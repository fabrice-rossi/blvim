#include <RcppArmadillo.h>

#include "model_kernels.h"
// [[Rcpp::depends(RcppArmadillo)]]

// Flows of Wilson's production constrained maximum entropy model,
// Y_ij = X_i Z_j^alpha exp(-beta c_ij) / sum_k Z_k^alpha exp(-beta c_ik).
// The kernel exp(-beta c_ij) is scaled by the maximum of each row (see
// scaled_kernel()), so that the flows of an origin whose terms all underflow
// remain finite.
// [[Rcpp::export(rng = false)]]
arma::mat we_oc(const arma::mat& costs,
                const arma::vec& X,
                double alpha,
                double beta,
                const arma::vec& Z) {
  const blvim::ScaledKernel kernel = blvim::scaled_kernel(costs, beta);
  const arma::vec Z_alpha = arma::pow(Z, alpha);
  return blvim::assemble_flows(kernel.W, X / (kernel.W * Z_alpha), Z_alpha);
}
