// [[Rcpp::depends(RcppArmadillo)]]
#include <RcppArmadillo.h>
#include <iomanip>
#include <limits>
#include <sstream>

// Relative tolerance on the mass of a nonnegative starting point under which
// the point is considered to be already in the simplex.
inline double feasibility_tolerance(arma::uword p) {
  return 1e3 * std::numeric_limits<double>::epsilon() *
         static_cast<double>(p);
}

inline void eval_g_and_gprime(double lambda,
                              const arma::vec& y,
                              const arma::vec& kappa,
                              double C,
                              double& g,
                              double& g_prime) {
  g = -C;
  g_prime = 0.0;
  arma::uword p = y.n_elem;
  for(arma::uword i = 0; i < p; ++i) {
    double val = y[i] - lambda * kappa[i];
    if(val > 0.0) {
      g += kappa[i] * val;
      g_prime -= kappa[i] * kappa[i];
    }
  }
}

// Projection onto the weighted simplex
// [[Rcpp::export]]
arma::vec project_weighted_simplex(const arma::vec& y_in,
                                   const arma::vec& kappa,
                                   double sum_kappa_sq,
                                   double C,
                                   double tol,
                                   int max_iter) {
  arma::uword p = y_in.n_elem;
  if(p == 0)
    return arma::vec();
  if(p == 1)
    return arma::vec({C / kappa[0]});

  // The projection of y + c kappa is the one of y: when some values are
  // huge, shifting y so that max(y / kappa) = 0 avoids cancellations (see
  // project_simplex(), the criterion is relative to the total mass C).
  const double shift =
      y_in.max() * std::numeric_limits<double>::epsilon() > tol * std::abs(C)
          ? arma::max(y_in / kappa)
          : 0.0;
  const arma::vec y = y_in - shift * kappa;

  // 1. Analytical bounds calculation in O(p)
  double sum_kappa_y = arma::dot(kappa, y);
  double max_ratio = y[0] / kappa[0];
  for(arma::uword i = 1; i < p; ++i) {
    double ratio = y[i] / kappa[i];
    if(ratio > max_ratio)
      max_ratio = ratio;
  }

  double lambda_low = (sum_kappa_y - C) / sum_kappa_sq;
  double lambda_high = max_ratio - (C / sum_kappa_sq);

  // Initial guess at the midpoint of analytical bounds
  double lambda = 0.5 * (lambda_low + lambda_high);

  for(int iter = 0; iter < max_iter; ++iter) {
    double g, g_prime;
    eval_g_and_gprime(lambda, y, kappa, C, g, g_prime);

    // Tighten active bracket
    if(g > 0.0) {
      lambda_low = lambda;
    } else {
      lambda_high = lambda;
    }

    // Convergence check on function value or interval width
    if(std::abs(g) < tol || (lambda_high - lambda_low) < tol)
      break;

    // 2. Proposed Newton-Raphson Step
    double lambda_next;
    if(g_prime < -1e-12) {
      lambda_next = lambda - (g / g_prime);
      if(lambda_next <= lambda_low || lambda_next >= lambda_high) {
        lambda_next = 0.5 * (lambda_low + lambda_high);
      }
    } else {
      lambda_next = 0.5 * (lambda_low + lambda_high);  // Force safeguard
    }

    lambda = lambda_next;
  }

  // Construct final Z
  arma::vec z(p);
  for(arma::uword i = 0; i < p; ++i) {
    z[i] = std::max(y[i] - lambda * kappa[i], 0.0);
  }
  return z;
}

// Projection onto the simplex
// [[Rcpp::export]]
arma::vec project_simplex(const arma::vec& y_in, double tol, int max_iter) {
  arma::uword p = y_in.n_elem;
  if(p == 0)
    return arma::vec();
  if(p == 1)
    return arma::vec({1.0});

  // The projection of y + c is the one of y. When max(y) is huge (huge
  // gradients in the projected ascent), the rounding errors of y - lambda
  // exceed the tolerance (catastrophic cancellations): we shift y so that
  // max(y) = 0. The shift changes the rounding errors of the projection, so it
  // is only used when needed, to keep the results unchanged otherwise.
  const double max_y_in = y_in.max();
  const double shift =
      max_y_in * std::numeric_limits<double>::epsilon() > tol ? max_y_in : 0.0;
  const arma::vec y = y_in - shift;

  // 1. Initialize lambda
  double lambda = (max_y_in - shift) - 1.0 / static_cast<double>(p);

  // 2. Newton Iterations
  for(int iter = 0; iter < max_iter; ++iter) {
    double sum_active = 0.0;
    arma::uword count_active = 0;

    // Scalar loop avoids intermediate memory allocation
    for(arma::uword j = 0; j < p; ++j) {
      if(y[j] > lambda) {
        sum_active += y[j];
        count_active++;
      }
    }

    double lambda_new = (sum_active - 1.0) / static_cast<double>(count_active);

    if(std::abs(lambda - lambda_new) < tol) {
      lambda = lambda_new;
      break;
    }
    lambda = lambda_new;
  }

  // Construct final Z
  // no memory allocation
  arma::vec z(p);
  arma::uword count_active = 0;
  for(size_t i = 0; i < p; ++i) {
    if(y[i] > lambda) {
      z[i] = y[i] - lambda;
      count_active++;
    } else {
      z[i] = 0.0;
    }
  }
  const double correction =
      (1.0 - arma::accu(z)) / static_cast<double>(count_active);

  if(std::abs(correction) < std::numeric_limits<double>::epsilon()) {
    // apply only to the largest value
    const arma::uword pivot = z.index_max();
    z[pivot] += static_cast<double>(count_active) * correction;
  } else {
    // spread the correction
    for(arma::uword j = 0; j < p; ++j) {
      if(z(j) > 0.0) {
        z(j) += correction;
      }
    }
  }
  // final check of the returned point. z>=0 is guaranteed by the construction
  // above we just need to test the sum
  double mass_error = std::abs(arma::accu(z) - 1.0);
  if(mass_error > tol) {
    // # nocov start
    std::ostringstream message;
    message << std::scientific
            << "Cannot project within the specified precision: "
            << "mass error = " << mass_error << ", tolerance = " << tol
            << ", correction = " << correction;
    Rcpp::stop(message.str());
    // # nocov end
  }
  return z;
}

// Projection onto the unit simplex for the norm sum_j v_j^2 / metric_j, that is
// z_j = max(y_j - lambda * metric_j, 0) with sum(z) = 1. Coordinates with a
// zero metric are not moved (apart from clipping at zero). metric must be
// nonnegative with at least one positive value.
// [[Rcpp::export]]
arma::vec project_simplex_metric(const arma::vec& y_in,
                                 const arma::vec& metric,
                                 double tol,
                                 int max_iter) {
  arma::uword p = y_in.n_elem;
  if(p == 0)
    return arma::vec();
  if(p == 1)
    return arma::vec({1.0});

  // The projection of y + c metric is the one of y: when some values are
  // huge, shifting the free coordinates so that their max(y / metric) is 0
  // avoids cancellations (see project_simplex(), same criterion).
  arma::vec y = y_in;
  {
    double shift = -std::numeric_limits<double>::infinity();
    double max_free = -std::numeric_limits<double>::infinity();
    for(arma::uword j = 0; j < p; ++j)
      if(metric[j] > 0.0) {
        shift = std::max(shift, y[j] / metric[j]);
        max_free = std::max(max_free, y[j]);
      }
    if(max_free * std::numeric_limits<double>::epsilon() > tol)
      for(arma::uword j = 0; j < p; ++j)
        if(metric[j] > 0.0)
          y[j] -= shift * metric[j];
  }

  // g(lambda) = sum_j max(y_j - lambda metric_j, 0) - 1 is convex and
  // nonincreasing. Starting with all free coordinates active gives g >= 0, and
  // Newton steps then increase lambda monotonically to the root, in a finite
  // number of steps as g is piecewise linear.
  double fixed_mass = 0.0;
  double sum_y = 0.0;
  double sum_metric = 0.0;
  arma::uword count_active = 0;
  for(arma::uword j = 0; j < p; ++j) {
    if(metric[j] > 0.0) {
      sum_y += y[j];
      sum_metric += metric[j];
      count_active++;
    } else {
      fixed_mass += std::max(y[j], 0.0);
    }
  }
  double lambda = (sum_y + fixed_mass - 1.0) / sum_metric;
  for(int iter = 0; iter < max_iter; ++iter) {
    sum_y = 0.0;
    sum_metric = 0.0;
    arma::uword count = 0;
    for(arma::uword j = 0; j < p; ++j) {
      if(metric[j] > 0.0 && y[j] - lambda * metric[j] > 0.0) {
        sum_y += y[j];
        sum_metric += metric[j];
        count++;
      }
    }
    if(count == 0 || count == count_active)
      break;
    count_active = count;
    const double lambda_new = (sum_y + fixed_mass - 1.0) / sum_metric;
    if(!(lambda_new > lambda))
      break;
    lambda = lambda_new;
  }

  arma::vec z(p);
  sum_metric = 0.0;
  for(arma::uword j = 0; j < p; ++j) {
    if(metric[j] > 0.0) {
      z[j] = std::max(y[j] - lambda * metric[j], 0.0);
      if(z[j] > 0.0)
        sum_metric += metric[j];
    } else {
      z[j] = std::max(y[j], 0.0);
    }
  }
  // remove the rounding error on the mass, keeping the structure of the
  // solution (this is a small change of lambda)
  const double correction =
      sum_metric > 0.0 ? (1.0 - arma::accu(z)) / sum_metric : 0.0;
  for(arma::uword j = 0; j < p; ++j) {
    if(metric[j] > 0.0 && z[j] > 0.0)
      z[j] = std::max(z[j] + correction * metric[j], 0.0);
  }
  double mass_error = std::abs(arma::accu(z) - 1.0);
  if(mass_error > tol) {
    // # nocov start
    std::ostringstream message;
    message << std::scientific
            << "Cannot project within the specified precision: "
            << "mass error = " << mass_error << ", tolerance = " << tol;
    Rcpp::stop(message.str());
    // # nocov end
  }
  return z;
}

// Starting points of the ascent. A point of a proper face of the simplex, that
// is a nonnegative point with at least one zero coordinate and whose mass is
// within the feasibility tolerance of the target, is only rescaled; other
// points are projected. Projecting a point of the simplex computes y - lambda
// with lambda close to 0, which turns its zero coordinates into rounding errors
// of either sign, hence possibly into tiny positive values. With alpha > 1, a
// zero attractiveness is absorbing for the ascent while a tiny positive one may
// give a huge gradient: a starting point on a face must stay on that face. (The
// projections themselves must not use this shortcut: in the line search, it
// would distort tiny steps. Interior points are projected as before to keep
// the results unchanged.)
static bool rescale_face_point(const arma::vec& y,
                               const arma::vec& kappa,
                               double C,
                               arma::vec& z) {
  const arma::uword p = y.n_elem;
  if(p == 0 || y.min() != 0.0)
    return false;
  const double mass = arma::dot(kappa, y);
  if(!(mass > 0.0) ||
     std::abs(mass - C) > feasibility_tolerance(p) * std::abs(C))
    return false;
  z = y * (C / mass);
  return true;
}

// Starting point on the weighted simplex sum(kappa % z) = C.
// [[Rcpp::export]]
arma::vec start_on_weighted_simplex(const arma::vec& y,
                                    const arma::vec& kappa,
                                    double C,
                                    double tol,
                                    int max_iter) {
  arma::vec z;
  if(rescale_face_point(y, kappa, C, z))
    return z;
  return project_weighted_simplex(y, kappa, arma::dot(kappa, kappa), C, tol,
                                  max_iter);
}

// Starting point on the unit simplex.
// [[Rcpp::export]]
arma::vec start_on_simplex(const arma::vec& y, double tol, int max_iter) {
  arma::vec z;
  if(rescale_face_point(y, arma::ones<arma::vec>(y.n_elem), 1.0, z))
    return z;
  return project_simplex(y, tol, max_iter);
}
