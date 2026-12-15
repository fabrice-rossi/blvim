## Sequential quadratic programming method of the "automatic" algorithm of
## blvim() for alpha = 1

## Ratios r_j = (sum_i X_i w_ij / S_i) / kappa_j, S_i = sum_l w_il Z_l, at
## alpha = 1: r_j = D_j / (kappa_j Z_j) for an active destination, and the
## KKT conditions of the (concave) maximisation of the potential on the
## weighted simplex are r_j = 1 where Z_j > 0 and r_j <= 1 elsewhere. They
## certify the global maximum.
kkt_ratios <- function(costs, X, beta, Z, kappa) {
  w <- exp(-beta * costs)
  S <- drop(w %*% Z)
  drop(crossprod(w, X / S)) / kappa
}

expect_kkt <- function(model, costs, X, beta, kappa, tolerance = 1e-8) {
  Z <- attractiveness(model)
  r <- kkt_ratios(costs, X, beta, Z, kappa)
  expect_lt(max(abs(r[Z > 0] - 1)), tolerance)
  expect_lt(max(r - 1), tolerance)
}

test_that("blvim uses the sequential quadratic programming method for alpha = 1", {
  config <- create_locations(10, 12, seed = 3)
  model <- blvim(config$costs, config$X, 1, 5, config$Z)
  expect_equal(sim_diagnostic(model)$algorithm, "sqp")
  expect_true(sim_converged(model))
  expect_equal(resolve_algorithm("automatic", 1), "sqp")
  expect_equal(resolve_algorithm("automatic", 1 + 1e-10), "gradient")
  expect_equal(resolve_algorithm("automatic", 1 - 1e-10), "newton")
  expect_equal(resolve_algorithm("linear", 1), "linear")
  expect_true(single_start_algorithm("sqp"))
  expect_true(single_start_algorithm("newton"))
  expect_false(single_start_algorithm("gradient"))
})

test_that("the sequential quadratic programming method reaches the maximum", {
  for (with_kappa in c(FALSE, TRUE)) {
    for (symmetric in c(FALSE, TRUE)) {
      config <- create_locations(20, 20,
        seed = 2, kappa = with_kappa, symmetric = symmetric
      )
      for (beta in c(0.5, 2, 8)) {
        model <- blvim(config$costs, config$X, 1, beta, config$Z,
          kappa = config$kappa, bipartite = !symmetric, precision = 1e-10
        )
        expect_true(sim_converged(model))
        expect_equal(sim_diagnostic(model)$cd$status, "converged")
        ## the iterations are few
        expect_lte(sim_iterations(model), 20)
        expect_kkt(model, config$costs, config$X, beta, config$kappa)
        expect_equal(rowSums(flows(model)), config$X)
        expect_equal(sum(config$kappa * attractiveness(model)), sum(config$X))
        expect_equal(sim_potential(model),
          internal_sim_potential(
            config$costs, config$X, 1, beta, attractiveness(model),
            config$kappa
          ),
          tolerance = 1e-10
        )
        ## at least as good as the gradient ascent
        gradient <- blvim(config$costs, config$X, 1, beta, config$Z,
          kappa = config$kappa, bipartite = !symmetric,
          algorithm = "gradient_z", iter_max = 1e5
        )
        expect_gte(
          sim_potential(model),
          sim_potential(gradient) - 1e-6 * sum(config$X)
        )
      }
    }
  }
})

test_that("the duality gap of the method bounds the distance to the maximum", {
  config <- create_locations(15, 25, seed = 4)
  best <- blvim(config$costs, config$X, 1, 3, config$Z, precision = 1e-12)
  for (iter_max in 1:3) {
    model <- suppressWarnings(
      blvim(config$costs, config$X, 1, 3, config$Z,
        iter_max = iter_max, precision = 1e-12
      )
    )
    expect_lte(
      sim_potential(best) - sim_potential(model),
      sim_diagnostic(model)$cd$duality_gap + 1e-10
    )
  }
})

test_that("the sequential quadratic programming method activates destinations", {
  config <- create_locations(15, 20, seed = 5, kappa = TRUE)
  ## a vertex of the simplex: the gradient ascent keeps the zeros
  vertex <- c(sum(config$X) / config$kappa[1], rep(0, 19))
  model <- blvim(config$costs, config$X, 1, 4, vertex,
    kappa = config$kappa, precision = 1e-10
  )
  expect_true(sim_converged(model))
  expect_gt(sum(sim_active(model)), 1)
  expect_kkt(model, config$costs, config$X, 4, config$kappa)
  from_z <- blvim(config$costs, config$X, 1, 4, config$Z,
    kappa = config$kappa, precision = 1e-10
  )
  expect_equal(attractiveness(model), attractiveness(from_z),
    tolerance = 1e-6
  )
  expect_equal(sim_potential(model), sim_potential(from_z), tolerance = 1e-10)
})

test_that("the sequential quadratic programming method stops on the active destinations of the maximum", {
  ## the potential is flat between the maximum, a single city, and the point
  ## reached after 4 iterations, where a second city keeps about 1 % of the
  ## attractiveness: its duality gap is within the default precision
  costs <- french_cities_distances / 1000
  X <- rep(1, 121)
  Z <- rep(1, 121)
  model <- blvim(costs, X, 1, 1 / 780, Z, bipartite = FALSE)
  best <- blvim(costs, X, 1, 1 / 780, Z, bipartite = FALSE, precision = 1e-10)
  expect_true(sim_converged(model))
  expect_equal(sum(sim_active(model)), 1)
  expect_identical(sim_active(model), sim_active(best))
  ## without a further iteration, the duality gap alone decides
  early <- blvim(costs, X, 1, 1 / 780, Z, bipartite = FALSE, iter_max = 3)
  expect_true(sim_converged(early))
  expect_equal(sum(sim_active(early)), 2)
  expect_lte(
    sim_potential(best) - sim_potential(early),
    sim_diagnostic(early)$cd$duality_gap + 1e-10
  )
})

test_that("the sequential quadratic programming method handles degenerate models", {
  config <- create_locations(10, 12, seed = 7)
  ## duplicated destinations: the maximum is not unique (singular Hessian)
  costs <- cbind(config$costs, config$costs[, 1:3])
  kappa <- rep(1, ncol(costs))
  model <- blvim(costs, config$X, 1, 3, precision = 1e-10)
  expect_true(sim_converged(model))
  expect_kkt(model, costs, config$X, 3, kappa)
  ## unreachable destinations receive nothing
  costs <- config$costs
  costs[, 1:2] <- Inf
  model <- blvim(costs, config$X, 1, 3, precision = 1e-10)
  expect_true(sim_converged(model))
  expect_equal(attractiveness(model)[1:2], c(0, 0))
  expect_equal(unname(colSums(flows(model)))[1:2], c(0, 0))
  ## origins without production (rejected by blvim(), handled by the solver)
  X <- config$X
  X[1:3] <- 0
  result <- blv_sqp(config$costs, X, 3, config$Z, rep(1, 12), 100L, 1e-10)
  expect_true(result$converged)
  r <- kkt_ratios(config$costs, X, 3, result$Z, rep(1, 12))
  expect_lt(max(abs(r[result$Z > 0] - 1)), 1e-8)
  expect_lt(max(r - 1), 1e-8)
  expect_equal(rowSums(result$Y), X)
  ## very large costs: the kernel underflows, and the starting point leaves
  ## some origins with no active destination of non zero weight
  start <- c(rep(0, 11), 1)
  model <- blvim(config$costs, config$X, 1, 300, start, precision = 1e-10)
  expect_true(sim_converged(model))
  expect_equal(rowSums(flows(model)), config$X)
})

test_that("the sequential quadratic programming method reports its stops", {
  config <- create_locations(15, 25, seed = 4)
  model <- blvim(config$costs, config$X, 1, 3, config$Z, iter_max = 1)
  expect_false(sim_converged(model))
  expect_equal(sim_diagnostic(model)$cd$status, "maximum iteration reached")
  expect_equal(sim_iterations(model), 2)
  ## a negative precision cannot be reached: the iterations stall at the
  ## rounding level (a zero precision can be, on some platforms, when the
  ## rounding errors give a zero or negative duality gap)
  result <- blv_sqp(config$costs, config$X, 3, config$Z, rep(1, 25), 200L, -1)
  expect_false(result$converged)
  expect_equal(result$status, "stalled")
  expect_lt(result$iter, 200)
  expect_lt(result$gap, 1e-12)
})

test_that("the sequential quadratic programming method checks its inputs", {
  config <- create_locations(10, 12, seed = 7)
  kappa <- rep(1, 12)
  expect_error(
    blv_sqp(config$costs, config$X, 3, -config$Z, kappa, 100L, 1e-10),
    "Invalid starting point"
  )
  costs <- config$costs
  costs[] <- Inf
  expect_error(
    blv_sqp(costs, config$X, 3, config$Z, kappa, 100L, 1e-10),
    "No destination can be reached"
  )
  ## a starting point on unreachable destinations only: uniform start
  costs <- config$costs
  costs[, 1:3] <- Inf
  start <- c(1, 1, 1, rep(0, 9))
  result <- blv_sqp(costs, config$X, 3, start, kappa, 100L, 1e-10)
  expect_true(result$converged)
  expect_equal(result$Z[1:3], c(0, 0, 0))
  reference <- blv_sqp(costs, config$X, 3, c(0, 0, 0, rep(1, 9)), kappa,
    100L, 1e-10
  )
  expect_equal(result$Z, reference$Z, tolerance = 1e-8)
})

test_that("the sequential quadratic programming method records its history", {
  config <- create_locations(15, 25, seed = 4)
  model <- blvim(config$costs, config$X, 1, 3, config$Z,
    control = blvim_gradient_control(history = TRUE)
  )
  history <- sim_history(model)
  expect_s3_class(history, "blvim_history")
  expect_equal(nrow(history), sim_iterations(model))
  expect_equal(history$gap[nrow(history)], sim_diagnostic(model)$cd$duality_gap)
  expect_equal(history$potential[nrow(history)], sim_potential(model))
  ## the potential increases
  expect_true(all(diff(history$potential) >= -1e-10))
  expect_true(all(history$step[-nrow(history)] > 0))
  expect_equal(history$n_active[nrow(history)], sum(sim_active(model)))
})

test_that("blvim uses only the first starting point for alpha = 1", {
  config <- create_locations(15, 20, seed = 5, kappa = TRUE)
  starts <- rbind(config$Z, config$Z[20:1], rev(config$Z) * 2)
  expect_message(
    model <- blvim(config$costs, config$X, 1, 2, starts,
      kappa = config$kappa
    ),
    class = "blvim_single_start"
  )
  expect_equal(nrow(sim_logs(model)), 1L)
  expect_snapshot(
    model <- blvim(config$costs, config$X, 1, 2, starts,
      kappa = config$kappa
    )
  )
  ## the gradient ascent still uses all the starting points
  expect_no_message(
    model <- blvim(config$costs, config$X, 1, 2, starts,
      kappa = config$kappa, algorithm = "gradient_z"
    )
  )
  expect_equal(nrow(sim_logs(model)), 3L)
})
