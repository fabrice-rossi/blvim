test_that("autoplot.sim_df works as expected", {
  config <- create_locations(25, 25, seed = 25, symmetric = TRUE)
  alphas <- seq(1.25, 2, by = 0.125)
  betas <- 1 / seq(0.05, 0.5, length.out = 8)
  ## iterations and convergence are reproducible across platforms only at a
  ## precision the runs reach: tighter ones make them stall where the rounding
  ## errors stop them. At the default precision, the runs need at most 50 or at
  ## least 63 iterations: iter_max stops 11 of them.
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 55
  )
  models_df <- sim_df(models)
  vdiffr::expect_doppelganger(
    "Default Shannon diversity",
    \() print(ggplot2::autoplot(models_df))
  )
  vdiffr::expect_doppelganger(
    "Default Shannon diversity, non inverted beta",
    \() print(ggplot2::autoplot(models_df, inverse = FALSE))
  )
  vdiffr::expect_doppelganger(
    "Terminal number",
    \() print(ggplot2::autoplot(models_df, diversity(sim, "ND")))
  )
  vdiffr::expect_doppelganger(
    "Iteration number",
    \() print(ggplot2::autoplot(models_df, iterations))
  )
  vdiffr::expect_doppelganger(
    "Convergence",
    \() print(ggplot2::autoplot(models_df, converged))
  )
  skip_on_os("mac")
  ## subtle differences appear between linux figures and mac os figures.
  vdiffr::expect_doppelganger(
    "Renyi diversity, order 0.5",
    \() print(ggplot2::autoplot(models_df, diversity(sim, "renyi", order = 0.5)))
  )
  vdiffr::expect_doppelganger(
    "Renyi diversity, order 2",
    \() print(ggplot2::autoplot(models_df, diversity(sim, "renyi", order = 2)))
  )
})

test_that("autoplot.sim_df border cases", {
  config <- create_locations(25, 25, seed = 10, symmetric = TRUE)
  ## only one alpha
  alphas <- 1.25
  betas <- 1 / seq(0.05, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    precision = 1e-6
  )
  models_df <- sim_df(models)
  vdiffr::expect_doppelganger(
    "Default Shannon diversity one alpha",
    \() print(ggplot2::autoplot(models_df))
  )
  vdiffr::expect_doppelganger(
    "Renyi o. 0.25 div. one alpha non inv. beta",
    \() print(ggplot2::autoplot(models_df, diversity(sim, "renyi", order = 0.25), inverse = FALSE))
  )
  ## only one beta, irregular alphas
  alphas <- c(1.05, 1.10, 1.35, 1.8, 2.5, 3, 4)
  betas <- 1 / 0.1
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    precision = 1e-6
  )
  models_df <- sim_df(models)
  vdiffr::expect_doppelganger(
    "Terminal number one beta",
    \() print(ggplot2::autoplot(models_df, diversity(sim, "RW")))
  )
  vdiffr::expect_doppelganger(
    "Renyi o. 4 div. one beta non inv. beta",
    \() print(ggplot2::autoplot(models_df, diversity(sim, "renyi", order = 4), inverse = FALSE))
  )
  ## only one of each
  alphas <- 2
  betas <- 1 / 0.1
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    precision = 1e-6
  )
  models_df <- sim_df(models)
  vdiffr::expect_doppelganger(
    "Default Shannon diversity one alpha one beta",
    \() print(ggplot2::autoplot(models_df))
  )
})

test_that("the graphics methods reject unused arguments", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(5, 5, seed = 5, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.2, 1.5), c(2, 5),
    config$Z,
    bipartite = FALSE
  )
  models_df <- sim_df(models)
  ## a misspelled or misplaced argument is an error, not silently ignored
  ## (the fortify() generic of ggplot2 >= 3.5.0 also warns about it)
  expect_error(
    ggplot2::autoplot(models_df, flows = "destination"),
    class = "rlib_error_dots_nonempty"
  )
  suppressWarnings(expect_error(
    ggplot2::fortify(models[[1]], unknown = TRUE),
    class = "rlib_error_dots_nonempty"
  ))
  suppressWarnings(expect_error(
    ggplot2::fortify(models, unknown = TRUE),
    class = "rlib_error_dots_nonempty"
  ))
  stability <- sim_stability(models[[1]])
  expect_error(
    ggplot2::autoplot(stability, unknown = TRUE),
    class = "rlib_error_dots_nonempty"
  )
  suppressWarnings(expect_error(
    ggplot2::fortify(sim_sensitivity(models[[1]]), unknown = TRUE),
    class = "rlib_error_dots_nonempty"
  ))
})
