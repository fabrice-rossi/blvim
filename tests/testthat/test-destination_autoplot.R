test_that("destination_autoplot represents values attached to destinations", {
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
    \() print(destination_autoplot(long_range, gain))
  )
  vdiffr::expect_doppelganger(
    "Signed destination values bar plot with names",
    \() print(destination_autoplot(long_range, gain, with_names = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Signed destination values map",
    \() print(destination_autoplot(long_range, gain,
      with_positions = TRUE, cut_off = 0.01
    ))
  )
  external_flow <- destination_flow(long_range) - diag(flows(long_range))
  vdiffr::expect_doppelganger(
    "Destination values bar plot",
    \() print(destination_autoplot(long_range, external_flow))
  )
  vdiffr::expect_doppelganger(
    "Destination values map",
    \() print(destination_autoplot(long_range, external_flow,
      with_positions = TRUE
    ))
  )
  ## data of the map: absolute values above the cut-off, sign as colour
  plot <- destination_autoplot(long_range, gain,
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
  plot <- destination_autoplot(long_range, external_flow,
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
  plot <- destination_autoplot(long_range, gain, with_positions = TRUE)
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

test_that("destination_autoplot detects wrong parameters", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 2, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  value <- seq_len(10) - 5
  expect_error(destination_autoplot(list(), value), "spatial interaction")
  expect_error(destination_autoplot(model, value[-1]), "one value per")
  expect_error(destination_autoplot(model, letters[1:10]), "one value per")
  expect_error(destination_autoplot(model, c(value[-1], NA)), "missing")
  expect_error(destination_autoplot(model, c(value[-1], Inf)), "missing")
  expect_error(destination_autoplot(model, value, with_names = "a"))
  expect_error(destination_autoplot(model, value, cut_off = -1))
  ## no positions
  expect_error(
    destination_autoplot(model, value, with_positions = TRUE),
    "positions"
  )
  ## unused parameters
  expect_warning(destination_autoplot(model, value, cut_off = 1))
  expect_warning(destination_autoplot(model, value, adjust_limits = TRUE))
  expect_warning(destination_autoplot(model, value, with_labels = TRUE))
})

test_that("destination_autoplot sets the size and transparency of the disks", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 2, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(model) <- config$pp
  for (value in list(seq_len(10), seq_len(10) - 5)) {
    plot <- destination_autoplot(model, value,
      with_positions = TRUE, disk_size = 3, disk_alpha = 0.5
    )
    disks <- ggplot2::layer_data(plot, 1)
    expect_equal(max(disks$size), 3)
    expect_true(all(disks$alpha == 0.5))
  }
  expect_error(
    destination_autoplot(model, seq_len(10),
      with_positions = TRUE, disk_alpha = -1
    ),
    "disk_alpha"
  )
  expect_warning(destination_autoplot(model, seq_len(10), disk_size = 3))
  expect_warning(destination_autoplot(model, seq_len(10), disk_alpha = 0.5))
})
