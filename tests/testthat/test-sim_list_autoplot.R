skip_figure_tests_on_cran()

test_that("autoplot.sim_list works as expected (destination without names)", {
  config <- create_locations(20, 30, seed = 20)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  ## introducing names
  withr::local_seed(42)
  on <- paste(sample(letters, 20, replace = TRUE), 1:20, sep = "_")
  dn <- paste(sample(LETTERS, 30, replace = TRUE), 1:30, sep = "_")
  rownames(config$costs) <- on
  colnames(config$costs) <- dn
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  expect_doppelganger(
    "Destination no names",
    \() print(ggplot2::autoplot(models,
      flow = "destination"
    ))
  )
  expect_doppelganger(
    "Destination no names set quantiles",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      qmin = 0.1,
      qmax = 0.7
    ))
  )
  expect_doppelganger(
    "Attractiveness no names",
    \() print(ggplot2::autoplot(models, flow = "attractiveness"))
  )
  expect_doppelganger(
    "Attractiveness no names set quantiles",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      qmin = 0.2,
      qmax = 1
    ))
  )
})


test_that("autoplot.sim_list works as expected (destination with names)", {
  config <- create_locations(25, 15, seed = 50)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  ## introducing names
  withr::local_seed(42)
  on <- paste(sample(letters, 25, replace = TRUE), 1:25, sep = "_")
  dn <- paste(sample(LETTERS, 15, replace = TRUE), 1:15, sep = "_")
  rownames(config$costs) <- on
  colnames(config$costs) <- dn
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  expect_doppelganger(
    "Destination names",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Destination names set quantiles",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      qmin = 0.1,
      qmax = 0.7,
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Attractiveness names",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Attractiveness names set quantiles",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      qmin = 0.2,
      qmax = 1,
      with_names = TRUE
    ))
  )
  ## empty names
  destination_names(models) <- NULL
  expect_doppelganger(
    "Destination empty names",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Destination empty names set quantiles",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      qmin = 0.1,
      qmax = 0.7,
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Attractiveness empty names",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Attractiveness empty names set quantiles",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      qmin = 0.2,
      qmax = 1,
      with_names = TRUE
    ))
  )
})

test_that("autoplot.sim_list works as expected (destination with positions)", {
  config <- create_locations(20, 30, seed = 20)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  origin_positions(models) <- config$pp
  destination_positions(models) <- config$pd
  expect_doppelganger(
    "Destination pos",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE
    ))
  )
  expect_doppelganger(
    "Destination pos cut off",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      cut_off = 4
    ))
  )
  expect_doppelganger(
    "Destination pos cut off zoom",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      cut_off = 4,
      adjust_limits = TRUE
    ))
  )
  expect_doppelganger(
    "Destination pos set quantiles",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      qmin = 0.1,
      qmax = 0.7,
      with_positions = TRUE
    ))
  )
  expect_doppelganger(
    "Attractiveness pos",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      with_positions = TRUE
    ))
  )
  expect_doppelganger(
    "Attractiveness pos set quantiles",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      qmin = 0.2,
      qmax = 1,
      with_positions = TRUE
    ))
  )
  expect_doppelganger(
    "Attractiveness pos cut off",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      with_positions = TRUE,
      cut_off = 4
    ))
  )
  expect_doppelganger(
    "Attractiveness pos cut off zoom",
    \() print(ggplot2::autoplot(models,
      flow = "attractiveness",
      with_positions = TRUE,
      cut_off = 4,
      adjust_limits = TRUE
    ))
  )
})

test_that("autoplot.sim_list works as expected (destination with named positions)", {
  config <- create_locations(20, 30, seed = 20)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  origin_positions(models) <- config$pp
  colnames(config$pd) <- c("A", "B")
  destination_positions(models) <- config$pd
  expect_doppelganger(
    "Destination pos named",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE
    ))
  )
  colnames(config$pd) <- c("My first coordinate", "My second coordinate")
  destination_positions(models) <- config$pd
  expect_doppelganger(
    "Destination pos named 2",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE
    ))
  )
})

test_that("autoplot.sim_list works as expected (destination with positions and names) ggrepel", {
  ## the ggrepel labels move slightly with the rounding errors on macOS; the
  ## same plots are tested without ggrepel in the next test
  skip_on_os("mac")
  config <- create_locations(15, 15, seed = 200)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  withr::local_seed(42)
  origin_positions(models) <- config$pp
  destination_positions(models) <- config$pd
  destination_names(models) <- sample(letters, 15, replace = TRUE)
  expect_doppelganger(
    "Destination pos names",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Destination pos labels",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      with_names = TRUE,
      with_labels = TRUE
    ))
  )
  expect_doppelganger(
    "Destination pos cut off names",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      cut_off = 4,
      with_names = TRUE
    ))
  )
  ## null names
  destination_names(models) <- NULL
  expect_doppelganger(
    "Destination pos cut off null names",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      cut_off = 2,
      with_names = TRUE
    ))
  )
})

test_that("autoplot.sim_list works as expected (destination with positions and names) base ggplot", {
  config <- create_locations(15, 15, seed = 200)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  withr::local_seed(42)
  origin_positions(models) <- config$pp
  destination_positions(models) <- config$pd
  destination_names(models) <- sample(letters, 15, replace = TRUE)
  local_mocked_bindings(has_ggrepel = function() FALSE)
  expect_doppelganger(
    "Destination pos names ggplot",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Destination pos labels ggplot",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      with_names = TRUE,
      with_labels = TRUE
    ))
  )
  expect_doppelganger(
    "Destination pos cut off names ggplot",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      cut_off = 4,
      with_names = TRUE
    ))
  )
  ## null names
  destination_names(models) <- NULL
  expect_doppelganger(
    "Destination pos cut off null names ggplot",
    \() print(ggplot2::autoplot(models,
      flow = "destination",
      with_positions = TRUE,
      cut_off = 2,
      with_names = TRUE
    ))
  )
})


test_that("autoplot.sim_list works as expected (full flows no names)", {
  config <- create_locations(20, 18, seed = 50)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  ## introducing names
  withr::local_seed(42)
  on <- paste(sample(letters, 20, replace = TRUE), 1:20, sep = "_")
  dn <- paste(sample(LETTERS, 18, replace = TRUE), 1:18, sep = "_")
  rownames(config$costs) <- on
  colnames(config$costs) <- dn
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  expect_doppelganger(
    "Full no names",
    \() print(ggplot2::autoplot(models,
      normalisation = "origin"
    ))
  )
  ## the flows are normalised by origin by default
  expect_equal(
    ggplot2::autoplot(models)$data,
    ggplot2::autoplot(models, normalisation = "origin")$data
  )
  expect_doppelganger(
    "Full no names set quantiles",
    \() print(ggplot2::autoplot(models,
      qmin = 0,
      qmax = 0.7,
      normalisation = "origin"
    ))
  )
  expect_doppelganger(
    "Full no names set quantiles no norm",
    \() print(ggplot2::autoplot(models,
      qmin = 0,
      qmax = 0.7,
      normalisation = "none"
    ))
  )
  expect_doppelganger(
    "Full no names set quantiles full norm",
    \() print(ggplot2::autoplot(models,
      qmin = 0,
      qmax = 0.7,
      normalisation = "full"
    ))
  )
})

test_that("autoplot.sim_list works as expected (full flows with names)", {
  config <- create_locations(20, 18, seed = 50)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  ## introducing names
  withr::local_seed(42)
  on <- paste(sample(letters, 20, replace = TRUE), 1:20, sep = "_")
  dn <- paste(sample(LETTERS, 18, replace = TRUE), 1:18, sep = "_")
  rownames(config$costs) <- on
  colnames(config$costs) <- dn
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  expect_doppelganger(
    "Full names",
    \() print(ggplot2::autoplot(models,
      with_names = TRUE,
      normalisation = "origin"
    ))
  )
  expect_doppelganger(
    "Full names set quantiles",
    \() print(ggplot2::autoplot(models,
      qmin = 0,
      qmax = 0.7,
      with_names = TRUE,
      normalisation = "origin"
    ))
  )
  expect_doppelganger(
    "Full names set quantiles no norm",
    \() print(ggplot2::autoplot(models,
      qmin = 0,
      qmax = 0.7,
      with_names = TRUE,
      normalisation = "none"
    ))
  )
  expect_doppelganger(
    "Full names set quantiles full norm",
    \() print(ggplot2::autoplot(models,
      qmin = 0,
      qmax = 0.7,
      normalisation = "full",
      with_names = TRUE
    ))
  )
})

test_that("autoplot.sim_list errors triggered", {
  config <- create_locations(20, 18, seed = 50)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  expect_error(ggplot2::autoplot(models,
    flows = "destination",
    with_positions = TRUE
  ))
})

test_that("autoplot.sim_list warnings are triggered", {
  config <- create_locations(20, 18, seed = 50)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  destination_positions(models) <- config$pd
  destination_names(models) <- letters[1:18]
  ## the flow maps need the positions of the origins
  expect_error(
    ggplot2::autoplot(models, with_positions = TRUE),
    "Missing location positions"
  )
  ## no position
  expect_warning(ggplot2::autoplot(models, adjust_limits = FALSE))
  expect_warning(ggplot2::autoplot(models, with_labels = FALSE))
  ## with names
  expect_warning(ggplot2::autoplot(models,
    with_names = TRUE,
    adjust_limits = FALSE
  ))
  expect_warning(ggplot2::autoplot(models,
    with_names = TRUE,
    with_labels = FALSE
  ))
  ## with positions
  expect_warning(ggplot2::autoplot(models,
    flows = "destination",
    with_positions = TRUE,
    with_labels = TRUE
  ))
  expect_warning(ggplot2::autoplot(models,
    flows = "attractiveness",
    with_positions = TRUE,
    with_labels = TRUE
  ))
  ## normalisation
  expect_warning(ggplot2::autoplot(models,
    flows = "destination",
    normalisation = "full"
  ))
  expect_warning(ggplot2::autoplot(models,
    flows = "attractiveness",
    normalisation = "full"
  ))
})


test_that("autoplot.sim_list tolerates duplicate names", {
  config <- create_locations(20, 18, seed = 50)
  alphas <- seq(1.25, 2.25, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 5)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6
  )
  withr::local_seed(42)
  destination_names(models) <- sample(letters[1:10], 18, replace = TRUE)
  origin_names(models) <- sample(LETTERS[1:10], 20, replace = TRUE)
  expect_no_error(ggplot2::autoplot(models, with_names = TRUE))
  expect_no_error(ggplot2::autoplot(models,
    flow = "destination",
    with_names = TRUE
  ))
})

## a small non bipartite collection with positions and names
sim_list_test_models <- function() {
  config <- create_locations(12, 12, seed = 1203, symmetric = TRUE)
  locations <- list(names = LETTERS[1:12], positions = config$pp)
  grid_blvim(config$costs, config$X,
    alphas = c(1.1, 1.3, 1.5),
    betas = 1 / c(0.25, 0.5, 1),
    config$Z,
    bipartite = FALSE,
    origin_data = locations, destination_data = locations
  )
}

test_that("autoplot.sim_list encodes the quantiles with nested disks", {
  models <- sim_list_test_models()
  plot <- ggplot2::autoplot(models,
    flows = "destination", with_positions = TRUE,
    qmin = 0.3, qmax = 0.9
  )
  disks <- ggplot2::layer_data(plot, 1)
  stats <- quantile(models, flows = "destination", probs = c(0.3, 0.5, 0.9))
  ## the upper quantiles, then the lower quantiles, then the medians
  quantile_order <- plot$data$quantile
  expect_equal(
    rle(as.character(quantile_order))$values,
    c("upper", "lower", "median")
  )
  values <- c(stats[["90%"]], stats[["30%"]], stats[["50%"]])
  ## zero quantiles are not drawn
  expect_equal(plot$data$value, values[values >= 100 * .Machine$double.eps^0.5])
  ## areas proportional to the values
  expect_equal(
    disks$size^2 / max(disks$size)^2,
    plot$data$value / max(plot$data$value)
  )
  expect_equal(max(disks$size), 6)
  ## light upper quantiles, dark lower quantiles, black outline for the median
  upper <- quantile_order == "upper"
  median <- quantile_order == "median"
  lower <- quantile_order == "lower"
  expect_true(all(disks$fill[upper] == "#9ecae1"))
  expect_true(all(disks$fill[lower] == "#3182bd"))
  expect_true(all(is.na(disks$fill[median])))
  expect_true(all(disks$colour[median] == "black"))
  ## a single legend explains the encoding
  legend <- ggplot2::get_guide_data(plot, "fill")
  expect_equal(legend$.label, c("90%", "median", "30%"))
  expect_equal(ggplot2::get_guide_data(plot, "colour")$.label, legend$.label)
  ## the legend keeps the quantiles that are not drawn (here, all the lower
  ## quantiles are zero)
  no_lower <- ggplot2::autoplot(models,
    flows = "destination", with_positions = TRUE, qmin = 0.1
  )
  expect_false("lower" %in% no_lower$data$quantile)
  expect_equal(
    ggplot2::get_guide_data(no_lower, "fill")$.label,
    c("95%", "median", "10%")
  )
  expect_doppelganger(
    "Destination quantile disks",
    \() print(plot)
  )
})

test_that("autoplot.sim_list keeps the names away from the disks", {
  withr::local_seed(42)
  skip_if_not_installed("ggrepel")
  models <- sim_list_test_models()
  plot <- ggplot2::autoplot(models,
    flows = "attractiveness", with_positions = TRUE, with_names = TRUE
  )
  names_layer <- plot$layers[[2]]
  expect_s3_class(names_layer$geom, "GeomTextRepel")
  expect_true("point.size" %in% names(names_layer$mapping))
  ## the names are repelled from the largest disks (upper quantiles)
  names_data <- ggplot2::layer_data(plot, 2)
  disks <- ggplot2::layer_data(plot, 1)
  expect_equal(
    sort(names_data$point.size),
    sort(disks$size[plot$data$quantile == "upper"])
  )
})

test_that("autoplot.sim_list draws the flows of a collection on a map", {
  withr::local_seed(42)
  models <- sim_list_test_models()
  plot <- ggplot2::autoplot(models, with_positions = TRUE, cut_off = 0.01)
  upper <- ggplot2::layer_data(plot, 1)
  median <- ggplot2::layer_data(plot, 2)
  ## the flows are normalised by origin by default
  stats <- quantile(models,
    probs = c(0.05, 0.5, 0.95), normalisation = "origin"
  )
  kept <- stats[["95%"]] >= 0.01 & stats$origin_idx != stats$destination_idx
  ## the same segments, with the upper quantiles and the medians
  expect_equal(nrow(upper), 2 * sum(kept))
  expect_equal(upper$group, median$group)
  expect_equal(
    sort(unique(plot$layers[[1]]$data$flow)),
    sort(unique(stats[["95%"]][kept]))
  )
  expect_equal(
    sort(unique(plot$layers[[2]]$data$flow)),
    sort(unique(stats[["50%"]][kept]))
  )
  ## the medians below the cut-off are transparent
  hidden <- plot$layers[[2]]$data$flow < 0.01
  expect_true(any(hidden))
  expect_true(all(median$alpha[hidden] == 0))
  expect_true(all(median$alpha[!hidden] == 1))
  expect_true(all(upper$colour == "#9ecae1"))
  expect_true(all(median$colour == "black"))
  expect_equal(
    ggplot2::get_guide_data(plot, "colour")$.label,
    c("95%", "median")
  )
  expect_doppelganger(
    "Full pos cut off",
    \() print(plot)
  )
  expect_doppelganger(
    "Full pos names",
    \() print(ggplot2::autoplot(models,
      with_positions = TRUE, with_names = TRUE, cut_off = 0.05,
      normalisation = "origin"
    ))
  )
  custom <- ggplot2::autoplot(models,
    with_positions = TRUE, cut_off = 0.05, normalisation = "none",
    flow_transform = "sqrt", flow_linewidth = c(0.5, 3), flow_alpha = 0.5,
    quantile_colours = c(
      upper = "#9ecae1", median = "darkred", lower = "#3182bd"
    ),
    arrow = NULL, separation = 1
  )
  median <- ggplot2::layer_data(custom, 2)
  expect_true(all(median$colour == "darkred"))
  expect_true(all(median$alpha %in% c(0, 0.5)))
  expect_true(all(ggplot2::layer_data(custom, 1)$alpha == 0.5))
  expect_null(custom$layers[[1]]$geom_params$arrow)
  expect_equal(custom$layers[[2]]$geom_params$separation, 1)
  widths <- c(
    ggplot2::layer_data(custom, 1)$linewidth,
    ggplot2::layer_data(custom, 2)$linewidth
  )
  expect_equal(range(widths), c(0.5, 3))
  expect_doppelganger(
    "Full pos custom",
    \() print(custom)
  )
  ## names of the destinations of the drawn flows only
  bipartite <- grid_blvim(
    create_locations(8, 5, seed = 12)$costs, rep(1, 8), c(1.2, 1.4),
    c(2, 4), rep(1, 5),
    origin_data = list(positions = create_locations(8, 5, seed = 12)$pp),
    destination_data = list(
      names = letters[1:5],
      positions = create_locations(8, 5, seed = 12)$pd
    )
  )
  named <- ggplot2::autoplot(bipartite,
    with_positions = TRUE, with_names = TRUE
  )
  bipartite_stats <- quantile(bipartite, probs = c(0.05, 0.5, 0.95))
  received <- bipartite_stats[["95%"]] >= 100 * .Machine$double.eps^0.5
  ## the empty names are the points of the arrows avoided by the names
  ## (with ggrepel)
  name_layer <- named$layers[[3]]$data$name
  expect_setequal(
    name_layer[name_layer != ""],
    letters[unique(bipartite_stats$destination_idx[received])]
  )
})

test_that("the names of the flow maps of a collection avoid the arrows", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("ggrepel")
  withr::local_seed(42)
  models <- sim_list_test_models()
  plot_names <- function(...) {
    ggplot2::autoplot(models,
      with_positions = TRUE, with_names = TRUE, cut_off = 0.05, ...
    )
  }
  default <- plot_names()
  names_layer <- default$layers[[3]]
  labels <- names_layer$data$name
  expect_true(any(labels == ""))
  expect_true(any(labels != ""))
  expect_equal(names_layer$geom_params$max.overlaps, Inf)
  ## the points of the arrows of the drawn medians above 0.25 of the
  ## largest one
  stats <- quantile(models,
    probs = c(0.05, 0.5, 0.95), normalisation = "origin"
  )
  drawn <- stats[["95%"]] >= 0.05 & stats[["50%"]] >= 0.05 &
    stats$origin_idx != stats$destination_idx
  medians <- stats[["50%"]][drawn]
  avoided <- sum(medians >= 0.25 * max(medians))
  expect_gte(sum(labels == ""), avoided)
  all_arrows <- plot_names(name_avoid_flows = 0)
  expect_gt(
    sum(all_arrows$layers[[3]]$data$name == ""), sum(labels == "")
  )
  ## no repulsion: the layer of the names alone
  none <- plot_names(name_avoid_flows = NA)
  expect_false(any(none$layers[[3]]$data$name == ""))
  expect_false(identical(none$layers[[3]]$geom_params$max.overlaps, Inf))
  expect_identical(
    plot_names(name_avoid_flows = NULL)$layers[[3]]$data,
    none$layers[[3]]$data
  )
  withr::with_options(list(blvim.name_avoid_flows = NA), {
    expect_identical(plot_names()$layers[[3]]$data, none$layers[[3]]$data)
  })
  ## the size of the zones is given by an option
  withr::with_options(list(blvim.name_avoid_size = 3), {
    sized <- ggplot2::layer_data(plot_names(), 3)
  })
  expect_true(all(sized$point.size[sized$label == ""] == 3))
  expect_true(all(sized$point.size[sized$label != ""] == 1))
  expect_no_warning(ggplot2::ggplot_build(default))
  ## all the ends of the drawn flows are named, each once
  names_all <- none$layers[[3]]$data$name
  every <- plot_names(name_locations = "all", name_avoid_flows = NA)
  kept <- stats[["95%"]] >= 0.05
  ends <- c(
    stats$destination_idx[kept],
    stats$origin_idx[kept & stats$origin_idx != stats$destination_idx]
  )
  expect_setequal(every$layers[[3]]$data$name, LETTERS[unique(ends)])
  expect_false(anyDuplicated(every$layers[[3]]$data$name) > 0)
  expect_true(all(names_all %in% every$layers[[3]]$data$name))
})

test_that("autoplot.sim_list checks the parameters of the names", {
  skip_if_not_installed("ggplot2")
  withr::local_seed(42)
  models <- sim_list_test_models()
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models,
      with_positions = TRUE, with_names = TRUE, name_avoid_flows = 2
    )
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models,
      with_positions = TRUE, with_names = TRUE, name_locations = "some"
    )
  })
  expect_snapshot({
    plot <- ggplot2::autoplot(models,
      flows = "destination", with_positions = TRUE, with_names = TRUE,
      name_avoid_flows = 0.5, name_locations = "all"
    )
  })
  ## not given: no warning, even with the option
  withr::with_options(list(blvim.name_avoid_flows = 0.5), {
    expect_no_warning(ggplot2::autoplot(models, with_positions = TRUE))
  })
})

test_that("autoplot.sim_list shows the activity of the destinations", {
  withr::local_seed(42)
  ## names without ggrepel, whose labels move slightly with the rounding errors
  ## on macOS
  local_mocked_bindings(has_ggrepel = function() FALSE)
  models <- sim_list_test_models()
  activity <- colMeans(grid_sim_active(models))
  bars <- ggplot2::autoplot(models, flows = "activity", with_names = TRUE)
  expect_equal(bars$data$activity, unname(activity))
  expect_doppelganger(
    "Activity bars",
    \() print(bars)
  )
  map <- ggplot2::autoplot(models,
    flows = "activity", with_positions = TRUE, with_names = TRUE
  )
  expect_equal(map$data$activity, unname(activity[activity > 0]))
  expect_equal(map$data$name, LETTERS[1:12][activity > 0])
  ## the largest disk corresponds to an activity of 1
  expect_equal(map$scales$get_scales("size")$limits, c(0, 1))
  expect_doppelganger(
    "Activity map",
    \() print(map)
  )
  expect_warning(
    ggplot2::autoplot(models, flows = "activity", qmin = 0.1),
    "qmin.*only used"
  )
  ## static models have no activity
  config <- create_locations(5, 5, seed = 1)
  static <- sim_list(list(
    static_blvim(config$costs, config$X, 1.5, 1, config$Z),
    static_blvim(config$costs, config$X, 1.5, 2, config$Z)
  ))
  expect_snapshot(error = TRUE, ggplot2::autoplot(static, flows = "activity"))
})

test_that("autoplot.sim_list sets the size and the transparency of the disks", {
  models <- sim_list_test_models()
  for (flows in c("destination", "attractiveness", "activity")) {
    plot <- ggplot2::autoplot(models,
      flows = flows, with_positions = TRUE, disk_size = 3, disk_alpha = 0.4
    )
    disks <- ggplot2::layer_data(plot, 1)
    expect_lte(max(disks$size), 3)
    expect_true(all(disks$alpha == 0.4))
  }
  expect_warning(
    ggplot2::autoplot(models, flows = "destination", disk_size = 3),
    "only used"
  )
  expect_warning(
    ggplot2::autoplot(models, with_positions = TRUE, disk_alpha = 0.5),
    "only used"
  )
  expect_error(
    ggplot2::autoplot(models,
      flows = "destination", with_positions = TRUE, disk_size = -1
    ),
    "disk_size"
  )
  expect_error(
    ggplot2::autoplot(models,
      flows = "destination", with_positions = TRUE, disk_alpha = 2
    ),
    "disk_alpha"
  )
})

test_that("autoplot.sim_list checks the parameters of the flow maps", {
  models <- sim_list_test_models()
  expect_warning(ggplot2::autoplot(models, flow_alpha = 0.5), "only used")
  expect_warning(
    ggplot2::autoplot(models, flow_transform = "sqrt"),
    "only used"
  )
  expect_warning(
    ggplot2::autoplot(models,
      flows = "destination", with_positions = TRUE, flow_linewidth = c(0, 2)
    ),
    "only used"
  )
  expect_error(
    ggplot2::autoplot(models, with_positions = TRUE, flow_linewidth = 2),
    "flow_linewidth"
  )
  expect_error(
    ggplot2::autoplot(models, with_positions = TRUE, flow_alpha = -1),
    "flow_alpha"
  )
  expect_error(
    ggplot2::autoplot(models, with_positions = TRUE, alpha = 0.5),
    "flow_alpha"
  )
})

test_that("autoplot.sim_list accepts only the parameters of the arrows in ...", {
  models <- sim_list_test_models()
  destination_variables(models) <- data.frame(region = rep(1:3, 4))
  ## misspelt parameter
  expect_error(
    ggplot2::autoplot(models, with_positions = TRUE, seperation = 1),
    "seperation"
  )
  ## parameters of autoplot.sim(), with or without positions, not evaluated
  for (with_positions in c(TRUE, FALSE)) {
    expect_error(
      ggplot2::autoplot(models,
        with_positions = with_positions, flow_colour = "red"
      ),
      "not supported for collections"
    )
  }
  expect_error(
    ggplot2::autoplot(models, with_positions = TRUE, show_destination = TRUE),
    "show_destination.*not supported for collections"
  )
  expect_error(
    ggplot2::autoplot(models,
      with_positions = TRUE,
      location_colours = c(origin = "red", destination = "blue")
    ),
    "location_colours.*not supported for collections"
  )
  expect_error(
    ggplot2::autoplot(models, with_positions = TRUE, disk_colour_by = region),
    "disk_colour_by.*not supported for collections"
  )
  ## unnamed parameters
  expect_error(
    ggplot2::autoplot(models, "full", FALSE, TRUE, 0.1, FALSE, FALSE, 0.05,
      0.95, "origin", NULL
    ),
    "must be named"
  )
  ## the parameters of the arrows are only used by the flow maps
  expect_warning(
    ggplot2::autoplot(models, separation = 1),
    "only used when the individual flows are drawn as arrows"
  )
  expect_warning(
    ggplot2::autoplot(models,
      flows = "destination", with_positions = TRUE, arrow = NULL
    ),
    "only used when the individual flows are drawn as arrows"
  )
  expect_no_warning(
    ggplot2::autoplot(models,
      with_positions = TRUE, arrow = NULL, separation = 1, gap = 1,
      exclusion_radius = 2, lineend = "butt", linejoin = "mitre",
      arrow.fill = "white", show.legend = FALSE
    )
  )
  expect_no_warning(
    ggplot2::autoplot(models, flows = "nodal", with_positions = TRUE,
      arrow = NULL
    )
  )
})

test_that("autoplot.sim_list warns about cut_off without positions", {
  models <- sim_list_test_models()
  for (flows in c("destination", "attractiveness", "activity")) {
    expect_warning(
      ggplot2::autoplot(models, flows = flows, cut_off = 0.1),
      "cut_off.*is only used"
    )
  }
  ## the matrices of the flows and of the shares use the cut-off
  for (flows in c("full", "nodal", "main")) {
    expect_no_warning(ggplot2::autoplot(models, flows = flows, cut_off = 0.1))
  }
  expect_warning(
    grid_var_autoplot(sim_df(models), alpha, flows = "activity", cut_off = 0.1),
    "cut_off.*is only used"
  )
})

test_that("the variability plots normalise the flows by origin by default", {
  expect_equal(
    eval(formals(autoplot.sim_list)$normalisation),
    eval(formals(grid_var_autoplot)$normalisation)
  )
  expect_equal(eval(formals(autoplot.sim_list)$normalisation)[1], "origin")
})

test_that("the medians of the variability maps have the ink of the theme", {
  skip_if_not_installed("ggplot2", "4.0.0")
  config <- create_locations(20, 30, seed = 20)
  models <- grid_blvim(config$costs, config$X,
    seq(1.25, 2.25, by = 0.5), 1 / seq(0.1, 0.5, length.out = 3), config$Z,
    iter_max = 5000, precision = 1e-6
  )
  origin_positions(models) <- config$pp
  destination_positions(models) <- config$pd
  ## the theme is added after the plot is built
  plot <- ggplot2::autoplot(models, flow = "full", with_positions = TRUE)
  expect_true(all(ggplot2::layer_data(plot, 2)$colour == "black"))
  plot <- plot + dark_theme()
  expect_true(all_white(ggplot2::layer_data(plot, 2)$colour))
  ## the colour given for the medians is kept
  plot <- ggplot2::autoplot(models,
    flow = "full", with_positions = TRUE,
    quantile_colours = c(upper = "#9ecae1", median = "red", lower = "#3182bd")
  ) + dark_theme()
  expect_true(all(ggplot2::layer_data(plot, 2)$colour == "red"))
  ## outlines of the nested disks and squares, and keys of the legend
  for (plot in list(
    ggplot2::autoplot(models, flow = "destination", with_positions = TRUE),
    ggplot2::autoplot(models, flow = "full")
  )) {
    plot <- plot + dark_theme()
    layer <- ggplot2::layer_data(plot, 1)
    medians <- is.na(layer$fill)
    expect_true(any(medians))
    expect_true(all_white(layer$colour[medians]))
    expect_false(any(layer$colour[!medians] == "white"))
  }
  keys <- legend_point_colours(
    ggplot2::autoplot(models, flow = "destination", with_positions = TRUE) +
      dark_theme() + ggplot2::guides(size = "none")
  )
  expect_true(any(is.na(keys$fill)))
  expect_true(all_white(keys$col[is.na(keys$fill)]))
})

## share of the models of a collection in which each flow is nodal (or
## main, or present), computed directly from nd_graph() and the definitions
## of the main and present flows
r_link_shares <- function(models, flows, tolerance = 0.1, threshold = 0.05) {
  counts <- 0
  for (k in seq_along(models)) {
    Y <- flows(models[[k]])
    if (flows == "nodal") {
      links <- nd_graph(models[[k]])
      is_link <- matrix(FALSE, nrow(Y), ncol(Y))
      is_link[cbind(links$from, links$to)] <- TRUE
    } else if (flows == "main") {
      is_link <- Y > 0 & Y >= (1 - tolerance) * apply(Y, 1, max)
    } else {
      is_link <- Y > 0 & Y >= threshold * production(models[[k]])
    }
    counts <- counts + is_link
  }
  counts / length(models)
}

test_that("autoplot.sim_list shows the shares of the nodal and main flows", {
  models <- main_test_models()
  for (flows in c("nodal", "main", "presence")) {
    expected <- r_link_shares(models, flows)
    matrix_plot <- ggplot2::autoplot(models, flows = flows)
    ## the pairs that are nodal (or main) in at least one model
    kept <- as.vector(expected) > 0
    expect_equal(matrix_plot$data$share, as.vector(expected)[kept])
    expect_equal(
      matrix_plot$data$destination_idx,
      as.vector(col(expected))[kept]
    )
    ## the first origin is at the top
    expect_equal(
      matrix_plot$data$origin_idx,
      11 - as.vector(row(expected))[kept]
    )
    expect_equal(matrix_plot$scales$get_scales("fill")$limits, c(0, 1))
    ## the cut-off applies to the shares
    half <- ggplot2::autoplot(models, flows = flows, cut_off = 0.5)
    expect_equal(
      half$data$share, as.vector(expected)[as.vector(expected) >= 0.5]
    )
    ## maps: one arrow per pair of distinct locations
    map <- ggplot2::autoplot(models, flows = flows, with_positions = TRUE)
    drawn <- kept & as.vector(row(expected)) != as.vector(col(expected))
    segments <- map$layers[[1]]$data
    expect_equal(nrow(segments), 2 * sum(drawn))
    expect_setequal(segments$flow, as.vector(expected)[drawn])
    expect_equal(map$scales$get_scales("linewidth")$limits, c(0, 1))
    expect_equal(map$scales$get_scales("linewidth")$name, "share")
    widths <- ggplot2::layer_data(map, 1)$linewidth
    expect_equal(widths, 0.25 + 1.25 * segments$flow)
  }
  ## the tolerance of the main flows
  strict <- ggplot2::autoplot(models, flows = "main", main_tolerance = 0)
  expected <- r_link_shares(models, "main", 0)
  expect_equal(strict$data$share, as.vector(expected)[as.vector(expected) > 0])
  large <- ggplot2::autoplot(models, flows = "main", main_tolerance = 0.5)
  expected <- r_link_shares(models, "main", 0.5)
  expect_equal(large$data$share, as.vector(expected)[as.vector(expected) > 0])
  ## the threshold of the present flows
  for (threshold in c(0.01, 0.2, 1)) {
    present <- ggplot2::autoplot(models,
      flows = "presence", presence_threshold = threshold
    )
    expected <- r_link_shares(models, "presence", threshold = threshold)
    expect_equal(
      present$data$share, as.vector(expected)[as.vector(expected) > 0]
    )
  }
  ## parameters of the arrows
  custom <- ggplot2::autoplot(models,
    flows = "nodal", with_positions = TRUE,
    flow_linewidth = c(1, 3), flow_alpha = 0.5, arrow = NULL
  )
  built <- ggplot2::layer_data(custom, 1)
  expect_true(all(built$linewidth >= 1 & built$linewidth <= 3))
  expect_true(all(built$alpha == 0.5))
  expect_null(custom$layers[[1]]$geom_params$arrow)
})

test_that("the shares of the nodal and main flows are named on the maps", {
  models <- main_test_models()
  local_mocked_bindings(has_ggrepel = function() FALSE)
  expected <- r_link_shares(models, "nodal")
  named <- ggplot2::autoplot(models,
    flows = "nodal", with_positions = TRUE, with_names = TRUE
  )
  ## the destinations of the drawn arrows
  expect_setequal(
    names_layer(named)$data$name,
    LETTERS[unique(as.vector(col(expected))[as.vector(expected) > 0])]
  )
  every <- ggplot2::autoplot(models,
    flows = "nodal", with_positions = TRUE, with_names = TRUE,
    name_locations = "all"
  )
  ends <- c(
    as.vector(col(expected))[as.vector(expected) > 0],
    as.vector(row(expected))[as.vector(expected) > 0]
  )
  expect_setequal(names_layer(every)$data$name, LETTERS[unique(ends)])
  expect_doppelganger(
    "Nodal share map with names",
    \() print(every)
  )
  expect_doppelganger(
    "Nodal share matrix",
    \() print(ggplot2::autoplot(models, flows = "nodal", with_names = TRUE))
  )
  expect_doppelganger(
    "Main share matrix",
    \() print(ggplot2::autoplot(models, flows = "main"))
  )
  expect_doppelganger(
    "Main share map",
    \() print(ggplot2::autoplot(models,
      flows = "main", with_positions = TRUE, cut_off = 0.3
    ))
  )
  expect_doppelganger(
    "Presence share map with names",
    \() print(ggplot2::autoplot(models,
      flows = "presence", with_positions = TRUE, with_names = TRUE,
      presence_threshold = 0.1
    ))
  )
})

test_that("autoplot.sim_list checks the threshold of the present flows", {
  models <- main_test_models()
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models, flows = "presence", presence_threshold = 0)
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models, flows = "presence", presence_threshold = 1.5)
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models,
      flows = "presence", presence_threshold = c(0.1, 0.2)
    )
  })
  expect_snapshot({
    plot <- ggplot2::autoplot(models, flows = "main", presence_threshold = 0.1)
    plot <- ggplot2::autoplot(models, flows = "presence", main_tolerance = 0.2)
    plot <- ggplot2::autoplot(models, flows = "presence", qmin = 0.1)
  })
  ## the present flows are defined for bipartite models
  config <- create_locations(8, 5, seed = 12)
  bipartite <- grid_blvim(config$costs, config$X, c(1.2, 1.4), c(2, 4),
    config$Z,
    precision = 1e-6
  )
  plot <- ggplot2::autoplot(bipartite, flows = "presence")
  expected <- r_link_shares(bipartite, "presence")
  expect_equal(plot$data$share, as.vector(expected)[as.vector(expected) > 0])
})

test_that("the names avoid the arrows of the shares", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("ggrepel")
  models <- main_test_models()
  plot_names <- function(...) {
    ggplot2::autoplot(models,
      flows = "main", with_positions = TRUE, with_names = TRUE, ...
    )
  }
  labels <- names_layer(plot_names())$data$name
  expect_true(any(labels == ""))
  none <- names_layer(plot_names(name_avoid_flows = NA))$data$name
  expect_false(any(none == ""))
  ## the largest shares only
  largest <- names_layer(plot_names(name_avoid_flows = 0.9))$data$name
  expect_gt(sum(largest == ""), 0)
  expect_lt(sum(largest == ""), sum(labels == ""))
})

test_that("autoplot.sim_list checks the parameters of the shares", {
  models <- main_test_models()
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models, flows = "main", main_tolerance = -1)
  })
  expect_snapshot({
    plot <- ggplot2::autoplot(models, flows = "nodal", main_tolerance = 0.2)
    plot <- ggplot2::autoplot(models, flows = "main", qmin = 0.1)
    plot <- ggplot2::autoplot(models, flows = "nodal", normalisation = "full")
    plot <- ggplot2::autoplot(models,
      flows = "main", with_positions = TRUE, flow_transform = "sqrt"
    )
    plot <- ggplot2::autoplot(models,
      flows = "main", with_positions = TRUE, disk_size = 3
    )
    plot <- ggplot2::autoplot(models,
      flows = "main", quantile_colours = c(
        upper = "grey80", median = "black", lower = "grey40"
      )
    )
  })
  ## the parameters of the maps are not used by the matrices
  expect_warning(
    ggplot2::autoplot(models, flows = "nodal", flow_alpha = 0.5),
    "only used"
  )
  ## not given: no warning
  expect_no_warning(ggplot2::autoplot(models,
    flows = "main", with_positions = TRUE, with_names = TRUE
  ))
  ## the nodal flows need non bipartite models, the main flows do not
  config <- create_locations(8, 5, seed = 12)
  bipartite <- grid_blvim(config$costs, config$X, c(1.2, 1.4), c(2, 4),
    config$Z,
    precision = 1e-6,
    origin_data = list(positions = config$pp),
    destination_data = list(positions = config$pd)
  )
  expect_snapshot(error = TRUE, ggplot2::autoplot(bipartite, flows = "nodal"))
  plot <- ggplot2::autoplot(bipartite, flows = "main", with_positions = TRUE)
  expected <- r_link_shares(bipartite, "main")
  ## no self flow in bipartite models: all the main flows are drawn
  expect_equal(nrow(plot$layers[[1]]$data), 2 * sum(expected > 0))
  ## the maps need the positions of the origins
  origin_positions(bipartite) <- NULL
  expect_error(
    ggplot2::autoplot(bipartite, flows = "main", with_positions = TRUE),
    "Missing location positions"
  )
})
