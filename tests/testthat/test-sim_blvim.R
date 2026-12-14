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

test_that("printed sim_blvim objects say how they were selected", {
  distances <- french_cities_distances[1:15, 1:15] / 1000
  production <- rep(1, 15)
  printed <- function(model) paste(format(model), collapse = " ")
  ## a single start for alpha > 1
  model <- blvim(distances, production, 1.5, 1 / 50, rep(1, 15),
    bipartite = FALSE
  )
  expect_match(printed(model), "the one reached from its starting point")
  expect_no_match(printed(model), "Best of")
  ## several starting points, concentrated on different destinations
  starts <- rbind(rep(1, 15), diag(15)[c(1, 8), ] + 0.01)
  model <- blvim(distances, production, 1.5, 1 / 50, starts,
    bipartite = FALSE
  )
  logs <- sim_logs(model)
  n_configurations <- length(unique(logs$configuration))
  reached <- sum(logs$configuration == logs$configuration[logs$selected])
  expect_match(
    printed(model),
    paste(
      "Best of 3 runs from different starting points:", n_configurations,
      "distinct final configuration"
    ),
    fixed = TRUE
  )
  expect_match(
    printed(model), paste("reached by", reached, "run"),
    fixed = TRUE
  )
  expect_match(printed(model), "not necessarily the global maximum")
  ## a local search
  model <- blvim(distances, production, 1.5, 1 / 50, rep(1, 15),
    bipartite = FALSE, search = "local"
  )
  expect_match(printed(model), "runs of a local search")
  expect_match(printed(model), "the best one found by the local search")
  ## a concave potential
  model <- blvim(distances, production, 0.8, 1 / 50, rep(1, 15),
    bipartite = FALSE
  )
  expect_match(printed(model), "the model is its global maximum")
  ## no statement on the maximum without convergence
  model <- blvim(distances, production, 1.5, 1 / 50, rep(1, 15),
    bipartite = FALSE, iter_max = 2
  )
  expect_no_match(printed(model), "maxim")
})
