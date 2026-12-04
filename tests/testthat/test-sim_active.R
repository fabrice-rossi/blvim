test_that("sim_active applies the threshold to the rescaled attractivenesses", {
  config <- create_locations(20, 20, seed = 4, symmetric = TRUE, kappa = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z,
    kappa = config$kappa, bipartite = FALSE
  )
  U <- config$kappa * attractiveness(model)
  U <- U / sum(U)
  active <- sim_active(model)
  expect_type(active, "logical")
  expect_equal(unname(active), U > 1e-5)
  expect_true(any(!active))
  expect_equal(unname(sim_active(model, active_tolerance = 0.1)), U > 0.1)
  ## the definition of sim_logs()
  expect_equal(sim_logs(model)$n_active, sum(active))
})

test_that("sim_active names the destinations", {
  config <- create_locations(10, 10, seed = 2, symmetric = TRUE)
  location_names <- paste0("city_", 1:10)
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z,
    bipartite = FALSE, origin_data = list(names = location_names)
  )
  expect_named(sim_active(model), location_names)
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z, bipartite = FALSE)
  expect_null(names(sim_active(model)))
})

test_that("sim_active ignores the tiny attractivenesses for alpha < 1", {
  config <- create_locations(20, 25, seed = 1)
  model <- blvim(config$costs, config$X, 0.99, 4, config$Z)
  expect_true(all(attractiveness(model) > 0))
  active <- sim_active(model)
  expect_true(any(!active))
  smallest_active <- min(attractiveness(model)[active])
  expect_true(all(attractiveness(model)[!active] < smallest_active))
})

test_that("sim_active returns NA for static models", {
  config <- create_locations(5, 6, seed = 3)
  model <- static_blvim(config$costs, config$X, 1.5, 3, config$Z)
  active <- sim_active(model)
  expect_length(active, 6)
  expect_true(all(is.na(active)))
})

test_that("sim_active and grid_sim_active work on sim_list", {
  config <- create_locations(15, 15, seed = 8, symmetric = TRUE)
  location_names <- paste0("city_", 1:15)
  models <- grid_blvim(config$costs, config$X, c(1.1, 1.5), c(2, 5, 10),
    config$Z,
    bipartite = FALSE, origin_data = list(names = location_names)
  )
  active <- sim_active(models)
  expect_true(is.matrix(active))
  expect_type(active, "logical")
  expect_equal(dim(active), c(length(models), 15))
  expect_equal(colnames(active), location_names)
  for (k in seq_along(models)) {
    expect_equal(active[k, ], sim_active(models[[k]]))
  }
  expect_equal(grid_sim_active(models), active)
  expect_equal(
    grid_sim_active(models, active_tolerance = 0.05),
    sim_active(models, active_tolerance = 0.05)
  )
  ## a single destination
  one <- grid_blvim(config$costs[, 1, drop = FALSE], config$X, 1.5, c(2, 5),
    config$Z[1]
  )
  expect_equal(dim(sim_active(one)), c(2, 1))
})

test_that("sim_active and grid_sim_active detect errors", {
  config <- create_locations(10, 10, seed = 2, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z, bipartite = FALSE)
  expect_error(sim_active(model, active_tolerance = 0), "positive")
  expect_error(sim_active(model, active_tolerance = c(1, 2)), "positive")
  models <- grid_blvim(config$costs, config$X, 1.5, c(2, 5), config$Z,
    bipartite = FALSE
  )
  expect_error(sim_active(models, active_tolerance = -1), "positive")
  expect_error(grid_sim_active(model), "sim_list")
})

test_that("the tolerance of the active destinations is stored in the models", {
  config <- create_locations(20, 25, seed = 1)
  model <- blvim(config$costs, config$X, 1.5, 10, config$Z)
  expect_equal(model$active_tolerance, 1e-5)
  U <- rescaled_attractiveness(attractiveness(model), sim_conversion(model))
  ## a threshold between two active destinations
  threshold <- sort(U[U > 1e-5])[1] * 1.01
  expect_equal(sum(sim_active(model)), sum(U > 1e-5))
  expect_equal(
    sum(sim_active(model, active_tolerance = threshold)),
    sum(U > threshold)
  )
  strict <- blvim(config$costs, config$X, 1.5, 10, config$Z,
    active_tolerance = threshold
  )
  expect_equal(strict$active_tolerance, threshold)
  expect_equal(sim_active(strict), U > threshold, ignore_attr = TRUE)
  expect_equal(sim_logs(strict)$n_active, sum(U > threshold))
  ## the option gives the default of the new models only
  withr::local_options(blvim.active_tolerance = threshold)
  expect_equal(sum(sim_active(model)), sum(U > 1e-5))
  from_option <- blvim(config$costs, config$X, 1.5, 10, config$Z)
  expect_equal(from_option$active_tolerance, threshold)
  expect_equal(sim_active(from_option), sim_active(strict))
  ## a model without stored tolerance uses the option
  model$active_tolerance <- NULL
  expect_equal(sim_active(model), sim_active(strict))
  grid <- grid_blvim(config$costs, config$X, 1.5, c(5, 10), config$Z)
  expect_equal(grid[[2]]$active_tolerance, threshold)
  greedy <- grid_blvim(config$costs, config$X, 1.5, c(5, 10), config$Z,
    search = "greedy", active_tolerance = 1e-3
  )
  expect_equal(greedy[[2]]$active_tolerance, 1e-3)
})

test_that("the tolerance of the active destinations is checked", {
  config <- create_locations(10, 10, seed = 2)
  expect_error(
    blvim(config$costs, config$X, 1.5, 5, config$Z, active_tolerance = 0),
    "positive"
  )
  expect_error(
    grid_blvim(config$costs, config$X, 1.5, 5, config$Z,
      active_tolerance = NULL
    ),
    "positive"
  )
  withr::local_options(blvim.active_tolerance = -1)
  expect_error(
    blvim(config$costs, config$X, 1.5, 5, config$Z),
    "positive"
  )
})

test_that("the iteration histories use the tolerance of the model", {
  config <- create_locations(20, 25, seed = 1)
  control <- blvim_gradient_control(history = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 10, config$Z, control = control)
  history <- sim_history(model)
  expect_equal(attr(history, "active_tolerance"), 1e-5)
  U <- rescaled_attractiveness(attractiveness(model), sim_conversion(model))
  threshold <- sort(U[U > 1e-5])[1] * 1.01
  strict <- blvim(config$costs, config$X, 1.5, 10, config$Z,
    control = control, active_tolerance = threshold
  )
  strict_history <- sim_history(strict)
  ## the gradient ascent counts the active destinations with the tolerance
  expect_equal(
    strict_history$n_active[nrow(strict_history)], sum(U > threshold)
  )
  expect_equal(history$n_active[nrow(history)], sum(U > 1e-5))
  ## the summary uses the tolerance of the history by default
  expect_equal(
    summary(strict_history)$runs$on_face,
    summary(history, active_tolerance = threshold)$runs$on_face
  )
})
