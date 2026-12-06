#pragma once

// Kernels of the production constrained model shared by the solvers: the
// interaction kernel W_ij = exp(-beta c_ij) / kappa_j^alpha, the flows and the
// potential.
//
// The solvers work either in Z (the attractivenesses, without kappa in the
// kernel) or in U = kappa Z / sum(X) on the unit simplex (with kappa in the
// kernel), with A_i = sum_j W_ij V_j where V = Z^alpha or U^alpha.

#include <RcppArmadillo.h>

#include <cmath>

namespace blvim {

// Logarithm of the kernel, -beta c_ij - alpha log kappa_j. The term of kappa
// is left out when kappa is empty.
inline arma::mat log_kernel(const arma::mat& costs,
                            double beta,
                            double alpha = 0.0,
                            const arma::vec& kappa = arma::vec()) {
  arma::mat log_W = -beta * costs;
  if(!kappa.is_empty())
    log_W.each_row() -= (alpha * arma::log(kappa)).t();
  return log_W;
}

// The kernel with each row scaled by its maximum, W_ij = exp(log_W_ij -
// log_row_scale_i) with log_row_scale_i = max_j log_W_ij, so that the largest
// value of each row is one and the rows do not underflow at large beta. The
// row scaling cancels from the flows, the gradient of the potential and the
// relative changes of A.
struct ScaledKernel {
  arma::mat W;
  arma::vec log_row_scale;
};

inline ScaledKernel scaled_kernel(const arma::mat& costs,
                                  double beta,
                                  double alpha = 0.0,
                                  const arma::vec& kappa = arma::vec()) {
  ScaledKernel kernel;
  arma::mat log_W = log_kernel(costs, beta, alpha, kappa);
  kernel.log_row_scale = arma::max(log_W, 1);
  log_W.each_col() -= kernel.log_row_scale;
  kernel.W = arma::exp(log_W);
  return kernel;
}

// Flows Y_ij = X_i W_ij V_j / A_i, from X / A (one value per origin) and V
// (Z^alpha or U^alpha, one value per destination): the row scaling of W
// cancels with the one of A.
inline arma::mat assemble_flows(const arma::mat& W,
                                const arma::vec& X_over_A,
                                const arma::vec& V) {
  arma::mat Y = W;
  Y.each_row() %= V.t();
  Y.each_col() %= X_over_A;
  return Y;
}

// The origin part of the potential, sum_i X_i log S_i / alpha, from the
// log S_i. The origins with a zero production are left out of the sum (their
// S_i can be zero).
inline double origin_potential(const arma::vec& X,
                               const arma::vec& log_S,
                               double alpha) {
  double total = 0.0;
  for(arma::uword i = 0; i < X.n_elem; ++i) {
    if(X[i] > 0.0)
      total += X[i] * log_S[i];
  }
  return total / alpha;
}

// Potential of the model, f = sum_i X_i log S_i / alpha - sum_j kappa_j Z_j
// with S_i = sum_j exp(-beta c_ij) Z_j^alpha, at U = kappa Z / X_tot: log_A
// is log sum_j W_ij U_j^alpha, for the kernel with kappa, plus its log row
// scale if it is scaled, and U_total is sum_j U_j. As S_i = X_tot^alpha A_i
// (times the row scale), f = sum_i X_i log A_i / alpha + X_tot log X_tot -
// X_tot U_total.
inline double potential_on_simplex(const arma::vec& X,
                                   const arma::vec& log_A,
                                   double alpha,
                                   double U_total) {
  const double X_tot = arma::accu(X);
  return origin_potential(X, log_A, alpha) + X_tot * std::log(X_tot) -
         X_tot * U_total;
}

}  // namespace blvim
