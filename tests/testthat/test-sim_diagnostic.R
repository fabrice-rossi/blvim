test_that("sim_diagnostic objects prints as expected", {
  config <- create_locations(40, 50, seed = 0)
  ## static
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_snapshot(sim_diagnostic(model), transform = round_duality_gap)
  ## linear
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z,
    precision = .Machine$double.eps^0.5, algorithm = "linear"
  )
  expect_snapshot(sim_diagnostic(model), transform = round_duality_gap)
  expect_warning(
    model_noconv <- blvim(config$costs, config$X, 1, 1, config$Z,
      iter_max = 1000, algorithm = "linear"
    ),
    class = "blvim_slow_algorithm"
  )
  expect_snapshot(sim_diagnostic(model_noconv), transform = round_duality_gap)
  ## gradient
  skip_on_ci() ## to fragile w.r.t. duality gap reporting
  model <- blvim(config$costs, config$X, 1.1, 10, config$Z,
    precision = .Machine$double.eps^0.5
  )
  expect_snapshot(sim_diagnostic(model), transform = round_duality_gap)
  model <- blvim(config$costs, config$X, 1.1, 10, config$Z,
    precision = 1e-6
  )
  expect_snapshot(sim_diagnostic(model), transform = round_duality_gap)
  model_noconv <- blvim(config$costs, config$X, 1, 10, config$Z,
    iter_max = 100, algorithm = "gradient_z"
  )
  expect_snapshot(sim_diagnostic(model_noconv), transform = round_duality_gap)
})
