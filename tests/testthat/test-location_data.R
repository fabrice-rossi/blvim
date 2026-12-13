test_that("the pair setters of the location data share their checks", {
  config <- create_locations(5, 5, symmetric = TRUE, seed = 12)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z,
    bipartite = FALSE
  )
  models <- sim_list(list(model, model))
  pairs <- list(
    names = list(origin = letters[1:5], destination = LETTERS[1:5]),
    positions = list(origin = config$pp, destination = 2 * config$pp),
    variables = list(
      origin = data.frame(v = 1:5),
      destination = data.frame(v = 5:1)
    )
  )
  setters <- list(
    names = `location_names<-`,
    positions = `location_positions<-`,
    variables = `location_variables<-`
  )
  for (x in list(model, models)) {
    for (field in names(pairs)) {
      ## a data frame with origin and destination columns is not a list of
      ## location data
      expect_error(
        setters[[field]](x, value = as.data.frame(pairs$names)),
        "`value` must be a <list>"
      )
      expect_error(
        setters[[field]](x, value = list(destination = NULL, origin = NULL)),
        "exactly two elements"
      )
      expect_error(
        setters[[field]](x, value = pairs[[field]]),
        paste("not bipartite but origin and destination location", field)
      )
    }
  }
})

test_that("the setters of the location data keep the non bipartite invariant", {
  config <- create_locations(5, 5, symmetric = TRUE, seed = 12)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z,
    bipartite = FALSE
  )
  models <- sim_list(list(model, model))
  for (x in list(model, models)) {
    origin_positions(x) <- config$pp
    expect_identical(destination_positions(x), config$pp)
    destination_variables(x) <- data.frame(v = 1:5)
    expect_identical(origin_variables(x), data.frame(v = 1:5))
    location_names(x) <- list(origin = 1:5, destination = 1:5)
    expect_identical(destination_names(x), as.character(1:5))
    ## NULL removes the data on both sides
    origin_variables(x) <- NULL
    expect_null(destination_variables(x))
    location_positions(x) <- NULL
    expect_identical(
      location_positions(x),
      list(origin = NULL, destination = NULL)
    )
    expect_identical(destination_names(x), as.character(1:5))
    store <- if (inherits(x, "sim")) x else attr(x, "common")
    expect_identical(store$origin, store$destination)
  }
})

test_that("the location data of a sim_df can be read and set", {
  config <- create_locations(5, 7, seed = 18)
  models <- grid_blvim(config$costs, config$X, c(1.1, 1.3), c(1, 2),
    config$Z,
    iter_max = 500
  )
  models_df <- sim_df(models, sim_column = "models")
  models_df$label <- letters[1:4]
  ## the core columns are not recomputed
  local_mocked_bindings(sim_df_core_columns = function(...) {
    stop("the core columns must not be recomputed")
  })
  on <- paste0("o", 1:5)
  dn <- paste0("d", 1:7)
  variables <- list(
    origin = data.frame(v = 1:5), destination = data.frame(w = 1:7)
  )
  for (x in list(models_df, models_df[integer(), ])) {
    origin_names(x) <- on
    destination_names(x) <- dn
    origin_positions(x) <- config$pp
    destination_positions(x) <- config$pd
    location_variables(x) <- variables
    expect_identical(origin_names(x), on)
    expect_identical(destination_names(x), dn)
    expect_identical(location_names(x), list(origin = on, destination = dn))
    expect_identical(origin_positions(x), config$pp)
    expect_identical(destination_positions(x), config$pd)
    expect_identical(
      location_positions(x),
      list(origin = config$pp, destination = config$pd)
    )
    expect_identical(location_variables(x), variables)
    expect_identical(origin_variables(x), variables$origin)
    expect_identical(destination_variables(x), variables$destination)
    ## the other columns and the class are kept
    expect_s3_class(x, "sim_df")
    expect_identical(class(x), class(models_df))
    expect_identical(attr(x, "sim_column"), "models")
    expect_identical(names(x), names(models_df))
    expect_s3_class(x$models, "AsIs")
    ## the same models as with the sim_list setters
    sims <- sim_column(x[integer(), ])
    location_names(sims) <- list(origin = on, destination = dn)
    expect_identical(location_names(sim_column(x)), location_names(sims))
    expect_identical(attr(sim_column(x), "common")$origin$names, on)
    ## errors are detected
    expect_error(origin_names(x) <- letters[1:3], "`value` must be of length 5")
    expect_error(
      location_positions(x) <- list(origin = config$pd, destination = NULL),
      "`value\\$origin` must have 5 rows"
    )
    location_names(x) <- NULL
    expect_null(origin_names(x))
    expect_null(destination_names(x))
  }
  ## the core columns are unchanged
  x <- models_df
  origin_names(x) <- on
  core <- c(sim_df_reserved_column(), "label")
  expect_identical(as.data.frame(x)[core], as.data.frame(models_df)[core])
})

test_that("the location data of a non bipartite sim_df stay identical", {
  config <- create_locations(6, 6, symmetric = TRUE, seed = 24)
  models <- grid_blvim(config$costs, config$X, c(1.1, 1.3), c(1, 2),
    config$Z,
    bipartite = FALSE, iter_max = 500
  )
  models_df <- sim_df(models)
  origin_names(models_df) <- letters[1:6]
  expect_identical(destination_names(models_df), letters[1:6])
  destination_positions(models_df) <- config$pp
  expect_identical(origin_positions(models_df), config$pp)
  origin_variables(models_df) <- data.frame(v = 6:1)
  expect_identical(destination_variables(models_df), data.frame(v = 6:1))
  expect_error(
    location_names(models_df) <- list(
      origin = letters[1:6], destination = LETTERS[1:6]
    ),
    "not bipartite"
  )
  ## the models of the sim_df keep their location data
  expect_identical(origin_names(models_df$sim[[2]]), letters[1:6])
  expect_identical(destination_positions(models_df$sim[[1]]), config$pp)
})

test_that("the model functions check the location data before any calculation", {
  config <- create_locations(10, 12, seed = 1)
  local_mocked_bindings(
    we_oc = function(...) stop("computed"),
    blvim_context = function(...) stop("computed"),
    parallel_plan = function(...) stop("computed")
  )
  names <- list(names = letters[1:3])
  expect_snapshot(error = TRUE, {
    static_blvim(config$costs, config$X, 1.5, 2, config$Z, origin_data = names)
  })
  expect_snapshot(error = TRUE, {
    blvim(config$costs, config$X, 1.5, 2, config$Z, destination_data = names)
  })
  expect_snapshot(error = TRUE, {
    grid_blvim(config$costs, config$X, 1.5, 2, config$Z, origin_data = names)
  })
})
