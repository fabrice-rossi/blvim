test_that("grid_autoplot works as expected", {
  config <- create_locations(25, 25, seed = 2828, symmetric = TRUE)
  alphas <- seq(1.25, 1.5, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 6)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 5000,
    precision = 1e-6,
  )
  destination_positions(models) <- config$pd
  models_df <- sim_df(models)
  vdiffr::expect_doppelganger(
    "Default flow matrices",
    \() print(grid_autoplot(models_df))
  )
  vdiffr::expect_doppelganger(
    "Flow matrices with alpha and 1/beta",
    \() print(grid_autoplot(models_df, paste(alpha, "~", round(1 / beta, 3))))
  )
  vdiffr::expect_doppelganger(
    "Default destination",
    \() print(grid_autoplot(models_df, flows = "destination"))
  )
  vdiffr::expect_doppelganger(
    "Default attractiveness",
    \() print(grid_autoplot(models_df, flows = "attractiveness"))
  )
  ## with positions
  vdiffr::expect_doppelganger(
    "Default flow graphs",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Flow graphs cut off",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE, cut_off = 0.5,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Flow graphs cut off arrow",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE, cut_off = 0.5,
      arrow = ggplot2::arrow(length = ggplot2::unit(0.05, "npc")),
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Default destination dots",
    \() print(grid_autoplot(models_df,
      flows = "destination", with_positions = TRUE, disk_size = 5
    ))
  )
  vdiffr::expect_doppelganger(
    "Default attractiveness dots",
    \() print(grid_autoplot(models_df,
      flows = "attractiveness", with_positions = TRUE, disk_size = 5
    ))
  )
  vdiffr::expect_doppelganger(
    "Destination dots with alpha and beta",
    \() print(grid_autoplot(models_df, paste(alpha, "~", round(beta, 3)),
      flows = "destination", with_positions = TRUE, disk_size = 5
    ))
  )
  vdiffr::expect_doppelganger(
    "Destination bars with free scales",
    \() print(grid_autoplot(models_df, paste(alpha, "~", round(beta, 3)),
      flows = "destination", fw_params = list(scale = "free_y")
    ))
  )
  ## first without legend
  vdiffr::expect_doppelganger(
    "NL Default flow graphs with att",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_attractiveness = TRUE,
      flow_linewidth = c(0, 2)
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Default flow graphs with prod",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_production = TRUE,
      flow_linewidth = c(0, 2), disk_size = 1.5
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Default flow graphs with dest",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_destination = TRUE,
      flow_linewidth = c(0, 2)
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  ## then with legend
  ## legend order is different on github CI
  skip_on_ci()
  vdiffr::expect_doppelganger(
    "Default flow graphs with att",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_attractiveness = TRUE,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Default flow graphs with prod",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_production = TRUE,
      flow_linewidth = c(0, 2), disk_size = 1.5
    ))
  )
  vdiffr::expect_doppelganger(
    "Default flow graphs with dest",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_destination = TRUE,
      flow_linewidth = c(0, 2)
    ))
  )
})

test_that("grid_autoplot represents nodal flows", {
  config <- create_locations(25, 25, seed = 2828, symmetric = TRUE)
  models <- grid_blvim(config$costs,
    config$X,
    c(1.25, 1.5),
    1 / c(0.2, 0.4),
    config$Z,
    bipartite = FALSE,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5,
  )
  destination_positions(models) <- config$pd
  models_df <- sim_df(models)
  ## without legend (the legend order is different on github CI)
  vdiffr::expect_doppelganger(
    "NL Nodal flows with destination flows",
    \() print(grid_autoplot(models_df,
      flows = "nodal",
      with_positions = TRUE, show_destination = TRUE,
      flow_linewidth = c(0.5, 2)
    ) +
      ggplot2::theme(legend.position = "none"))
  )
})

test_that("grid_autoplot rejects nodal flows for bipartite models", {
  config <- create_locations(20, 15, seed = 12)
  models <- grid_blvim(config$costs, config$X, c(1.25, 1.5), 1 / c(0.2, 0.4),
    config$Z,
    iter_max = 5000
  )
  expect_error(grid_autoplot(sim_df(models), flows = "nodal"), "non bipartite")
})

test_that("grid_autoplot works as expected in the bipartite case", {
  config <- create_locations(10, 15, seed = 82)
  alphas <- seq(1.25, 1.5, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 6)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = 1e-6,
  )
  destination_positions(models) <- config$pd
  origin_positions(models) <- config$pp
  models_df <- sim_df(models)

  ## first without legend
  vdiffr::expect_doppelganger(
    "NL Default biflow graphs with dest",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_destination = TRUE,
      flow_linewidth = c(0, 2)
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Default biflow graphs with att",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_attractiveness = TRUE,
      flow_linewidth = c(0, 2)
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Default biflow graphs with prod",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_production = TRUE,
      flow_linewidth = c(0, 2), disk_size = 1.5
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Default biflow graphs with prod and dest",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_destination = TRUE,
      show_production = TRUE,
      flow_linewidth = c(0, 2), disk_size = 5
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Default biflow graphs with prod and att",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_attractiveness = TRUE,
      show_production = TRUE,
      flow_linewidth = c(0, 2), disk_size = 5
    ) +
      ggplot2::theme(legend.position = "none"))
  )

  ## then with legend
  ## legend order is different on github CI
  skip_on_ci()
  vdiffr::expect_doppelganger(
    "Default biflow graphs with dest",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_destination = TRUE,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Default biflow graphs with att",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_attractiveness = TRUE,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Default biflow graphs with prod",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_production = TRUE,
      flow_linewidth = c(0, 2), disk_size = 1.5
    ))
  )
  vdiffr::expect_doppelganger(
    "Default biflow graphs with prod and dest",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_destination = TRUE,
      show_production = TRUE,
      flow_linewidth = c(0, 2), disk_size = 5
    ))
  )
  vdiffr::expect_doppelganger(
    "Default biflow graphs with prod and att",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE,
      show_attractiveness = TRUE,
      show_production = TRUE,
      flow_linewidth = c(0, 2), disk_size = 5
    ))
  )
})

test_that("grid_autoplot works as expected in borderline cases", {
  config <- create_locations(25, 25, seed = 666, symmetric = TRUE)
  alphas <- seq(1.25, 1.75, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 8)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 5000,
    precision = 1e-6,
  )
  destination_positions(models) <- config$pd
  models_df <- sim_df(models)
  ## too many sims
  expect_error(grid_autoplot(models_df))
  vdiffr::expect_doppelganger(
    "Default flow matrices (too many)",
    \() print(grid_autoplot(models_df, max_sims = 40))
  )
  ## a single sim
  vdiffr::expect_doppelganger(
    "Default flow matrix (single model)",
    \() print(grid_autoplot(models_df[1, ]))
  )
})


test_that("grid_autoplot shows the names of the destinations without disks", {
  config <- create_locations(25, 25, seed = 2828, symmetric = TRUE)
  models <- grid_blvim(config$costs,
    config$X,
    c(1.25, 1.5),
    1 / c(0.1, 0.3),
    config$Z,
    bipartite = FALSE,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5,
  )
  destination_positions(models) <- config$pd
  destination_names(models) <- letters[1:25]
  models_df <- sim_df(models)
  local_mocked_bindings(has_ggrepel = function() FALSE)
  vdiffr::expect_doppelganger(
    "Flow graphs with names",
    \() print(grid_autoplot(models_df,
      with_positions = TRUE, with_names = TRUE,
      flow_linewidth = c(0, 2)
    ))
  )
})

test_that("grid_autoplot reports the problems of max_sims", {
  config <- create_locations(10, 10, seed = 12, symmetric = TRUE)
  models <- grid_blvim(config$costs,
    config$X,
    c(1.25, 1.5),
    1 / c(0.1, 0.3),
    config$Z,
    bipartite = FALSE
  )
  models_df <- sim_df(models)
  expect_snapshot(error = TRUE, grid_autoplot(models_df, max_sims = 0))
  expect_snapshot(error = TRUE, grid_autoplot(models_df, max_sims = 3))
})

test_that("grid_autoplot detects errors", {
  expect_error(grid_autoplot(list()))
  config <- create_locations(25, 25, seed = 666, symmetric = TRUE)
  alphas <- seq(1.25, 1.75, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 8)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 5000,
    precision = 1e-6,
  )
  expect_error(grid_autoplot(models, max_sims = TRUE))
})

test_that("grid_autoplot warns about unused parameters", {
  config <- create_locations(25, 25, seed = 28, symmetric = TRUE)
  alphas <- seq(1.25, 1.5, by = 0.125)
  betas <- 1 / seq(0.1, 0.5, length.out = 6)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 5000,
    precision = 1e-6,
  )
  destination_positions(models) <- config$pd
  destination_names(models) <- letters[1:25]
  models_df <- sim_df(models)
  ## no position
  expect_warning(grid_autoplot(models_df, cut_off = 1))
  expect_warning(grid_autoplot(models_df, adjust_limits = FALSE))
  expect_warning(grid_autoplot(models_df, with_labels = FALSE))
  ## with names
  expect_warning(grid_autoplot(models_df, with_names = TRUE, cut_off = 1))
  expect_warning(grid_autoplot(models_df,
    with_names = TRUE,
    adjust_limits = FALSE
  ))
  expect_warning(grid_autoplot(models_df,
    with_names = TRUE,
    with_labels = FALSE
  ))
  ## with positions
  expect_warning(grid_autoplot(models_df,
    with_positions = TRUE,
    with_labels = TRUE
  ))
})

test_that("grid_autoplot transforms the scale of the flows", {
  config <- create_locations(10, 10, seed = 28, symmetric = TRUE)
  models <- grid_blvim(config$costs,
    config$X,
    c(1.25, 1.5),
    1 / c(0.1, 0.5),
    config$Z,
    bipartite = FALSE
  )
  destination_positions(models) <- config$pd
  models_df <- sim_df(models)
  plot <- grid_autoplot(models_df,
    with_positions = TRUE,
    show_destination = TRUE,
    flow_transform = "sqrt"
  )
  root <- sqrt(plot$data$flow)
  expect_equal(
    sort(ggplot2::layer_data(plot, 1)$linewidth),
    sort(1.5 * (root - min(root)) / (max(root) - min(root)))
  )
  expect_error(grid_autoplot(models_df, flow_transform = TRUE), "flow_transform")
  ## range of the widths of the lines
  plot <- grid_autoplot(models_df,
    with_positions = TRUE,
    show_destination = TRUE,
    flow_transform = "sqrt", flow_linewidth = c(0, 3)
  )
  expect_equal(
    sort(ggplot2::layer_data(plot, 1)$linewidth),
    sort(3 * (root - min(root)) / (max(root) - min(root)))
  )
  expect_error(
    grid_autoplot(models_df, with_positions = TRUE, flow_linewidth = 2),
    "flow_linewidth"
  )
  expect_warning(
    grid_autoplot(models_df, flow_linewidth = c(0, 2)),
    "only used"
  )
  expect_warning(
    grid_autoplot(models_df, flows = "attractiveness", flow_transform = "sqrt"),
    "only used"
  )
})

test_that("grid_autoplot sets the transparency of the segments and disks", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(15, 15, seed = 8, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.1, 1.5), c(2, 5), config$Z,
    bipartite = FALSE,
    origin_data = list(positions = config$pp)
  )
  models_df <- sim_df(models)
  layer_alpha <- function(plot, i) unique(ggplot2::layer_data(plot, i)$alpha)
  plot <- grid_autoplot(models_df,
    with_positions = TRUE, show_destination = TRUE
  )
  expect_equal(layer_alpha(plot, 1), 1)
  expect_equal(layer_alpha(plot, 2), 1)
  plot <- grid_autoplot(models_df,
    with_positions = TRUE, show_destination = TRUE,
    flow_alpha = 0.4, disk_alpha = 0.6
  )
  expect_equal(layer_alpha(plot, 1), 0.4)
  expect_equal(layer_alpha(plot, 2), 0.6)
  plot <- grid_autoplot(models_df,
    flows = "destination",
    with_positions = TRUE, disk_alpha = 0.3
  )
  expect_equal(layer_alpha(plot, 1), 0.3)
  rlang::local_options(lifecycle_verbosity = "warning")
  expect_warning(
    plot <- grid_autoplot(models_df, with_positions = TRUE, alpha = 0.5),
    class = "lifecycle_warning_deprecated"
  )
  expect_equal(layer_alpha(plot, 1), 0.5)
  expect_error(
    grid_autoplot(models_df, with_positions = TRUE, disk_alpha = 2),
    "disk_alpha"
  )
  expect_warning(grid_autoplot(models_df, flow_alpha = 0.5), "only used")
  ## size of the largest disk
  plot <- grid_autoplot(models_df,
    with_positions = TRUE, show_destination = TRUE, disk_size = 3
  )
  expect_equal(max(ggplot2::layer_data(plot, 2)$size), 3)
  expect_error(
    grid_autoplot(models_df, with_positions = TRUE, disk_size = 0),
    "disk_size"
  )
  expect_warning(grid_autoplot(models_df, disk_size = 3), "only used")
})

test_that("grid_autoplot draws panels without flows", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 5, symmetric = TRUE)
  ## with a very small cost scale, all the locations are terminals: no nodal
  ## flow in the first panels
  models <- grid_blvim(config$costs, config$X, 1.5, c(50, 0.5),
    config$Z,
    bipartite = FALSE, iter_max = 5000, precision = 1e-6
  )
  origin_positions(models) <- config$pp
  destination_positions(models) <- config$pd
  nodal <- lapply(models, function(model) {
    df <- ggplot2::fortify(model, flows = "nodal", with_positions = TRUE)
    df[df$origin_idx != df$destination_idx, ]
  })
  sizes <- vapply(nodal, nrow, integer(1))
  expect_equal(sizes[1], 0L)
  expect_gt(sizes[2], 0L)
  plot <- grid_autoplot(sim_df(models), flows = "nodal", with_positions = TRUE)
  segments <- ggplot2::layer_data(plot, 1)
  expect_equal(length(unique(segments$group)), sum(sizes))
})

test_that("the names of grid_autoplot() avoid the arrows of their panel", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("ggrepel")
  config <- create_locations(15, 15, seed = 28, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.1, 1.3), c(2, 6),
    config$Z,
    bipartite = FALSE, precision = 1e-6,
    origin_data = list(names = letters[1:15], positions = config$pp),
    destination_data = list(names = letters[1:15], positions = config$pp)
  )
  models_df <- sim_df(models)
  plot <- grid_autoplot(models_df,
    flows = "nodal", with_positions = TRUE, with_names = TRUE
  )
  name_data <- names_layer(plot)$data
  points <- name_data[name_data$name == "", ]
  expect_gt(nrow(points), 0)
  expect_equal(names_layer(plot)$geom_params$max.overlaps, Inf)
  ## the points of each panel are on the arrows of its model
  for (id in unique(points$id)) {
    nodal <- ggplot2::fortify(models[[id]], "nodal", with_positions = TRUE)
    nodal <- nodal[nodal$origin_idx != nodal$destination_idx, ]
    nodal <- nodal[nodal$flow > 0, ]
    panel_points <- points[points$id == id, ]
    dx <- nodal$xend - nodal$x
    dy <- nodal$yend - nodal$y
    distances <- vapply(seq_len(nrow(panel_points)), function(k) {
      cross <- (panel_points[k, 1] - nodal$x) * dy -
        (panel_points[k, 2] - nodal$y) * dx
      min(abs(cross) / sqrt(dx^2 + dy^2))
    }, numeric(1))
    expect_true(all(distances < 1e-8))
  }
  none <- grid_autoplot(models_df,
    flows = "nodal", with_positions = TRUE, with_names = TRUE,
    name_avoid_flows = NA
  )
  expect_false(any(names_layer(none)$data$name == ""))
  ## each end of the drawn arrows is named once per panel
  every <- grid_autoplot(models_df,
    flows = "nodal", with_positions = TRUE, with_names = TRUE,
    name_locations = "all", name_avoid_flows = NA
  )
  every_data <- names_layer(every)$data
  expect_false(anyDuplicated(every_data[c("name", "id")]) > 0)
  for (id in unique(every_data$id)) {
    nodal <- ggplot2::fortify(models[[id]], "nodal",
      with_positions = TRUE, with_names = TRUE
    )
    drawn <- nodal$origin_idx != nodal$destination_idx &
      nodal$flow >= 100 * .Machine$double.eps^0.5
    ends <- c(nodal$origin_name[drawn], nodal$destination_name[drawn])
    expect_true(all(ends %in% every_data$name[every_data$id == id]))
  }
  expect_no_warning(ggplot2::ggplot_build(plot))
})

test_that("grid_autoplot checks the parameters of the names", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 12, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.25, 1.5), 1 / c(0.1, 0.3),
    config$Z,
    bipartite = FALSE, precision = 1e-6
  )
  destination_positions(models) <- config$pd
  models_df <- sim_df(models)
  expect_snapshot(error = TRUE, {
    grid_autoplot(models_df,
      with_positions = TRUE, with_names = TRUE, name_avoid_flows = 1.5
    )
  })
  expect_snapshot({
    plot <- grid_autoplot(models_df, flows = "destination",
      with_positions = TRUE, with_names = TRUE, name_locations = "all"
    )
  })
})

test_that("grid_autoplot represents the main flows", {
  config <- create_locations(12, 12, seed = 2828, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.25, 1.5), 1 / c(0.2, 0.4),
    config$Z,
    bipartite = FALSE, precision = 1e-6,
    origin_data = list(names = LETTERS[1:12], positions = config$pp),
    destination_data = list(names = LETTERS[1:12], positions = config$pp)
  )
  models_df <- sim_df(models)
  plot <- grid_autoplot(models_df, flows = "main", main_tolerance = 0.3)
  for (k in seq_along(models)) {
    Y <- flows(models[[k]])
    expected <- Y * (Y >= 0.7 * apply(Y, 1, max))
    expect_equal(plot$data$flow[plot$data$id == k], as.vector(expected))
  }
  coloured <- grid_autoplot(models_df,
    flows = "main", with_positions = TRUE, main_tolerance = 0.3,
    flow_colour_by = factor(destination_idx)
  )
  expect_false(anyNA(coloured$data$.flow_colour))
  local_mocked_bindings(has_ggrepel = function() FALSE)
  vdiffr::expect_doppelganger(
    "Main flows with destination flows",
    \() print(grid_autoplot(models_df,
      flows = "main", with_positions = TRUE, show_destination = TRUE,
      with_names = TRUE, main_tolerance = 0.3
    ))
  )
  expect_snapshot({
    plot <- grid_autoplot(models_df, flows = "full", main_tolerance = 0.3)
  })
})

test_that("grid_autoplot keeps the panels of the models without flows", {
  skip_if_not_installed("ggplot2")
  positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
  colnames(positions) <- c("longitude", "latitude")
  locations <- list(names = french_cities$name[1:10], positions = positions)
  ## at the largest beta, the main flows of all the cities stay at home
  models <- grid_blvim(french_cities_distances[1:10, 1:10] / 1000,
    rep(1, 10), 1.2, c(1 / 10, 1 / 300), rep(1, 10),
    bipartite = FALSE, origin_data = locations, destination_data = locations
  )
  models_df <- sim_df(models)
  plot <- grid_autoplot(models_df, flows = "main", with_positions = TRUE)
  expect_equal(nrow(ggplot2::ggplot_build(plot)$layout$layout), 2L)
  ## no flow at all above the cut-off
  plot <- grid_autoplot(models_df, with_positions = TRUE, cut_off = 10)
  layout <- ggplot2::ggplot_build(plot)$layout$layout
  expect_equal(nrow(layout), 2L)
  expect_equal(layout$id, 1:2)
})
