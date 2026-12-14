## symmetric two zone city of Osawa, Akamatsu and Kogure (2025): unit total
## production and kappa, phi = exp(-beta) for a unit distance
two_zone_model <- function(alpha, phi, Z = c(0.5, 0.5)) {
  blvim(matrix(c(0, 1, 1, 0), 2), c(0.5, 0.5), alpha, -log(phi), Z,
    bipartite = FALSE
  )
}

## random configurations with several active and inactive destinations
stability_test_model <- function(seed, alpha = 1.5, beta = 10) {
  config <- create_locations(20, 25, seed = seed, kappa = TRUE)
  blvim(config$costs, config$X, alpha, beta, config$Z, kappa = config$kappa)
}

## Jacobian of the linear dynamics on the active destinations (reference)
linear_jacobian <- function(model) {
  active <- sim_active(model)
  sim_residual_jacobian(model)[active, active] /
    sim_conversion(model)[active]
}

test_that("stability is NA when it cannot be computed", {
  config <- create_locations(40, 50, seed = 0)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_true(is.na(sim_stability(model)))
  expect_true(is.na(sim_stability_margin(model)))
  expect_true(is.na(sim_sensitivity(model)))
})

test_that("stability matches the two zone analytical results", {
  alpha <- 1.2
  for (phi in c(0.2, 0.3, 0.6, 0.8)) {
    stability <- sim_stability(two_zone_model(alpha, phi))
    expected <- 4 * alpha * phi / (1 + phi)^2 - 1
    expect_equal(stability$eigenvalues, expected)
    expect_equal(stability$margin, expected)
    expect_equal(stability$stable, expected < 0)
    expect_equal(stability$index, as.integer(expected > 0))
    ## the sign of the slowest direction is arbitrary for this symmetric case
    expect_equal(abs(unname(stability$slowest_direction)), rep(1 / sqrt(2), 2))
    expect_equal(sum(stability$slowest_direction), 0)
    expect_length(stability$transverse, 0)
  }
})

test_that("concentration on a single destination is stable for alpha > 1", {
  model <- two_zone_model(1.2, 0.3, c(1, 0))
  expect_equal(attractiveness(model), c(1, 0))
  stability <- sim_stability(model)
  expect_length(stability$eigenvalues, 0)
  expect_equal(unname(stability$transverse), -1)
  expect_equal(stability$margin, -1)
  expect_true(stability$stable)
  expect_equal(stability$index, 0L)
  expect_true(all(is.na(stability$slowest_direction)))
  expect_equal(stability$active, c(TRUE, FALSE))
})

test_that("stability eigenvalues are those of the linear dynamics", {
  for (seed in 1:4) {
    model <- stability_test_model(seed)
    expect_true(sim_converged(model))
    stability <- sim_stability(model)
    active <- stability$active
    kappa <- sim_conversion(model)
    jacobian <- linear_jacobian(model)
    ## the eigenvalue -1 of the direction Z* is removed
    reference <- sort(eigen(jacobian, only.values = TRUE)$values)
    reference <- reference[-which.min(abs(reference + 1))]
    expect_equal(sort(stability$eigenvalues), reference, tolerance = 1e-6)
    expect_true(all(stability$eigenvalues >= -1 - 1e-8))
    expect_true(all(diff(stability$eigenvalues) <= 0))
    expect_equal(stability$margin, max(c(stability$eigenvalues, -1)))
    ## eigenvectors are tangent eigenvectors of the Jacobian
    vectors <- stability$eigenvectors
    expect_equal(nrow(vectors), length(active))
    expect_true(all(vectors[!active, ] == 0))
    expect_equal(as.vector(crossprod(kappa, vectors)),
      rep(0, ncol(vectors)),
      tolerance = 1e-8
    )
    expect_equal(jacobian %*% vectors[active, ],
      sweep(vectors[active, ], 2, stability$eigenvalues, "*"),
      tolerance = 1e-6, ignore_attr = TRUE
    )
    expect_equal(stability$slowest_direction, vectors[, 1])
    expect_equal(sqrt(sum(stability$slowest_direction^2)), 1)
    expect_equal(unname(stability$transverse), rep(-1, sum(!active)))
  }
})

test_that("transverse rates for alpha = 1 are the derivatives of the flows", {
  model <- stability_test_model(1, alpha = 1, beta = 6)
  stability <- sim_stability(model)
  inactive <- which(!stability$active)
  expect_true(length(inactive) > 0)
  kappa <- sim_conversion(model)
  h <- 1e-7
  for (k in seq_along(inactive)) {
    j <- inactive[k]
    Z <- attractiveness(model)
    Z[!stability$active] <- 0
    Z[j] <- h
    D <- colSums(we_oc(
      costs(model), production(model), 1, inverse_cost(model), Z
    ))
    expect_equal(unname(stability$transverse[k]), D[j] / (h * kappa[j]) - 1,
      tolerance = 1e-5
    )
  }
})

test_that("equilibria are stable for alpha < 1, including tiny destinations", {
  config <- create_locations(20, 25, seed = 1)
  for (alpha in c(0.5, 0.95)) {
    model <- blvim(config$costs, config$X, alpha, 1, precision = 1e-10)
    stability <- sim_stability(model)
    expect_true(stability$stable)
    ## the eigenvalues are between -1 and alpha - 1, reached here as there
    ## are more destinations than origins (up to the destinations below the
    ## activity threshold, left out of the restricted model)
    expect_true(all(stability$eigenvalues >= -1 - 1e-4))
    expect_true(all(stability$eigenvalues <= alpha - 1 + 1e-4))
    expect_equal(stability$margin, alpha - 1, tolerance = 1e-4)
  }
  ## for alpha = 0.95, destinations below the activity threshold are positive:
  ## their rate is close to alpha - 1
  expect_gt(length(stability$transverse), 0)
  expect_true(all(attractiveness(model) > 0))
  expect_equal(unname(stability$transverse),
    rep(0.95 - 1, length(stability$transverse)),
    tolerance = 1e-4
  )
  ## an exact zero is unstable for alpha < 1
  face <- blvim(config$costs, config$X, 0.95, 1,
    c(rep(0, 5), rep(sum(config$X) / 20, 20)),
    algorithm = "linear"
  )
  stability <- sim_stability(face)
  expect_false(stability$stable)
  expect_equal(unname(stability$transverse), rep(Inf, 5))
  ## for alpha very close to one, some attractivenesses underflow to zero in a
  ## converged model: they keep the rate alpha - 1
  distances <- french_cities_distances[1:30, 1:30] / 1000
  model <- blvim(distances, rep(1, 30), 0.9999, 1 / 200, bipartite = FALSE)
  expect_true(sim_converged(model))
  expect_true(any(attractiveness(model) == 0))
  stability <- sim_stability(model)
  expect_true(stability$stable)
  expect_equal(stability$margin, 0.9999 - 1, tolerance = 1e-3)
})

test_that("stability parameters are checked", {
  model <- two_zone_model(1.2, 0.2)
  expect_error(sim_stability(model, tolerance = -1))
  expect_error(sim_stability(model, tolerance = NULL))
  expect_error(sim_stability(model, active_tolerance = 0))
})

test_that("degenerate equilibria are detected", {
  ## critical value of phi for alpha = 1.2
  alpha <- 1.2
  phi <- (sqrt(alpha) - sqrt(alpha - 1))^2
  stability <- sim_stability(two_zone_model(alpha, phi))
  expect_true(is.na(stability$stable))
})

test_that("an exact tie gives a degenerate equilibrium for alpha = 1", {
  ## a single origin at the same cost of two destinations: the maxima of the
  ## potential form a segment
  model <- blvim(matrix(c(1, 1, 2), 1), 1, 1, 1, rep(1 / 3, 3),
    precision = 1e-10
  )
  ## a point of the segment (not its middle, in general)
  expect_equal(sum(attractiveness(model)[1:2]), 1)
  expect_equal(attractiveness(model)[3], 0)
  stability <- sim_stability(model)
  expect_true(is.na(stability$stable))
  expect_match(format(stability), "degenerate", all = FALSE)
  ## the equilibrium does not depend smoothly on the parameters
  expect_warning(sensitivity <- sim_sensitivity(model), "singular")
  expect_true(all(is.na(sensitivity[1:2, ])))
  expect_equal(unname(sensitivity[3, ]), c(0, 0))
})

test_that("stability is printed correctly", {
  expect_snapshot({
    sim_stability(two_zone_model(1.2, 0.2))
    sim_stability(two_zone_model(1.2, 0.6))
    sim_stability(two_zone_model(1.2, 0.3, c(1, 0)))
    sim_stability(stability_test_model(2))
  })
})

test_that("stability works on sim_list", {
  config <- create_locations(10, 10, seed = 3, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.1, 1.5), c(1, 2, 4),
    config$Z,
    bipartite = FALSE
  )
  stabilities <- sim_stability(models)
  expect_length(stabilities, length(models))
  margins <- grid_sim_stability_margin(models)
  expect_equal(margins, sapply(stabilities, function(x) x$margin))
  for (k in seq_along(models)) {
    expect_equal(margins[k], sim_stability_margin(models[[k]]))
  }
  sensitivities <- sim_sensitivity(models)
  expect_length(sensitivities, length(models))
  expect_equal(sensitivities[[2]], sim_sensitivity(models[[2]]))
})

## Newton refinement of an equilibrium on its active destinations: the
## precision of the gradient ascent is not sufficient for finite differences
refine_equilibrium <- function(config, alpha, beta, Z) {
  active <- Z > 0
  costs <- config$costs[, active, drop = FALSE]
  kappa <- config$kappa[active]
  for (k in 1:20) {
    D <- colSums(we_oc(costs, config$X, alpha, beta, Z[active]))
    jacobian <- residual_jacobian(
      costs, config$X, alpha, beta, Z[active], kappa
    )
    Z[active] <- Z[active] - solve(jacobian, D - kappa * Z[active])
  }
  Z
}

test_that("sensitivity matches finite differences", {
  h <- 1e-4
  alpha <- 1.5
  beta <- 10
  for (seed in 1:3) {
    config <- create_locations(20, 25, seed = seed, kappa = TRUE)
    model <- blvim(config$costs, config$X, alpha, beta, config$Z,
      kappa = config$kappa
    )
    Z <- refine_equilibrium(config, alpha, beta, attractiveness(model))
    model$Z <- Z
    sensitivity <- sim_sensitivity(model)
    expect_equal(colnames(sensitivity), c("alpha", "beta"))
    expect_equal(nrow(sensitivity), length(Z))
    expect_true(any(Z == 0))
    expect_true(all(sensitivity[Z == 0, ] == 0))
    expect_equal(as.vector(crossprod(config$kappa, sensitivity)), c(0, 0),
      tolerance = 1e-8
    )
    fd_beta <- (refine_equilibrium(config, alpha, beta + h, Z) -
      refine_equilibrium(config, alpha, beta - h, Z)) / (2 * h)
    fd_alpha <- (refine_equilibrium(config, alpha + h, beta, Z) -
      refine_equilibrium(config, alpha - h, beta, Z)) / (2 * h)
    expect_equal(sensitivity[, "beta"], fd_beta, tolerance = 1e-6)
    expect_equal(sensitivity[, "alpha"], fd_alpha, tolerance = 1e-6)
  }
})

test_that("sensitivity handles infinite costs", {
  h <- 1e-4
  alpha <- 0.9
  beta <- 0.25
  config <- create_locations(6, 5, seed = 1)
  ## destination 2, unreachable from origin 1, close to the other origins
  config$costs[1, 2] <- Inf
  config$costs[-1, 2] <- 0.01
  config$kappa <- rep(1, 5)
  model <- blvim(config$costs, config$X, alpha, beta, config$Z,
    precision = 1e-10
  )
  Z <- refine_equilibrium(config, alpha, beta, attractiveness(model))
  expect_true(all(Z > 0.1))
  model$Z <- Z
  sensitivity <- sim_sensitivity(model)
  expect_false(anyNA(sensitivity))
  fd_beta <- (
    refine_equilibrium(config, alpha, beta + h, Z) -
      refine_equilibrium(config, alpha, beta - h, Z)
  ) / (2 * h)
  fd_alpha <- (
    refine_equilibrium(config, alpha + h, beta, Z) -
      refine_equilibrium(config, alpha - h, beta, Z)
  ) / (2 * h)
  expect_equal(sensitivity[, "beta"], fd_beta, tolerance = 1e-6)
  expect_equal(sensitivity[, "alpha"], fd_alpha, tolerance = 1e-6)
})

test_that("sensitivity in other parameters matches finite differences", {
  h <- 1e-4
  alpha <- 1.5
  beta <- 10
  config <- create_locations(20, 25, seed = 2, kappa = TRUE)
  model <- blvim(config$costs, config$X, alpha, beta, config$Z,
    kappa = config$kappa
  )
  Z <- refine_equilibrium(config, alpha, beta, attractiveness(model))
  model$Z <- Z
  equilibrium <- function(alpha, beta) {
    refine_equilibrium(config, alpha, beta, Z)
  }
  ## the cost scale 1 / beta
  sensitivity <- sim_sensitivity(model, cost_parameter = "cost_scale")
  expect_equal(colnames(sensitivity), c("alpha", "cost_scale"))
  expect_false(attr(sensitivity, "elasticity"))
  ## the same relative step as for beta
  scale <- 1 / beta
  h_scale <- h * scale / beta
  fd_scale <- (
    equilibrium(alpha, 1 / (scale + h_scale)) -
      equilibrium(alpha, 1 / (scale - h_scale))
  ) / (2 * h_scale)
  expect_equal(sensitivity[, "cost_scale"], fd_scale, tolerance = 1e-6)
  expect_equal(sensitivity[, "alpha"], sim_sensitivity(model)[, "alpha"])
  ## alpha and gamma = beta / alpha, alpha at fixed gamma
  sensitivity <- sim_sensitivity(model, cost_parameter = "beta/alpha")
  expect_equal(colnames(sensitivity), c("alpha", "beta/alpha"))
  gamma <- beta / alpha
  fd_gamma <- (
    equilibrium(alpha, (gamma + h) * alpha) -
      equilibrium(alpha, (gamma - h) * alpha)
  ) / (2 * h)
  fd_alpha <- (
    equilibrium(alpha + h, gamma * (alpha + h)) -
      equilibrium(alpha - h, gamma * (alpha - h))
  ) / (2 * h)
  expect_equal(sensitivity[, "beta/alpha"], fd_gamma, tolerance = 1e-6)
  expect_equal(sensitivity[, "alpha"], fd_alpha, tolerance = 1e-6)
  expect_equal(as.vector(crossprod(config$kappa, sensitivity)), c(0, 0),
    tolerance = 1e-8
  )
})

test_that("sensitivity gives elasticities", {
  config <- create_locations(20, 25, seed = 1, kappa = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 10, config$Z,
    kappa = config$kappa
  )
  Z <- attractiveness(model)
  active <- sim_active(model)
  expect_true(any(!active))
  for (cost_parameter in c("beta", "cost_scale", "beta/alpha")) {
    derivatives <- sim_sensitivity(model, cost_parameter = cost_parameter)
    elasticities <- sim_sensitivity(model,
      cost_parameter = cost_parameter, elasticity = TRUE
    )
    expect_s3_class(elasticities, "sim_sensitivity")
    expect_true(attr(elasticities, "elasticity"))
    value <- c(
      alpha = 1.5, beta = 10, cost_scale = 1 / 10, "beta/alpha" = 10 / 1.5
    )
    for (parameter in colnames(derivatives)) {
      expect_equal(
        elasticities[active, parameter],
        derivatives[active, parameter] * value[[parameter]] / Z[active]
      )
      expect_true(all(elasticities[!active, parameter] == 0))
    }
  }
  ## relations between the elasticities of the parametrisations
  e_beta <- sim_sensitivity(model, elasticity = TRUE)
  e_scale <- sim_sensitivity(model,
    cost_parameter = "cost_scale", elasticity = TRUE
  )
  e_ratio <- sim_sensitivity(model,
    cost_parameter = "beta/alpha", elasticity = TRUE
  )
  expect_equal(e_scale[, "cost_scale"], -e_beta[, "beta"])
  expect_equal(e_ratio[, "beta/alpha"], e_beta[, "beta"])
  expect_equal(e_ratio[, "alpha"], e_beta[, "alpha"] + e_beta[, "beta"])
})

test_that("sensitivity checks its new parameters", {
  config <- create_locations(10, 10, seed = 3)
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_error(
    sim_sensitivity(model, cost_parameter = "range"), "cost_parameter"
  )
  expect_error(sim_sensitivity(model, elasticity = NA), "elasticity")
  expect_error(
    sim_sensitivity(model, elasticity = c(TRUE, FALSE)), "elasticity"
  )
})
