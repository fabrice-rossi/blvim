#ifndef PROJECTION_H
#define PROJECTION_H

#include <RcppArmadillo.h>

// Projections onto simplices (a single implementation, see projection.cpp).
// tol is the tolerance of the iterations and of the final check of the mass
// (relative to C), max_iter the maximum number of iterations.

// Projection onto the weighted simplex sum(kappa % z) = C.
arma::vec project_weighted_simplex(const arma::vec& y,
                                   const arma::vec& kappa,
                                   double C,
                                   double tol,
                                   int max_iter);

// Euclidean projection onto the unit simplex.
arma::vec project_simplex(const arma::vec& y, double tol, int max_iter);

// Projection onto the unit simplex for the norm sum_j v_j^2 / metric_j.
arma::vec project_simplex_metric(const arma::vec& y,
                                 const arma::vec& metric,
                                 double tol,
                                 int max_iter);

// Starting points on the weighted and on the unit simplex: nonnegative points
// with a positive mass are rescaled, the other ones are projected.
arma::vec start_on_weighted_simplex(const arma::vec& y,
                                    const arma::vec& kappa,
                                    double C,
                                    double tol,
                                    int max_iter);

arma::vec start_on_simplex(const arma::vec& y, double tol, int max_iter);

#endif
