#include <RcppArmadillo.h>

#include <cmath>
#include <limits>
#include <vector>

#include "iteration_history.h"
#include "model_kernels.h"
#include "projected_ascent.h"
#include "rcpp_conversions.h"
#include "solver_status.h"
// [[Rcpp::depends(RcppArmadillo)]]

namespace {

  // Number of iterations used to estimate the convergence rate.
  constexpr int rate_window = 100;
  // The iterations stop early when the estimated number of iterations needed
  // to converge exceeds this factor times the remaining budget, on two
  // consecutive windows.
  constexpr double slow_factor = 10.0;

  struct BlvResult {
    arma::vec Z;
    arma::mat Y;
    int iterations = 0;
    int evaluations = 0;
    double gap = R_PosInf;
    double potential = NA_REAL;
    double constraint_residual = 0.0;
    double rate = NA_REAL;
    blvim::SolverStatus status;
    blvim::IterationHistory history;
  };

}  // namespace

// Original Boltzmann-Lotka-Volterra iterations of the Harris and Wilson model,
// with the linear (Harris and Wilson, 1978) or the quadratic (Wilson, 2008)
// update rule.
//
// Convergence is assessed as for the projected gradient ascent, using the
// duality gap of the potential maximisation on the unit simplex, computed at
// U = kappa Z / sum(kappa Z) (the flows do not depend on the scale of Z). For
// the quadratic rule, whose iterates are not on the weighted simplex, the
// relative constraint residual |sum(kappa Z) - sum(X)| / sum(X) must also be
// small. The iterations stop when the normalised residual
// max(gap / (1 + scale), constraint_residual) is below precision. The
// returned Z, Y and potential correspond to the same (last evaluated) iterate.
//
// The convergence rate of the normalised residual is estimated over windows of
// rate_window iterations. When it is below one but so close to one that the
// precision cannot be reached within the remaining iterations, the iterations
// stop early with a "slow convergence" status. The flows Y are NULL when
// return_flows is false.
// [[Rcpp::export(rng = false)]]
Rcpp::List blv(const arma::mat& costs,
               const arma::vec& X,
               double alpha,
               double beta,
               const arma::vec& Z_init,
               const arma::vec& kappa,
               double epsilon,
               int iter_max,
               double precision,
               bool quadratic,
               bool use_kappa,
               bool record_history = false,
               double active_tolerance = 1e-5,
               bool return_flows = true) {
  // exp(-beta c_ij), with each row scaled by its maximum to avoid underflows.
  // The row scaling cancels from the flows.
  const blvim::ScaledKernel kernel = blvim::scaled_kernel(costs, beta);
  const arma::mat& W = kernel.W;
  const arma::vec& log_row_scale = kernel.log_row_scale;
  const double X_tot = arma::sum(X);
  const double log_X_part = X_tot * std::log(X_tot) - X_tot;

  BlvResult out;
  arma::vec Z(Z_init);
  // logarithms of the residuals of the last rate_window + 1 iterations, the
  // one of iteration k at index k % (rate_window + 1)
  std::vector<double> log_residuals(rate_window + 1);
  const auto log_residual = [&log_residuals](int k) -> double& {
    return log_residuals[k % (rate_window + 1)];
  };
  // Z^alpha, A and X / A of the last valid iterate, from which the flows
  // and the potential are computed after the iterations
  arma::vec last_Z_alpha;
  arma::vec last_A;
  arma::vec last_XA;
  int slow_windows = 0;
  bool converged = false;
  blvim::SolverCode code = blvim::SolverCode::maximum_iterations;
  const char* message = "maximum iteration reached";

  int iter = 0;
  for(;; iter++) {
    if((iter & 63) == 0)
      Rcpp::checkUserInterrupt();
    const arma::vec Z_alpha = arma::pow(Z, alpha);
    const arma::vec A = W * Z_alpha;
    if(!Z.is_finite() || Z.min() < 0.0 || !A.is_finite() || A.min() <= 0.0) {
      code = blvim::SolverCode::invalid_state;
      message = "invalid state";
      break;
    }
    // one step of the production constrained model: the flows received by
    // the destinations, D_j = Z_j^alpha sum_i W_ij X_i / A_i, without the
    // flow matrix
    const arma::vec XA = X / A;
    const arma::vec weights = W.t() * XA;
    const arma::vec D = Z_alpha % weights;
    ++out.evaluations;
    last_Z_alpha = Z_alpha;
    last_A = A;
    last_XA = XA;
    // convergence assessment on the unit simplex
    const arma::vec kZ = kappa % Z;
    const double total = arma::sum(kZ);
    const arma::vec U = kZ / total;
    arma::vec gradient(U.n_elem, arma::fill::zeros);
    const arma::uvec positive = arma::find(U > 0.0);
    gradient.elem(positive) = D.elem(positive) / U.elem(positive);
    // at a vanishing destination, g_j = D_j / U_j is replaced by its limit
    // (total / kappa_j) Z_j^(alpha - 1) (W' (X / A))_j: 0 for alpha > 1, finite
    // for alpha = 1 and infinite for alpha < 1
    const arma::uvec vanishing = arma::find(U <= 0.0);
    if(vanishing.n_elem > 0 && alpha <= 1.0) {
      if(alpha < 1.0) {
        gradient.elem(vanishing).fill(R_PosInf);
      } else {
        gradient.elem(vanishing) =
            total * weights.elem(vanishing) / kappa.elem(vanishing);
      }
    }
    double scale;
    blvim::simplex_gap(gradient, U, out.gap, scale);
    out.constraint_residual =
        quadratic ? std::abs(total - X_tot) / X_tot : 0.0;
    const double residual =
        std::max(out.gap / (1.0 + scale), out.constraint_residual);
    log_residual(iter) =
        std::log(std::max(residual, std::numeric_limits<double>::min()));
    if(iter >= rate_window) {
      out.rate = std::exp((log_residual(iter) -
                           log_residual(iter - rate_window)) / rate_window);
    }
    if(record_history) {
      blvim::IterationRecord record;
      record.iteration = iter;
      record.residual = out.gap;
      // potential f(Z) = (1 / alpha) sum_i X_i log S_i - sum_j kappa_j Z_j,
      // stored as the merit of the projected ascent (see ascent_history())
      const double potential =
          blvim::origin_potential(X, arma::log(A) + log_row_scale, alpha) -
          total;
      record.merit = log_X_part - potential;
      record.line_search_reductions = 0;
      record.minimum_U = U.min();
      record.active = static_cast<int>(arma::accu(U > active_tolerance));
      record.beta = beta;
      out.history.push_back(record);
    }
    if(!std::isfinite(out.gap)) {
      // for alpha < 1, a vanishing destination stays at zero with both
      // update rules, while the maximum of the potential is interior
      code = blvim::SolverCode::non_interior_state;
      message = "stuck on a face";
      break;
    }
    if(residual <= precision) {
      converged = true;
      break;
    }
    if(iter >= iter_max) {
      break;
    }
    if(iter >= 2 * rate_window && iter % rate_window == 0) {
      bool slow = false;
      if(out.rate < 1.0) {
        const double needed =
            (std::log(precision) - log_residual(iter)) / std::log(out.rate);
        slow = needed > slow_factor * (iter_max - iter);
      }
      slow_windows = slow ? slow_windows + 1 : 0;
      if(slow_windows >= 2) {
        code = blvim::SolverCode::slow_convergence;
        message = "slow convergence";
        break;
      }
    }
    // dynamic part
    arma::vec target = D;
    if(use_kappa) {
      target /= kappa;
    }
    arma::vec delta_Z = target - Z;
    if(quadratic) {
      delta_Z %= Z;
    }
    const arma::vec Z_new = Z + epsilon * delta_Z;
    if(record_history) {
      const arma::vec kZ_new = kappa % Z_new;
      out.history.back().step_norm =
          arma::norm(kZ_new / arma::sum(kZ_new) - U, 2);
      out.history.back().accepted_scale = epsilon;
    }
    Z = Z_new;
  }
  out.iterations = iter;
  out.Z = Z;
  // flows of the last valid iterate (the last evaluated one, unless the
  // iterations stopped on an invalid state)
  if(return_flows && out.evaluations > 0)
    out.Y = blvim::assemble_flows(W, last_XA, last_Z_alpha);
  // potential of the returned Z, the last valid iterate unless the
  // iterations stopped on an invalid state
  const arma::vec A_final = code == blvim::SolverCode::invalid_state
                                ? arma::vec(W * arma::pow(Z, alpha))
                                : last_A;
  out.potential =
      blvim::origin_potential(X, arma::log(A_final) + log_row_scale, alpha) -
      arma::dot(kappa, Z);
  if(converged)
    blvim::set_solver_status(out, blvim::SolverCode::converged, "converged");
  else
    blvim::set_solver_status(out, code, message);

  Rcpp::List output = Rcpp::List::create(
      Rcpp::Named("Y") = return_flows ? Rcpp::wrap(out.Y) : R_NilValue,
      Rcpp::Named("iter") = out.iterations,
      Rcpp::Named("Z") = out.Z, Rcpp::Named("eval") = out.evaluations,
      Rcpp::Named("gap") = out.gap,
      Rcpp::Named("potential") = out.potential,
      Rcpp::Named("constraint_residual") = out.constraint_residual,
      Rcpp::Named("rate") = out.rate,
      Rcpp::Named("status") = out.status.message,
      Rcpp::Named("converged") = out.status.converged);
  if(record_history) {
    output.push_back(blvim::solver_status_list(out.status), "solver_status");
    output.push_back(blvim::iteration_history_frame(out.history), "history");
  }
  return output;
}
