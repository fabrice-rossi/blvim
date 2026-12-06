// [[Rcpp::depends(RcppArmadillo)]]
#include <RcppArmadillo.h>

// this file contains R exports used to test in isolation some of the C++
// components used in the higher level functions.

#include "projection.h"

using namespace Rcpp;

namespace blvim_test {
  NumericVector as_r_vector(const arma::vec& x) {
    return NumericVector(x.begin(), x.end());
  }
}  // namespace blvim_test

// Projections onto simplices and starting points of the ascent (see
// projection.cpp). The default tolerance is the one used by the tests, not
// the one of the production code.
// [[Rcpp::export(rng = false)]]
NumericVector cpp_test_project_simplex(const arma::vec& y,
                                       double tol = 1e-9,
                                       int max_iter = 50) {
  return blvim_test::as_r_vector(project_simplex(y, tol, max_iter));
}

// [[Rcpp::export(rng = false)]]
NumericVector cpp_test_project_simplex_metric(const arma::vec& y,
                                              const arma::vec& metric,
                                              double tol = 1e-9,
                                              int max_iter = 50) {
  return blvim_test::as_r_vector(
      project_simplex_metric(y, metric, tol, max_iter));
}

// [[Rcpp::export(rng = false)]]
NumericVector cpp_test_project_weighted_simplex(const arma::vec& y,
                                                const arma::vec& kappa,
                                                double C,
                                                double tol = 1e-9,
                                                int max_iter = 50) {
  return blvim_test::as_r_vector(project_weighted_simplex(
      y, kappa, arma::dot(kappa, kappa), C, tol, max_iter));
}

// [[Rcpp::export(rng = false)]]
NumericVector cpp_test_start_on_simplex(const arma::vec& y,
                                        double tol = 1e-9,
                                        int max_iter = 50) {
  return blvim_test::as_r_vector(start_on_simplex(y, tol, max_iter));
}

// [[Rcpp::export(rng = false)]]
NumericVector cpp_test_start_on_weighted_simplex(const arma::vec& y,
                                                 const arma::vec& kappa,
                                                 double C,
                                                 double tol = 1e-9,
                                                 int max_iter = 50) {
  return blvim_test::as_r_vector(
      start_on_weighted_simplex(y, kappa, C, tol, max_iter));
}
