skip_figure_tests_on_cran()

test_that("grid_var_autoplot works as expected", {
  config <- create_locations(15, 15, seed = 2828, symmetric = TRUE)
  alphas <- seq(1.25, 1.5, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 6)
  ## iterations and convergence are reproducible across platforms only at a
  ## precision the runs reach: tighter ones make them stall where the
  ## rounding errors stop them. At the default precision, the runs need at
  ## most 28 or at least 41 iterations: iter_max stops 8 of them.
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 35
  )
  withr::local_seed(42)
  destination_positions(models) <- config$pd
  models_df <- sim_df(models)
  models_df$group <- as.factor(sample(c(0, 1, 2), nrow(models_df),
    replace = TRUE
  ))
  expect_doppelganger(
    "Default flow matrices iter",
    \() print(grid_var_autoplot(models_df, iterations,
      normalisation = "origin"
    ))
  )
  expect_doppelganger(
    "Default flow matrices conv",
    \() print(grid_var_autoplot(models_df, converged,
      normalisation = "origin"
    ))
  )
  expect_doppelganger(
    "Default flow matrices group",
    \() print(grid_var_autoplot(models_df, group,
      normalisation = "origin"
    ))
  )
  expect_doppelganger(
    "Default flow matrices conv nfull",
    \() print(grid_var_autoplot(models_df, converged, normalisation = "full"))
  )
  expect_doppelganger(
    "Default flow matrices iter names",
    \() print(grid_var_autoplot(models_df, iterations,
      with_names = TRUE,
      normalisation = "origin"
    ))
  )
  withr::local_seed(42)
  destination_names(models_df$sim) <- sample(letters, 15)
  expect_doppelganger(
    "Default flow matrices conv null names",
    \() print(grid_var_autoplot(models_df, converged,
      with_names = TRUE,
      normalisation = "origin"
    ))
  )
  expect_doppelganger(
    "Default destination iter",
    \() print(grid_var_autoplot(models_df, iterations, flow = "destination"))
  )
  expect_doppelganger(
    "Default attr iter",
    \() print(grid_var_autoplot(models_df, converged, flow = "attractiveness"))
  )
  expect_doppelganger(
    "Default destination iter names",
    \() print(grid_var_autoplot(models_df, iterations,
      flow = "destination",
      with_names = TRUE
    ))
  )
  destination_names(models_df$sim) <- NULL
  expect_doppelganger(
    "Default attr conv names",
    \() print(grid_var_autoplot(models_df, converged,
      flow = "attractiveness",
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Default destination iter pos",
    \() print(grid_var_autoplot(models_df, iterations,
      flow = "destination",
      with_positions = TRUE
    ))
  )
  expect_doppelganger(
    "Default att iter pos ct",
    \() print(grid_var_autoplot(models_df, iterations,
      flow = "attractiveness", with_positions = TRUE, cut_off = 0.5
    ))
  )
  expect_doppelganger(
    "Default att iter pos ct qt",
    \() print(grid_var_autoplot(models_df, iterations,
      flow = "attractiveness", with_positions = TRUE, cut_off = 1, qmin = 0,
      qmax = 1
    ))
  )
  expect_doppelganger(
    "Default att iter pos ct qt limits",
    \() print(grid_var_autoplot(models_df, iterations,
      flow = "attractiveness", with_positions = TRUE, cut_off = 1, qmin = 0,
      qmax = 1,
      adjust_limits = TRUE
    ))
  )
  expect_doppelganger(
    "Default att iter pos ct qt limits fw",
    \() print(grid_var_autoplot(models_df, iterations,
      flow = "attractiveness", with_positions = TRUE, cut_off = 1, qmin = 0,
      qmax = 1,
      adjust_limits = TRUE, fw_params = list(ncol = 1),
    ))
  )
})

test_that("grid_var_autoplot works as expected with names (ggrepel)", {
  config <- create_locations(15, 15, seed = 2842, symmetric = TRUE)
  alphas <- seq(1.25, 1.5, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 6)
  ## default precision (see above): the runs need at most 38 or at least 65
  ## iterations, iter_max stops 2 of them
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 50
  )
  withr::local_seed(42)
  destination_positions(models) <- config$pd
  destination_names(models) <- sample(letters, 15)
  models_df <- sim_df(models)
  models_df$group <- as.factor(sample(c(0, 1, 2), nrow(models_df),
    replace = TRUE
  ))
  ## the ggrepel labels move slightly with the rounding errors on macOS and
  ## with R-devel on github CI; the same plots are tested without ggrepel in the
  ## next test
  skip_on_os("mac")
  skip_on_ci()
  expect_doppelganger(
    "Default destination iter names pos",
    \() print(grid_var_autoplot(models_df, iterations,
      flow = "destination",
      with_positions = TRUE, with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Default attr conv names pos",
    \() print(grid_var_autoplot(models_df, converged,
      flow = "attractiveness",
      with_positions = TRUE, with_names = TRUE,
      with_labels = TRUE
    ))
  )
  destination_names(models_df$sim) <- NULL
  expect_doppelganger(
    "Default attr conv null names pos",
    \() print(grid_var_autoplot(models_df, converged,
      flow = "attractiveness",
      with_positions = TRUE, with_names = TRUE,
      with_labels = TRUE
    ))
  )
})

test_that("grid_var_autoplot works as expected with names (base ggplot)", {
  config <- create_locations(15, 15, seed = 2842, symmetric = TRUE)
  alphas <- seq(1.25, 1.5, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 6)
  ## default precision (see above): the runs need at most 38 or at least 65
  ## iterations, iter_max stops 2 of them
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 50
  )
  withr::local_seed(42)
  destination_positions(models) <- config$pd
  destination_names(models) <- sample(letters, 15)
  models_df <- sim_df(models)
  models_df$group <- as.factor(sample(c(0, 1, 2), nrow(models_df), replace = TRUE))
  local_mocked_bindings(has_ggrepel = function() FALSE)
  expect_doppelganger(
    "Default dest iter names pos base ggplot",
    \() print(grid_var_autoplot(models_df, iterations,
      flow = "destination",
      with_positions = TRUE, with_names = TRUE
    ))
  )
  expect_doppelganger(
    "Default attr conv names pos base ggplot",
    \() print(grid_var_autoplot(models_df, converged,
      flow = "attractiveness",
      with_positions = TRUE, with_names = TRUE,
      with_labels = TRUE
    ))
  )
})


test_that("grid_var_autoplot errors are triggered", {
  config <- create_locations(15, 15, seed = 4242, symmetric = TRUE)
  alphas <- seq(1.25, 1.5, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 6)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 750,
    precision = 1e-6,
  )
  destination_positions(models) <- config$pd
  models_df <- sim_df(models)
  expect_error(grid_var_autoplot(models, iterations, with_positions = TRUE))
  expect_error(grid_var_autoplot(models_df))
  destination_positions(models_df$sim) <- NULL
  expect_error(grid_var_autoplot(models_df, iterations,
    flows = "destination",
    with_positions = TRUE
  ))
})

test_that("grid_var_autoplot warnings are triggered", {
  config <- create_locations(15, 15, seed = 4242, symmetric = TRUE)
  alphas <- seq(1.25, 1.5, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 6)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 750,
    precision = 1e-6,
  )
  destination_positions(models) <- config$pd
  destination_names(models) <- LETTERS[1:15]
  models_df <- sim_df(models)
  ## flow maps (non bipartite models share the positions of their locations)
  expect_no_warning(
    grid_var_autoplot(models_df, iterations, with_positions = TRUE)
  )
  ## no position
  expect_warning(grid_var_autoplot(models_df, iterations,
    adjust_limits = FALSE
  ))
  expect_warning(grid_var_autoplot(models_df, iterations, with_labels = FALSE))
  ## with names
  expect_warning(grid_var_autoplot(models_df, iterations,
    with_names = TRUE,
    adjust_limits = FALSE
  ))
  expect_warning(grid_var_autoplot(models_df, iterations,
    with_names = TRUE,
    with_labels = FALSE
  ))
  ## with positions
  expect_warning(grid_var_autoplot(models_df, iterations,
    flows = "destination",
    with_positions = TRUE,
    with_labels = TRUE
  ))
  expect_warning(grid_var_autoplot(models_df, iterations,
    flows = "attractiveness",
    with_positions = TRUE,
    with_labels = TRUE
  ))
  ## normalisation
  expect_warning(grid_var_autoplot(models_df, iterations,
    flows = "destination",
    normalisation = "full"
  ))
  expect_warning(grid_var_autoplot(models_df, iterations,
    flows = "attractiveness",
    normalisation = "full"
  ))
})

## a small non bipartite collection with positions and names, in groups
grid_var_test_models <- function() {
  config <- create_locations(12, 12, seed = 1203, symmetric = TRUE)
  config$X <- config$X * 5
  locations <- list(names = LETTERS[1:12], positions = config$pp)
  models <- grid_blvim(config$costs, config$X,
    alphas = c(1.1, 1.3, 1.5),
    betas = 1 / c(0.25, 0.5, 1),
    config$Z * 5,
    bipartite = FALSE,
    origin_data = locations, destination_data = locations
  )
  models_df <- sim_df(models)
  models_df$range <- factor(ifelse(models_df$beta > 2, "short", "long"),
    levels = c("short", "long")
  )
  models_df
}

test_that("grid_var_autoplot normalises the flows by origin by default", {
  models_df <- grid_var_test_models()
  by_default <- grid_var_autoplot(models_df, range)
  by_origin <- grid_var_autoplot(models_df, range, normalisation = "origin")
  expect_equal(by_default$data, by_origin$data)
  ## normalised flows: the largest square almost fills its cell (a share of 1
  ## can exceed 1 by a rounding error)
  expect_lte(max(by_default$data$side), 0.9 * (1 + 1e-12))
  unnormalised <- grid_var_autoplot(models_df, range, normalisation = "none")
  expect_false(identical(by_default$data$value, unnormalised$data$value))
})

test_that("grid_var_autoplot ignores the unused levels of a factor key", {
  models_df <- grid_var_test_models()
  models_df$extra <- factor(models_df$range,
    levels = c("short", "unused", "long")
  )
  for (flows in c("full", "destination", "activity")) {
    plot <- grid_var_autoplot(models_df, extra, flows = flows)
    reference <- grid_var_autoplot(models_df, range, flows = flows)
    expect_equal(levels(plot$data$extra), c("short", "long"))
    expect_equal(
      as.character(plot$data$extra), as.character(reference$data$range)
    )
  }
})

test_that("grid_var_autoplot shows the activity of the destinations", {
  withr::local_seed(42)
  ## names without ggrepel, whose labels move slightly with the rounding errors
  ## on macOS
  local_mocked_bindings(has_ggrepel = function() FALSE)
  models_df <- grid_var_test_models()
  bars <- grid_var_autoplot(models_df, range,
    flows = "activity", with_names = TRUE
  )
  short <- models_df$range == "short"
  expect_equal(
    bars$data$activity,
    unname(c(
      colMeans(grid_sim_active(models_df$sim[short])),
      colMeans(grid_sim_active(models_df$sim[!short]))
    ))
  )
  expect_doppelganger(
    "Activity bars by range",
    \() print(bars)
  )
  expect_doppelganger(
    "Activity map by range",
    \() print(grid_var_autoplot(models_df, range,
      flows = "activity", with_positions = TRUE, with_names = TRUE,
      disk_size = 4
    ))
  )
})

test_that("grid_var_autoplot draws the flows of the groups on maps", {
  withr::local_seed(42)
  ## names without ggrepel, whose labels move slightly with the rounding errors
  ## on macOS
  local_mocked_bindings(has_ggrepel = function() FALSE)
  models_df <- grid_var_test_models()
  plot <- grid_var_autoplot(models_df, range,
    with_positions = TRUE, with_names = TRUE, cut_off = 0.02,
    flow_transform = "sqrt", flow_alpha = 0.8, separation = 1
  )
  ## the segments are in the panels of their group
  expect_setequal(unique(plot$layers[[1]]$data$range), c("short", "long"))
  expect_true(all(ggplot2::layer_data(plot, 1)$alpha == 0.8))
  expect_doppelganger(
    "Flow maps by range",
    \() print(plot)
  )
  expect_doppelganger(
    "Destination disks by range",
    \() print(grid_var_autoplot(models_df, range,
      flows = "destination", with_positions = TRUE, with_names = TRUE,
      disk_size = 4, disk_alpha = 0.7
    ))
  )
})

test_that("grid_var_autoplot checks its parameters", {
  models_df <- grid_var_test_models()
  expect_error(grid_var_autoplot(models_df, range, qmin = 2), "qmin")
  expect_error(
    grid_var_autoplot(models_df, range, with_names = 1),
    "with_names"
  )
  expect_warning(
    grid_var_autoplot(models_df, range, flows = "activity", qmax = 0.9),
    "qmax.*only used"
  )
  expect_warning(
    grid_var_autoplot(models_df, range, flow_linewidth = c(0, 2)),
    "only used"
  )
  expect_warning(
    grid_var_autoplot(models_df, range, flows = "destination", disk_size = 2),
    "only used"
  )
  expect_error(
    grid_var_autoplot(models_df, range, with_positions = TRUE, alpha = 0.5),
    "flow_alpha"
  )
})

test_that("grid_var_autoplot accepts only the parameters of the arrows in ...", {
  models_df <- grid_var_test_models()
  destination_variables(models_df$sim) <- data.frame(region = rep(1:3, 4))
  expect_error(
    grid_var_autoplot(models_df, range, with_positions = TRUE, gpa = 1),
    "gpa"
  )
  expect_error(
    grid_var_autoplot(models_df, range,
      with_positions = TRUE, flow_colour_by = region
    ),
    "flow_colour_by.*grid_autoplot.*not supported for collections"
  )
  expect_error(
    grid_var_autoplot(models_df, range, max_sims = 10),
    "max_sims.*grid_autoplot"
  )
  expect_warning(
    grid_var_autoplot(models_df, range, flows = "activity", separation = 1),
    "only used when the individual flows are drawn as arrows"
  )
  expect_no_warning(
    grid_var_autoplot(models_df, range, with_positions = TRUE, arrow = NULL)
  )
})

test_that("the names of grid_var_autoplot avoid the arrows of their panel", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("ggrepel")
  withr::local_seed(42)
  models_df <- grid_var_test_models()
  plot <- grid_var_autoplot(models_df, range,
    with_positions = TRUE, with_names = TRUE, cut_off = 0.02
  )
  name_data <- names_layer(plot)$data
  points <- name_data[name_data$name == "", ]
  expect_gt(nrow(points), 0)
  expect_equal(names_layer(plot)$geom_params$max.overlaps, Inf)
  ## each point carries the panel of its arrow
  expect_true(all(points$range %in% c("short", "long")))
  medians <- plot$layers[[2]]$data
  for (panel in unique(points$range)) {
    drawn <- medians[medians$range == panel & medians$.alpha > 0, ]
    start <- drawn[seq(1, nrow(drawn), by = 2), ]
    end <- drawn[seq(2, nrow(drawn), by = 2), ]
    dx <- end$x - start$x
    dy <- end$y - start$y
    panel_points <- points[points$range == panel, ]
    distances <- vapply(seq_len(nrow(panel_points)), function(k) {
      cross <- (panel_points$x[k] - start$x) * dy -
        (panel_points$y[k] - start$y) * dx
      min(abs(cross) / sqrt(dx^2 + dy^2))
    }, numeric(1))
    expect_true(all(distances < 1e-8))
  }
  none <- grid_var_autoplot(models_df, range,
    with_positions = TRUE, with_names = TRUE, cut_off = 0.02,
    name_avoid_flows = NA
  )
  expect_false(any(names_layer(none)$data$name == ""))
  ## each end of the drawn flows is named once per panel
  every <- grid_var_autoplot(models_df, range,
    with_positions = TRUE, with_names = TRUE, cut_off = 0.02,
    name_locations = "all", name_avoid_flows = NA
  )
  every_data <- names_layer(every)$data
  expect_false(anyDuplicated(every_data[c("name", "range")]) > 0)
  expect_gte(nrow(every_data), nrow(names_layer(none)$data))
  expect_warning(
    grid_var_autoplot(models_df, range, name_avoid_flows = 0.5),
    "only used"
  )
  expect_warning(
    grid_var_autoplot(models_df, range,
      flows = "destination", with_positions = TRUE, with_names = TRUE,
      name_locations = "all"
    ),
    "only used"
  )
  expect_error(
    grid_var_autoplot(models_df, range,
      with_positions = TRUE, with_names = TRUE, name_avoid_flows = "a"
    ),
    "name_avoid_flows"
  )
})

test_that("grid_var_autoplot shows the shares of the nodal and main flows", {
  models_df <- grid_var_test_models()
  ## share of the models of each group in which each flow is nodal or main
  group_shares <- function(models, flows) {
    counts <- 0
    for (k in seq_along(models)) {
      Y <- flows(models[[k]])
      if (flows == "nodal") {
        links <- nd_graph(models[[k]])
      } else if (flows == "main") {
        links <- main_flows(models[[k]])
      } else {
        links <- which(Y >= 0.05 * rowSums(Y) & Y > 0, arr.ind = TRUE)
        links <- data.frame(from = links[, 1], to = links[, 2])
      }
      is_link <- matrix(FALSE, nrow(Y), ncol(Y))
      is_link[cbind(links$from, links$to)] <- TRUE
      counts <- counts + is_link
    }
    as.vector(counts / length(models))
  }
  for (flows in c("nodal", "main", "presence")) {
    plot <- grid_var_autoplot(models_df, range, flows = flows)
    for (panel in c("short", "long")) {
      expected <- group_shares(
        sim_column(models_df)[models_df$range == panel], flows
      )
      panel_data <- plot$data[plot$data$range == panel, ]
      expect_equal(panel_data$share, expected[expected > 0])
    }
  }
  map <- grid_var_autoplot(models_df, range,
    flows = "main", with_positions = TRUE, with_names = TRUE,
    cut_off = 0.2, name_avoid_flows = NA
  )
  expect_setequal(unique(names_layer(map)$data$range), c("short", "long"))
  local_mocked_bindings(has_ggrepel = function() FALSE)
  expect_doppelganger(
    "Main share maps by range",
    \() print(grid_var_autoplot(models_df, range,
      flows = "main", with_positions = TRUE, with_names = TRUE,
      cut_off = 0.2
    ))
  )
  expect_doppelganger(
    "Nodal share matrices by range",
    \() print(grid_var_autoplot(models_df, range, flows = "nodal"))
  )
  ## warnings and errors
  expect_snapshot({
    plot <- grid_var_autoplot(models_df, range,
      flows = "nodal", main_tolerance = 0.2
    )
    plot <- grid_var_autoplot(models_df, range, flows = "main", qmax = 0.9)
  })
  config <- create_locations(8, 5, seed = 12)
  bipartite <- sim_df(grid_blvim(config$costs, config$X, c(1.2, 1.4),
    c(2, 4), config$Z,
    precision = 1e-6
  ))
  expect_snapshot(error = TRUE, {
    grid_var_autoplot(bipartite, alpha, flows = "nodal")
  })
  expect_no_error(grid_var_autoplot(bipartite, alpha, flows = "main"))
})

test_that("grid_var_autoplot keeps the panels of the groups without flows", {
  skip_if_not_installed("ggplot2")
  positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
  colnames(positions) <- c("longitude", "latitude")
  locations <- list(names = french_cities$name[1:10], positions = positions)
  models <- grid_blvim(french_cities_distances[1:10, 1:10] / 1000,
    rep(1, 10), 1.2, c(1 / 10, 1 / 12, 1 / 300, 1 / 250), rep(1, 10),
    bipartite = FALSE, origin_data = locations, destination_data = locations
  )
  models_df <- sim_df(models)
  models_df$range <- rep(c("short", "long"), each = 2)
  plot <- grid_var_autoplot(models_df, range,
    flows = "main", with_positions = TRUE
  )
  layout <- ggplot2::ggplot_build(plot)$layout$layout
  expect_equal(nrow(layout), 2L)
  expect_equal(as.character(layout$range), c("long", "short"))
  plot <- grid_var_autoplot(models_df, range,
    with_positions = TRUE, cut_off = 10
  )
  expect_equal(nrow(ggplot2::ggplot_build(plot)$layout$layout), 2L)
})
