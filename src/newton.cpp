// [[Rcpp::depends(RcppArmadillo)]]
#include <RcppArmadillo.h>

#include <algorithm>
#include <cmath>
#include <limits>
#include <utility>

#include "iteration_history.h"
#include "model_kernels.h"
#include "rcpp_conversions.h"
#include "solver_status.h"

namespace {

  // Maximal number of step reductions of the Newton line search, before a
  // fixed-point step is taken instead.
  constexpr int newton_max_linesearch = 10;
  // Sufficient decrease of the norm of the residual in the line search.
  constexpr double newton_sufficient_decrease = 1e-4;
  // Mass given to the uniform distribution to lift a starting point with zero
  // coordinates into the interior of the simplex.
  constexpr double interior_lift = 1e-6;

  // log(sum(exp(m_ij))) over each column of m, as a column vector, robust to
  // underflows. m is taken by value and overwritten (pass a temporary or move
  // it to avoid a copy).
  arma::vec log_sum_exp_cols(arma::mat m) {
    const arma::rowvec m_max = arma::max(m, 0);
    m.each_row() -= m_max;
    m = arma::exp(m);
    return (m_max + arma::log(arma::sum(m, 0))).t();
  }

  double log_sum_exp(const arma::vec& v) {
    const double v_max = v.max();
    return v_max + std::log(arma::accu(arma::exp(v - v_max)));
  }

  // State of the log-Newton iterations at v = log U, with U on the unit
  // simplex (log_sum_exp(v) = 0). All the quantities are computed in logs:
  // at alpha < 1, the attractivenesses of some destinations can be
  // astronomically small but positive.
  struct LogState {
    arma::vec v;      // log U_j
    arma::mat log_P;  // log P_ij, P_ij = W_ij U_j^alpha / A_i
    arma::mat P;      // P_ij
    arma::vec log_A;  // log A_i, A_i = sum_j W_ij U_j^alpha
    arma::vec log_D;  // log D_j, D_j = sum_i X_i P_ij
    arma::vec F;      // F_j = log(X_tot U_j / D_j)
    double norm_F = R_PosInf;
  };

  // Equilibrium equations of the model in U = kappa Z / sum(X), with
  // W_ij = exp(-beta c_ij) / kappa_j^alpha.
  class LogModel {
   public:
    LogModel(const arma::mat& costs, const arma::vec& X, double alpha,
             double beta, const arma::vec& kappa)
        : alpha_(alpha),
          log_W_(blvim::log_kernel(costs, beta, alpha, kappa)),
          X_(X),
          log_X_(arma::log(X)),
          X_tot_(arma::accu(X)) {
      log_X_tot_ = std::log(X_tot_);
    }

    LogState evaluate(const arma::vec& v_raw) const {
      LogState s;
      s.v = v_raw - log_sum_exp(v_raw);
      s.log_P = log_W_;
      s.log_P.each_row() += alpha_ * s.v.t();
      // log A_i = m_i + log(sum_j exp(log_P_ij - m_i)), m_i the maximum of
      // the row (robust to underflows); the exponentials give P
      const arma::vec row_max = arma::max(s.log_P, 1);
      s.log_P.each_col() -= row_max;
      s.P = arma::exp(s.log_P);
      const arma::vec row_sum = arma::sum(s.P, 1);
      const arma::vec log_row_sum = arma::log(row_sum);
      s.log_A = row_max + log_row_sum;
      s.log_P.each_col() -= log_row_sum;
      s.P.each_col() /= row_sum;
      arma::mat log_XP = s.log_P;
      log_XP.each_col() += log_X_;
      s.log_D = log_sum_exp_cols(std::move(log_XP));
      s.F = log_X_tot_ + s.v - s.log_D;
      s.norm_F = arma::norm(s.F, 2);
      return s;
    }

    // Jacobian of F with respect to v: J = (1 - alpha) I + alpha M, with
    // M_jk = sum_i q_ij P_ik and q_ij = X_i P_ij / D_j. M is row stochastic,
    // so that the inverse of J has an infinity norm of at most 1 / (1 - alpha).
    arma::mat jacobian(const LogState& s) const {
      // q_ij computed in logs: D_j can underflow with P_ij
      arma::mat Q = s.log_P;
      Q.each_col() += log_X_;
      Q.each_row() -= s.log_D.t();
      Q = arma::exp(Q);
      arma::mat J = alpha_ * (Q.t() * s.P);
      J.diag() += 1.0 - alpha_;
      return J;
    }

    // Duality gap max_j g_j - sum_j g_j U_j, with g_j = D_j / U_j: as
    // sum_j g_j U_j = X_tot, the gap is X_tot (exp(-min F) - 1). Its scale is
    // max(1, X_tot, max g), as in simplex_gap(). F is finite for valid data
    // (all the quantities are computed in logs): the gap is NaN otherwise.
    double gap(const LogState& s, double& scale) const {
      if(!s.F.is_finite()) {
        scale = 1.0;
        return R_NaN;
      }
      const double excess = -s.F.min();
      scale = std::max({1.0, X_tot_, X_tot_ * std::exp(excess)});
      return X_tot_ * std::expm1(excess);
    }

    // Fixed-point step U_j <- D_j / X_tot: the linear BLV update with
    // epsilon = 1. It increases the potential (minorisation-maximisation).
    arma::vec fixed_point(const LogState& s) const {
      return s.log_D - log_X_tot_;
    }

    // Minus the potential, up to a constant (see ascent_history()).
    double merit(const LogState& s) const {
      return -blvim::origin_potential(X_, s.log_A, alpha_);
    }

    arma::mat flows(const LogState& s) const {
      arma::mat Y = s.P;
      Y.each_col() %= X_;
      return Y;
    }

    double X_tot() const { return X_tot_; }

   private:
    double alpha_;
    arma::mat log_W_;
    arma::vec X_;
    arma::vec log_X_;
    double X_tot_;
    double log_X_tot_;
  };

  struct NewtonResult {
    int iterations = 0;
    int evaluations = 0;
    double gap = R_PosInf;
    blvim::SolverStatus status;
    blvim::IterationHistory history;
  };

}  // namespace

// Newton method in log coordinates for the equilibrium of the model when
// alpha < 1. The potential is then strictly concave in U and its maximum, the
// unique equilibrium, is in the interior of the simplex. The method solves
// F(v) = log(X_tot U / D(U)) = 0 in v = log U, with a backtracking line search
// on the norm of F; when the line search fails, a fixed-point step (linear BLV
// update with epsilon = 1) is taken instead. Convergence is assessed with the
// duality gap of the potential maximisation, as for the other algorithms.
// Destinations that no origin can reach (infinite costs) receive no flow:
// their attractiveness is zero at the maximum, which is the one of the model
// restricted to the other destinations. The flows Y are NULL when
// return_flows is false.
// [[Rcpp::export(rng = false)]]
Rcpp::List blv_newton(const arma::mat& costs,
                      const arma::vec& X,
                      double alpha,
                      double beta,
                      const arma::vec& Z_init,
                      const arma::vec& kappa,
                      int iter_max,
                      double precision,
                      bool record_history = false,
                      double active_tolerance = 1e-5,
                      bool return_flows = true) {
  if(!(alpha > 0.0 && alpha < 1.0))
    Rcpp::stop("The Newton method requires 0 < alpha < 1.");
  const arma::vec U_init = kappa % Z_init;
  if(!U_init.is_finite() || U_init.min() < 0.0 || arma::accu(U_init) <= 0.0)
    Rcpp::stop("Invalid starting point.");
  const arma::uvec reachable =
      arma::find(arma::any(costs < R_PosInf, 0).t());
  if(reachable.is_empty())
    Rcpp::stop("No destination can be reached.");
  const bool restricted = reachable.n_elem < costs.n_cols;
  const arma::vec kappa_reachable = kappa.elem(reachable);
  const LogModel model(costs.cols(reachable), X, alpha, beta,
                       kappa_reachable);
  const double eps = std::numeric_limits<double>::epsilon();
  const double log_active = std::log(active_tolerance);

  // starting point in the interior of the simplex (uniform when its mass is
  // on unreachable destinations only)
  arma::vec U = U_init.elem(reachable);
  if(arma::accu(U) <= 0.0)
    U.ones();
  U /= arma::accu(U);
  if(U.min() <= 0.0)
    U = (1.0 - interior_lift) * U + interior_lift / U.n_elem;
  LogState state = model.evaluate(arma::log(U));

  NewtonResult out;
  out.evaluations = 1;
  bool converged = false;
  bool stalled = false;
  blvim::SolverCode code = blvim::SolverCode::maximum_iterations;
  const char* message = "maximum iteration reached";

  int iter = 0;
  for(;; ++iter) {
    if((iter & 63) == 0)
      Rcpp::checkUserInterrupt();
    double scale;
    out.gap = model.gap(state, scale);
    if(record_history) {
      blvim::IterationRecord record;
      record.iteration = iter;
      record.residual = out.gap;
      record.merit = model.merit(state);
      record.minimum_U = restricted ? 0.0 : std::exp(state.v.min());
      record.active = static_cast<int>(arma::accu(state.v > log_active));
      record.beta = beta;
      out.history.push_back(record);
    }
    if(out.gap <= precision + precision * scale) {
      converged = true;
      break;
    }
    if(stalled) {
      code = blvim::SolverCode::step_too_small;
      message = "stalled";
      break;
    }
    if(!std::isfinite(out.gap)) {
      code = blvim::SolverCode::invalid_state;
      message = "invalid state";
      break;
    }
    if(iter >= iter_max)
      break;

    // Newton direction, with a backtracking line search on the norm of F
    arma::vec direction;
    const bool solved = arma::solve(direction, model.jacobian(state), -state.F,
                                    arma::solve_opts::no_approx);
    LogState next;
    double step = 1.0;
    int reductions = 0;
    bool accepted = false;
    if(solved && direction.is_finite()) {
      for(; reductions < newton_max_linesearch; ++reductions) {
        next = model.evaluate(state.v + step * direction);
        ++out.evaluations;
        if(next.F.is_finite() &&
           next.norm_F <=
               (1.0 - newton_sufficient_decrease * step) * state.norm_F) {
          accepted = true;
          break;
        }
        step *= 0.5;
      }
    }
    if(!accepted) {
      next = model.evaluate(model.fixed_point(state));
      ++out.evaluations;
      step = 1.0;
    }
    if(record_history) {
      out.history.back().step_norm =
          arma::norm(arma::exp(next.v) - arma::exp(state.v), 2);
      out.history.back().accepted_scale = step;
      out.history.back().line_search_reductions = reductions;
    }
    // the iterations stall when the steps are below the accuracy of v
    const double change = arma::abs(next.v - state.v).max();
    stalled = !(change > 10.0 * eps * std::max(1.0, arma::abs(state.v).max()));
    state = std::move(next);
  }
  out.iterations = iter;
  if(converged)
    blvim::set_solver_status(out, blvim::SolverCode::converged, "converged");
  else
    blvim::set_solver_status(out, code, message);

  // Z = X_tot U / kappa, zero for the unreachable destinations
  arma::vec Z(costs.n_cols, arma::fill::zeros);
  Z.elem(reachable) = model.X_tot() * arma::exp(state.v) / kappa_reachable;
  SEXP Y = R_NilValue;
  if(return_flows) {
    arma::mat flows(costs.n_rows, costs.n_cols, arma::fill::zeros);
    flows.cols(reachable) = model.flows(state);
    Y = Rcpp::wrap(flows);
  }
  // the unreachable destinations do not contribute to the S_i
  const double potential = blvim::potential_on_simplex(
      X, state.log_A, alpha, arma::accu(arma::exp(state.v)));
  Rcpp::List output = Rcpp::List::create(
      Rcpp::Named("Z") = Z, Rcpp::Named("Y") = Y,
      Rcpp::Named("iter") = out.iterations,
      Rcpp::Named("eval") = out.evaluations,
      Rcpp::Named("gap") = out.gap,
      Rcpp::Named("potential") = potential,
      Rcpp::Named("status") = out.status.message,
      Rcpp::Named("converged") = out.status.converged);
  if(record_history) {
    output.push_back(blvim::solver_status_list(out.status), "solver_status");
    output.push_back(blvim::iteration_history_frame(out.history), "history");
  }
  return output;
}
