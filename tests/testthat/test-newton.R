## Newton method of the "automatic" algorithm of blvim() for alpha < 1

## Residual log(kappa_j Z_j / D_j) of the equilibrium equations, on the
## weighted simplex
log_residual <- function(model) {
  received <- sim_conversion(model) * attractiveness(model)
  log(received / destination_flow(model))
}

test_that("blvim uses the Newton method for alpha < 1", {
  config <- create_locations(10, 12, seed = 3)
  model <- blvim(config$costs, config$X, 0.8, 5, config$Z)
  expect_equal(sim_diagnostic(model)$algorithm, "newton")
  expect_true(sim_converged(model))
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  expect_equal(sim_diagnostic(model)$algorithm, "gradient")
})

test_that("the Newton method computes the equilibrium for alpha < 1", {
  for (with_kappa in c(FALSE, TRUE)) {
    for (symmetric in c(FALSE, TRUE)) {
      config <- create_locations(20, 20,
        seed = 2, kappa = with_kappa, symmetric = symmetric
      )
      for (alpha in c(0.3, 0.8, 0.95)) {
        for (beta in c(1, 4)) {
          model <- blvim(config$costs, config$X, alpha, beta, config$Z,
            kappa = config$kappa, bipartite = !symmetric, precision = 1e-10
          )
          expect_true(sim_converged(model))
          expect_equal(sim_diagnostic(model)$cd$status, "converged")
          ## the iterations are few
          expect_lte(sim_iterations(model), 15)
          ## all the attractivenesses are positive and solve the equilibrium
          ## equations, including the tiny ones
          expect_true(all(attractiveness(model) > 0))
          expect_lt(max(abs(log_residual(model))), 1e-8)
          expect_equal(rowSums(flows(model)), config$X)
          expect_equal(sum(config$kappa * attractiveness(model)), sum(config$X))
          ## same equilibrium as the linear update (unique maximum)
          r_model <- r_blvim(config$costs, config$X, alpha, beta, config$Z,
            kappa = config$kappa, algorithm = "linear", epsilon = 1,
            precision = 1e-12, iter_max = 1e5
          )
          expect_true(r_model$converged)
          expect_equal(attractiveness(model), attractiveness(r_model),
            tolerance = 1e-6
          )
          expect_equal(sim_potential(model),
            internal_sim_potential(
              config$costs, config$X, alpha, beta, attractiveness(r_model),
              config$kappa
            ),
            tolerance = 1e-10
          )
        }
      }
    }
  }
})

test_that("the Newton method handles astronomically small attractivenesses", {
  config <- create_locations(20, 25, seed = 1)
  model <- blvim(config$costs, config$X, 0.99, 4, precision = 1e-10)
  expect_true(sim_converged(model))
  expect_lt(min(attractiveness(model)), 1e-50)
  expect_true(all(attractiveness(model) > 0))
  expect_lt(max(abs(log_residual(model))), 1e-8)
})

test_that("the result of the Newton method does not depend on the start", {
  config <- create_locations(15, 20, seed = 5, kappa = TRUE)
  starts <- rbind(
    config$Z,
    ## a face point and a vertex
    c(rep(0, 10), config$Z[11:20] * 2),
    c(sum(config$X) / config$kappa[1], rep(0, 19))
  )
  ## blvim() uses only the first of several starting points: one call per
  ## starting point
  models <- lapply(seq_len(nrow(starts)), function(k) {
    blvim(config$costs, config$X, 0.7, 2, starts[k, ],
      kappa = config$kappa, precision = 1e-10
    )
  })
  expect_true(all(vapply(models, sim_converged, logical(1))))
  for (k in 2:3) {
    expect_equal(attractiveness(models[[k]]), attractiveness(models[[1]]),
      tolerance = 1e-8
    )
  }
})

test_that("blvim uses only the first starting point for the Newton method", {
  config <- create_locations(15, 20, seed = 5, kappa = TRUE)
  starts <- rbind(config$Z, config$Z[20:1], rev(config$Z) * 2)
  expect_message(
    model <- blvim(config$costs, config$X, 0.7, 2, starts,
      kappa = config$kappa, keep_runs = TRUE
    ),
    class = "blvim_single_start"
  )
  single <- blvim(config$costs, config$X, 0.7, 2, config$Z,
    kappa = config$kappa
  )
  expect_equal(attractiveness(model), attractiveness(single))
  expect_equal(initial_attractiveness(model), config$Z)
  logs <- sim_logs(model)
  expect_equal(nrow(logs), 1L)
  expect_true(logs$selected)
  expect_length(sim_runs(model), 1L)
  ## the fields of the message
  cnd <- rlang::catch_cnd(
    blvim(config$costs, config$X, 0.7, 2, starts, kappa = config$kappa),
    classes = "blvim_single_start"
  )
  expect_s3_class(cnd, "message")
  expect_equal(cnd$alpha, 0.7)
  expect_equal(cnd$n_starts, 3L)
  expect_snapshot(
    model <- blvim(config$costs, config$X, 0.7, 2, starts,
      kappa = config$kappa
    )
  )
  ## no message for a single starting point, for alpha >= 1 or for the BLV
  ## algorithms
  expect_no_message(
    blvim(config$costs, config$X, 0.7, 2, starts[1, , drop = FALSE],
      kappa = config$kappa
    )
  )
  expect_no_message(
    model <- blvim(config$costs, config$X, 1.2, 2, starts,
      kappa = config$kappa
    )
  )
  expect_equal(nrow(sim_logs(model)), 3L)
  expect_no_message(
    model <- blvim(config$costs, config$X, 0.7, 2, starts,
      kappa = config$kappa, algorithm = "linear"
    )
  )
  expect_equal(nrow(sim_logs(model)), 3L)
})

test_that("a generator is evaluated in full for the Newton method", {
  config <- create_locations(10, 12, seed = 2)
  context <- blvim_context(config$costs, config$X, 0.7, 2, 1, TRUE)
  withr::local_seed(3)
  starts <- resolve_blvim_initialise(blvim_initialise(n = 4), context)$Z
  after <- stats::runif(1)
  withr::local_seed(3)
  expect_message(
    model <- blvim(config$costs, config$X, 0.7, 2, blvim_initialise(n = 4)),
    class = "blvim_single_start"
  )
  expect_equal(stats::runif(1), after)
  expect_equal(initial_attractiveness(model), starts[1, ])
})

test_that("grid_blvim gives a single message about the starting points", {
  config <- create_locations(10, 12, seed = 2)
  starts <- rbind(config$Z, rev(config$Z), config$Z * 2)
  messages <- 0L
  models <- withCallingHandlers(
    grid_blvim(config$costs, config$X, c(0.5, 0.8, 1.5), c(1, 3), starts),
    blvim_single_start = function(cnd) {
      messages <<- messages + 1L
      expect_equal(cnd$alpha, c(0.5, 0.8))
      expect_equal(cnd$n_models, 4L)
      rlang::cnd_muffle(cnd)
    }
  )
  expect_equal(messages, 1L)
  n_runs <- vapply(models, function(s) nrow(sim_logs(s)), integer(1))
  expect_equal(n_runs, c(1L, 1L, 3L, 1L, 1L, 3L))
  ## with a generator evaluated for each model
  expect_snapshot(
    models <- grid_blvim(config$costs, config$X, c(0.5, 1.5), c(1, 3),
      blvim_initialise(n = 3)
    )
  )
  ## no message for a single starting point or alpha > 1
  expect_no_message(
    grid_blvim(config$costs, config$X, c(0.5, 1.5), c(1, 3), config$Z)
  )
  expect_no_message(
    grid_blvim(config$costs, config$X, c(1.2, 1.5), c(1, 3), starts)
  )
  ## alpha = 1 uses a single starting point too
  cnd <- rlang::catch_cnd(
    grid_blvim(config$costs, config$X, c(1, 1.5), c(1, 3), starts),
    classes = "blvim_single_start"
  )
  expect_equal(cnd$alpha, 1)
  expect_equal(cnd$n_models, 2L)
  ## greedy search: a single ascent from the first starting point at the
  ## largest beta
  messages <- 0L
  expect_message(
    models <- withCallingHandlers(
      grid_blvim(config$costs, config$X, c(0.5, 0.8, 1.5), c(1, 3), starts,
        search = "greedy", keep_runs = TRUE
      ),
      blvim_single_start = function(cnd) {
        messages <<- messages + 1L
        expect_equal(cnd$n_models, 2L)
        rlang::cnd_muffle(cnd)
      }
    ),
    class = "blvim_local_search_skipped"
  )
  expect_equal(messages, 1L)
  for (k in 4:5) {
    expect_equal(sim_logs(models[[k]])$move, "start")
    expect_equal(initial_attractiveness(models[[k]]), config$Z)
  }
  expect_equal(
    sim_logs(models[[6]])$move[1:4],
    c("large beta", rep("start", 3))
  )
  for (k in 1:2) {
    expect_equal(sim_logs(models[[k]])$move, "warm start")
  }
  ## without several starting points, the single ascent starts from Z (and
  ## the only message is about the local search)
  expect_no_message(
    expect_message(
      models <- grid_blvim(config$costs, config$X, 0.5, c(1, 3), config$Z,
        search = "greedy"
      ),
      class = "blvim_local_search_skipped"
    )
  )
  expect_equal(sim_logs(models[[2]])$move, "start")
})

test_that("the Newton method reports its stopping status", {
  config <- create_locations(20, 25, seed = 1)
  model <- blvim(config$costs, config$X, 0.95, 4, iter_max = 1)
  expect_false(sim_converged(model))
  expect_equal(sim_diagnostic(model)$cd$status, "maximum iteration reached")
  ## the precision cannot be reached: the iterations stall
  model <- blvim(config$costs, config$X, 0.5, 1, precision = 1e-20)
  expect_false(sim_converged(model))
  expect_equal(sim_diagnostic(model)$cd$status, "stalled")
  ## alpha >= 1 is not supported by the C++ code
  expect_error(blv_newton(config$costs, config$X, 1, 1, config$Z,
    rep(1, 25), 100, 1e-6
  ))
  ## structured codes of the C++ code, including invalid data (missing costs
  ## are rejected by blvim())
  newton <- function(costs, Z = config$Z, precision = 1e-6) {
    blv_newton(costs, config$X, 0.5, 1, Z, rep(1, 25), 100, precision,
      record_history = TRUE
    )
  }
  expect_equal(newton(config$costs)$solver_status$code, "converged")
  expect_equal(
    newton(config$costs, precision = 1e-20)$solver_status$code,
    "step_too_small"
  )
  costs <- config$costs
  costs[1, 1] <- NaN
  result <- newton(costs)
  expect_false(result$converged)
  expect_equal(result$status, "invalid state")
  expect_equal(result$solver_status$code, "invalid_state")
  expect_error(newton(config$costs, -config$Z), "starting point")
  expect_error(newton(matrix(Inf, 20, 25)), "reached")
})

test_that("the Newton method handles unreachable destinations", {
  ## the first destination receives no flow: its attractiveness vanishes and
  ## the other ones are those of the model without it
  config <- create_locations(20, 25, seed = 1)
  costs <- config$costs
  costs[, 1] <- Inf
  model <- blvim(costs, config$X, 0.9, 1, config$Z, precision = 1e-10)
  expect_true(sim_converged(model))
  expect_equal(attractiveness(model)[1], 0)
  expect_true(all(flows(model)[, 1] == 0))
  reduced <- blvim(config$costs[, -1], config$X, 0.9, 1, config$Z[-1],
    precision = 1e-10
  )
  expect_equal(attractiveness(model)[-1], attractiveness(reduced))
  ## even when starting from the unreachable destination
  vertex <- blvim(costs, config$X, 0.9, 1, c(sum(config$X), rep(0, 24)),
    precision = 1e-10
  )
  expect_true(sim_converged(vertex))
  expect_equal(attractiveness(vertex), attractiveness(model), tolerance = 1e-8)
  ## it relaxes at rate -1 (no flow), the other ones at about alpha - 1
  stability <- sim_stability(model)
  expect_true(stability$stable)
  expect_equal(unname(stability$transverse[1]), -1)
  expect_equal(unname(stability$transverse[-1]),
    rep(0.9 - 1, length(stability$transverse) - 1),
    tolerance = 1e-3
  )
})

test_that("the Newton method records its history", {
  config <- create_locations(20, 25, seed = 1)
  model <- blvim(config$costs, config$X, 0.95, 4,
    control = blvim_gradient_control(history = TRUE)
  )
  history <- sim_history(model)
  expect_s3_class(history, "blvim_history")
  expect_equal(nrow(history), sim_iterations(model))
  expect_equal(history$gap[nrow(history)], sim_diagnostic(model)$cd$duality_gap)
  expect_equal(history$potential[nrow(history)], sim_potential(model))
  expect_gt(history$potential[nrow(history)], history$potential[1])
  expect_true(all(history$step[-nrow(history)] > 0))
  expect_equal(history$n_active[nrow(history)], sum(sim_active(model)))
})

test_that("grid_blvim selects the algorithm for each alpha", {
  config <- create_locations(10, 12, seed = 3)
  models <- grid_blvim(config$costs, config$X, c(0.5, 0.9, 1, 1.5), c(1, 5),
    config$Z
  )
  algorithms <- sapply(models, function(model) sim_diagnostic(model)$algorithm)
  alphas <- sapply(models, return_to_scale)
  expect_equal(
    algorithms,
    ifelse(alphas < 1, "newton", ifelse(alphas == 1, "sqp", "gradient"))
  )
  expect_true(all(grid_sim_converged(models)))
})

test_that("gradient_z is not available for alpha < 1", {
  config <- create_locations(10, 12, seed = 3)
  expect_snapshot(error = TRUE, {
    blvim(config$costs, config$X, 0.8, 5, config$Z, algorithm = "gradient_z")
    grid_blvim(config$costs, config$X, c(0.8, 1.2), 5, config$Z,
      algorithm = "gradient_z"
    )
  })
  expect_no_error(blvim(config$costs, config$X, 1, 5, config$Z,
    algorithm = "gradient_z"
  ))
})

test_that("the BLV algorithms warn when alpha is close to 1", {
  config <- create_locations(10, 12, seed = 3)
  for (algorithm in c("linear", "quadratic")) {
    ## alpha = 1 and alpha < 1 too close to 1 for iter_max
    for (alpha in c(1, 0.99)) {
      expect_warning(
        blvim(config$costs, config$X, alpha, 5, config$Z,
          algorithm = algorithm, iter_max = 10
        ),
        class = "blvim_slow_algorithm"
      )
    }
    ## slightly above 1, only the linear update warns
    if (algorithm == "linear") {
      expect_warning(
        blvim(config$costs, config$X, 1.01, 5, config$Z,
          algorithm = algorithm, iter_max = 10
        ),
        class = "blvim_slow_algorithm"
      )
    } else {
      expect_no_warning(
        blvim(config$costs, config$X, 1.01, 5, config$Z,
          algorithm = algorithm, iter_max = 10
        )
      )
    }
    ## no warning away from 1 (whatever iter_max), for a larger epsilon or a
    ## larger iter_max (about 2,800 iterations are needed for epsilon = 0.5)
    expect_no_warning(
      blvim(config$costs, config$X, 0.5, 5, config$Z,
        algorithm = algorithm, iter_max = 10
      )
    )
    expect_no_warning(
      blvim(config$costs, config$X, 1.5, 5, config$Z,
        algorithm = algorithm, iter_max = 10
      )
    )
    expect_no_warning(
      blvim(config$costs, config$X, 0.99, 5, config$Z,
        algorithm = algorithm, epsilon = 0.5, iter_max = 1e4
      )
    )
    expect_no_warning(
      blvim(config$costs, config$X, 0.99, 5, config$Z,
        algorithm = algorithm, iter_max = 2e5, precision = 1e-2
      )
    )
    ## about 28,000 iterations are needed for alpha = 1.05
    expect_no_warning(
      blvim(config$costs, config$X, 1.05, 5, config$Z,
        algorithm = algorithm, iter_max = 3e4
      )
    )
    ## a single warning for a grid
    expect_warning(
      grid_blvim(config$costs, config$X, c(0.5, 0.99, 1, 1.5), 5, config$Z,
        algorithm = algorithm, iter_max = 10
      ),
      class = "blvim_slow_algorithm"
    )
  }
  expect_snapshot({
    model <- blvim(config$costs, config$X, 0.99, 5, config$Z,
      algorithm = "linear", iter_max = 10
    )
    models <- grid_blvim(config$costs, config$X, c(0.5, 1, 1.5), 5, config$Z,
      algorithm = "linear", iter_max = 10
    )
  })
  expect_no_warning(blvim(config$costs, config$X, 1, 5, config$Z))
  expect_no_warning(blvim(config$costs, config$X, 0.99, 5, config$Z))
})
