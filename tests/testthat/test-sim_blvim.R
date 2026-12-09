test_that("sim_blvim objects prints as expected", {
  config <- create_locations(40, 50, seed = 0)
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z, precision = .Machine$double.eps^0.5)
  expect_snapshot(model)
  ## at alpha = 1, "automatic" converges in a few iterations: "gradient_z" is
  ## the gradient ascent of "automatic" for alpha > 1 (equal kappa)
  model_noconv <- blvim(config$costs, config$X, 1, 1, config$Z,
    iter_max = 10, algorithm = "gradient_z"
  )
  expect_snapshot(model_noconv)
})
