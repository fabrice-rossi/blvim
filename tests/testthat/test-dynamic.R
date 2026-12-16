test_that("blvim detects errors", {
  config <- create_locations(4, 5, seed = 2)
  ## not a cost matrix
  expect_error(blvim(config$X, c(config$X, 2), 1.5, 1, config$Z))
  ## not enough rows
  expect_error(blvim(config$costs, c(config$X, 2), 1.5, 1, config$Z))
  ## not enough columns
  expect_error(blvim(config$costs, config$X, 1.5, 1, c(config$Z, 1)))
  ## negative return to scale
  expect_error(blvim(config$costs, config$X, -1.5, 1, config$Z))
  ## negative inverse cost
  expect_error(blvim(config$costs, config$X, 1.5, -1, config$Z))
  ## wrong kappa
  expect_error(blvim(config$costs, config$X, 1.5, 1, config$Z, -2))
  expect_error(blvim(config$costs, config$X, 1.5, 1, config$Z, "A"))
  ## wrong X
  expect_error(blvim(config$costs, c(1, 2, 3 - 4), 1.5, 1, config$Z))
  expect_error(blvim(config$costs, c(1, 2, Inf, 1), 1.5, 1, config$Z))
  ## wrong costs: missing values, -Inf, an origin that reaches no destination
  costs <- config$costs
  costs[1, 2] <- NA
  expect_error(blvim(costs, config$X, 1.5, 1, config$Z), "missing")
  costs[1, 2] <- -Inf
  expect_error(blvim(costs, config$X, 1.5, 1, config$Z), "missing")
  costs <- config$costs
  costs[2, ] <- Inf
  expect_snapshot(error = TRUE, blvim(costs, config$X, 1.5, 1, config$Z))
  ## wrong algorithm
  expect_error(blvim(config$costs, config$X, 1.5, 1, config$Z,
    algorithm = "gradient_unit"
  ))
})

test_that("blvim validates its inputs before the calculation", {
  config <- create_locations(4, 5, seed = 2)
  costs <- config$costs
  X <- config$X
  ## kappa of the wrong length (it was recycled)
  expect_error(blvim(costs, X, 1.5, 1, kappa = c(1, 2)), "kappa")
  expect_error(blvim(costs, X, 1.5, 1, kappa = c(1, NA, 1, 1, 1)), "kappa")
  expect_no_error(blvim(costs, X, 1.5, 1, kappa = 1:5))
  ## empty vectors
  expect_error(blvim(costs, X, 1.5, 1, kappa = numeric()), "kappa.*empty")
  expect_error(blvim(costs, numeric(), 1.5, 1), "X.*empty")
  ## vectors instead of single values
  expect_error(blvim(costs, X, c(1.5, 2), 1), "alpha")
  expect_error(blvim(costs, X, 1.5, c(1, 2)), "beta")
  expect_error(blvim(as.vector(costs), X, 1.5, 1), "numeric matrix")
  expect_error(blvim(costs, X, 1.5, 1, bipartite = "no"), "bipartite")
  ## starting points
  for (k in c(NA, -1, Inf)) {
    Z <- config$Z
    Z[3] <- k
    expect_error(blvim(costs, X, 1.5, 1, Z), "non-negative")
    expect_error(blvim(costs, X, 1.5, 1, rbind(config$Z, Z)), "non-negative")
  }
  expect_error(blvim(costs, X, 1.5, 1, rep(0, 5)), "positive value")
  expect_error(
    blvim(costs, X, 1.5, 1, rbind(config$Z, 0)),
    "row 2 are zero"
  )
  expect_error(blvim(costs, X, 1.5, 1, matrix(1, 2, 4)), "one column per")
  expect_error(blvim(costs, X, 1.5, 1, matrix(1, 0, 5)), "at least one row")
  expect_error(blvim(costs, X, 1.5, 1, "a"), "numeric vector")
  ## parameters of the calculation
  expect_error(blvim(costs, X, 1.5, 1, keep_runs = NA), "keep_runs")
  expect_error(blvim(costs, X, 1.5, 1, precision = -1), "precision")
  expect_error(blvim(costs, X, 1.5, 1, iter_max = 2.5), "iter_max")
  expect_error(blvim(costs, X, 1.5, 1, iter_max = 0), "iter_max")
  expect_error(blvim(costs, X, 1.5, 1, epsilon = 0), "epsilon")
  expect_error(blvim(costs, X, 1.5, 1, active_tolerance = -1), "active_tol")
})

test_that("blvim checks the generated starting points", {
  config <- create_locations(4, 5, seed = 2)
  negative <- blvim_initialise(generator = function(context) {
    rep(-1, context$n_destinations)
  })
  expect_error(
    blvim(config$costs, config$X, 1.5, 1, negative),
    "generated.*non-negative"
  )
})

test_that("blvim uses the gradient algorithm by default", {
  config <- create_locations(10, 12, seed = 3)
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z)
  expect_equal(sim_diagnostic(model)$algorithm, "gradient")
})

test_that("blvim fulfills its contracts", {
  for (with_kappa in c(FALSE, TRUE)) {
    config <- create_locations(40, 50, seed = 0, kappa = with_kappa)
    model <- blvim(config$costs, config$X, 1.5, 10, config$Z,
      kappa = config$kappa, precision = 1e-7
    )
    expect_true(sim_converged(model))
    ## correct dimensions
    expect_equal(dim(flows(model)), c(length(config$X), length(config$Z)))
    ## production constraints
    expect_equal(rowSums(flows(model)), config$X)
    expect_equal(production(model), config$X)
    ## attractiveness times kappa equal to the destination flows, up to the
    ## precision
    expect_equal(destination_flow(model), attractiveness(model) * config$kappa,
      tolerance = 1e-6
    )
    expect_equal(sim_conversion(model), config$kappa)
  }
})

test_that("blvim computes the gradient model", {
  ## at small beta, the maximum is unique
  for (with_kappa in c(FALSE, TRUE)) {
    config <- create_locations(40, 50, seed = 1, kappa = with_kappa)
    for (beta in c(1, 5)) {
      model <- blvim(config$costs, config$X, 1.5, beta, config$Z,
        kappa = config$kappa, precision = 1e-8
      )
      r_model <- r_blvim(config$costs, config$X, 1.5, beta, config$Z,
        kappa = config$kappa, precision = 1e-8
      )
      expect_true(r_model$converged)
      expect_equal(attractiveness(model), attractiveness(r_model),
        tolerance = 1e-5
      )
      expect_equal(flows(model), flows(r_model), tolerance = 1e-5)
    }
  }
})

test_that("blvim computes the linear BLV model", {
  ## long-running (the R reference iterates in R): skipped on CRAN to shorten
  ## the check, run on the CI
  skip_on_cran()
  for (with_kappa in c(FALSE, TRUE)) {
    config <- create_locations(40, 50, seed = 1, kappa = with_kappa)
    for (epsilon in c(0.01, 0.1)) {
      model <- blvim(config$costs, config$X, 1.5, 5, config$Z,
        kappa = config$kappa, algorithm = "linear", epsilon = epsilon
      )
      r_model <- r_blvim(config$costs, config$X, 1.5, 5, config$Z,
        kappa = config$kappa, algorithm = "linear", epsilon = epsilon
      )
      expect_true(sim_converged(model))
      ## same iterates
      expect_equal(sim_iterations(model), r_model$iterations + 1L)
      expect_equal(flows(model), flows(r_model))
      expect_equal(attractiveness(model), attractiveness(r_model))
      expect_equal(sim_diagnostic(model)$cd$duality_gap, r_model$gap)
    }
  }
})

test_that("blvim computes the quadratic BLV model", {
  ## long-running (the R reference iterates in R): skipped on CRAN to shorten
  ## the check, run on the CI
  skip_on_cran()
  ## the quadratic update converges in reasonable time only for interior
  ## maxima (no vanishing destination)
  for (with_kappa in c(FALSE, TRUE)) {
    config <- create_locations(20, 25, seed = 3, kappa = with_kappa)
    model <- blvim(config$costs, config$X, 0.8, 0.5, config$Z,
      kappa = config$kappa, algorithm = "quadratic", epsilon = 0.05
    )
    r_model <- r_blvim(config$costs, config$X, 0.8, 0.5, config$Z,
      kappa = config$kappa, algorithm = "quadratic", epsilon = 0.05
    )
    expect_true(sim_converged(model))
    expect_equal(sim_iterations(model), r_model$iterations + 1L)
    expect_equal(flows(model), flows(r_model))
    expect_equal(attractiveness(model), attractiveness(r_model))
    diagnostic <- sim_diagnostic(model)$cd
    expect_equal(diagnostic$duality_gap, r_model$gap)
    expect_equal(diagnostic$constraint_residual, r_model$constraint_residual)
    expect_lte(diagnostic$constraint_residual, 1e-6)
  }
})

test_that("the BLV algorithms stop on the duality gap", {
  config <- create_locations(20, 25, seed = 4, kappa = TRUE)
  X_tot <- sum(config$X)
  for (precision in c(1e-4, 1e-6, 1e-8)) {
    model <- blvim(config$costs, config$X, 1.5, 5, config$Z,
      kappa = config$kappa, algorithm = "linear", epsilon = 0.1,
      precision = precision
    )
    diagnostic <- sim_diagnostic(model)$cd
    expect_true(sim_converged(model))
    expect_equal(diagnostic$status, "converged")
    expect_equal(diagnostic$eval, sim_iterations(model))
    expect_true(is.finite(diagnostic$rate))
    expect_lt(diagnostic$rate, 1)
    ## the gap is computed at the returned point, flows included
    D <- destination_flow(model)
    Z <- attractiveness(model)
    gap <- r_gap(Z, D, config$kappa)
    ## same gap up to rounding errors (the gap is a difference of numbers of
    ## the order of the scale)
    expect_lt(abs(diagnostic$duality_gap - gap$gap), 1e-10 * gap$scale)
    expect_lte(diagnostic$duality_gap, precision * gap$scale)
    expect_equal(flows(model), r_flows(config$costs, config$X, 1.5, 5, Z))
    ## the largest relative excess of incoming flow is bounded
    expect_lte(
      max(D / (config$kappa * Z)) - 1,
      precision * gap$scale / X_tot + 1e-12
    )
    ## linear iterates stay on the weighted simplex
    expect_equal(sum(config$kappa * Z), X_tot)
  }
})

test_that("the BLV algorithms do not converge on a face for alpha <= 1", {
  config <- create_locations(20, 25, seed = 1)
  Z <- c(rep(0, 5), rep(sum(config$X) / 20, 20))
  for (algorithm in c("linear", "quadratic")) {
    ## for alpha < 1, the iterations cannot leave the face
    model <- blvim(config$costs, config$X, 0.8, 1, Z,
      algorithm = algorithm, epsilon = 1
    )
    expect_false(sim_converged(model))
    expect_equal(sim_diagnostic(model)$cd$status, "stuck on a face")
    expect_equal(sim_diagnostic(model)$cd$duality_gap, Inf)
    expect_equal(sim_iterations(model), 1L)
  }
  result <- blv(config$costs, config$X, 0.8, 1, Z, rep(1, 25), 1, 100L, 1e-6,
    FALSE, FALSE,
    record_history = TRUE
  )
  expect_equal(result$solver_status$code, "non_interior_state")
  ## for alpha = 1, the gap of the face equilibrium is positive when the
  ## KKT conditions are not satisfied
  model <- suppressWarnings(blvim(config$costs, config$X, 1, 1, Z,
    algorithm = "linear", epsilon = 1, iter_max = 500
  ))
  expect_false(sim_converged(model))
  expect_gt(sim_diagnostic(model)$cd$duality_gap, 1e-5)
  best <- blvim(config$costs, config$X, 1, 1)
  expect_true(sim_converged(best))
  expect_gt(sim_potential(best), sim_potential(model))
})

test_that("the BLV algorithms detect slow convergence", {
  ## with vanishing destinations, the quadratic update converges sublinearly
  config <- create_locations(20, 25, seed = 3)
  model <- blvim(config$costs, config$X, 1.5, 2, config$Z,
    algorithm = "quadratic"
  )
  diagnostic <- sim_diagnostic(model)$cd
  expect_false(sim_converged(model))
  expect_equal(diagnostic$status, "slow convergence")
  expect_lt(sim_iterations(model), 50000)
  expect_gt(diagnostic$rate, 0.999)
  expect_lt(diagnostic$rate, 1)
  expect_match(format(sim_diagnostic(model)), "slow convergence", all = FALSE)
})

test_that("the quadratic BLV algorithm reports invalid states", {
  ## a too large epsilon makes the quadratic update diverge
  config <- create_locations(40, 50, seed = 1)
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z,
    algorithm = "quadratic", epsilon = 0.1
  )
  expect_false(sim_converged(model))
  expect_equal(sim_diagnostic(model)$cd$status, "invalid state")
})

test_that("conv_check is deprecated", {
  config <- create_locations(10, 12, seed = 5)
  lifecycle::expect_deprecated(
    blvim(config$costs, config$X, 1.5, 2, config$Z, conv_check = 10)
  )
  lifecycle::expect_deprecated(
    grid_blvim(config$costs, config$X, 1.5, c(1, 2), config$Z, conv_check = 10)
  )
})

test_that("blvim obeys to iteration control", {
  config <- create_locations(40, 50, seed = 2)
  for (algorithm in c("automatic", "linear")) {
    for (k in c(5L, 20L, seq(500L, 5000L, by = 1500L))) {
      model <- blvim(config$costs, config$X, 1.5, 1, config$Z,
        iter_max = k, algorithm = algorithm
      )
      expect_lte(sim_iterations(model), k + 1L)
      expect_equal(
        sim_converged(model),
        sim_diagnostic(model)$cd$status == "converged"
      )
      ## the BLV algorithm may stop early when its convergence is too slow
      if (sim_diagnostic(model)$cd$status == "maximum iteration reached") {
        expect_equal(sim_iterations(model), k + 1L)
      }
    }
  }
})

test_that("blvim reports consistently the logs and the runs", {
  config <- create_locations(40, 50, seed = 1)
  withr::local_seed(12)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  sample <- sample_weighted_simplex(kappas, C = sum(config$X), n = 75)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    keep_runs = TRUE
  )
  all_runs <- sim_runs(model)
  expect_length(all_runs, nrow(sample$Z))
  ## check consistency with logs
  expect_equal(sim_logs(model)$run, 1:nrow(sample$Z))
  expect_equal(sim_potential(all_runs), sim_logs(model)$potential)
  expect_equal(sim_iterations(all_runs), sim_logs(model)$iteration)
  expect_equal(sim_converged(all_runs), sim_logs(model)$converged)
  all_diags <- lapply(all_runs, sim_diagnostic)
  expect_equal(sapply(all_diags, function(x) x$cd$status), sim_logs(model)$status)
  expect_equal(sapply(all_diags, function(x) x$cd$duality_gap), sim_logs(model)$gap)
  expect_equal(sapply(all_diags, function(x) x$cd$eval), sim_logs(model)$evaluation)
  ## if we do not keep the runs AND have multiple of thems, sim_runs returns NULL
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    keep_runs = FALSE
  )
  expect_null(sim_runs(model))
})

test_that("blvim selects the best model", {
  config <- create_locations(40, 50, seed = 12)
  withr::local_seed(12)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  sample <- sample_weighted_simplex(kappas, C = sum(config$X), n = 75)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    keep_runs = TRUE
  )
  all_runs <- sim_runs(model)
  ## sim_potential() uses the productions recomputed from the flows, which
  ## differ from X by rounding errors, while blvim() selects the run with X:
  ## runs that reach the same maximum can exceed the selected one by about 1e-14
  tolerance <- 1e-10 * abs(sim_potential(model))
  expect_all_true(sim_potential(all_runs) <= sim_potential(model) + tolerance)
})

test_that("blvim selects the best model with the standard linear algorithm", {
  ## long-running (75 runs of the linear algorithm): skipped on CRAN to
  ## shorten the check, run on the CI
  skip_on_cran()
  config <- create_locations(40, 50, seed = 12)
  withr::local_seed(12)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  sample <- sample_weighted_simplex(kappas, C = sum(config$X), n = 75)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    algorithm = "linear", keep_runs = TRUE
  )
  all_runs <- sim_runs(model)
  ## sim_potential() uses the productions recomputed from the flows, which
  ## differ from X by rounding errors, while blvim() selects the run with X:
  ## runs that reach the same maximum can exceed the selected one by about 1e-14
  tolerance <- 1e-10 * abs(sim_potential(model))
  expect_all_true(sim_potential(all_runs) <= sim_potential(model) + tolerance)
})


test_that("blvim fills run information with a single starting point", {
  config <- create_locations(40, 50, seed = 12)
  withr::local_seed(12)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  model <- blvim(config$costs, config$X, 1.5, 20, config$Z)
  all_runs <- sim_runs(model)
  expect_length(all_runs, 1)
  expect_equal(flows(all_runs[[1]]), flows(model))
  expect_equal(attractiveness(all_runs[[1]]), attractiveness(model))
  expect_equal(sim_potential(model), sim_logs(model)$potential)
  expect_equal(sim_iterations(model), sim_logs(model)$iteration)
  expect_equal(sim_converged(model), sim_logs(model)$converged)
  all_diags <- sim_diagnostic(model)
  expect_equal(all_diags$cd$status, sim_logs(model)$status)
  expect_equal(all_diags$cd$duality_gap, sim_logs(model)$gap)
  expect_equal(all_diags$cd$eval, sim_logs(model)$evaluation)
})

test_that("sim_runs keeps the best run of each final configuration", {
  config <- create_locations(20, 25, seed = 21)
  withr::local_seed(21)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 15)
  starts <- rbind(sample$Z, sample$Z[1:3, ])
  model <- blvim(config$costs, config$X, 1.5, 20, starts,
    keep_runs = TRUE
  )
  logs <- sim_logs(model)
  distinct <- sim_runs(model, unique = TRUE)
  expect_s3_class(distinct, "sim_list")
  expect_length(distinct, max(logs$configuration))
  ## element k is the best run of configuration k
  best <- tapply(logs$potential, logs$configuration, max)
  expect_equal(grid_sim_potential(distinct), as.vector(best))
  expect_equal(flows(distinct[[1]]), flows(model))
  ## the tolerances are passed to sim_logs()
  merged <- sim_runs(model, unique = TRUE, configuration_tolerance = 10)
  expect_length(
    merged,
    max(sim_logs(model, configuration_tolerance = 10)$configuration)
  )
  ## unique = FALSE keeps all the runs
  expect_length(sim_runs(model), nrow(starts))
})

test_that("sim_runs with unique = TRUE handles the special cases", {
  config <- create_locations(20, 25, seed = 22)
  single <- blvim(config$costs, config$X, 1.5, 20, config$Z)
  runs <- sim_runs(single, unique = TRUE)
  expect_length(runs, 1)
  expect_equal(flows(runs[[1]]), flows(single))
  withr::local_seed(22)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 3)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z)
  expect_null(sim_runs(model))
  expect_error(sim_runs(model, unique = TRUE), "keep_runs")
  expect_error(sim_runs(model, unique = NA), "unique")
  expect_error(sim_runs(single, unique = "yes"), "unique")
  expect_error(
    sim_runs(single, unique = TRUE, configuration_tolerance = 0),
    "positive"
  )
})

## multiple start model with 18 runs, the last three starting from the same
## points as the first three
best_runs_model <- function() {
  config <- create_locations(20, 25, seed = 21)
  withr::local_seed(21)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 15)
  starts <- rbind(sample$Z, sample$Z[1:3, ])
  blvim(config$costs, config$X, 1.5, 20, starts, keep_runs = TRUE)
}

test_that("sim_runs keeps the best runs with top", {
  model <- best_runs_model()
  logs <- sim_logs(model)
  all_runs <- sim_runs(model)
  by_potential <- order(-logs$potential)
  expect_equal(sim_runs(model, top = 5), all_runs[by_potential[1:5]])
  expect_equal(sim_runs(model, top = 100), all_runs[by_potential])
  expect_equal(sim_runs(model, top = 1)[[1]], all_runs[[by_potential[1]]])
  ## identical starting points give exact ties, kept in the order of the runs
  expect_identical(logs$potential[16:18], logs$potential[1:3])
  expect_all_true(match(1:3, by_potential) < match(16:18, by_potential))
  ## with unique = TRUE, the best configurations
  distinct <- sim_runs(model, unique = TRUE)
  expect_equal(sim_runs(model, unique = TRUE, top = 2), distinct[1:2])
  expect_equal(sim_runs(model, unique = TRUE, top = 100), distinct)
})

test_that("sim_runs keeps the runs within max_loss of the best one", {
  model <- best_runs_model()
  logs <- sim_logs(model)
  all_runs <- sim_runs(model)
  best <- max(logs$potential)
  expect_lt(best, 0)
  ## loss per unit of production (default) or relative to the best potential
  scales <- list(production = sum(production(model)), relative = abs(best))
  for (loss_type in names(scales)) {
    scale <- scales[[loss_type]]
    run_loss <- (best - logs$potential) / scale
    loss <- stats::median(run_loss)
    expected <- order(-logs$potential)
    expected <- expected[run_loss[expected] <= loss]
    expect_gt(length(expected), 1)
    expect_lt(length(expected), nrow(logs))
    expect_equal(
      sim_runs(model, max_loss = loss, loss_type = loss_type),
      all_runs[expected]
    )
    expect_equal(
      sim_runs(model, max_loss = loss, top = 2, loss_type = loss_type),
      all_runs[expected[1:2]]
    )
    ## with unique = TRUE, the configurations are already sorted
    distinct <- sim_runs(model, unique = TRUE)
    distinct_loss <- (best - grid_sim_potential(distinct)) / scale
    ## sim_potential() can differ from the potential of the logs by rounding
    ## errors: avoid configurations at the boundary
    loss <- mean(sort(distinct_loss)[2:3])
    expect_equal(
      sim_runs(model, unique = TRUE, max_loss = loss, loss_type = loss_type),
      distinct[1:2]
    )
    expect_equal(
      sim_runs(model,
        unique = TRUE, max_loss = loss, top = 1,
        loss_type = loss_type
      ),
      distinct[1]
    )
    expect_equal(
      sim_runs(model, unique = TRUE, max_loss = 1e3, loss_type = loss_type),
      distinct
    )
  }
  ## the default is the loss per unit of production
  loss <- stats::median((best - logs$potential) / scales$production)
  expect_equal(
    sim_runs(model, max_loss = loss),
    sim_runs(model, max_loss = loss, loss_type = "production")
  )
})

test_that("the default max_loss does not depend on a shift of the costs", {
  model <- best_runs_model()
  logs <- sim_logs(model)
  ## a shift d_i of the costs of the origins adds the same constant,
  ## -(beta / alpha) sum(X * d), to the potentials of all the runs
  shifted <- model
  shifted$logs$potential <- model$logs$potential - 1000
  per_production <- (max(logs$potential) - logs$potential) /
    sum(production(model))
  ## a threshold between two distinct losses, away from rounding errors
  losses <- sort(unique(signif(per_production, 6)))
  k <- length(losses) %/% 2
  loss <- mean(losses[k:(k + 1)])
  selected <- sim_runs(model, max_loss = loss)
  expect_gt(length(selected), 1)
  expect_lt(length(selected), nrow(logs))
  ## the shift can swap two runs of the same final configuration whose
  ## potentials differ by rounding errors: compare the selected runs ordered
  ## by their starting points (identical starting points give identical runs)
  by_start <- function(runs) {
    runs[order(vapply(runs, function(run) run$initial_Z[1], numeric(1)))]
  }
  expect_equal(
    by_start(sim_runs(shifted, max_loss = loss)), by_start(selected)
  )
  ## the relative loss changes: all the runs are within it after the shift
  relative <- (max(logs$potential) - logs$potential) / abs(max(logs$potential))
  loss <- stats::median(relative)
  expect_lt(
    length(sim_runs(model, max_loss = loss, loss_type = "relative")),
    nrow(logs)
  )
  expect_length(
    sim_runs(shifted, max_loss = loss, loss_type = "relative"),
    nrow(logs)
  )
})

test_that("the loss per unit of production does not depend on the scale of X", {
  ## scaling the productions by s scales the attractivenesses at equilibrium
  ## by s, hence P -> s P + s log(s) sum(X)
  potential <- c(-3, -1, -2, -1.5, -4)
  total <- 10
  expected <- select_best_runs(potential,
    max_loss = 0.12, production = total
  )
  expect_equal(expected, c(2L, 4L, 3L))
  for (s in c(0.1, 7, 1000)) {
    expect_equal(
      select_best_runs(s * potential + s * log(s) * total,
        max_loss = 0.12, production = s * total
      ),
      expected
    )
  }
})

test_that("the relative max_loss uses the absolute best potential", {
  model <- best_runs_model()
  all_runs <- sim_runs(model)
  relative_loss <- rep(1, 18)
  relative_loss[c(11, 4, 9, 2)] <- c(0.02, 0, 0, 0.005)
  for (best in c(-10, 10, 0)) {
    modified <- model
    modified$logs$potential <- if (best == 0) {
      -relative_loss
    } else {
      best - abs(best) * relative_loss
    }
    ## ties (runs 4 and 9) in the order of the runs
    expect_equal(
      sim_runs(modified, max_loss = 0.01, loss_type = "relative"),
      all_runs[c(4, 9, 2)]
    )
    expect_equal(
      sim_runs(modified, max_loss = 0.05, loss_type = "relative"),
      all_runs[c(4, 9, 2, 11)]
    )
    expect_equal(
      sim_runs(modified, max_loss = 0, loss_type = "relative"),
      all_runs[c(4, 9)]
    )
    expect_equal(sim_runs(modified, top = 3), all_runs[c(4, 9, 2)])
    expect_equal(
      sim_runs(modified,
        max_loss = 0.05, top = 3, loss_type = "relative"
      ),
      all_runs[c(4, 9, 2)]
    )
    expect_equal(
      sim_runs(modified,
        max_loss = 0.01, top = 10, loss_type = "relative"
      ),
      all_runs[c(4, 9, 2)]
    )
  }
})

test_that("sim_runs with top and max_loss handles the special cases", {
  config <- create_locations(20, 25, seed = 22)
  single <- blvim(config$costs, config$X, 1.5, 20, config$Z)
  runs <- sim_runs(single, top = 1, max_loss = 0)
  expect_length(runs, 1)
  expect_equal(flows(runs[[1]]), flows(single))
  withr::local_seed(22)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 3)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z)
  expect_null(sim_runs(model, top = 2))
  expect_null(sim_runs(model, max_loss = 0.1))
  expect_error(sim_runs(model, unique = TRUE, top = 2), "keep_runs")
  for (top in list(0, -1, 1.5, NA, Inf, "a", c(1, 2))) {
    expect_error(sim_runs(single, top = top), "positive integer")
  }
  for (loss in list(-0.1, NA, Inf, "a", c(0.1, 0.2))) {
    expect_error(sim_runs(single, max_loss = loss), "non-negative number")
  }
  expect_error(sim_runs(single, loss_type = "absolute"), "loss_type")
})

test_that("reporting error cases", {
  expect_error(sim_runs(list()))
  expect_error(sim_logs(list()))
})

test_that("sim_runs uses the location data of the main model", {
  config <- create_locations(20, 25, seed = 21)
  withr::local_seed(21)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 5)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    keep_runs = TRUE
  )
  origin <- matrix(runif(40), ncol = 2)
  destination <- matrix(runif(50), ncol = 2)
  origin_positions(model) <- origin
  destination_positions(model) <- destination
  destination_names(model) <- paste0("d", 1:25)
  origin_names(model) <- paste0("o", 1:20)
  for (unique in c(FALSE, TRUE)) {
    runs <- sim_runs(model, unique = unique)
    expect_equal(origin_positions(runs), origin)
    expect_equal(destination_positions(runs), destination)
    expect_equal(origin_names(runs), paste0("o", 1:20))
    expect_equal(destination_names(runs), paste0("d", 1:25))
    expect_equal(destination_positions(runs[[1]]), destination)
    expect_equal(destination_names(runs[[1]]), paste0("d", 1:25))
  }
  runs_df <- sim_df_runs(model, unique = TRUE)
  expect_equal(destination_positions(sim_column(runs_df)), destination)
})

test_that("sim_runs uses the location data of a non bipartite main model", {
  config <- create_locations(15, 15, seed = 23)
  withr::local_seed(23)
  sample <- sample_weighted_simplex(rep(1, 15), C = sum(config$X), n = 5)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    bipartite = FALSE, keep_runs = TRUE
  )
  positions <- matrix(runif(30), ncol = 2)
  location_positions(model) <- list(
    origin = positions, destination = positions
  )
  location_names(model) <- list(
    origin = letters[1:15], destination = letters[1:15]
  )
  runs <- sim_runs(model, unique = TRUE)
  expect_equal(location_positions(runs), location_positions(model))
  expect_equal(location_names(runs), location_names(model))
})

test_that("the calculations do not touch the random number generator", {
  ## the compiled code must not create the seed (Rcpp::RNGScope): future
  ## checks that parallel tasks do not use random numbers
  config <- list(
    costs = french_cities_distances[1:15, 1:15] / 1000, X = rep(1, 15)
  )
  withr::local_preserve_seed()
  if (exists(".Random.seed", globalenv())) {
    rm(".Random.seed", envir = globalenv())
  }
  model <- blvim(config$costs, config$X, 1.3, 0.02, bipartite = FALSE)
  model <- blvim(config$costs, config$X, 0.7, 0.02, bipartite = FALSE)
  model <- blvim(config$costs, config$X, 1.3, 0.02,
    bipartite = FALSE, algorithm = "linear"
  )
  potential <- sim_potential(model)
  expect_false(exists(".Random.seed", globalenv()))
})

test_that("the flows of the runs are those computed by the solvers", {
  config <- create_locations(12, 10, seed = 6)
  withr::local_seed(7)
  Z <- matrix(runif(3 * 10, min = 0.5, max = 1.5), nrow = 3)
  for (algorithm in c("automatic", "linear")) {
    model <- blvim(config$costs, config$X, 1.3, 4, Z,
      algorithm = algorithm, keep_runs = TRUE
    )
    runs <- sim_runs(model)
    for (k in seq_len(nrow(Z))) {
      ## the runs do not build their flows, computed from their
      ## attractivenesses afterwards
      pre <- one_blvim(config$costs, config$X, 1.3, 4, Z[k, ], rep(1, 10),
        epsilon = 0.01, iter_max = 50000, precision = 1e-6,
        algorithm = sim_diagnostic(model)$algorithm,
        control = blvim_gradient_control(), with_kappa = FALSE,
        active_tolerance = 1e-5
      )
      expect_equal(flows(runs[[k]]), pre$Y, ignore_attr = TRUE)
    }
    best <- which(sim_logs(model)$selected)
    expect_equal(flows(model), flows(runs[[best]]))
  }
})
