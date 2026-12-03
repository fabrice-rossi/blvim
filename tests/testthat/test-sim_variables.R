## variables of the origin and of the destination locations
test_variables <- function(n, seed = 0) {
  withr::local_seed(seed)
  data.frame(
    group = sample(c("a", "b", "c"), n, replace = TRUE),
    size = runif(n)
  )
}

test_that("variables are reported and modified as expected", {
  config <- create_locations(40, 50, seed = 0)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  ov <- test_variables(40, seed = 1)
  dv <- test_variables(50, seed = 2)
  ## no variables by construction
  expect_null(origin_variables(model))
  expect_null(destination_variables(model))
  full_variables <- location_variables(model)
  expect_named(full_variables, c("origin", "destination"))
  expect_null(full_variables$origin)
  expect_null(full_variables$destination)
  ## set them
  origin_variables(model) <- ov
  expect_equal(origin_variables(model), ov)
  expect_null(destination_variables(model))
  destination_variables(model) <- dv
  expect_equal(destination_variables(model), dv)
  expect_equal(origin_variables(model), ov)
  full_variables <- location_variables(model)
  expect_equal(full_variables$origin, ov)
  expect_equal(full_variables$destination, dv)
  ## the other location data are not modified
  expect_null(origin_positions(model))
  expect_null(destination_names(model))
  ## and remove them
  origin_variables(model) <- NULL
  expect_null(origin_variables(model))
  expect_equal(destination_variables(model), dv)
  destination_variables(model) <- NULL
  expect_null(destination_variables(model))
  ## all at once
  location_variables(model) <- list(origin = ov, destination = dv)
  expect_equal(origin_variables(model), ov)
  expect_equal(destination_variables(model), dv)
  location_variables(model) <- NULL
  expect_null(origin_variables(model))
  expect_null(destination_variables(model))
  ## the variables do not change the model
  expect_equal(flows(model), flows(static_blvim(
    config$costs, config$X, 1.5, 1, config$Z
  )))
})

test_that("variables are correctly set in sim calculation functions", {
  config <- create_locations(40, 50, seed = 0)
  ov <- test_variables(40, seed = 1)
  dv <- test_variables(50, seed = 2)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z,
    origin_data = list(positions = config$pp, variables = ov),
    destination_data = list(variables = dv)
  )
  expect_equal(origin_variables(model), ov)
  expect_equal(destination_variables(model), dv)
  expect_equal(origin_positions(model), config$pp)
  ## dynamic models
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z,
    origin_data = list(variables = ov),
    destination_data = list(variables = dv)
  )
  expect_equal(origin_variables(model), ov)
  expect_equal(destination_variables(model), dv)
  ## the models of the runs share the variables, including modifications
  model <- blvim(config$costs, config$X, 1.5, 1,
    rbind(config$Z, rev(config$Z)),
    origin_data = list(variables = ov),
    destination_data = list(variables = dv),
    keep_runs = TRUE
  )
  destination_variables(model) <- dv[, "size", drop = FALSE]
  runs <- sim_runs(model)
  expect_equal(origin_variables(runs), ov)
  expect_equal(destination_variables(runs), dv[, "size", drop = FALSE])
  expect_equal(destination_variables(runs[[2]]), dv[, "size", drop = FALSE])
})

test_that("non bipartite models share their origin and destination variables", {
  config <- create_locations(30, 30, symmetric = TRUE, seed = 84)
  lv <- test_variables(30, seed = 3)
  model <- blvim(config$costs, config$X, 1.5, 4, config$Z,
    bipartite = FALSE,
    origin_data = list(variables = lv)
  )
  expect_equal(origin_variables(model), lv)
  expect_equal(destination_variables(model), lv)
  model <- blvim(config$costs, config$X, 1.5, 4, config$Z,
    bipartite = FALSE,
    destination_data = list(variables = lv)
  )
  expect_equal(origin_variables(model), lv)
  other <- test_variables(30, seed = 4)
  origin_variables(model) <- other
  expect_equal(destination_variables(model), other)
  destination_variables(model) <- lv
  expect_equal(origin_variables(model), lv)
  location_variables(model) <- list(origin = other, destination = other)
  expect_equal(destination_variables(model), other)
  destination_variables(model) <- NULL
  expect_null(origin_variables(model))
  expect_error(
    location_variables(model) <- list(origin = lv, destination = other),
    "not bipartite"
  )
  expect_error(
    blvim(config$costs, config$X, 1.5, 4, config$Z,
      bipartite = FALSE,
      origin_data = list(variables = lv),
      destination_data = list(variables = other)
    ),
    "must be identical"
  )
})

test_that("erroneous variable settings are detected", {
  config <- create_locations(40, 50, seed = 0)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  ov <- test_variables(40, seed = 1)
  dv <- test_variables(50, seed = 2)
  ## wrong number of rows
  expect_error(origin_variables(model) <- dv, "one row per location")
  expect_error(destination_variables(model) <- ov, "one row per location")
  ## not a data frame
  expect_error(origin_variables(model) <- as.list(ov), "must be a data frame")
  expect_error(destination_variables(model) <- dv$size, "must be a data frame")
  ## names of the columns
  duplicated <- data.frame(a = 1:40, a = 1:40, check.names = FALSE)
  expect_error(
    origin_variables(model) <- duplicated,
    "unique non empty names"
  )
  unnamed <- data.frame(a = 1:50, b = 1:50)
  names(unnamed)[2] <- ""
  expect_error(destination_variables(model) <- unnamed, "unique non empty")
  ## wrong object type
  expect_error(origin_variables(config))
  expect_error(destination_variables(config) <- dv)
  ## wrong parameter to location_variables<-()
  expect_error(location_variables(model) <- ov, "must be a")
  expect_error(location_variables(model) <- list(), "exactly two elements")
  expect_error(
    location_variables(model) <- list(origin = ov, destination = ov),
    "one row per location"
  )
  expect_error(
    location_variables(model) <- list(destination = dv, origin = ov),
    "exactly two elements"
  )
  ## at creation
  expect_snapshot(
    static_blvim(config$costs, config$X, 1.5, 1, config$Z,
      origin_data = list(variables = dv)
    ),
    error = TRUE
  )
  expect_error(
    blvim(config$costs, config$X, 1.5, 1, config$Z,
      destination_data = list(variables = ov$size)
    ),
    "must be a data frame"
  )
})
