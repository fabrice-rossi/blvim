// [[Rcpp::depends(RcppArmadillo)]]
#include <RcppArmadillo.h>

#include <algorithm>
#include <cmath>
#include <limits>
#include <vector>

#include "iteration_history.h"
#include "model_kernels.h"
#include "projected_ascent.h"
#include "rcpp_conversions.h"
#include "solver_status.h"

// Sequential quadratic programming for alpha = 1.
//
// At alpha = 1, with U = kappa Z / X_tot and the kernel
// W_ij = exp(-beta c_ij) / kappa_j, the potential is, up to a constant,
//
//   Phi(U) = sum_i X_i log A_i - X_tot sum_j U_j,   A_i = sum_j W_ij U_j,
//
// a concave function, maximised over U >= 0: the constraint sum_j U_j = 1 is
// free, as the maximum of Phi along the ray {c U, c > 0} is at
// c = 1 / sum_j U_j. This is the estimation of the weights of a mixture with
// known components: the linear BLV update with epsilon = 1 is its EM
// algorithm, sublinear when the maximum has zeros, and the maximum is often
// ill-conditioned (nearly proportional columns of the kernel, inactive
// destinations close to activation), which slows down the gradient ascent.
// Each iteration minimises the quadratic model of -Phi subject to U >= 0 with
// a primal active set method, performs a backtracking line search on the
// segment towards its solution and rescales U onto the simplex, as in mixSQP
// (Kim, Carbonetto, Stephens and Anitescu, 2020, Journal of Computational and
// Graphical Statistics). On the simplex, the gradient g of
// sum_i X_i log A_i satisfies sum_j g_j U_j = X_tot, and the duality gap
// max_j g_j - X_tot bounds the distance to the maximum of the potential.

namespace {

  // Maximal number of iterations of the active set method of one quadratic
  // subproblem. An unfinished subproblem still gives an ascent direction.
  constexpr int sqp_max_inner = 50;
  // Maximal number of step reductions of the line search, before a
  // fixed-point step is taken instead.
  constexpr int sqp_max_linesearch = 50;
  // Sufficient increase of the potential in the line search.
  constexpr double sqp_sufficient_increase = 1e-4;
  // Ridge added to the Jacobi scaled Hessian of the quadratic subproblems
  // (the Hessian is singular when two destinations have proportional columns
  // in the kernel).
  constexpr double sqp_ridge = 1e-10;
  // Mass given to the uniform distribution to lift a starting point at which
  // a producing origin reaches none of the destinations.
  constexpr double sqp_interior_lift = 1e-6;
  // Maximal number of iterations taken once the duality gap has reached the
  // precision because the solution of the quadratic subproblem changes the
  // active destinations; the gap alone decides the convergence afterwards.
  constexpr int sqp_max_active_set_changes = 10;

  // Whether U and the solution x of a quadratic subproblem, rescaled onto the
  // simplex, have the same active destinations, those above tolerance (as in
  // sim_active()).
  bool same_active_set(const arma::vec& U, const arma::vec& x,
                       double tolerance) {
    const double total = arma::accu(x);
    if(!(total > 0.0) || !x.is_finite())
      return false;
    return arma::all((U > tolerance) == (x / total > tolerance));
  }

  // Minimises q(x) = x' H x / 2 + b' x subject to x >= 0 with a primal active
  // set method (Nocedal and Wright, 2006, Algorithm 16.3), starting from the
  // feasible point x, its zeros forming the initial working set. The equality
  // constrained subproblems are solved on the Jacobi scaled Hessian (the
  // bound constraints are invariant to a diagonal scaling), with a small
  // ridge. x is updated in place: it stays feasible and q(x) does not
  // increase. Returns the number of iterations.
  int active_set_qp(const arma::mat& H, const arma::vec& b, arma::vec& x) {
    const arma::uword p = x.n_elem;
    std::vector<bool> working(p);
    for(arma::uword j = 0; j < p; ++j) {
      working[j] = !(x[j] > 0.0);
      if(working[j])
        x[j] = 0.0;
    }
    const arma::vec dh = arma::sqrt(arma::clamp(
        H.diag(), std::numeric_limits<double>::min(), R_PosInf));
    int it = 1;
    for(; it <= sqp_max_inner; ++it) {
      arma::vec grad = H * x + b;
      std::vector<arma::uword> free_list;
      for(arma::uword j = 0; j < p; ++j) {
        if(!working[j])
          free_list.push_back(j);
      }
      if(!free_list.empty()) {
        const arma::uvec free = arma::conv_to<arma::uvec>::from(free_list);
        const arma::vec dh_free = dh.elem(free);
        arma::mat H_free = H.submat(free, free);
        H_free.each_col() /= dh_free;
        H_free.each_row() /= dh_free.t();
        H_free.diag() += sqp_ridge;
        arma::vec step;
        const arma::vec rhs = -grad.elem(free) / dh_free;
        if(!arma::solve(step, H_free, rhs,
                        arma::solve_opts::likely_sympd +
                            arma::solve_opts::no_approx) ||
           !step.is_finite())
          break;
        step /= dh_free;
        // ratio test: largest step in [0, 1] keeping x >= 0
        double scale = 1.0;
        arma::uword blocking = p;
        for(arma::uword k = 0; k < free.n_elem; ++k) {
          if(step[k] < 0.0) {
            const double ratio = -x[free[k]] / step[k];
            if(ratio < scale) {
              scale = ratio;
              blocking = free[k];
            }
          }
        }
        for(arma::uword k = 0; k < free.n_elem; ++k)
          x[free[k]] = std::max(0.0, x[free[k]] + scale * step[k]);
        if(blocking < p) {
          working[blocking] = true;
          x[blocking] = 0.0;
          continue;
        }
        grad = H * x + b;
      }
      // minimiser on the working set: release the constraint of the most
      // negative multiplier, if any
      arma::uword release = p;
      double most_negative = 0.0;
      for(arma::uword j = 0; j < p; ++j) {
        if(working[j] && grad[j] < most_negative &&
           grad[j] < -1e-12 * std::max(1.0, std::abs(b[j]))) {
          most_negative = grad[j];
          release = j;
        }
      }
      if(release == p)
        break;
      working[release] = false;
    }
    return std::min(it, sqp_max_inner);
  }

  // Model of the SQP iterations: the scaled kernel and the productions. The
  // origins with a zero production are left out of the potential and of its
  // derivatives (their A_i can be zero).
  class SqpModel {
   public:
    SqpModel(const arma::mat& costs, const arma::vec& X, double beta,
             const arma::vec& kappa)
        : kernel_(blvim::scaled_kernel(costs, beta, 1.0, kappa)),
          X_(X),
          producing_(arma::find(X > 0.0)),
          X_tot_(arma::accu(X)) {}

    const arma::mat& W() const { return kernel_.W; }
    double X_tot() const { return X_tot_; }

    // whether every producing origin reaches a destination with a positive U
    bool reaches_all(const arma::vec& A) const {
      return arma::all(A.elem(producing_) > 0.0);
    }

    // X_i / A_i, zero for the origins with a zero production
    arma::vec X_over_A(const arma::vec& A) const {
      arma::vec out(X_.n_elem, arma::fill::zeros);
      out.elem(producing_) = X_.elem(producing_) / A.elem(producing_);
      return out;
    }

    // sqrt(X_i) / A_i, zero for the origins with a zero production: the
    // Hessian of -Phi is B' B with B_ij = W_ij sqrt(X_i) / A_i
    arma::vec root_X_over_A(const arma::vec& A) const {
      arma::vec out(X_.n_elem, arma::fill::zeros);
      out.elem(producing_) =
          arma::sqrt(X_.elem(producing_)) / A.elem(producing_);
      return out;
    }

    // log A_i of the unscaled kernel
    arma::vec log_A(const arma::vec& A) const {
      return arma::log(A) + kernel_.log_row_scale;
    }

    // -Phi(U), up to a constant (infinite when a producing origin reaches no
    // active destination)
    double objective(const arma::vec& U, const arma::vec& A) const {
      if(!reaches_all(A))
        return R_PosInf;
      return -blvim::origin_potential(X_, arma::log(A), 1.0) +
             X_tot_ * arma::accu(U);
    }

    // minus the potential, up to a constant, for U on the simplex (see
    // ascent_history())
    double merit(const arma::vec& A) const {
      return -blvim::origin_potential(X_, log_A(A), 1.0);
    }

   private:
    blvim::ScaledKernel kernel_;
    arma::vec X_;
    arma::uvec producing_;
    double X_tot_;
  };

  struct SqpResult {
    int iterations = 0;
    int evaluations = 0;
    double gap = R_PosInf;
    blvim::SolverStatus status;
    blvim::IterationHistory history;
  };

}  // namespace

// Maximum of the potential of the model at alpha = 1, by sequential quadratic
// programming (see above). Convergence is assessed with the duality gap of the
// potential maximisation, as for the other algorithms, and with the active
// destinations (above active_tolerance) of the solution of the quadratic
// subproblem, which must be those of the current point. When the line search
// fails, a fixed-point step (linear BLV update with epsilon = 1) is taken
// instead. Unlike the gradient ascent and the BLV updates, the method can
// activate a destination whose starting attractiveness is zero. Destinations
// that no origin can reach (infinite costs) receive no flow: their
// attractiveness is zero at the maximum, which is the one of the model
// restricted to the other destinations. The flows Y are NULL when
// return_flows is false.
// [[Rcpp::export(rng = false)]]
Rcpp::List blv_sqp(const arma::mat& costs,
                   const arma::vec& X,
                   double beta,
                   const arma::vec& Z_init,
                   const arma::vec& kappa,
                   int iter_max,
                   double precision,
                   bool record_history = false,
                   double active_tolerance = 1e-5,
                   bool return_flows = true) {
  const arma::vec U_init = kappa % Z_init;
  if(!U_init.is_finite() || U_init.min() < 0.0 || arma::accu(U_init) <= 0.0)
    Rcpp::stop("Invalid starting point.");
  const arma::uvec reachable =
      arma::find(arma::any(costs < R_PosInf, 0).t());
  if(reachable.is_empty())
    Rcpp::stop("No destination can be reached.");
  const bool restricted = reachable.n_elem < costs.n_cols;
  const arma::vec kappa_reachable = kappa.elem(reachable);
  const SqpModel model(costs.cols(reachable), X, beta, kappa_reachable);
  const arma::mat& W = model.W();
  const double X_tot = model.X_tot();
  const double eps = std::numeric_limits<double>::epsilon();

  // starting point on the simplex (uniform when its mass is on unreachable
  // destinations only), lifted when a producing origin reaches none of its
  // active destinations
  arma::vec U = U_init.elem(reachable);
  if(arma::accu(U) <= 0.0)
    U.ones();
  U /= arma::accu(U);
  arma::vec A = W * U;
  if(!model.reaches_all(A)) {
    U = (1.0 - sqp_interior_lift) * U + sqp_interior_lift / U.n_elem;
    A = W * U;
  }
  double objective = model.objective(U, A);

  SqpResult out;
  out.evaluations = 1;
  bool converged = false;
  bool stalled = false;
  int active_set_changes = 0;
  blvim::SolverCode code = blvim::SolverCode::maximum_iterations;
  const char* message = "maximum iteration reached";

  int iter = 0;
  for(;; ++iter) {
    if((iter & 63) == 0)
      Rcpp::checkUserInterrupt();
    const arma::vec X_over_A = model.X_over_A(A);
    const arma::vec g = W.t() * X_over_A;
    double scale;
    blvim::simplex_gap(g, U, out.gap, scale);
    if(record_history) {
      blvim::IterationRecord record;
      record.iteration = iter;
      record.residual = out.gap;
      record.merit = model.merit(A);
      record.minimum_U = restricted ? 0.0 : U.min();
      record.active = static_cast<int>(arma::accu(U > active_tolerance));
      record.beta = beta;
      out.history.push_back(record);
    }
    // the gap certifies the potential, not the active destinations: when the
    // potential is flat between the maximum and a point where a destination
    // that vanishes at the maximum keeps a small attractiveness, this point
    // can reach the precision. The convergence also requires the solution of
    // the quadratic subproblem to keep the active destinations (see below),
    // unless no further step can be taken
    const bool gap_reached = out.gap <= precision + precision * scale;
    if(gap_reached &&
       (stalled || iter >= iter_max ||
        active_set_changes >= sqp_max_active_set_changes)) {
      converged = true;
      break;
    }
    if(!gap_reached) {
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
    }

    // quadratic model of -Phi at U: gradient X_tot - g, Hessian
    // H = W' diag(X / A^2) W, so that H U = g and the linear term of the
    // subproblem in x = U + d is X_tot - 2 g
    arma::mat B = W;
    B.each_col() %= model.root_X_over_A(A);
    const arma::mat H = B.t() * B;
    const arma::vec b = X_tot - 2.0 * g;
    arma::vec x = U;
    active_set_qp(H, b, x);
    if(gap_reached) {
      // the quadratic subproblem identifies the active destinations of the
      // maximum close to it: when it changes them, its step is taken
      if(same_active_set(U, x, active_tolerance)) {
        converged = true;
        break;
      }
      ++active_set_changes;
    }
    const arma::vec direction = x - U;
    const double slope = arma::dot(X_tot - g, direction);

    // backtracking line search on the segment [U, x], which is feasible. The
    // objective -Phi is convex along the segment, so that its derivative at
    // the trial point bounds its decrease: phi(t) <= phi(0) + t phi'(t). The
    // test on the derivative is used with the usual sufficient decrease
    // test, as the decrease close to the maximum is below the rounding errors
    // of the objective.
    const arma::vec W_direction = W * direction;
    const double direction_total = arma::accu(direction);
    arma::vec next_U;
    arma::vec next_A;
    double next_objective = R_PosInf;
    double step = 1.0;
    int reductions = 0;
    bool accepted = false;
    if(slope < 0.0 && direction.is_finite()) {
      for(; reductions < sqp_max_linesearch; ++reductions) {
        next_U = U + step * direction;
        next_A = A + step * W_direction;
        ++out.evaluations;
        if(model.reaches_all(next_A)) {
          const double next_slope =
              X_tot * direction_total -
              arma::dot(model.X_over_A(next_A), W_direction);
          next_objective = model.objective(next_U, next_A);
          if(next_slope <= sqp_sufficient_increase * slope ||
             next_objective <=
                 objective + sqp_sufficient_increase * step * slope) {
            accepted = true;
            break;
          }
        }
        step *= 0.5;
      }
    }
    if(accepted) {
      // rescaling onto the simplex maximises the potential along the ray
      const double total = arma::accu(next_U);
      next_U /= total;
      next_A /= total;
    } else {
      // fixed-point step U_j <- U_j g_j / X_tot, which stays on the simplex
      // and does not decrease the potential
      next_U = U % g / X_tot;
      next_U /= arma::accu(next_U);
      next_A = W * next_U;
      ++out.evaluations;
      step = 1.0;
    }
    next_objective = model.objective(next_U, next_A);
    if(record_history) {
      out.history.back().step_norm = arma::norm(next_U - U, 2);
      out.history.back().accepted_scale = step;
      out.history.back().line_search_reductions = reductions;
    }
    // the iterations stall when the steps are below the accuracy of U
    const double change = arma::abs(next_U - U).max();
    stalled = !(change > 10.0 * eps * U.max());
    U = std::move(next_U);
    A = std::move(next_A);
    objective = next_objective;
  }
  out.iterations = iter;
  if(converged)
    blvim::set_solver_status(out, blvim::SolverCode::converged, "converged");
  else
    blvim::set_solver_status(out, code, message);

  // Z = X_tot U / kappa, zero for the unreachable destinations
  arma::vec Z(costs.n_cols, arma::fill::zeros);
  Z.elem(reachable) = X_tot * U / kappa_reachable;
  SEXP Y = R_NilValue;
  if(return_flows) {
    arma::mat flows(costs.n_rows, costs.n_cols, arma::fill::zeros);
    flows.cols(reachable) = blvim::assemble_flows(W, model.X_over_A(A), U);
    Y = Rcpp::wrap(flows);
  }
  const double potential =
      blvim::potential_on_simplex(X, model.log_A(A), 1.0, arma::accu(U));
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
