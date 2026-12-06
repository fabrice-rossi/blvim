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
