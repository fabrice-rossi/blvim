## colours mapped to values: disk_colour_by and flow_colour_by

skip_figure_tests_on_cran()

colour_by_model <- function(bipartite = FALSE) {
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
  n_dest <- ncol(flows(model))
  destination_variables(model) <- data.frame(
    side = rep(c("west", "east"), length.out = n_dest),
    size = seq_len(n_dest)
  )
  if (bipartite) {
    origin_variables(model) <- data.frame(
      group = rep(c("a", "b"), length.out = nrow(flows(model)))
    )
  }
  model
}

## TRUE when the colours match the values one to one
same_partition <- function(colours, values) {
  values <- as.character(values)
  n_colours <- length(unique(colours))
  n_colours == length(unique(values)) &&
    n_colours == length(unique(paste(colours, values)))
}

## the colours and the values of the segments drawn by the flow layer, one
## row per segment
segment_colours <- function(plot) {
  data <- ggplot2::layer_data(plot, 1)
  data[!duplicated(data$group), c("group", "colour")]
}

test_that("disk_colour_by colours the disks by a variable of the locations", {
  skip_if_not_installed("ggplot2")
  model <- colour_by_model()
  side <- destination_variables(model)$side
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_destination = TRUE,
    disk_colour_by = side
  )
  disks <- ggplot2::layer_data(plot, 2)
  kept <- destination_flow(model) >= 100 * .Machine$double.eps^0.5
  expect_equal(nrow(disks), sum(kept))
  ## one fill per value, the border of the colour of the fill
  expect_length(unique(disks$fill), 2)
  expect_equal(disks$colour, disks$fill)
  expect_true(same_partition(disks$fill, side[kept]))
  expect_equal(plot$labels$fill, "side")
  ## an expression of the variables, and the maps of the destination values
  plot <- ggplot2::autoplot(model, "destination",
    with_positions = TRUE, disk_colour_by = size > 6
  )
  disks <- ggplot2::layer_data(plot, 1)
  expect_length(unique(disks$fill), 2)
  expect_equal(plot$labels$fill, "size > 6")
  ## a continuous value
  plot <- ggplot2::autoplot(model, "attractiveness",
    with_positions = TRUE, disk_colour_by = size
  )
  expect_gt(length(unique(ggplot2::layer_data(plot, 1)$fill)), 2)
})

test_that("disk_colour_by uses the variables of the origins for the productions", {
  skip_if_not_installed("ggplot2")
  model <- colour_by_model(bipartite = TRUE)
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_production = TRUE,
    disk_colour_by = group
  )
  disks <- ggplot2::layer_data(plot, 2)
  expect_equal(nrow(disks), nrow(flows(model)))
  expect_true(same_partition(disks$fill, origin_variables(model)$group))
  ## the destination variables are not available for the productions
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE, show_production = TRUE,
      disk_colour_by = side
    ),
    "variables of the origins"
  )
})

test_that("flow_colour_by colours the arrows by the columns of the flows", {
  skip_if_not_installed("ggplot2")
  model <- colour_by_model()
  cut_off <- 0.05
  flow_data <- ggplot2::fortify(model,
    with_positions = TRUE, with_variables = TRUE, cut_off = cut_off
  )
  ## the drawn segments: without the flows of the locations to themselves
  drawn <- flow_data[flow_data$origin_idx != flow_data$destination_idx, ]
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, cut_off = cut_off,
    flow_colour_by = destination_side
  )
  segments <- segment_colours(plot)
  expect_equal(nrow(segments), nrow(drawn))
  expect_true(same_partition(segments$colour, drawn$destination_side))
  expect_equal(plot$labels$colour, "destination_side")
  ## an expression combining both ends
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, cut_off = cut_off,
    flow_colour_by = origin_side == destination_side
  )
  segments <- segment_colours(plot)
  same <- drawn$origin_side == drawn$destination_side
  expect_true(same_partition(segments$colour, same))
  ## the disks keep their own colour scale (fill)
  plot <- ggplot2::autoplot(model, "nodal",
    with_positions = TRUE, show_destination = TRUE,
    flow_colour_by = factor(destination_idx), disk_colour_by = side
  )
  nodal <- ggplot2::fortify(model, flows = "nodal", with_positions = TRUE)
  nodal <- nodal[nodal$origin_idx != nodal$destination_idx, ]
  expect_true(same_partition(segment_colours(plot)$colour, nodal$destination_idx))
  expect_length(unique(ggplot2::layer_data(plot, 2)$fill), 2)
})

test_that("flow_colour_by works without location variables", {
  skip_if_not_installed("ggplot2")
  model <- colour_by_model()
  destination_variables(model) <- NULL
  plot <- ggplot2::autoplot(model, "nodal",
    with_positions = TRUE, flow_colour_by = factor(destination_idx)
  )
  nodal <- ggplot2::fortify(model, flows = "nodal", with_positions = TRUE)
  nodal <- nodal[nodal$origin_idx != nodal$destination_idx, ]
  expect_equal(nrow(segment_colours(plot)), nrow(nodal))
  expect_error(
    ggplot2::autoplot(model, with_positions = TRUE, flow_colour_by = region),
    "origin_idx"
  )
})

test_that("flow_colour_by sees the names and the variables of the locations", {
  skip_if_not_installed("ggplot2")
  model <- colour_by_model(bipartite = TRUE)
  location_names(model) <- list(
    origin = paste0("o", 1:8), destination = paste0("d", 1:12)
  )
  cut_off <- 0.01
  ## the data frame of fortify(), whether the names are drawn or not
  flow_data <- ggplot2::fortify(model,
    with_positions = TRUE, with_names = TRUE, with_variables = TRUE,
    cut_off = cut_off
  )
  for (with_names in c(FALSE, TRUE)) {
    plot <- ggplot2::autoplot(model,
      with_positions = TRUE, with_names = with_names, cut_off = cut_off,
      flow_colour_by = paste(origin_name, origin_group, destination_size)
    )
    ## two rows per segment, in the order of the flows (bipartite model)
    expect_equal(
      plot$data$.flow_colour[!duplicated(plot$data$.segment)],
      paste(flow_data$origin_name, flow_data$origin_group,
        flow_data$destination_size)
    )
  }
  ## the available columns are listed in the order of fortify()
  expect_snapshot(
    ggplot2::autoplot(model, with_positions = TRUE, flow_colour_by = nope),
    error = TRUE
  )
})

test_that("the colour mappings accept .env without location variables", {
  skip_if_not_installed("ggplot2")
  model <- colour_by_model()
  n_dest <- ncol(flows(model))
  side <- rep(c("west", "east"), length.out = n_dest)
  destination_variables(model) <- NULL
  plot <- ggplot2::autoplot(model, "destination",
    with_positions = TRUE, disk_colour_by = .env$side
  )
  disks <- ggplot2::layer_data(plot, 1)
  kept <- destination_flow(model) >= 100 * .Machine$double.eps^0.5
  expect_true(same_partition(disks$fill, side[kept]))
  expect_error(
    ggplot2::autoplot(model, "destination",
      with_positions = TRUE, disk_colour_by = .data$side
    ),
    "disk_colour_by"
  )
  flow_data <- ggplot2::fortify(model, with_positions = TRUE, cut_off = 0.05)
  flow_data <- flow_data[flow_data$origin_idx != flow_data$destination_idx, ]
  big <- flow_data$flow > stats::median(flow_data$flow)
  threshold <- stats::median(flow_data$flow)
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, cut_off = 0.05,
    flow_colour_by = flow > .env$threshold
  )
  expect_true(same_partition(segment_colours(plot)$colour, big))
  ## with variables, .env still designates the calling environment
  destination_variables(model) <- data.frame(side = rep("all", n_dest))
  plot <- ggplot2::autoplot(model, "destination",
    with_positions = TRUE, disk_colour_by = .env$side
  )
  expect_true(same_partition(ggplot2::layer_data(plot, 1)$fill, side[kept]))
})

test_that("colour mappings are validated", {
  skip_if_not_installed("ggplot2")
  model <- colour_by_model()
  ## unknown names: the error lists the available names
  expect_snapshot(
    ggplot2::autoplot(model, with_positions = TRUE, flow_colour_by = region),
    error = TRUE
  )
  expect_snapshot(
    ggplot2::autoplot(model,
      with_positions = TRUE, show_destination = TRUE,
      disk_colour_by = region
    ),
    error = TRUE
  )
  ## wrong lengths or types
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE, show_destination = TRUE,
      disk_colour_by = 1:3
    ),
    "one value per destination"
  )
  expect_error(
    ggplot2::autoplot(model, with_positions = TRUE, flow_colour_by = list(1)),
    "one value per flow"
  )
  ## a fixed colour and a mapping
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE,
      flow_colour = "red", flow_colour_by = destination_side
    ),
    "cannot be used together"
  )
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE, show_destination = TRUE,
      disk_colour = "red", disk_colour_by = side
    ),
    "cannot be used together"
  )
  ## disks of two kinds
  bipartite <- colour_by_model(bipartite = TRUE)
  expect_error(
    ggplot2::autoplot(bipartite,
      with_positions = TRUE, show_production = TRUE,
      show_destination = TRUE, disk_colour_by = side
    ),
    "both shown"
  )
  ## unused mappings
  expect_warning(
    ggplot2::autoplot(model, flow_colour_by = destination_side),
    "only used"
  )
  expect_warning(
    ggplot2::autoplot(model, with_positions = TRUE, disk_colour_by = side),
    "only used"
  )
  expect_warning(
    ggplot2::autoplot(model, "destination", disk_colour_by = side),
    "only used"
  )
})

test_that("grid_autoplot maps the colours in each panel", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 5, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.2, 1.5), c(0.5, 5),
    config$Z,
    bipartite = FALSE, iter_max = 5000, precision = 1e-6
  )
  origin_positions(models) <- config$pp
  destination_positions(models) <- config$pd
  destination_variables(models) <- data.frame(
    side = rep(c("west", "east"), length.out = 10)
  )
  models_df <- sim_df(models)
  plot <- grid_autoplot(models_df,
    flows = "nodal", with_positions = TRUE, show_destination = TRUE,
    flow_colour_by = factor(destination_idx), disk_colour_by = side
  )
  ## the levels of all the panels
  nodal <- lapply(models, function(model) {
    df <- ggplot2::fortify(model, flows = "nodal", with_positions = TRUE)
    df[df$origin_idx != df$destination_idx, ]
  })
  all_idx <- unlist(lapply(nodal, function(df) df$destination_idx))
  segments <- segment_colours(plot)
  expect_equal(nrow(segments), length(all_idx))
  expect_length(unique(segments$colour), length(unique(all_idx)))
  expect_equal(plot$labels$colour, "factor(destination_idx)")
  expect_equal(plot$labels$fill, "side")
  expect_length(unique(ggplot2::layer_data(plot, 2)$fill), 2)
  ## the maps of the destination values
  plot <- grid_autoplot(models_df,
    flows = "destination", with_positions = TRUE, disk_colour_by = side
  )
  expect_length(unique(ggplot2::layer_data(plot, 1)$fill), 2)
})

test_that("colour mappings give the expected maps", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("vdiffr")
  model <- colour_by_model()
  expect_doppelganger(
    "Nodal colour by",
    \() print(ggplot2::autoplot(model, "nodal",
      with_positions = TRUE, show_destination = TRUE,
      flow_colour_by = factor(destination_idx), disk_colour_by = side
    ))
  )
  expect_doppelganger(
    "Full colour by expression",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE, cut_off = 0.05,
      flow_colour_by = origin_side == destination_side
    ))
  )
})
