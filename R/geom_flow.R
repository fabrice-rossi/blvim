## Flows drawn as segments between the disks of the position-based maps
##
## The segments of the position-based flow maps (`sim_autoplot_flow_pos()`)
## stop at the border of the disks drawn at their ends, so that the arrowheads
## remain visible, and the two directions of a two-way flow are drawn side by
## side. The radius of a disk is a length in mm given by the size scale, which
## the user can replace, while the segments are in data coordinates: the
## geometry is therefore computed at draw time, by the makeContent() method of
## a custom grob.
##
## Each segment is given by two rows of the layer data (its start then its
## end) sharing the same `group`, with in `size` the value of the disk drawn at
## each end (`NA` without disk). The values go through the same size scale as
## the disks, so the radii follow any `scale_size_*()` set by the user.
##
## ggplot2 is only suggested: the ggproto object is created on first use.

## cache of the ggproto objects created on first use
ggproto_cache <- new.env(parent = emptyenv())

## conversion factors of ggplot2 (ggplot2::.pt and ggplot2::.stroke): points
## per mm and lwd units (1/96 inch) per mm
flow_pt <- 72.27 / 25.4
flow_stroke <- 96 / 25.4

## growth of the arrowheads with the width of the lines (mm of head per mm of
## line width)
flow_head_growth <- 1

## radius in mm of the disk drawn by ggplot2::geom_point() with the default
## shape (19) for a given size (as mapped by the size scale) and stroke
## (stroke 0.5 by default). The symbol is a circle of radius 0.375 times the
## font size (in big points) drawn with a border of width stroke / 2 mm
flow_point_radius <- function(size, stroke = 0.5) {
  fontsize <- size * flow_pt + stroke * flow_stroke / 2
  0.375 * fontsize * 25.4 / 72 + stroke / 4
}

## width in mm of a line of a given ggplot2 linewidth
flow_line_width <- function(linewidth) {
  linewidth * flow_pt / flow_stroke
}

## geometry of the flow segments, all lengths in mm
##
## - x0, y0, x1, y1: centres of the start and end locations
## - r0, r1: radii of the disks at the start and at the end (0 without disk)
## - width: widths of the lines
## - two_way: TRUE when the reverse segment is drawn too
## - head: lengths of the arrowheads (0 without arrow), n_heads: number of
##   heads of each segment (1 or 2)
## - gap: space between the border of a disk and the visible end of a segment
## - exclusion_radius: radius of the space around each location that the
##   segments do not enter (with or without disk)
## - separation: space between the two directions of a two-way flow, NULL to
##   draw them on top of each other
##
## Two-way segments are shifted to their right by half their width plus half
## the separation. The ends are then moved back to `gap` mm from the border of
## the disk, or to `exclusion_radius` mm from the location when it is further,
## accounting for the round caps and joins of the lines which extend them by
## half their width. The heads take at most half of the remaining
## length (shared between the heads when there are two), and segments with no
## remaining length are not visible.
flow_segments_mm <- function(x0, y0, x1, y1, r0, r1, width, two_way,
                             head, n_heads, gap, separation,
                             exclusion_radius = 0) {
  dx <- x1 - x0
  dy <- y1 - y0
  len <- sqrt(dx^2 + dy^2)
  ux <- ifelse(len > 0, dx / len, 0)
  uy <- ifelse(len > 0, dy / len, 0)
  if (is.null(separation)) {
    offset <- 0
  } else {
    offset <- two_way * (width / 2 + separation / 2)
  }
  ## shift to the right of the direction of the segment
  x0 <- x0 + offset * uy
  y0 <- y0 - offset * ux
  x1 <- x1 + offset * uy
  y1 <- y1 - offset * ux
  ## a shifted segment crosses the circle of radius R around the location at
  ## sqrt(R^2 - offset^2) from the projection of its centre, with R = r + gap
  ## for a disk of radius r, at least exclusion_radius
  cut_end <- function(r) {
    free <- pmax((r > 0) * (r + gap), exclusion_radius)
    (free > 0) * (sqrt(pmax(free^2 - offset^2, 0)) + width / 2)
  }
  cut0 <- cut_end(r0)
  cut1 <- cut_end(r1)
  remaining <- len - cut0 - cut1
  list(
    x0 = x0 + cut0 * ux,
    y0 = y0 + cut0 * uy,
    x1 = x1 - cut1 * ux,
    y1 = y1 - cut1 * uy,
    head = pmax(pmin(head, remaining / (2 * n_heads)), 0),
    visible = len > 0 & remaining > 0
  )
}

## grob of the flow segments: the coordinates are in native units of the panel
## and converted to mm at draw time by makeContent.blvim_flow_grob()
flow_grob <- function(x0, y0, x1, y1, r0, r1, width, two_way, arrow, gap,
                      separation, segment_gp, exclusion_radius = 0) {
  grid::gTree(
    x0 = x0, y0 = y0, x1 = x1, y1 = y1, r0 = r0, r1 = r1,
    width = width, two_way = two_way, arrow = arrow, gap = gap,
    separation = separation, exclusion_radius = exclusion_radius,
    segment_gp = segment_gp,
    name = grid::grobName(prefix = "blvim_flow"),
    cl = "blvim_flow_grob"
  )
}

#' @exportS3Method grid::makeContent
makeContent.blvim_flow_grob <- function(x) {
  to_mm_x <- function(v) {
    grid::convertX(grid::unit(v, "native"), "mm", valueOnly = TRUE)
  }
  to_mm_y <- function(v) {
    grid::convertY(grid::unit(v, "native"), "mm", valueOnly = TRUE)
  }
  n <- length(x$x0)
  arrow <- x$arrow
  if (is.null(arrow)) {
    head <- rep(0, n)
    n_heads <- rep(1, n)
  } else {
    base <- grid::convertWidth(arrow$length, "mm", valueOnly = TRUE)
    head <- rep_len(base, n) + flow_head_growth * x$width
    ## ends: 1 = "first", 2 = "last", 3 = "both"
    n_heads <- ifelse(rep_len(arrow$ends, n) == 3L, 2, 1)
  }
  geometry <- flow_segments_mm(
    to_mm_x(x$x0), to_mm_y(x$y0), to_mm_x(x$x1), to_mm_y(x$y1),
    x$r0, x$r1, x$width, x$two_way, head, n_heads, x$gap, x$separation,
    x$exclusion_radius
  )
  ## hidden segments get missing coordinates (not drawn by grid), which keeps
  ## the graphical parameters aligned with the segments
  hidden <- !geometry$visible
  for (coord in c("x0", "y0", "x1", "y1")) {
    geometry[[coord]][hidden] <- NA
  }
  if (!is.null(arrow)) {
    arrow$length <- grid::unit(geometry$head, "mm")
  }
  segments <- grid::segmentsGrob(
    x0 = grid::unit(geometry$x0, "mm"),
    y0 = grid::unit(geometry$y0, "mm"),
    x1 = grid::unit(geometry$x1, "mm"),
    y1 = grid::unit(geometry$y1, "mm"),
    arrow = arrow,
    gp = x$segment_gp
  )
  grid::setChildren(x, grid::gList(segments))
}

## draw_panel method of the flow geom: each group of the data is a segment, its
## first row being the start and its last row the end (the dotted parameter
## names are those of ggplot2)
# nolint start: object_name_linter.
flow_draw_panel <- function(self, data, panel_params, coord, arrow = NULL,
                            arrow.fill = NULL, lineend = "butt",
                            linejoin = "round", gap = 0.75,
                            separation = 0.5, exclusion_radius = 1.5,
                            na.rm = FALSE) {
  data <- data[order(data$group), , drop = FALSE]
  first <- !duplicated(data$group)
  last <- !duplicated(data$group, fromLast = TRUE)
  ## groups reduced to a single row (e.g. by missing values) are dropped
  start <- which(first & !last)
  end <- which(last & !first)
  if (length(start) == 0) {
    return(grid::nullGrob())
  }
  key0 <- paste(data$x[start], data$y[start])
  key1 <- paste(data$x[end], data$y[end])
  two_way <- paste(key0, key1) %in% paste(key1, key0)
  coords <- coord$transform(data, panel_params)
  disk_radius <- function(idx) {
    size <- data$size[idx]
    if (is.null(size)) {
      rep(0, length(idx))
    } else {
      ifelse(is.na(size), 0, flow_point_radius(size))
    }
  }
  segment_data <- coords[start, , drop = FALSE]
  colour <- segment_data$colour
  fill <- if (is.null(arrow.fill)) colour else arrow.fill
  flow_grob(
    x0 = coords$x[start], y0 = coords$y[start],
    x1 = coords$x[end], y1 = coords$y[end],
    r0 = disk_radius(start), r1 = disk_radius(end),
    width = flow_line_width(segment_data$linewidth),
    two_way = two_way,
    arrow = arrow,
    gap = gap,
    separation = separation,
    exclusion_radius = exclusion_radius,
    segment_gp = grid::gpar(
      col = ggplot2::alpha(colour, segment_data$alpha),
      fill = ggplot2::alpha(fill, segment_data$alpha),
      lwd = segment_data$linewidth * flow_pt,
      lty = segment_data$linetype,
      lineend = lineend,
      linejoin = linejoin
    )
  )
}

## the flow geom, created on first use
flow_geom <- function() {
  if (is.null(ggproto_cache$flow_geom)) {
    ggproto_cache$flow_geom <- ggplot2::ggproto("GeomBlvimFlow", ggplot2::Geom,
      required_aes = c("x", "y"),
      non_missing_aes = c("linetype", "linewidth"),
      optional_aes = "size",
      default_aes = ggplot2::GeomSegment$default_aes,
      ## size is the size of the disks, not the width of the lines
      rename_size = FALSE,
      draw_key = ggplot2::draw_key_path,
      draw_panel = flow_draw_panel
    )
  }
  ggproto_cache$flow_geom
}
# nolint end

## layer of flow segments (same interface as ggplot2::geom_segment(), plus
## gap, separation and exclusion_radius, see flow_segments_mm())
# nolint start: object_name_linter.
geom_flow <- function(mapping = NULL, data = NULL, stat = "identity",
                      position = "identity", ..., arrow = NULL,
                      arrow.fill = NULL, lineend = "butt",
                      linejoin = "round", gap = 0.75, separation = 0.5,
                      exclusion_radius = 1.5, na.rm = FALSE, show.legend = NA,
                      inherit.aes = TRUE) {
  ggplot2::layer(
    data = data,
    mapping = mapping,
    stat = stat,
    geom = flow_geom(),
    position = position,
    show.legend = show.legend,
    inherit.aes = inherit.aes,
    params = c(
      list(
        arrow = arrow, arrow.fill = arrow.fill, lineend = lineend,
        linejoin = linejoin, gap = gap, separation = separation,
        exclusion_radius = exclusion_radius, na.rm = na.rm
      ),
      list(...)
    )
  )
}
# nolint end

## layer data of the flow segments: two rows per segment of sim_data (start,
## given by the first two columns, then end, given by xend and yend, see
## individual_flows_df()), linked by a ".segment" column, keeping the "flow"
## column and the
## facet_var column (if any). When disks is not NULL, the size_name column
## gives the value of the largest disk drawn at each end (NA without disk):
## disks is a data frame whose first two columns are the positions of the
## disks, and the size_name column their values (plus the facet_var column
## when facet_var is not NULL)
flow_segment_data <- function(sim_data, disks = NULL, size_name = NULL,
                              facet_var = NULL) {
  coord_names <- names(sim_data)[1:2]
  n <- nrow(sim_data)
  long <- data.frame(
    c(sim_data[[1]], sim_data[["xend"]]),
    c(sim_data[[2]], sim_data[["yend"]])
  )
  names(long) <- coord_names
  long$flow <- rep(sim_data$flow, 2)
  long$.segment <- rep(seq_len(n), 2)
  if (!is.null(facet_var)) {
    long[[facet_var]] <- rep(sim_data[[facet_var]], 2)
  }
  if (!is.null(disks)) {
    disk_key <- function(df) {
      key <- paste(df[[1]], df[[2]])
      if (!is.null(facet_var)) {
        key <- paste(key, df[[facet_var]], sep = "\r")
      }
      key
    }
    values <- tapply(disks[[size_name]], disk_key(disks), max)
    long[[size_name]] <- as.vector(values[disk_key(long)])
  }
  long <- long[order(long$.segment), , drop = FALSE]
  rownames(long) <- NULL
  long
}
