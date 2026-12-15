## background layers of the maps

skip_figure_tests_on_cran()

background_model <- function() {
  config <- create_locations(10, 10, seed = 7, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 2, config$Z,
    bipartite = FALSE
  )
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  model
}

background_models <- function() {
  config <- create_locations(10, 10, seed = 7, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.2, 1.5), c(0.5, 2),
    config$Z,
    bipartite = FALSE
  )
  origin_positions(models) <- config$pp
  destination_positions(models) <- config$pd
  models
}

## the classes of the geoms of the layers of a plot
layer_geoms <- function(plot) {
  geoms <- vapply(plot$layers, \(layer) class(layer$geom)[1], character(1))
  unname(geoms)
}

background_rect <- function() {
  ggplot2::annotate("rect",
    xmin = -1, xmax = 1, ymin = -1, ymax = 1,
    fill = "grey85"
  )
}

test_that("the background is drawn below the layers of the map", {
  skip_if_not_installed("ggplot2")
  model <- background_model()
  plain <- ggplot2::autoplot(model,
    with_positions = TRUE, show_attractiveness = TRUE
  )
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_attractiveness = TRUE,
    background = background_rect()
  )
  expect_equal(layer_geoms(plot), c("GeomRect", layer_geoms(plain)))
  expect_no_warning(ggplot2::ggplot_build(plot))
  ## the rectangle extends beyond the limits of the map, which are unchanged:
  ## it is kept (and clipped by the panel)
  expect_gt(ggplot2::layer_scales(plain)$y$get_limits()[1], -1)
  limits <- ggplot2::ggplot_build(plain)$layout$panel_params[[1]]$y.range
  expect_equal(
    ggplot2::ggplot_build(plot)$layout$panel_params[[1]]$y.range,
    limits
  )
  expect_equal(unlist(ggplot2::layer_data(plot, 1)[c("ymin", "ymax")]),
    c(ymin = -1, ymax = 1)
  )
  ## the layers of the map are unchanged
  expect_equal(
    ggplot2::layer_data(plot, 2)[c("x", "y")],
    ggplot2::layer_data(plain, 1)[c("x", "y")]
  )
  ## a list of layers, in its order
  rect <- background_rect()
  plot <- ggplot2::autoplot(model,
    flows = "destination", with_positions = TRUE,
    background = list(
      rect,
      ggplot2::geom_point(
        data = data.frame(x = 0, y = 0), ggplot2::aes(x, y),
        shape = 3
      )
    )
  )
  expect_equal(
    layer_geoms(plot)[1:3],
    c("GeomRect", "GeomPoint", "GeomPoint")
  )
  expect_equal(nrow(ggplot2::layer_data(plot, 2)), 1)
  ## the background does not inherit the aesthetics of the map, and the layer
  ## of the user is left unchanged
  expect_false(plot$layers[[2]]$inherit.aes)
  origin <- data.frame(x = 0, y = 0)
  layer <- ggplot2::geom_point(ggplot2::aes(x, y), data = origin)
  plot <- ggplot2::autoplot(model,
    flows = "destination", with_positions = TRUE, background = layer
  )
  expect_true(layer$inherit.aes)
  expect_equal(ggplot2::layer_data(plot, 1)[c("x", "y")], origin)
})

test_that("all the maps accept a background", {
  skip_if_not_installed("ggplot2")
  model <- background_model()
  models <- background_models()
  models_df <- sim_df(models)
  plots <- list(
    location_autoplot(model, destination_flow(model),
      with_positions = TRUE, background = background_rect()
    ),
    grid_autoplot(models_df,
      with_positions = TRUE, background = background_rect()
    ),
    grid_autoplot(models_df, flows = "attractiveness",
      with_positions = TRUE, background = background_rect()
    ),
    ggplot2::autoplot(models,
      with_positions = TRUE, background = background_rect()
    ),
    ggplot2::autoplot(models, "activity",
      with_positions = TRUE, background = background_rect()
    ),
    grid_var_autoplot(models_df, alpha,
      flows = "destination", with_positions = TRUE,
      background = background_rect()
    ),
    ggplot2::autoplot(sim_stability(model), "eigenvector",
      with_positions = TRUE, background = background_rect()
    ),
    ggplot2::autoplot(sim_sensitivity(model),
      with_positions = TRUE, background = background_rect()
    )
  )
  for (plot in plots) {
    expect_equal(layer_geoms(plot)[[1]], "GeomRect")
    expect_gt(length(plot$layers), 1)
    expect_no_warning(ggplot2::ggplot_build(plot))
  }
  ## the background is repeated in all the panels
  data <- ggplot2::layer_data(plots[[2]], 1)
  expect_setequal(as.integer(data$PANEL), seq_len(nrow(models_df)))
})

test_that("a geom_sf background keeps the limits of the map", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("sf")
  model <- background_model()
  square <- sf::st_polygon(list(rbind(
    c(-10, -10), c(10, -10), c(10, 10), c(-10, 10), c(-10, -10)
  )))
  borders <- sf::st_sf(id = 1, geometry = sf::st_sfc(square))
  background <- ggplot2::geom_sf(data = borders, fill = NA)
  plain <- ggplot2::autoplot(model, "destination",
    with_positions = TRUE
  ) + ggplot2::coord_sf()
  plot <- ggplot2::autoplot(model, "destination",
    with_positions = TRUE, background = background
  )
  built <- ggplot2::ggplot_build(plot)
  expect_s3_class(built$layout$coord, "CoordSf")
  expect_equal(
    built$layout$panel_params[[1]]$x_range,
    ggplot2::ggplot_build(plain)$layout$panel_params[[1]]$x_range
  )
  ## a coordinate system added by the user replaces the default one
  expect_no_message(plot <- plot + ggplot2::coord_sf(expand = FALSE))
  expect_false(ggplot2::ggplot_build(plot)$layout$coord$default)
  ## with adjusted limits, the map includes the background
  plot <- ggplot2::autoplot(model, "destination",
    with_positions = TRUE, background = background, adjust_limits = TRUE
  )
  x_range <- ggplot2::ggplot_build(plot)$layout$panel_params[[1]]$x_range
  expect_lte(x_range[1], -10)
  expect_gte(x_range[2], 10)
})

test_that("the background is validated", {
  skip_if_not_installed("ggplot2")
  model <- background_model()
  expect_error(
    ggplot2::autoplot(model, with_positions = TRUE, background = 1),
    "must be a ggplot2 layer"
  )
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE,
      background = list(background_rect(), "grey")
    ),
    "must be a ggplot2 layer"
  )
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE, background = ggplot2::theme_bw()
    ),
    "must be a ggplot2 layer"
  )
  expect_error(
    location_autoplot(model, destination_flow(model),
      with_positions = TRUE, background = list()
    ),
    "must be a ggplot2 layer"
  )
  ## not a map
  expect_warning(
    plot <- ggplot2::autoplot(model, background = background_rect()),
    "background"
  )
  expect_false("GeomRect" %in% layer_geoms(plot))
  expect_warning(
    location_autoplot(model, destination_flow(model),
      background = background_rect()
    ),
    "background"
  )
  models <- background_models()
  expect_warning(
    ggplot2::autoplot(models, background = background_rect()),
    "background"
  )
  expect_warning(
    grid_autoplot(sim_df(models), background = background_rect()),
    "background"
  )
  expect_warning(
    grid_var_autoplot(sim_df(models), alpha,
      flows = "destination", background = background_rect()
    ),
    "background"
  )
  expect_warning(
    ggplot2::autoplot(sim_stability(model), background = background_rect()),
    "eigenvector"
  )
  expect_warning(
    ggplot2::autoplot(sim_sensitivity(model), background = background_rect()),
    "background"
  )
})

test_that("the maps with a background give the expected figures", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("vdiffr")
  model <- background_model()
  expect_doppelganger(
    "Flow map with a background",
    \() {
      print(ggplot2::autoplot(model,
        with_positions = TRUE, show_attractiveness = TRUE,
        background = background_rect()
      ))
    }
  )
})
