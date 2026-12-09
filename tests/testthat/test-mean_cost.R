## Tests of the mean cost of the trips and of the calibration of beta

test_that("mean_cost computes the mean cost of the trips", {
  config <- create_locations(10, 15, seed = 2)
  model <- static_blvim(config$costs, config$X, 1.2, 2, config$Z)
  Y <- flows(model)
  expect_equal(mean_cost(model), sum(Y * config$costs) / sum(Y))
  dynamic <- blvim(config$costs, config$X, 1.2, 2, config$Z)
  Y <- flows(dynamic)
  expect_equal(mean_cost(dynamic), sum(Y * config$costs) / sum(Y))
  ## longer trips with a larger cost scale
  expect_gt(
    mean_cost(static_blvim(config$costs, config$X, 1.2, 1, config$Z)),
    mean_cost(model)
  )
  expect_error(mean_cost(model, 2))
})

test_that("mean_cost ignores the flows with an infinite cost", {
  config <- create_locations(10, 15, seed = 2)
  costs <- config$costs
  costs[1:3, 1] <- Inf
  model <- static_blvim(costs, config$X, 1.2, 2, config$Z)
  Y <- flows(model)
  expect_equal(Y[1:3, 1], c(0, 0, 0))
  used <- is.finite(costs)
  expect_equal(mean_cost(model), sum(Y[used] * costs[used]) / sum(Y))
})

test_that("grid_mean_cost and sim_df give the mean costs of a collection", {
  config <- create_locations(10, 15, seed = 2)
  models <- grid_blvim(config$costs, config$X, c(1.1, 1.3), c(1, 2), config$Z)
  expected <- vapply(models, mean_cost, numeric(1))
  expect_equal(grid_mean_cost(models), expected)
  expect_equal(mean_cost(models), expected)
  models_df <- sim_df(models)
  expect_equal(models_df$mean_cost, expected)
  ## a core column
  expect_error(models_df$mean_cost <- 1)
})

## statistics of the static model with equal attractivenesses
uniform_statistics <- function(costs, X, beta) {
  model <- static_blvim(costs, X, 1.5, beta, rep(1, ncol(costs)))
  Y <- flows(model)
  cheapest <- costs == apply(costs, 1, min)
  list(
    mean_cost = mean_cost(model),
    local_share = sum(Y * cheapest) / sum(Y)
  )
}

test_that("calibrate_beta reaches the target mean costs", {
  config <- create_locations(20, 25, seed = 3)
  limits <- c(
    mean(rowMeans(config$costs) * config$X) / mean(config$X),
    sum(apply(config$costs, 1, min) * config$X) / sum(config$X)
  )
  targets <- limits[2] + c(0.1, 0.5, 0.9) * (limits[1] - limits[2])
  betas <- calibrate_beta(config$costs, config$X, mean_cost = targets)
  expect_length(betas, 3)
  ## a larger mean cost needs a smaller beta
  expect_true(all(diff(betas) < 0))
  for (k in seq_along(targets)) {
    expect_equal(
      uniform_statistics(config$costs, config$X, betas[k])$mean_cost,
      targets[k],
      tolerance = 1e-6
    )
  }
})

test_that("calibrate_beta reaches the target shares of local trips", {
  config <- create_locations(15, 15, seed = 4, symmetric = TRUE)
  ## zero diagonal: the local trips stay at their origin
  betas <- calibrate_beta(config$costs, config$X,
    local_share = c(0.5, 0.9, 0.99)
  )
  expect_true(all(diff(betas) > 0))
  for (k in seq_along(betas)) {
    model <- static_blvim(config$costs, config$X, 1, betas[k],
      rep(1, 15),
      bipartite = FALSE
    )
    expect_equal(
      sum(diag(flows(model))) / sum(config$X),
      c(0.5, 0.9, 0.99)[k],
      tolerance = 1e-6
    )
  }
  ## bipartite model: share of the trips to the cheapest destination
  config <- create_locations(10, 30, seed = 5)
  beta <- calibrate_beta(config$costs, config$X, local_share = 0.8)
  expect_equal(
    uniform_statistics(config$costs, config$X, beta)$local_share, 0.8,
    tolerance = 1e-6
  )
})

test_that("calibrate_beta handles infinite costs and large scales", {
  config <- create_locations(10, 15, seed = 6)
  costs <- config$costs * 1e4
  costs[2, 3:5] <- Inf
  beta <- calibrate_beta(costs, config$X, local_share = 0.95)
  expect_equal(
    uniform_statistics(costs, config$X, beta)$local_share, 0.95,
    tolerance = 1e-6
  )
  ## mean of the finite costs of each origin: mean cost at beta = 0
  finite_means <- apply(costs, 1, function(cost) mean(cost[is.finite(cost)]))
  target <- 0.5 * (
    sum(apply(costs, 1, min) * config$X) / sum(config$X) +
      sum(finite_means * config$X) / sum(config$X)
  )
  beta <- calibrate_beta(costs, config$X, mean_cost = target)
  expect_equal(uniform_statistics(costs, config$X, beta)$mean_cost, target,
    tolerance = 1e-6
  )
})

test_that("calibrate_beta checks its parameters", {
  config <- create_locations(5, 6, seed = 7)
  expect_snapshot(error = TRUE, {
    calibrate_beta(config$costs, config$X)
    calibrate_beta(config$costs, config$X, mean_cost = 1, local_share = 0.5)
    calibrate_beta(config$costs, config$X, local_share = 1)
    calibrate_beta(config$costs, config$X, local_share = NA)
    calibrate_beta(config$costs, config$X, mean_cost = 1e6)
    calibrate_beta(config$costs, -config$X, mean_cost = 1)
    calibrate_beta(matrix(1, 3, 4), rep(1, 3), mean_cost = 1)
  })
})
