test_that("flow_point_radius matches the disks of geom_point", {
  ## measured on ggplot2 renderings: diameters of 4.2 mm for size 5 and
  ## 15.6 mm for size 20 (default shape and stroke)
  expect_equal(2 * flow_point_radius(c(5, 20)), c(4.2, 15.6), tolerance = 0.02)
  expect_equal(flow_line_width(1), 72.27 / 96)
})

test_that("flow_segments_mm shortens the segments at the disks", {
  ## horizontal segment of 100 mm, disk of radius 5 at the end only
  geo <- flow_segments_mm(0, 0, 100, 0,
    r0 = 0, r1 = 5, width = 1, two_way = FALSE,
    head = 3, n_heads = 1, gap = 1, separation = 0.5
  )
  expect_equal(geo$x0, 0)
  expect_equal(geo$x1, 100 - 6 - 0.5)
  expect_equal(c(geo$y0, geo$y1), c(0, 0))
  expect_equal(geo$head, 3)
  expect_true(geo$visible)
  ## disks at both ends, oblique segment
  geo <- flow_segments_mm(0, 0, 30, 40,
    r0 = 2, r1 = 4, width = 0, two_way = FALSE,
    head = 0, n_heads = 1, gap = 1, separation = 0.5
  )
  expect_equal(c(geo$x0, geo$y0), c(0.6 * 3, 0.8 * 3))
  expect_equal(c(geo$x1, geo$y1), c(30 - 0.6 * 5, 40 - 0.8 * 5))
})

test_that("flow_segments_mm separates the two directions of a flow", {
  geo <- flow_segments_mm(c(0, 100), c(0, 0), c(100, 0), c(0, 0),
    r0 = c(0, 5), r1 = c(5, 0), width = c(1, 2), two_way = TRUE,
    head = 0, n_heads = 1, gap = 1, separation = 0.5
  )
  offset <- c(0.5, 1) + 0.25
  ## each direction is shifted to its right
  expect_equal(geo$y0, c(-offset[1], offset[2]))
  expect_equal(geo$y1, c(-offset[1], offset[2]))
  ## the ends follow the border of the disk
  expect_equal(geo$x1[1], 100 - sqrt(36 - offset[1]^2) - 0.5)
  expect_equal(geo$x0[2], 100 - sqrt(36 - offset[2]^2) - 1)
  ## one way segments are not shifted
  geo <- flow_segments_mm(0, 0, 100, 0,
    r0 = 0, r1 = 0, width = 1, two_way = FALSE,
    head = 0, n_heads = 1, gap = 1, separation = 0.5
  )
  expect_equal(c(geo$y0, geo$y1), c(0, 0))
  ## separation = NULL keeps the two directions on top of each other
  geo <- flow_segments_mm(0, 0, 100, 0,
    r0 = 0, r1 = 0, width = 1, two_way = TRUE,
    head = 0, n_heads = 1, gap = 1, separation = NULL
  )
  expect_equal(c(geo$y0, geo$y1), c(0, 0))
})

test_that("flow_segments_mm keeps the segments away from the locations", {
  ## no disk: the segment stops at exclusion_radius from both locations
  geo <- flow_segments_mm(0, 0, 100, 0,
    r0 = 0, r1 = 0, width = 1, two_way = FALSE,
    head = 3, n_heads = 1, gap = 1, separation = 0.5, exclusion_radius = 3
  )
  expect_equal(c(geo$x0, geo$x1), c(3.5, 100 - 3.5))
  ## with a disk, the furthest of the two limits is used
  geo <- flow_segments_mm(c(0, 0), c(0, 0), c(100, 100), c(0, 0),
    r0 = 0, r1 = c(5, 1), width = 0, two_way = FALSE,
    head = 0, n_heads = 1, gap = 1, separation = 0.5, exclusion_radius = 3
  )
  expect_equal(geo$x1, c(100 - 6, 100 - 3))
  ## shifted two-way segments end on the circle of radius exclusion_radius
  geo <- flow_segments_mm(c(0, 100), c(0, 0), c(100, 0), c(0, 0),
    r0 = 0, r1 = 0, width = 1, two_way = TRUE,
    head = 0, n_heads = 1, gap = 1, separation = 0.5, exclusion_radius = 3
  )
  offset <- 0.75
  expect_equal(geo$x1[1], 100 - sqrt(9 - offset^2) - 0.5)
  ## without exclusion radius, the segments go up to the locations without
  ## disk
  geo <- flow_segments_mm(0, 0, 100, 0,
    r0 = 0, r1 = 0, width = 1, two_way = FALSE,
    head = 0, n_heads = 1, gap = 1, separation = 0.5
  )
  expect_equal(c(geo$x0, geo$x1), c(0, 100))
})

test_that("flow_segments_mm fits the heads and hides covered segments", {
  ## 10 mm segment, 3 mm left between the disks: the heads take at most half
  ## of it
  geo <- flow_segments_mm(c(0, 0, 0), c(0, 0, 0), c(10, 10, 10), c(0, 0, 0),
    r0 = 2, r1 = 3, width = 0, two_way = FALSE,
    head = c(5, 5, 1), n_heads = c(1, 2, 1), gap = 1, separation = 0.5
  )
  expect_equal(geo$head, c(1.5, 0.75, 1))
  expect_equal(geo$visible, c(TRUE, TRUE, TRUE))
  ## overlapping disks and zero-length segments
  geo <- flow_segments_mm(c(0, 0), c(0, 0), c(5, 0), c(0, 0),
    r0 = 2, r1 = 3, width = 0, two_way = FALSE,
    head = 1, n_heads = 1, gap = 1, separation = 0.5
  )
  expect_equal(geo$visible, c(FALSE, FALSE))
  expect_equal(geo$head, c(0, 0))
})

test_that("flow_segment_data has two rows per segment and the disk values", {
  sim_data <- data.frame(
    X = c(0, 0, 1), Y = c(0, 0, 1),
    xend = c(1, 2, 2), yend = c(1, 2, 2),
    flow = c(1, 2, 3)
  )
  long <- flow_segment_data(sim_data)
  expect_named(long, c("X", "Y", "flow", ".segment"))
  expect_equal(long$X, c(0, 1, 0, 2, 1, 2))
  expect_equal(long$Y, c(0, 1, 0, 2, 1, 2))
  expect_equal(long$flow, rep(1:3, each = 2))
  expect_equal(long$.segment, rep(1:3, each = 2))
  ## disks at (1, 1) and (2, 2), two of them at (2, 2)
  disks <- data.frame(
    X = c(1, 2, 2), Y = c(1, 2, 2), value = c(5, 3, 7),
    name = c("a", "b", "c")
  )
  long <- flow_segment_data(sim_data, disks, "value")
  expect_equal(long$value, c(NA, 5, NA, 7, 5, 7))
  ## facets: the disks are looked up in the panel of each segment
  sim_data$id <- c(1, 1, 2)
  disks$id <- c(1, 2, 2)
  long <- flow_segment_data(sim_data, disks, "value", "id")
  expect_equal(long$id, rep(c(1, 1, 2), each = 2))
  expect_equal(long$value, c(NA, 5, NA, NA, NA, 7))
})

test_that("the flow grob shortens the segments at draw time", {
  withr::local_pdf(NULL, width = 100 / 25.4, height = 100 / 25.4)
  grid::grid.newpage()
  ## native coordinates in [0, 1], as in the panels of ggplot2
  grid::pushViewport(grid::viewport())
  grob <- flow_grob(
    x0 = c(0.1, 0.5), y0 = c(0.5, 0.5), x1 = c(0.9, 0.5), y1 = c(0.5, 0.5),
    r0 = c(0, 0), r1 = c(5, 0), width = c(1, 1), two_way = c(FALSE, FALSE),
    arrow = grid::arrow(length = grid::unit(2, "mm")), gap = 1,
    separation = 0.5, segment_gp = grid::gpar()
  )
  segments <- grid::makeContent(grob)$children[[1]]
  expect_s3_class(segments, "segments")
  expect_equal(
    grid::convertX(segments$x1, "mm", valueOnly = TRUE),
    c(90 - 6.5, NA)
  )
  expect_equal(
    grid::convertWidth(segments$arrow$length, "mm", valueOnly = TRUE),
    ## base length plus 1 mm of head per mm of line width
    c(2 + 1, 0)
  )
  ## exclusion radius around the locations without disk
  grob$exclusion_radius <- 3
  segments <- grid::makeContent(grob)$children[[1]]
  expect_equal(
    grid::convertX(segments$x0, "mm", valueOnly = TRUE),
    c(10 + 3.5, NA)
  )
  grob$exclusion_radius <- 0
  ## without arrowheads
  grob$arrow <- NULL
  segments <- grid::makeContent(grob)$children[[1]]
  expect_null(segments$arrow)
})

test_that("the exclusion radius can be a grid unit", {
  withr::local_pdf(NULL, width = 100 / 25.4, height = 50 / 25.4)
  grid::grid.newpage()
  grid::pushViewport(grid::viewport())
  start_mm <- function(grob) {
    segments <- grid::makeContent(grob)$children[[1]]
    grid::convertX(segments$x0, "mm", valueOnly = TRUE)
  }
  ## no disk at the start: the segment starts at the exclusion radius plus
  ## half the width of the line (0.5 mm)
  grob <- flow_grob(
    x0 = 0.1, y0 = 0.5, x1 = 0.9, y1 = 0.5, r0 = 0, r1 = 0, width = 1,
    two_way = FALSE, arrow = grid::arrow(length = grid::unit(2, "mm")),
    gap = 1, separation = 0.5, segment_gp = grid::gpar(),
    exclusion_radius = 1
  )
  expect_equal(start_mm(grob), 10 + 1 + 0.5)
  ## converted at draw time: 3 % of the smaller side of the panel (50 mm)
  grob$exclusion_radius <- grid::unit(0.03, "snpc")
  expect_equal(start_mm(grob), 10 + 1.5 + 0.5)
  ## or of its width (100 mm) in npc
  grob$exclusion_radius <- grid::unit(0.03, "npc")
  expect_equal(start_mm(grob), 10 + 3 + 0.5)
})

test_that("the flow geom is created once", {
  skip_if_not_installed("ggplot2")
  geom <- flow_geom()
  expect_s3_class(geom, "Geom")
  expect_identical(flow_geom(), geom)
  expect_false(geom$rename_size)
  expect_true("size" %in% geom$aesthetics())
  expect_true(all(c("gap", "separation", "arrow") %in% geom$parameters()))
})

test_that("autoplot.sim maps the ends of the segments to the disks", {
  skip_if_not_installed("ggplot2")
  ## bipartite: disks at the destinations only
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE,
    show_destination = TRUE
  )
  segments <- ggplot2::layer_data(plot, 1)
  starts <- segments[!duplicated(segments$group), ]
  ends <- segments[duplicated(segments$group), ]
  expect_true(all(is.na(starts$size)))
  expect_false(anyNA(ends$size))
  ## the ends use the size scale of the disks, including a custom one
  disks <- ggplot2::layer_data(plot, 2)
  expect_true(all(ends$size >= min(disks$size) & ends$size <= max(disks$size)))
  expect_message(
    plot <- plot + ggplot2::scale_size_continuous(range = c(2, 12)),
    "already present"
  )
  ends <- ggplot2::layer_data(plot, 1)
  ends <- ends[!is.na(ends$size), ]
  expect_true(all(ends$size >= 2 & ends$size <= 12))
  ## no size mapping without disks
  plot <- ggplot2::autoplot(model, with_positions = TRUE)
  expect_null(ggplot2::layer_data(plot, 1)$size)
})
