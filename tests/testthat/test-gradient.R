test_that("blvim fulfills its contracts", {
  config <- create_locations(40, 50, seed = 0)
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z,
    precision = .Machine$double.eps^0.5,
    algorithm = "gradient_z"
  )
  ## correct dimensions
  expect_equal(dim(flows(model)), c(length(config$X), length(config$Z)))
  ## production constraints
  expect_equal(rowSums(flows(model)), config$X)
  expect_equal(production(model), config$X)
  ## attractiveness should equal to the destination flows
  ## as testthat comparison model is different from ours, we set at relatively
  ## high value of tolerance
  expect_equal(destination_flow(model), attractiveness(model),
    tolerance = 10 * (.Machine$double.eps^0.5)
  )
})

test_that("blvim fulfills its contracts with kappas", {
  config <- create_locations(40, 50, seed = 0)
  withr::local_seed(12)
  for (rep in 1:10) {
    kappas <- runif(length(config$Z), min = 0.5, max = 2)
    model <- blvim(config$costs, config$X, 1.5, 200, config$Z,
      kappa = kappas,
      precision = 1e-7,
      algorithm = "gradient_z",
    )
    expect_equal(dim(flows(model)), c(length(config$X), length(config$Z)))
    ## production constraints
    expect_equal(rowSums(flows(model)), config$X)
    expect_equal(production(model), config$X)
    ## attractiveness times kappas should equal to the destination flows
    ## as testthat comparison model is different from ours, we set at relatively
    ## high value of tolerance
    expect_equal(destination_flow(model), attractiveness(model) * kappas,
      tolerance = 10 * (.Machine$double.eps^0.5)
    )
    expect_equal(kappas, sim_conversion(model))
  }
})

test_that("blvim fulfills its contracts with kappas", {
  config <- create_locations(40, 50, seed = 0)
  withr::local_seed(12)
  for (rep in 1:10) {
    kappas <- runif(length(config$Z), min = 0.5, max = 2)
    model <- blvim(config$costs, config$X, 1.5, 200, config$Z,
      kappa = kappas,
      precision = 1e-7,
      algorithm = "automatic",
    )
    expect_equal(dim(flows(model)), c(length(config$X), length(config$Z)))
    ## production constraints
    expect_equal(rowSums(flows(model)), config$X)
    expect_equal(production(model), config$X)
    expect_equal(destination_flow(model), attractiveness(model) * kappas,
      tolerance = model$diagnostic$duality_gap
    )
    expect_equal(kappas, sim_conversion(model))
  }
})

test_that("blvim computes the BLV model", {
  config <- create_locations(40, 50, seed = 1)
  ## we compare the algorithms
  g_model <- blvim(config$costs, config$X, 1.5, 200, config$Z,
    algorithm = "gradient_z",
    precision = (.Machine$double.eps^0.5)
  )
  u_model <- blvim(config$costs, config$X, 1.5, 200, config$Z,
    precision = (.Machine$double.eps^0.5), algorithm = "automatic"
  )
  expect_equal(flows(g_model), flows(u_model))
  expect_equal(production(g_model), production(u_model))
  expect_equal(attractiveness(g_model), attractiveness(u_model),
    tolerance = max(
      g_model$diagnostic$duality_gap,
      u_model$diagnostic$duality_gap
    )
  )
})

test_that("blvim obeys to iteration control", {
  config <- create_locations(40, 50, seed = 2)
  for (k in seq(20L, 100L, by = 10L)) {
    model <- blvim(config$costs, config$X, 1.5, 200, config$Z, iter_max = k, algorithm = "gradient_z")
    expect_lte(sim_iterations(model), k + 1L)
    expect_true(sim_converged(model) == (sim_iterations(model) <= k))
  }
  for (k in seq(20L, 100L, by = 10L)) {
    model <- blvim(config$costs, config$X, 1.5, 200, config$Z, iter_max = k, algorithm = "automatic")
    expect_lte(sim_iterations(model), k + 1L)
    expect_true(sim_converged(model) == (sim_iterations(model) <= k))
  }
})

test_that("gradient and gradient_unit agree for a constant kappa", {
  config <- create_locations(40, 50, seed = 3)
  kappas <- rep(2.5, length(config$Z))
  g_model <- blvim(config$costs, config$X, 1.5, 200, config$Z,
    kappa = kappas, algorithm = "gradient_z"
  )
  u_model <- blvim(config$costs, config$X, 1.5, 200, config$Z,
    kappa = kappas, algorithm = "automatic"
  )
  expect_identical(attractiveness(g_model), attractiveness(u_model))
  expect_identical(sim_iterations(g_model), sim_iterations(u_model))
})

test_that("gradient follows the Euclidean geometry of the attractivenesses", {
  ## first step of the ascent in Z, computed directly in R
  fixture <- fixture_ascent(p = 6, beta = 2)
  X_tot <- sum(fixture$X)
  ## the (positive) starting point is rescaled onto the weighted simplex
  Z <- fixture$Z / sum(fixture$kappa * fixture$Z) * X_tot
  W <- exp(-fixture$beta * fixture$costs)
  A <- drop(W %*% Z^fixture$alpha)
  grad_Z <- Z^(fixture$alpha - 1) * drop(crossprod(W, fixture$X / A))
  ## rho_init is applied in U, to the gradient of the potential per unit of
  ## production, with a unit mean metric
  metric <- fixture$kappa^2
  rho_Z <- 1e-3 * X_tot / mean(metric)
  Z_new <- cpp_test_project_weighted_simplex(
    Z + rho_Z * grad_Z, fixture$kappa, X_tot
  )
  result <- run_ascent(fixture,
    metric = metric, rho_init = 1e-3, iter_max = 1L,
    record_history = TRUE
  )
  ## the small initial step is accepted without line search reduction
  expect_identical(result$history$line_search_reductions[1], 0L)
  expect_equal(result$Z[, 1], Z_new)
})

test_that("blvim_gradient_control validates the preconditioner", {
  expect_null(blvim_gradient_control()$preconditioner)
  expect_identical(
    blvim_gradient_control(preconditioner = 1:3)$preconditioner,
    c(1, 2, 3)
  )
  for (wrong in list("a", numeric(), c(1, 0), c(1, -1), c(1, NA), c(1, Inf))) {
    expect_error(blvim_gradient_control(preconditioner = wrong), "preconditioner")
  }
})

test_that("blvim checks the length of the preconditioner", {
  config <- create_locations(10, 12, seed = 4)
  control <- blvim_gradient_control(preconditioner = rep(1, 11))
  for (algorithm in c("gradient_z", "automatic")) {
    expect_error(
      blvim(config$costs, config$X, 1.5, 2, config$Z,
        algorithm = algorithm, control = control
      ),
      "preconditioner"
    )
  }
  ## not used by the BLV algorithms
  expect_no_error(
    blvim(config$costs, config$X, 1.5, 2, config$Z,
      algorithm = "linear", control = control
    )
  )
})

test_that("a constant preconditioner has no effect", {
  config <- create_locations(20, 25, seed = 5)
  withr::local_seed(5)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  control <- blvim_gradient_control(preconditioner = rep(7, length(config$Z)))
  for (algorithm in c("gradient_z", "automatic")) {
    ref <- blvim(config$costs, config$X, 1.5, 20, config$Z,
      kappa = kappas, algorithm = algorithm
    )
    pre <- blvim(config$costs, config$X, 1.5, 20, config$Z,
      kappa = kappas, algorithm = algorithm, control = control
    )
    ## the rescaling of the preconditioner is exact only up to rounding
    expect_equal(attractiveness(pre), attractiveness(ref))
    expect_equal(sim_iterations(pre), sim_iterations(ref))
  }
})

test_that("preconditioners relate the two gradient algorithms", {
  config <- create_locations(20, 25, seed = 6)
  withr::local_seed(6)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  g_model <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    kappa = kappas, algorithm = "gradient_z"
  )
  u_model <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    kappa = kappas, algorithm = "automatic",
    control = blvim_gradient_control(preconditioner = kappas^2)
  )
  expect_identical(attractiveness(u_model), attractiveness(g_model))
  expect_identical(sim_iterations(u_model), sim_iterations(g_model))
  ## kappa^2 / kappa^2 is not exactly one, hence the tolerance
  g_model <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    kappa = kappas, algorithm = "gradient_z",
    control = blvim_gradient_control(preconditioner = 1 / kappas^2)
  )
  u_model <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    kappa = kappas, algorithm = "automatic"
  )
  expect_equal(attractiveness(g_model), attractiveness(u_model))
})

test_that("a preconditioner changes the path of the algorithm", {
  config <- create_locations(20, 25, seed = 7)
  ## a strong preconditioner makes high precisions hard to reach
  ref <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    algorithm = "automatic", precision = 1e-6
  )
  withr::local_seed(7)
  pre <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    algorithm = "automatic", precision = 1e-6,
    control = blvim_gradient_control(
      preconditioner = runif(length(config$Z), min = 0.1, max = 10)
    )
  )
  expect_true(sim_converged(pre))
  same_path <- identical(sim_iterations(pre), sim_iterations(ref)) &&
    identical(attractiveness(pre), attractiveness(ref))
  expect_false(same_path)
  expect_equal(destination_flow(pre), attractiveness(pre), tolerance = 1e-5)
})

test_that("grid_blvim uses the gradient control parameters", {
  config <- create_locations(15, 15, seed = 8)
  withr::local_seed(8)
  control <- blvim_gradient_control(
    rho_init = 0.1,
    preconditioner = runif(length(config$Z), min = 0.1, max = 10)
  )
  grid <- grid_blvim(config$costs, config$X, c(1.2, 1.5), 20, config$Z,
    algorithm = "automatic", control = control
  )
  for (k in seq_along(grid)) {
    model <- blvim(config$costs, config$X, grid[[k]]$alpha, 20, config$Z,
      algorithm = "automatic", control = control
    )
    expect_identical(attractiveness(grid[[k]]), attractiveness(model))
  }
})

test_that("gradient algorithms keep exact zeros of the starting point", {
  ## Nice is 15 km from Cagnes-sur-Mer (destination 10) and 250 km from the
  ## next destination: starting from a zero attractiveness at Cagnes-sur-Mer
  ## used to give a huge gradient (rounding errors in the initial projection)
  ## and a failure of the simplex projection.
  costs <- french_cities_distances[1:20, 102:121] / 1000
  X <- log(french_cities$population[1:20])
  Z <- rep(sum(X) / 19, 20)
  Z[10] <- 0
  for (algorithm in c("automatic", "gradient_z")) {
    for (alpha in c(1.05, 1.5)) {
      for (inv_beta in c(5, 12, 50)) {
        model <- blvim(costs, X, alpha, 1 / inv_beta, Z, algorithm = algorithm)
        expect_true(sim_converged(model))
        expect_identical(attractiveness(model)[[10]], 0)
      }
    }
  }
})

test_that("gradient algorithms do not depend on the scale of the start", {
  ## the flows depend only on the ratios of the attractivenesses: a starting
  ## point is rescaled, never projected, so that its zeros stay zero whatever
  ## its mass (a projection spreads a missing mass over all the destinations)
  costs <- french_cities_distances[1:20, 1:20] / 1000
  X <- rep(1, 20)
  kappa <- seq(0.5, 1.5, length.out = 20)
  withr::local_seed(17)
  face <- stats::runif(20)
  face[c(2, 5, 11, 17)] <- 0
  for (Z in list(face, stats::runif(20))) {
    for (algorithm in c("automatic", "gradient_z")) {
      reference <- blvim(costs, X, 1.2, 1 / 100, Z, kappa = kappa,
        algorithm = algorithm
      )
      for (factor in c(1e-3, 0.5, 3, 1e4)) {
        model <- blvim(costs, X, 1.2, 1 / 100, factor * Z, kappa = kappa,
          algorithm = algorithm
        )
        expect_equal(attractiveness(model), attractiveness(reference))
        expect_identical(
          attractiveness(model) == 0, attractiveness(reference) == 0
        )
      }
    }
  }
  model <- blvim(costs, X, 1.2, 1 / 100, 0.1 * face, kappa = kappa)
  expect_identical(unname(attractiveness(model))[c(2, 5, 11, 17)], rep(0, 4))
})

test_that("gradient algorithms do not depend on the scale of the productions", {
  ## the model is invariant (Z scales with X, U is unchanged); so is the path
  ## of the ascent in U, as the steps follow the gradient of the potential per
  ## unit of production: from the same starting point in U, the ascent
  ## reaches the same maximum (the gradient used to be proportional to the
  ## total production: here 3 of the 8 runs reached another maximum with X
  ## times 7). The stopping test is relative: the same iterations, up to
  ## rounding errors. These errors differ between the scales and can move
  ## the last iterations (one or two of them in the coverage build of the
  ## CI): the attractivenesses are compared within the precision of the runs
  ## (the default 1e-6) and the iterations within 5 %
  config <- create_locations(20, 25, seed = 21, kappa = TRUE)
  withr::local_seed(21)
  starts <- sample_weighted_simplex(config$kappa, C = sum(config$X), n = 8)$Z
  for (algorithm in c("automatic", "gradient_z")) {
    for (first_step in list(NULL, 0.01)) {
      control <- blvim_gradient_control(first_step = first_step)
      reference <- blvim(config$costs, config$X, 1.5, 20, starts,
        kappa = config$kappa, algorithm = algorithm, control = control,
        keep_runs = TRUE
      )
      for (factor in c(1e-2, 7, 1e3)) {
        model <- blvim(config$costs, factor * config$X, 1.5, 20,
          factor * starts,
          kappa = config$kappa, algorithm = algorithm, control = control,
          keep_runs = TRUE
        )
        runs <- sim_runs(model)
        reference_runs <- sim_runs(reference)
        for (k in seq_along(runs)) {
          expect_identical(
            attractiveness(runs[[k]]) == 0,
            attractiveness(reference_runs[[k]]) == 0
          )
          expect_equal(
            attractiveness(runs[[k]]) / factor,
            attractiveness(reference_runs[[k]]),
            tolerance = 1e-6
          )
          expect_equal(
            sim_iterations(runs[[k]]), sim_iterations(reference_runs[[k]]),
            tolerance = 0.05
          )
        }
      }
    }
  }
})

test_that("blvim_gradient_control validates the first step", {
  expect_null(blvim_gradient_control()$first_step)
  expect_identical(blvim_gradient_control(first_step = 1L)$first_step, 1)
  for (wrong in list("a", numeric(), c(1, 2), 0, -1, NA_real_, Inf)) {
    expect_error(blvim_gradient_control(first_step = wrong), "first_step")
  }
})

test_that("blvim_gradient_control validates the line search parameters", {
  expect_no_error(blvim_gradient_control(0.1, 0.9, 0.5, 1))
  for (wrong in list("a", c(1, 2), 0, -1, NA_real_, Inf)) {
    expect_error(blvim_gradient_control(rho_init = wrong), "rho_init")
  }
  for (wrong in list("a", c(0.5, 0.6), 0, 1, -1, NA_real_)) {
    expect_error(blvim_gradient_control(shrink = wrong), "shrink")
    expect_error(
      blvim_gradient_control(sufficient_increase = wrong),
      "sufficient_increase"
    )
  }
  for (wrong in list("a", c(1, 2), 0, -3, 2.5, NA_real_)) {
    expect_error(blvim_gradient_control(ls_iter_max = wrong), "ls_iter_max")
  }
})

test_that("first_step limits the first step of the gradient ascent", {
  costs <- french_cities_distances[1:20, 1:20] / 1000
  X <- rep(1, 20)
  withr::local_seed(3)
  Z <- stats::runif(20)
  ## at alpha = 1, "automatic" does not use the gradient ascent: "gradient_z"
  ## with equal kappa is the ascent of "automatic" (Euclidean geometry of U)
  for (equal_kappa in c(TRUE, FALSE)) {
    kappa <- if (equal_kappa) 1 else seq(0.5, 1.5, length.out = 20)
    free <- blvim(costs, X, 1, 1 / 100, Z, kappa = kappa,
      algorithm = "gradient_z",
      control = blvim_gradient_control(history = TRUE)
    )
    free_steps <- sim_history(free)$step_norm
    expect_gt(free_steps[1], 1e-2)
    short <- blvim(costs, X, 1, 1 / 100, Z, kappa = kappa,
      algorithm = "gradient_z",
      control = blvim_gradient_control(first_step = 1e-3, history = TRUE)
    )
    short_history <- sim_history(short)
    ## the limit applies before the projection onto the simplex, which
    ## shortens the step in the Euclidean geometry of U (equal kappa) and
    ## changes it slightly with the metric of "gradient_z" otherwise
    limit <- if (equal_kappa) 1e-3 * (1 + 1e-12) else 1.1e-3
    expect_lte(short_history$step_norm[1], limit)
    ## the step grows afterwards, up to the steps allowed by rho_init
    expect_gt(max(short_history$step_norm, na.rm = TRUE), 1e-2)
    ## alpha = 1: a single maximum, reached from both
    expect_true(sim_converged(short))
    expect_equal(attractiveness(short), attractiveness(free), tolerance = 1e-5)
  }
})
