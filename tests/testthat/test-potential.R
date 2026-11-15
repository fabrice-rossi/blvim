test_that("potential is NA when it cannot be computed", {
  config <- create_locations(40, 50, seed = 0)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_true(is.na(sim_potential(model)))
})

test_that("potential is correctly computed", {
  for (k in 1:5) {
    config <- create_locations(35 + k, 45 + k, seed = k)
    withr::local_seed(2 * k)
    kappas <- runif(45 + k, min = 0.5, max = 1.5)
    model <- blvim(config$costs, config$X, 1.5, 1, config$Z,
      kappa = kappas,
      precision = .Machine$double.eps^0.5
    )
    exp_c <- exp(-inverse_cost(model) * costs(model))
    z_alpha <- attractiveness(model)^(return_to_scale(model))
    the_potential <- as.numeric(production(model) %*% log(exp_c %*% z_alpha)) / return_to_scale(model) - sum(kappas * attractiveness(model))
    expect_equal(sim_potential(model), the_potential)
  }
})

test_that("Jacobian is NA when it cannot be computed", {
  config <- create_locations(40, 50, seed = 0)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_true(is.na(sim_residual_jacobian(model)))
})

test_that("Jacobian is correctly computed", {
  for (k in 1:5) {
    config <- create_locations(35 + k, 45 + k, seed = k)
    withr::local_seed(2 * k)
    kappas <- runif(45 + k, min = 0.5, max = 1.5)
    ## the reference implementation assumes positive attractivenesses, as
    ## obtained with the BLV algorithms
    model <- blvim(config$costs, config$X, 1.5, 25, config$Z,
      kappa = kappas, algorithm = "linear",
      precision = .Machine$double.eps^0.5
    )
    expect_equal(sim_residual_jacobian(model),
      residual_jacobian_non_zero(model),
      tolerance = 1e-5
    )
  }
})

test_that("restricted Jacobian is the Jacobian of the restricted model", {
  config <- create_locations(20, 25, seed = 1, kappa = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 10, config$Z,
    kappa = config$kappa
  )
  active <- sim_active(model)
  expect_true(any(!active) && sum(active) > 2)
  jacobian <- sim_residual_jacobian(model, active_only = TRUE)
  expect_equal(dim(jacobian), rep(sum(active), 2))
  expect_equal(jacobian, sim_residual_jacobian(model)[active, active])
  dnames <- destination_names(model)[active]
  expect_equal(dimnames(jacobian), list(dnames, dnames))
})

test_that("restricted Jacobian is finite for alpha < 1", {
  config <- create_locations(20, 25, seed = 2, kappa = TRUE)
  model <- blvim(config$costs, config$X, 0.8, 1, config$Z,
    kappa = config$kappa, algorithm = "linear"
  )
  ## a destination with a zero attractiveness makes the full Jacobian infinite
  model$Z[1] <- 0
  expect_false(all(is.finite(sim_residual_jacobian(model))))
  jacobian <- sim_residual_jacobian(model, active_only = TRUE)
  expect_equal(dim(jacobian), c(24, 24))
  expect_true(all(is.finite(jacobian)))
})

test_that("restricted Jacobian parameters are checked", {
  config <- create_locations(10, 10, seed = 1)
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_error(sim_residual_jacobian(model, active_only = "yes"))
  expect_error(sim_residual_jacobian(model, active_only = NA))
  expect_error(sim_residual_jacobian(model, active_tolerance = -1))
  expect_error(sim_residual_jacobian(model, active_tolerance = NULL))
})
