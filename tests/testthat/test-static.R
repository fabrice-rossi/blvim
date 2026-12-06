test_that("static_blvim detects errors", {
  config <- create_locations(4, 5, seed = 2)
  ## not a cost matrix
  expect_error(static_blvim(config$X, c(config$X, 2), 1.5, 1, config$Z))
  ## not enough rows
  expect_error(static_blvim(config$costs, c(config$X, 2), 1.5, 1, config$Z))
  ## not enough columns
  expect_error(static_blvim(config$costs, config$X, 1.5, 1, c(config$Z, 1)))
  ## negative return to scale
  expect_error(static_blvim(config$costs, config$X, -1.5, 1, config$Z))
  ## negative inverse cost
  expect_error(static_blvim(config$costs, config$X, 1.5, -1, config$Z))
})

test_that("static_blvim validates the attractivenesses", {
  config <- create_locations(4, 5, seed = 2)
  for (k in c(NA, -1, Inf)) {
    Z <- config$Z
    Z[2] <- k
    expect_error(
      static_blvim(config$costs, config$X, 1.5, 1, Z),
      "non-negative"
    )
  }
  expect_error(
    static_blvim(config$costs, config$X, 1.5, 1, rep(0, 5)),
    "positive value"
  )
  expect_error(
    static_blvim(config$costs, config$X, 1.5, 1, matrix(config$Z, nrow = 1)),
    "numeric vector"
  )
  ## an origin that reaches only a destination with a zero attractiveness
  costs <- config$costs
  costs[1, -2] <- Inf
  Z <- config$Z
  Z[2] <- 0
  expect_error(
    static_blvim(costs, config$X, 1.5, 1, Z),
    "Origin 1 reaches only destinations with zero attractiveness"
  )
  ## zero attractivenesses are allowed otherwise
  model <- static_blvim(config$costs, config$X, 1.5, 1, Z)
  expect_true(all(is.finite(flows(model))))
  expect_equal(unname(flows(model)[, 2]), rep(0, 4))
})

test_that("static_blvim validates its parameters before the calculation", {
  config <- create_locations(4, 5, seed = 2)
  expect_error(
    static_blvim(as.vector(config$costs), config$X, 1.5, 1, config$Z),
    "numeric matrix"
  )
  expect_error(
    static_blvim(config$costs, config$X, c(1.5, 2), 1, config$Z),
    "alpha"
  )
  expect_error(
    static_blvim(config$costs, config$X, 1.5, c(1, 2), config$Z),
    "beta"
  )
  expect_error(
    static_blvim(config$costs, config$X, 1.5, 1, config$Z, bipartite = NA),
    "bipartite"
  )
  expect_error(
    static_blvim(config$costs, config$X, 1.5, 1, config$Z, bipartite = FALSE),
    "numbers of origins and destinations"
  )
})

test_that("static_blvim fulfills its contracts", {
  config <- create_locations(40, 50, seed = 0)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  ## correct dimensions
  expect_equal(dim(flows(model)), c(length(config$X), length(config$Z)))
  ## production constraints
  expect_equal(rowSums(flows(model)), config$X)
  expect_equal(production(model), config$X)
  ## attractiveness
  expect_equal(attractiveness(model), config$Z)
})

test_that("static_blvim fulfills computes Wilson's equation", {
  config <- create_locations(40, 50, seed = 1)
  ## we compare the C++ implementation with a R one
  alpha <- 1.5
  beta <- 2
  exp_costs <- exp(-beta * config$costs)
  XZeC <- outer(config$X, config$Z**alpha) * exp_costs
  Y_norm <- exp_costs %*% config$Z**alpha
  Y <- sweep(XZeC, 1, Y_norm[, 1], "/")
  model <- static_blvim(config$costs, config$X, alpha, beta, config$Z)
  expect_equal(flows(model), Y, ignore_attr = TRUE)
})

test_that("static_blvim use names from the cost matrix", {
  config <- create_locations(20, 25, seed = 12308)
  rownames(config$costs) <- letters[1:20]
  colnames(config$costs) <- LETTERS[1:25]
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_equal(origin_names(model), letters[1:20])
  expect_equal(destination_names(model), LETTERS[1:25])
})

test_that("production and destination flows are named by location", {
  config <- create_locations(10, 15, seed = 5)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_null(names(production(model)))
  expect_null(names(destination_flow(model)))
  origin_names(model) <- letters[1:10]
  destination_names(model) <- LETTERS[1:15]
  expect_identical(production(model), rowSums(flows(model)))
  expect_identical(destination_flow(model), colSums(flows(model)))
  expect_identical(names(production(model)), letters[1:10])
  expect_identical(names(destination_flow(model)), LETTERS[1:15])
})

test_that("static_blvim gives finite flows when exp(-beta c) underflows", {
  ## all the terms exp(-beta c_ij) of the origins underflow to zero: the
  ## kernel is scaled by the maximum of each row
  costs <- matrix(800 + (1:100) / 100, 10)
  X <- rep(1, 10)
  Z <- (1:10) / 10
  model <- static_blvim(costs, X, 1.2, 1, Z = Z)
  Y <- flows(model)
  expect_true(all(is.finite(Y)))
  expect_equal(rowSums(Y), X, ignore_attr = TRUE)
  ## the flows do not depend on a common shift of the costs of an origin
  expect_equal(Y, flows(static_blvim(costs - 800, X, 1.2, 1, Z = Z)))
})
