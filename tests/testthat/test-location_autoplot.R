test_that("location_autoplot represents values attached to destinations", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  short_range <- blvim(config$costs, config$X, 1.2, 10, config$Z,
    bipartite = FALSE
  )
  long_range <- blvim(config$costs, config$X, 1.2, 5, config$Z,
    bipartite = FALSE
  )
  origin_positions(long_range) <- config$pp
  withr::local_seed(12)
  destination_names(long_range) <- sample(letters, 20, replace = FALSE)
  gain <- destination_flow(long_range) - destination_flow(short_range)
  expect_true(any(gain < 0) && any(gain > 0))
  vdiffr::expect_doppelganger(
    "Signed destination values bar plot",
    \() print(location_autoplot(long_range, gain))
  )
  vdiffr::expect_doppelganger(
    "Signed destination values bar plot with names",
    \() print(location_autoplot(long_range, gain, with_names = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Signed destination values map",
    \() print(location_autoplot(long_range, gain,
      with_positions = TRUE, cut_off = 0.01
    ))
  )
  external_flow <- destination_flow(long_range) - diag(flows(long_range))
  vdiffr::expect_doppelganger(
    "Destination values bar plot",
    \() print(location_autoplot(long_range, external_flow))
  )
  vdiffr::expect_doppelganger(
    "Destination values map",
    \() print(location_autoplot(long_range, external_flow,
      with_positions = TRUE
    ))
  )
  ## data of the map: absolute values above the cut-off, sign as colour
  plot <- location_autoplot(long_range, gain,
    with_positions = TRUE, with_names = TRUE, cut_off = 0.01
  )
  kept <- abs(gain) >= 0.01
  expect_equal(plot$data$value, unname(gain[kept]))
  expect_equal(plot$data$abs_value, unname(abs(gain[kept])))
  expect_equal(
    as.character(plot$data$sign),
    unname(ifelse(gain[kept] >= 0, "+", "-"))
  )
  expect_equal(plot$data$name, destination_names(long_range)[kept])
  ## non negative values: plain size scale, no sign
  plot <- location_autoplot(long_range, external_flow,
    with_positions = TRUE
  )
  expect_null(plot$data$sign)
})

test_that("the colour of the disks of signed values is their fill", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  short_range <- blvim(config$costs, config$X, 1.2, 10, config$Z,
    bipartite = FALSE
  )
  long_range <- blvim(config$costs, config$X, 1.2, 5, config$Z,
    bipartite = FALSE
  )
  origin_positions(long_range) <- config$pp
  gain <- destination_flow(long_range) - destination_flow(short_range)
  plot <- location_autoplot(long_range, gain, with_positions = TRUE)
  disks <- ggplot2::layer_data(plot, 1)
  expect_true(all(disks$shape == 21))
  expect_length(unique(disks$fill), 2)
  expect_equal(disks$colour, disks$fill)
  ## the colours of the signs are set with a fill scale
  expect_message(
    plot <- plot + ggplot2::scale_fill_manual(
      values = c("+" = "darkgreen", "-" = "purple")
    ),
    "already present"
  )
  disks <- ggplot2::layer_data(plot, 1)
  expect_equal(
    disks$fill,
    ifelse(gain[abs(gain) >= 100 * sqrt(.Machine$double.eps)] >= 0,
      "darkgreen", "purple"
    ),
    ignore_attr = TRUE
  )
  expect_equal(disks$colour, disks$fill)
})

test_that("location_autoplot detects wrong parameters", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 2, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  value <- seq_len(10) - 5
  expect_error(location_autoplot(list(), value), "spatial interaction")
  expect_error(location_autoplot(model, value[-1]), "one value per")
  expect_error(location_autoplot(model, letters[1:9]), "one value per")
  expect_error(location_autoplot(model, as.list(value)), "categorical")
  expect_error(
    location_autoplot(model, Sys.Date() + seq_len(10)),
    "categorical"
  )
  expect_error(location_autoplot(model, value, "both"), "locations")
  expect_error(location_autoplot(model, c(value[-1], NA)), "missing")
  expect_error(location_autoplot(model, c(value[-1], Inf)), "missing")
  expect_error(location_autoplot(model, value, with_names = "a"))
  expect_error(location_autoplot(model, value, cut_off = -1))
  ## no positions
  expect_error(
    location_autoplot(model, value, with_positions = TRUE),
    "positions"
  )
  ## unused parameters
  expect_warning(location_autoplot(model, value, cut_off = 1))
  expect_warning(location_autoplot(model, value, adjust_limits = TRUE))
  expect_warning(location_autoplot(model, value, with_labels = TRUE))
})

test_that("location_autoplot sets the size and transparency of the disks", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 2, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(model) <- config$pp
  for (value in list(seq_len(10), seq_len(10) - 5)) {
    plot <- location_autoplot(model, value,
      with_positions = TRUE, disk_size = 3, disk_alpha = 0.5
    )
    disks <- ggplot2::layer_data(plot, 1)
    expect_equal(max(disks$size), 3)
    expect_true(all(disks$alpha == 0.5))
  }
  expect_error(
    location_autoplot(model, seq_len(10),
      with_positions = TRUE, disk_alpha = -1
    ),
    "disk_alpha"
  )
  expect_warning(location_autoplot(model, seq_len(10), disk_size = 3))
  expect_warning(location_autoplot(model, seq_len(10), disk_alpha = 0.5))
})

test_that("location_autoplot evaluates the value in the location variables", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(8, 6, seed = 5)
  model <- static_blvim(config$costs, config$X, 1.2, 2, config$Z)
  origin_variables(model) <- data.frame(pop = 10 * seq_len(8), x = 1:8)
  destination_variables(model) <- data.frame(size = 6:1, x = 11:16)
  plot <- location_autoplot(model, size)
  expect_equal(plot$data$value, 6:1)
  expect_identical(plot$data$destination_idx, 1:6)
  expect_equal(plot$labels$x, "destination")
  expect_equal(plot$labels$y, "size")
  plot <- location_autoplot(model, pop / 10, "origin")
  expect_equal(plot$data$value, seq_len(8))
  expect_identical(plot$data$origin_idx, 1:8)
  expect_equal(plot$labels$x, "origin")
  expect_equal(plot$labels$y, "pop/10")
  ## the variables take precedence over the calling environment
  x <- 21:26
  expect_equal(location_autoplot(model, x)$data$value, 11:16)
  expect_equal(location_autoplot(model, .env$x)$data$value, 21:26)
  ## the pronouns are available without variables
  destination_variables(model) <- NULL
  expect_equal(location_autoplot(model, .env$x)$data$value, 21:26)
  expect_error(location_autoplot(model, .data$x), "x")
  destination_variables(model) <- data.frame(size = 6:1, x = 11:16)
  ## any vector
  expect_equal(
    location_autoplot(model, production(model), "origin")$data$value,
    config$X
  )
  expect_error(location_autoplot(model, pop), "pop")
  ## the error lists the variables, as for the colour mappings of the maps
  expect_error(
    location_autoplot(model, pop),
    "variables of the destinations are .*size"
  )
  expect_error(location_autoplot(model, size, "origin"), "size")
  expect_error(
    location_autoplot(model, x[1:6], "origin"),
    "one value per origin"
  )
})

test_that("location_autoplot represents the values of the origins", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(8, 6, seed = 5)
  model <- static_blvim(config$costs, config$X, 1.2, 2, config$Z)
  origin_names(model) <- LETTERS[1:8]
  expect_error(
    location_autoplot(model, production(model), "origin",
      with_positions = TRUE
    ),
    "origin location positions"
  )
  origin_positions(model) <- config$pp
  plot <- location_autoplot(model, production(model), "origin",
    with_positions = TRUE, with_names = TRUE
  )
  expect_equal(unname(as.matrix(plot$data[1:2])), config$pp)
  expect_equal(plot$data$name, LETTERS[1:8])
  expect_equal(plot$data$value, config$X)
  ## the destinations have no positions
  expect_error(
    location_autoplot(model, attractiveness(model), with_positions = TRUE),
    "destination location positions"
  )
  vdiffr::expect_doppelganger(
    "Origin values map",
    \() print(location_autoplot(model, production(model), "origin",
      with_positions = TRUE
    ))
  )
})

test_that("location_autoplot represents categorical values", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 2, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(model) <- config$pp
  origin_names(model) <- letters[1:10]
  group <- factor(rep(c("north", "south", NA), c(4, 4, 2)))
  destination_variables(model) <- data.frame(group = group)
  ## dot plot
  plot <- location_autoplot(model, group, with_names = TRUE)
  expect_equal(plot$data$value, group)
  expect_equal(plot$labels$y, "group")
  ## the missing values have no position and are not drawn
  points <- ggplot2::layer_data(plot, 1)
  expect_equal(points$y, rep(c(1:2, NA), c(4, 4, 2)), ignore_attr = TRUE)
  expect_equal(
    ggplot2::layer_scales(plot)$y$get_limits(),
    c("north", "south")
  )
  vdiffr::expect_doppelganger(
    "Categorical values dot plot",
    \() print(location_autoplot(model, group, with_names = TRUE))
  )
  ## map: disks of constant size, without the missing values
  plot <- location_autoplot(model, group,
    with_positions = TRUE, with_names = TRUE, disk_size = 4, disk_alpha = 0.5
  )
  expect_equal(plot$data$value, group[1:8])
  expect_equal(plot$data$name, letters[1:8])
  expect_equal(plot$labels$fill, "group")
  disks <- ggplot2::layer_data(plot, 1)
  expect_true(all(disks$size == 4))
  expect_true(all(disks$alpha == 0.5))
  expect_true(all(disks$shape == 21))
  expect_length(unique(disks$fill), 2)
  expect_equal(disks$colour, disks$fill)
  vdiffr::expect_doppelganger(
    "Categorical values map",
    \() print(location_autoplot(model, group, with_positions = TRUE))
  )
  ## character and logical values
  plot <- location_autoplot(model, as.character(group), with_positions = TRUE)
  expect_equal(nrow(plot$data), 8)
  plot <- location_autoplot(model, seq_len(10) > 5, with_positions = TRUE)
  expect_length(unique(ggplot2::layer_data(plot, 1)$fill), 2)
  ## the cut-off does not apply
  expect_warning(
    location_autoplot(model, group, with_positions = TRUE, cut_off = 1),
    "numeric values"
  )
})
