test_that("sim_list handles variables correctly", {
  config <- create_locations(20, 30, seed = 4)
  ov <- data.frame(group = rep(c("a", "b"), 10), size = 1:20)
  dv <- data.frame(group = rep(c("a", "b", "c"), 10))
  models <- grid_blvim(config$costs, config$X,
    alphas = c(1.25, 1.5), betas = 1 / c(0.1, 0.5),
    config$Z,
    origin_data = list(variables = ov),
    destination_data = list(variables = dv)
  )
  ## the variables are shared by the models
  expect_equal(origin_variables(models), ov)
  expect_equal(destination_variables(models), dv)
  expect_equal(destination_variables(models[[3]]), dv)
  expect_equal(destination_variables(models[2:3]), dv)
  full_variables <- location_variables(models)
  expect_named(full_variables, c("origin", "destination"))
  expect_equal(full_variables$origin, ov)
  ## modifications
  origin_variables(models) <- NULL
  expect_null(origin_variables(models))
  expect_null(origin_variables(models[[1]]))
  expect_equal(destination_variables(models), dv)
  destination_variables(models) <- ov[1:10, ][c(1:10, 1:10, 1:10), ]
  expect_equal(destination_variables(models[[4]])$size, rep(1:10, 3))
  location_variables(models) <- list(origin = ov, destination = dv)
  expect_equal(origin_variables(models), ov)
  expect_equal(destination_variables(models), dv)
  location_variables(models) <- NULL
  expect_null(destination_variables(models))
  ## errors
  expect_error(origin_variables(models) <- dv, "one row per location")
  expect_error(destination_variables(models) <- ov, "one row per location")
  expect_error(location_variables(models) <- list(), "exactly two elements")
  ## models with different variables are not compatible
  model <- blvim(config$costs, config$X, 1.5, 2, config$Z,
    destination_data = list(variables = dv)
  )
  other <- model
  destination_variables(other) <- dv[30:1, , drop = FALSE]
  expect_error(sim_list(list(model, other)))
  expect_equal(destination_variables(sim_list(list(model, model))), dv)
})

test_that("sim_list handles variables correctly, non bipartite case", {
  config <- create_locations(15, 15, symmetric = TRUE, seed = 84)
  lv <- data.frame(group = rep(c("a", "b", "c"), 5))
  models <- grid_blvim(config$costs, config$X,
    alphas = c(1.25, 1.5), betas = c(2, 4),
    config$Z,
    bipartite = FALSE,
    origin_data = list(variables = lv)
  )
  expect_equal(origin_variables(models), lv)
  expect_equal(destination_variables(models), lv)
  other <- data.frame(size = 15:1)
  origin_variables(models) <- other
  expect_equal(destination_variables(models), other)
  destination_variables(models) <- lv
  expect_equal(origin_variables(models), lv)
  expect_error(
    location_variables(models) <- list(origin = lv, destination = other),
    "not bipartite"
  )
})
