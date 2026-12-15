## colour parameters of the figures: flow_colour, disk_colour,
## location_colours, sign_colours, kind_colours and quantile_colours

skip_figure_tests_on_cran()

colour_test_model <- function(bipartite = FALSE) {
  if (bipartite) {
    config <- create_locations(8, 12, seed = 3)
  } else {
    config <- create_locations(12, 12, seed = 3, symmetric = TRUE)
  }
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z,
    bipartite = bipartite
  )
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  model
}

colour_test_collection <- function() {
  config <- create_locations(10, 10, seed = 5, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.2, 1.5), c(2, 5),
    config$Z,
    bipartite = FALSE, iter_max = 5000, precision = 1e-6
  )
  origin_positions(models) <- config$pp
  destination_positions(models) <- config$pd
  models
}

test_that("check_colour_param validates single and named colours", {
  expect_null(check_colour_param(NULL, "col"))
  expect_equal(check_colour_param("red", "col"), "red")
  expect_equal(check_colour_param("#12345678", "col"), "#12345678")
  expect_error(check_colour_param(NULL, "col", null_ok = FALSE), "single")
  expect_error(check_colour_param("notacolour", "col"), "is not a colour")
  expect_error(check_colour_param(c("red", "blue"), "col"), "single colour")
  expect_error(check_colour_param(2, "col"), "single colour")
  expect_error(check_colour_param(NA_character_, "col"), "single colour")
  levels <- c("a", "b")
  expect_equal(
    check_colour_param(c(b = "red", a = "blue"), "col", levels),
    c(a = "blue", b = "red")
  )
  expect_error(check_colour_param(c("red", "blue"), "col", levels), "names")
  expect_error(
    check_colour_param(c(a = "red"), "col", levels),
    "has the names"
  )
  expect_error(
    check_colour_param(c(a = "red", b = "blue", c = "green"), "col", levels),
    "has the names"
  )
  expect_error(
    check_colour_param(c(a = "red", a = "blue"), "col", levels),
    "has the names"
  )
  expect_error(check_colour_param(list(a = "red", b = "blue"), "col", levels))
  expect_error(
    check_colour_param(c(a = "red", b = "nope"), "col", levels),
    "valid colours"
  )
  expect_error(
    check_colour_param(c(a = "red", b = NA), "col", levels),
    "missing colour"
  )
  expect_equal(
    check_colour_param(c(a = "red", b = NA), "col", levels, na_levels = "b"),
    c(a = "red", b = NA)
  )
  expect_error(
    check_colour_param(c(a = NA, b = NA), "col", levels, na_levels = "b"),
    "Only"
  )
})

test_that("flow_colour and disk_colour set the colours of the maps", {
  skip_if_not_installed("ggplot2")
  model <- colour_test_model()
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_destination = TRUE,
    flow_colour = "darkred", disk_colour = "steelblue"
  )
  expect_true(all(ggplot2::layer_data(plot, 1)$colour == "darkred"))
  disks <- ggplot2::layer_data(plot, 2)
  expect_true(all(disks$colour == "steelblue"))
  expect_true(all(disks$fill == "steelblue"))
  ## the keys of the size legend have the colour of the disks
  keys <- legend_point_colours(plot)
  expect_true(length(keys$fill) > 0)
  expect_true(all(keys$fill == grDevices::rgb(t(grDevices::col2rgb(
    "steelblue"
  )), alpha = 255, maxColorValue = 255)))
  ## maps of the destination values
  for (flows in c("destination", "attractiveness")) {
    plot <- ggplot2::autoplot(model, flows,
      with_positions = TRUE, disk_colour = "orange"
    )
    disks <- ggplot2::layer_data(plot, 1)
    expect_true(all(disks$colour == "orange"))
    expect_true(all(disks$fill == "orange"))
  }
  ## flow maps with only the productions as disks
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_production = TRUE, disk_colour = "orange"
  )
  expect_true(all(ggplot2::layer_data(plot, 2)$fill == "orange"))
  ## the defaults follow the theme
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_destination = TRUE
  ) + dark_theme()
  expect_true(all_white(ggplot2::layer_data(plot, 2)$fill))
})

test_that("location_colours sets the colours of the kinds of disks", {
  skip_if_not_installed("ggplot2")
  model <- colour_test_model(bipartite = TRUE)
  for (show in c("show_destination", "show_attractiveness")) {
    args <- list(model,
      with_positions = TRUE, show_production = TRUE,
      location_colours = c(destination = "red", origin = "blue")
    )
    args[[show]] <- TRUE
    plot <- do.call(ggplot2::autoplot, args)
    disks <- ggplot2::layer_data(plot, 2)
    n_destinations <- sum(disks$fill == "red")
    expect_gt(n_destinations, 0)
    expect_equal(sum(disks$fill == "blue"), nrow(flows(model)))
    expect_equal(disks$colour, disks$fill)
  }
  df <- sim_df(sim_list(list(model, model)))
  plot <- grid_autoplot(df,
    with_positions = TRUE, show_production = TRUE, show_destination = TRUE,
    location_colours = c(destination = "red", origin = "blue")
  )
  expect_setequal(unique(ggplot2::layer_data(plot, 2)$fill), c("red", "blue"))
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE, show_production = TRUE, show_destination = TRUE,
      location_colours = c(production = "red", destination = "blue")
    ),
    "location_colours"
  )
})

test_that("grid_autoplot passes the colours of the maps", {
  skip_if_not_installed("ggplot2")
  model <- colour_test_model()
  df <- sim_df(sim_list(list(model, model)))
  plot <- grid_autoplot(df,
    with_positions = TRUE, show_destination = TRUE,
    flow_colour = "darkred", disk_colour = "steelblue"
  )
  expect_true(all(ggplot2::layer_data(plot, 1)$colour == "darkred"))
  expect_true(all(ggplot2::layer_data(plot, 2)$fill == "steelblue"))
  expect_warning(grid_autoplot(df, flow_colour = "red"), "flow_colour")
  rlang::local_options(lifecycle_verbosity = "warning")
  expect_warning(
    plot <- grid_autoplot(df, with_positions = TRUE, colour = "green"),
    class = "lifecycle_warning_deprecated"
  )
  expect_true(all(ggplot2::layer_data(plot, 1)$colour == "green"))
})

test_that("unused colour parameters give warnings", {
  skip_if_not_installed("ggplot2")
  model <- colour_test_model()
  expect_warning(ggplot2::autoplot(model, flow_colour = "red"), "flow_colour")
  expect_warning(
    ggplot2::autoplot(model, "destination",
      with_positions = TRUE, flow_colour = "red"
    ),
    "flow_colour"
  )
  expect_warning(
    ggplot2::autoplot(model, "destination", disk_colour = "red"),
    "disk_colour"
  )
  ## no disks on the flow map
  expect_warning(
    ggplot2::autoplot(model, with_positions = TRUE, disk_colour = "red"),
    "disk_colour"
  )
  expect_warning(
    ggplot2::autoplot(model,
      with_positions = TRUE, show_destination = TRUE,
      location_colours = c(origin = "red", destination = "blue")
    ),
    "location_colours"
  )
  bipartite <- colour_test_model(bipartite = TRUE)
  expect_warning(
    ggplot2::autoplot(bipartite,
      with_positions = TRUE, show_production = TRUE, show_destination = TRUE,
      disk_colour = "red"
    ),
    "disk_colour"
  )
  expect_no_warning(
    ggplot2::autoplot(model,
      with_positions = TRUE, show_destination = TRUE,
      flow_colour = "red", disk_colour = "blue"
    )
  )
})

test_that("the colour of ... is a deprecated alias of flow_colour", {
  skip_if_not_installed("ggplot2")
  model <- colour_test_model()
  rlang::local_options(lifecycle_verbosity = "warning")
  for (colour_name in c("colour", "color")) {
    args <- list(model, with_positions = TRUE)
    args[[colour_name]] <- "darkgreen"
    expect_warning(
      plot <- do.call(ggplot2::autoplot, args),
      class = "lifecycle_warning_deprecated"
    )
    expect_true(all(ggplot2::layer_data(plot, 1)$colour == "darkgreen"))
  }
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE, colour = "red", flow_colour = "blue"
    ),
    "cannot be given together"
  )
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE, colour = "red", color = "blue"
    ),
    "cannot be given together"
  )
  expect_error(
    ggplot2::autoplot(model, with_positions = TRUE, flow_colour = "nope"),
    "is not a colour"
  )
})

test_that("kind_colours and sign_colours set the colours of the stability", {
  skip_if_not_installed("ggplot2")
  model <- colour_test_model()
  stability <- sim_stability(model)
  plot <- ggplot2::autoplot(stability,
    kind_colours = c("transverse rate" = "blue", eigenvalue = "red")
  )
  points <- ggplot2::layer_data(plot, 2)
  kinds <- ggplot2::fortify(stability)$kind
  expect_equal(
    points$colour,
    ifelse(kinds == "eigenvalue", "red", "blue")
  )
  plot <- ggplot2::autoplot(stability, "eigenvector",
    with_positions = TRUE, sign_colours = c("-" = "purple", "+" = "orange")
  )
  disks <- ggplot2::layer_data(plot, 1)
  expect_true(all(disks$fill %in% c("purple", "orange")))
  expect_equal(disks$colour, disks$fill)
  ## both signs in the legend
  expect_setequal(
    ggplot2::get_guide_data(plot, "fill")$fill, c("purple", "orange")
  )
  expect_warning(
    ggplot2::autoplot(stability,
      sign_colours = c("-" = "purple", "+" = "orange")
    ),
    "sign_colours"
  )
  expect_warning(
    ggplot2::autoplot(stability, "eigenvector",
      kind_colours = c("transverse rate" = "blue", eigenvalue = "red")
    ),
    "kind_colours"
  )
  expect_error(
    ggplot2::autoplot(stability, kind_colours = c(eigenvalue = "red")),
    "kind_colours"
  )
  sensitivity <- sim_sensitivity(model)
  plot <- ggplot2::autoplot(sensitivity,
    with_positions = TRUE, sign_colours = c("+" = "darkgreen", "-" = "pink")
  )
  expect_true(all(
    ggplot2::layer_data(plot, 1)$fill %in% c("darkgreen", "pink")
  ))
  expect_warning(
    ggplot2::autoplot(sensitivity,
      sign_colours = c("+" = "darkgreen", "-" = "pink")
    ),
    "sign_colours"
  )
  expect_error(
    ggplot2::autoplot(sensitivity,
      with_positions = TRUE, sign_colours = c(plus = "red", minus = "blue")
    ),
    "sign_colours"
  )
})

test_that("location_autoplot uses disk_colour and sign_colours", {
  skip_if_not_installed("ggplot2")
  model <- colour_test_model()
  values <- destination_flow(model)
  plot <- location_autoplot(model, values,
    with_positions = TRUE, disk_colour = "pink"
  )
  expect_true(all(ggplot2::layer_data(plot, 1)$fill == "pink"))
  signed <- values - mean(values)
  plot <- location_autoplot(model, signed,
    with_positions = TRUE, sign_colours = c("+" = "red", "-" = "blue")
  )
  expect_setequal(unique(ggplot2::layer_data(plot, 1)$fill), c("red", "blue"))
  expect_warning(
    location_autoplot(model, signed,
      with_positions = TRUE, disk_colour = "red"
    ),
    "disk_colour"
  )
  expect_warning(
    location_autoplot(model, values,
      with_positions = TRUE, sign_colours = c("+" = "red", "-" = "blue")
    ),
    "sign_colours"
  )
  expect_warning(
    location_autoplot(model, values, disk_colour = "red"),
    "disk_colour"
  )
  expect_warning(
    location_autoplot(model, letters[1:12],
      with_positions = TRUE, disk_colour = "red"
    ),
    "disk_colour"
  )
})

test_that("quantile_colours sets the colours of the variability plots", {
  skip_if_not_installed("ggplot2")
  models <- colour_test_collection()
  colours <- c(lower = "darkred", upper = "pink", median = "green")
  ## flow matrix and maps of the destination values: nested squares and disks
  for (plot in list(
    ggplot2::autoplot(models, quantile_colours = colours),
    ggplot2::autoplot(models, "destination",
      with_positions = TRUE, quantile_colours = colours
    )
  )) {
    layer <- ggplot2::layer_data(plot, 1)
    medians <- is.na(layer$fill)
    expect_true(all(layer$colour[medians] == "green"))
    expect_setequal(unique(layer$fill[!medians]), c("pink", "darkred"))
  }
  ## flow map: upper quantile lines and median arrows
  plot <- ggplot2::autoplot(models,
    with_positions = TRUE, quantile_colours = colours
  )
  expect_true(all(ggplot2::layer_data(plot, 1)$colour == "pink"))
  expect_true(all(ggplot2::layer_data(plot, 2)$colour == "green"))
  ## the default median follows the theme
  plot <- ggplot2::autoplot(models,
    with_positions = TRUE,
    quantile_colours = c(upper = "pink", median = NA, lower = "darkred")
  ) + dark_theme()
  expect_true(all_white(ggplot2::layer_data(plot, 2)$colour))
  ## grid_var_autoplot
  df <- sim_df(models)
  plot <- grid_var_autoplot(df, alpha, "destination",
    with_positions = TRUE, quantile_colours = colours
  )
  layer <- ggplot2::layer_data(plot, 1)
  expect_setequal(unique(layer$fill[!is.na(layer$fill)]), c("pink", "darkred"))
  ## validation and unused parameter
  expect_error(
    ggplot2::autoplot(models,
      quantile_colours = c(upper = NA, median = NA, lower = "red")
    ),
    "missing colour"
  )
  expect_error(
    ggplot2::autoplot(models, quantile_colours = NULL),
    "quantile_colours"
  )
  expect_warning(
    ggplot2::autoplot(models, "activity", quantile_colours = colours),
    "quantile_colours"
  )
  expect_warning(
    ggplot2::autoplot(models, "destination", quantile_colours = colours),
    "quantile_colours"
  )
  expect_warning(
    grid_var_autoplot(df, alpha, "activity", quantile_colours = colours),
    "quantile_colours"
  )
})

test_that("the colour of ... is a deprecated alias of the median colour", {
  skip_if_not_installed("ggplot2")
  models <- colour_test_collection()
  rlang::local_options(lifecycle_verbosity = "warning")
  expect_warning(
    plot <- ggplot2::autoplot(models, with_positions = TRUE, colour = "purple"),
    class = "lifecycle_warning_deprecated"
  )
  expect_true(all(ggplot2::layer_data(plot, 2)$colour == "purple"))
  expect_error(
    ggplot2::autoplot(models,
      with_positions = TRUE, colour = "purple",
      quantile_colours = c(upper = "pink", median = NA, lower = "darkred")
    ),
    "cannot be given together"
  )
  expect_error(
    suppressWarnings(
      ggplot2::autoplot(models, with_positions = TRUE, colour = "nope")
    ),
    "valid colours"
  )
})

test_that("disk_colour sets the colour of the activity maps", {
  skip_if_not_installed("ggplot2")
  models <- colour_test_collection()
  plot <- ggplot2::autoplot(models, "activity",
    with_positions = TRUE, disk_colour = "orange"
  )
  disks <- ggplot2::layer_data(plot, 1)
  expect_true(all(disks$fill == "orange"))
  expect_true(all(disks$colour == "orange"))
  plot <- grid_var_autoplot(sim_df(models), alpha, "activity",
    with_positions = TRUE, disk_colour = "orange"
  )
  expect_true(all(ggplot2::layer_data(plot, 1)$fill == "orange"))
  expect_warning(
    ggplot2::autoplot(models, "destination",
      with_positions = TRUE, disk_colour = "orange"
    ),
    "disk_colour"
  )
  expect_warning(
    ggplot2::autoplot(models, "activity", disk_colour = "orange"),
    "disk_colour"
  )
  expect_error(
    ggplot2::autoplot(models, "activity",
      with_positions = TRUE, disk_colour = c("red", "blue")
    ),
    "single colour"
  )
})
