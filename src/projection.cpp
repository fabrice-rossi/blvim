// [[Rcpp::depends(RcppArmadillo)]]
#include "projection.h"

#include <RcppArmadillo.h>
#include <cmath>
#include <iomanip>
#include <limits>
#include <sstream>

// The three projections compute
//
//   z_j = max(y_j - lambda m_j, 0) with sum_j w_j z_j = C
//
// for a nonnegative "metric" m and positive weights w: the Euclidean
// projection onto the unit simplex (m = w = 1, C = 1), the projection onto the
// unit simplex for the norm sum_j v_j^2 / metric_j (m = metric, w = 1, C = 1;
// the coordinates with a zero metric are fixed: they are not moved, apart from
// clipping at zero) and the projection onto the weighted simplex
// sum_j kappa_j z_j = C (m = w = kappa). They share a single implementation,
// project_onto_simplex(): the policies below only give m and w (and the
// weighted mass), the unit case being specialised at compile time so that it
// accesses no metric vector at all.
//
// g(lambda) = sum_j w_j max(y_j - lambda m_j, 0) - C is convex, nonincreasing
// and piecewise linear: on the set A of the active coordinates (those with a
// positive y_j - lambda m_j), it is sum_A w_j y_j - lambda sum_A w_j m_j - C,
// hence the Newton step lambda = (sum_A w_j y_j - C) / sum_A w_j m_j, which
// finds the root in a finite number of steps.
namespace {

  struct UnitSimplex {
    static constexpr bool unit = true;
    static constexpr bool has_fixed = false;
    double m(arma::uword) const { return 1.0; }
    double w(arma::uword) const { return 1.0; }
    double wm(arma::uword) const { return 1.0; }
    double mass(const arma::vec& z) const { return arma::accu(z); }
  };

  struct MetricSimplex {
    static constexpr bool unit = false;
    static constexpr bool has_fixed = true;
    const arma::vec& metric;
    double m(arma::uword j) const { return metric[j]; }
    double w(arma::uword) const { return 1.0; }
    double wm(arma::uword j) const { return metric[j]; }
    double mass(const arma::vec& z) const { return arma::accu(z); }
  };

  struct WeightedSimplex {
    static constexpr bool unit = false;
    static constexpr bool has_fixed = false;
    const arma::vec& kappa;
    double m(arma::uword j) const { return kappa[j]; }
    double w(arma::uword j) const { return kappa[j]; }
    double wm(arma::uword j) const { return kappa[j] * kappa[j]; }
    double mass(const arma::vec& z) const { return arma::dot(kappa, z); }
  };

  // a coordinate is free when it can move, that is when m_j > 0
  template <typename Policy>
  inline bool is_free(const Policy& policy, arma::uword j) {
    if constexpr(Policy::has_fixed)
      return policy.m(j) > 0.0;
    else
      return true;
  }

  // value of g(lambda) + C given sum_A w_j y_j, the fixed coordinates
  // contributing their (constant) mass
  template <typename Policy>
  inline double active_mass(double sum_wy, double fixed_mass) {
    if constexpr(Policy::has_fixed)
      return sum_wy + fixed_mass;
    else
      return sum_wy;
  }

  // y_j - lambda m_j > 0, that is coordinate j is active, tested without the
  // subtraction
  template <typename Policy>
  inline bool is_active(const Policy& policy,
                        double y_j,
                        double lambda,
                        arma::uword j) {
    return y_j > lambda * policy.m(j);
  }

  inline double positive_part(double v) {
    return v > 0.0 ? v : 0.0;
  }

  template <typename Policy>
  arma::vec project_onto_simplex(const arma::vec& y_in,
                                 const Policy& policy,
                                 double C,
                                 double tol,
                                 int max_iter) {
    const arma::uword p = y_in.n_elem;
    if(p == 0)
      return arma::vec();
    if(p == 1)
      return arma::vec({C / policy.w(0)});

    // The projection of y + c m is the one of y. When max(y) is huge (huge
    // gradients in the projected ascent), the rounding errors of y - lambda m
    // exceed the tolerance (catastrophic cancellations): we shift the free
    // coordinates so that their max(y / m) is 0. The shift changes the
    // rounding errors of the projection, so it is only used when needed, to
    // keep the results unchanged otherwise. The criterion is relative to the
    // total mass C.
    double max_ratio = -std::numeric_limits<double>::infinity();
    double max_free = -std::numeric_limits<double>::infinity();
    if constexpr(Policy::unit) {
      // the two maxima are equal: Armadillo's max() is faster than the loop
      max_free = max_ratio = y_in.max();
    } else {
      for(arma::uword j = 0; j < p; ++j) {
        if(is_free(policy, j)) {
          const double ratio = y_in[j] / policy.m(j);
          if(ratio > max_ratio)
            max_ratio = ratio;
          if(y_in[j] > max_free)
            max_free = y_in[j];
        }
      }
    }
    const bool shifted =
        max_free * std::numeric_limits<double>::epsilon() > tol * std::abs(C);
    const double shift = shifted ? max_ratio : 0.0;
    arma::vec y = y_in;
    if(shifted)
      for(arma::uword j = 0; j < p; ++j)
        if(is_free(policy, j))
          y[j] -= shift * policy.m(j);

    // 1. Initialise lambda at a lower bound of the root: with all the free
    // coordinates active, g(lambda) >= 0, and Newton steps then increase
    // lambda monotonically to the root.
    double sum_wy = 0.0;
    double sum_wm = 0.0;
    double fixed_mass = 0.0;
    arma::uword count_active = 0;
    for(arma::uword j = 0; j < p; ++j) {
      if(is_free(policy, j)) {
        sum_wy += policy.w(j) * y[j];
        if constexpr(!Policy::unit)
          sum_wm += policy.wm(j);
        count_active++;
      } else {
        fixed_mass += positive_part(y[j]);
      }
    }
    if constexpr(Policy::unit)
      sum_wm = static_cast<double>(count_active);
    double lambda = (active_mass<Policy>(sum_wy, fixed_mass) - C) / sum_wm;

    // 2. Newton iterations
    for(int iter = 0; iter < max_iter; ++iter) {
      sum_wy = 0.0;
      sum_wm = 0.0;
      arma::uword count = 0;
      // Scalar loop avoids intermediate memory allocation
      for(arma::uword j = 0; j < p; ++j) {
        if(is_free(policy, j) && is_active(policy, y[j], lambda, j)) {
          sum_wy += policy.w(j) * y[j];
          if constexpr(!Policy::unit)
            sum_wm += policy.wm(j);
          count++;
        }
      }
      // an unchanged active set means that lambda is the root
      if(count == 0 || count == count_active)
        break;
      count_active = count;
      if constexpr(Policy::unit)
        sum_wm = static_cast<double>(count);
      const double lambda_new =
          (active_mass<Policy>(sum_wy, fixed_mass) - C) / sum_wm;
      if(!(lambda_new > lambda))
        break;
      lambda = lambda_new;
    }

    // 3. Construct the final z (no memory allocation)
    arma::vec z(p);
    sum_wm = 0.0;
    arma::uword count = 0;
    for(arma::uword j = 0; j < p; ++j) {
      if(!is_free(policy, j)) {
        z[j] = positive_part(y[j]);
        continue;
      }
      if(is_active(policy, y[j], lambda, j)) {
        // (the positive part protects against a contraction of the
        // subtraction into a fused multiply-add, impossible when m = 1)
        if constexpr(Policy::unit)
          z[j] = y[j] - lambda;
        else
          z[j] = positive_part(y[j] - lambda * policy.m(j));
        if constexpr(!Policy::unit)
          sum_wm += policy.wm(j);
        count++;
      } else {
        z[j] = 0.0;
      }
    }
    if constexpr(Policy::unit)
      sum_wm = static_cast<double>(count);

    // 4. Remove the rounding error on the mass, keeping the structure of the
    // solution (this is a small change of lambda)
    const double correction =
        sum_wm > 0.0 ? (C - policy.mass(z)) / sum_wm : 0.0;
    if(std::abs(correction) < std::numeric_limits<double>::epsilon() *
                                  std::abs(C)) {
      // a correction below the precision would be lost when spread: apply it
      // only to the largest value
      const arma::uword pivot = z.index_max();
      z[pivot] += sum_wm * correction / policy.w(pivot);
    } else {
      for(arma::uword j = 0; j < p; ++j) {
        if(is_free(policy, j) && z[j] > 0.0)
          z[j] = positive_part(z[j] + correction * policy.m(j));
      }
    }

    // final check of the returned point. z >= 0 is guaranteed by the
    // construction above we just need to test the mass
    const double tolerance = tol * std::abs(C);
    const double mass_error = std::abs(policy.mass(z) - C);
    if(mass_error > tolerance) {
      // # nocov start
      std::ostringstream message;
      message << std::scientific
              << "Cannot project within the specified precision: "
              << "mass error = " << mass_error << ", tolerance = " << tolerance
              << ", correction = " << correction;
      Rcpp::stop(message.str());
      // # nocov end
    }
    return z;
  }

}  // namespace

// Projection onto the weighted simplex sum(kappa * z) = C
arma::vec project_weighted_simplex(const arma::vec& y_in,
                                   const arma::vec& kappa,
                                   double C,
                                   double tol,
                                   int max_iter) {
  return project_onto_simplex(y_in, WeightedSimplex{kappa}, C, tol, max_iter);
}

// Projection onto the unit simplex
arma::vec project_simplex(const arma::vec& y_in, double tol, int max_iter) {
  return project_onto_simplex(y_in, UnitSimplex{}, 1.0, tol, max_iter);
}

// Projection onto the unit simplex for the norm sum_j v_j^2 / metric_j, that is
// z_j = max(y_j - lambda * metric_j, 0) with sum(z) = 1. Coordinates with a
// zero metric are not moved (apart from clipping at zero). metric must be
// nonnegative with at least one positive value.
arma::vec project_simplex_metric(const arma::vec& y_in,
                                 const arma::vec& metric,
                                 double tol,
                                 int max_iter) {
  return project_onto_simplex(y_in, MetricSimplex{metric}, 1.0, tol, max_iter);
}

// Starting points of the ascent. The flows depend only on the ratios of the
// attractivenesses, so that a nonnegative point y and c y (c > 0) describe the
// same state: a nonnegative point with a positive mass is rescaled to the
// target mass, its zero coordinates staying zero. Other points (negative or
// non finite coordinates, zero mass) are projected. A projection would change
// the state of a nonnegative point whose mass differs from the target: it
// spreads a missing mass over all the coordinates, reviving the zero ones
// (with alpha > 1, a zero attractiveness is absorbing for the ascent, so that
// a start on a face must stay on that face), and removes an excess of mass
// from all the coordinates, killing the small ones. Even with the right mass,
// projecting computes y - lambda with lambda close to 0, which turns the zero
// coordinates into rounding errors of either sign. (The projections of the
// line search must not use this shortcut: it would distort tiny steps.)
static bool rescale_nonnegative_point(const arma::vec& y,
                                      const arma::vec& kappa,
                                      double C,
                                      arma::vec& z) {
  if(y.n_elem == 0 || !y.is_finite() || y.min() < 0.0)
    return false;
  const double mass = arma::dot(kappa, y);
  if(!(mass > 0.0) || !std::isfinite(mass))
    return false;
  z = y * (C / mass);
  return true;
}

// Starting point on the weighted simplex sum(kappa % z) = C.
arma::vec start_on_weighted_simplex(const arma::vec& y,
                                    const arma::vec& kappa,
                                    double C,
                                    double tol,
                                    int max_iter) {
  arma::vec z;
  if(rescale_nonnegative_point(y, kappa, C, z))
    return z;
  return project_onto_simplex(y, WeightedSimplex{kappa}, C, tol, max_iter);
}

// Starting point on the unit simplex.
arma::vec start_on_simplex(const arma::vec& y, double tol, int max_iter) {
  arma::vec z;
  if(rescale_nonnegative_point(y, arma::ones<arma::vec>(y.n_elem), 1.0, z))
    return z;
  return project_simplex(y, tol, max_iter);
}
