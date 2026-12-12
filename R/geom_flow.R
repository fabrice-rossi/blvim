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

## Cache of the ggproto objects created on first use. This is one of the two
## global variables of the package (with `thread_control`, see R/threads.R):
## ggplot2 is only suggested, so that the ggproto objects cannot be created
## when the package is built, and the cache avoids creating a new ggproto
## class at each plot.
ggproto_cache <- new.env(parent = emptyenv())

#' Default aesthetics with the ink of the theme
#'
#' Adds to default aesthetics of a geom an `ink` aesthetic, which is not drawn
#' but gives the ink of the theme of the plot (`ggplot2::from_theme()`, black
#' before ggplot2 4) to the modifiers of the aesthetics evaluated after the
#' scales: see `ink_colour()`.
#'
#' @param default_aes the default aesthetics of a geom
#' @returns `default_aes` with the `ink` aesthetic
#' @noRd
ink_default_aes <- function(default_aes) {
  ink <- if (exists("from_theme", envir = asNamespace("ggplot2"))) {
    ggplot2::aes(ink = ggplot2::from_theme(ink))
  } else {
    ggplot2::aes(ink = "black")
  }
  default_aes$ink <- ink$ink
  default_aes
}

#' Geom with the ink of the theme
#'
#' Subclass of `ggplot2::GeomTile` or `ggplot2::GeomPoint` whose default
#' aesthetics include the ink of the theme (see `ink_default_aes()`), created
#' on first use and then kept in `ggproto_cache`.
#'
#' @param geom `"tile"` or `"point"`
#' @returns the ggproto object
#' @noRd
ink_geom <- function(geom = c("tile", "point")) {
  geom <- rlang::arg_match(geom)
  name <- paste0("ink_", geom)
  if (is.null(ggproto_cache[[name]])) {
    parent <- switch(geom,
      tile = ggplot2::GeomTile,
      point = ggplot2::GeomPoint
    )
    ggproto_cache[[name]] <- ggplot2::ggproto(
      switch(geom, tile = "GeomBlvimInkTile", point = "GeomBlvimInkPoint"),
      parent,
      default_aes = ink_default_aes(parent$default_aes)
    )
  }
  ggproto_cache[[name]]
}

#' Colour aesthetic that defaults to the ink of the theme
#'
#' Maps `colour` to `value`, then replaces after the scales the missing
#' colours (a scale value `NA`) by the ink of the theme, given by the `ink`
#' aesthetic of the geom (see `ink_default_aes()`). The colour then follows
#' the theme of the plot, including a theme added after the plot is built.
#'
#' @param value the mapped value, as in `ggplot2::aes()`
#' @returns the quosure of the `colour` aesthetic, for an aesthetic mapping
#' @noRd
ink_colour <- function(value) {
  value <- rlang::enquo(value)
  ggplot2::aes(colour = ggplot2::stage(!!value,
    after_scale = ifelse(is.na(.data$colour), .data$ink, .data$colour)
  ))$colour
}

#' Radius in mm of a disk drawn by `ggplot2::geom_point()`
#'
#' Computes the radius in mm of the disk drawn by `ggplot2::geom_point()` with
#' the default shape (19) or with shape 21 (used by `disk_layer()`), which is
#' the same circle with a separate fill, for a given size (as mapped by the
#' size scale) and stroke (stroke 0.5 by default). The symbol is a circle of
#' radius 0.375 times the font size (in big points) drawn with a border of
#' width stroke / 2 mm, half of which lies outside the circle.
#'
#' @param size sizes of the points, as mapped by the size scale (`size`
#'   aesthetic of ggplot2)
#' @param stroke width of the border of the points (`stroke` aesthetic of
#'   ggplot2, 0.5 by default)
#' @returns a numeric vector of the radii of the disks in mm, including the
#'   outer half of their border
#' @noRd
flow_point_radius <- function(size, stroke = 0.5) {
  fontsize <- size * ggplot2::.pt + stroke * ggplot2::.stroke / 2
  0.375 * fontsize * 25.4 / 72 + stroke / 4
}

#' Width in mm of a line of a given ggplot2 linewidth
#'
#' A line of ggplot2 linewidth `linewidth` is drawn with
#' `lwd = linewidth * .pt` in lwd units (1/96 inch), hence a width of
#' `linewidth * .pt / .stroke` mm (`ggplot2::.pt` points per mm and
#' `ggplot2::.stroke` lwd units per mm).
#'
#' @param linewidth ggplot2 linewidths (`linewidth` aesthetic)
#' @returns a numeric vector of the widths of the lines in mm
#' @noRd
flow_line_width <- function(linewidth) {
  linewidth * ggplot2::.pt / ggplot2::.stroke
}

#' Geometry of the flow segments
#'
#' Computes the visible part of the flow segments and the lengths of their
#' arrowheads, all lengths being in mm.
#'
#' Two-way segments are shifted to their right (with respect to their
#' direction) by half their width plus half the separation. The ends are then
#' moved back to `gap` mm from the border of the disk, or to
#' `exclusion_radius` mm from the location when it is further, accounting for
#' the round caps and joins of the lines which extend them by half their
#' width (an end with neither disk nor exclusion radius is not moved). The
#' heads take at most half of the remaining length (shared between the heads
#' when there are two), and segments with no remaining length are not visible.
#'
#' @param x0,y0,x1,y1 centres of the start and end locations
#' @param r0,r1 radii of the disks at the start and at the end (0 without
#'   disk)
#' @param width widths of the lines
#' @param two_way `TRUE` when the reverse segment is drawn too
#' @param head lengths of the arrowheads (0 without arrow)
#' @param n_heads number of heads of each segment (1 or 2)
#' @param gap space between the border of a disk and the visible end of a
#'   segment
#' @param separation space between the two directions of a two-way flow,
#'   `NULL` to draw them on top of each other
#' @param exclusion_radius radius of the space around each location that the
#'   segments do not enter (with or without disk), 0 by default
#' @returns a list with `x0`, `y0`, `x1` and `y1`, the coordinates of the
#'   visible ends of the segments, `head`, the lengths of the arrowheads
#'   reduced to fit in the segments, and `visible`, a logical vector, `FALSE`
#'   for the segments of zero length or with no remaining length
#' @noRd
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

#' Grob of the flow segments
#'
#' Creates the grob of the flow segments: the coordinates are in native units
#' of the panel and converted to mm at draw time by
#' `makeContent.blvim_flow_grob()`, which computes the geometry of the
#' segments with `flow_segments_mm()`.
#'
#' @param x0,y0,x1,y1 coordinates of the start and end locations of the
#'   segments, in native units of the panel
#' @param r0,r1 radii in mm of the disks at the start and at the end (0
#'   without disk)
#' @param width widths of the lines in mm
#' @param two_way `TRUE` when the reverse segment is drawn too
#' @param arrow specification of the arrowheads (`grid::arrow()`), whose
#'   length is the one of the heads of the thinnest lines (the heads grow with
#'   the width of the lines), or `NULL` for no arrowhead
#' @param gap,separation lengths in mm, see `flow_segments_mm()`
#' @param exclusion_radius radius of the space around each location that the
#'   segments do not enter, see `flow_segments_mm()`: a length in mm or a
#'   grid unit (e.g. `grid::unit(0.03, "snpc")`), converted to mm at draw
#'   time
#' @param segment_gp graphical parameters of the segments (`grid::gpar()`)
#' @returns a `grid::gTree()` of class `blvim_flow_grob`, without children,
#'   that stores all the arguments: its segments are created at draw time
#' @noRd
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
    ## growth of the arrowheads with the width of the lines (mm of head per mm
    ## of line width)
    head_growth <- 1
    head <- rep_len(base, n) + head_growth * x$width
    ## ends: 1 = "first", 2 = "last", 3 = "both"
    n_heads <- ifelse(rep_len(arrow$ends, n) == 3L, 2, 1)
  }
  exclusion_radius <- x$exclusion_radius
  if (grid::is.unit(exclusion_radius)) {
    ## e.g. relative to the panel
    exclusion_radius <- grid::convertWidth(
      exclusion_radius, "mm",
      valueOnly = TRUE
    )
  }
  geometry <- flow_segments_mm(
    to_mm_x(x$x0), to_mm_y(x$y0), to_mm_x(x$x1), to_mm_y(x$y1),
    x$r0, x$r1, x$width, x$two_way, head, n_heads, x$gap, x$separation,
    exclusion_radius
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

#' Draw the flow segments of a panel
#'
#' `draw_panel` method of the flow geom: each group of the data is a segment,
#' its first row being the start and its last row the end (the dotted
#' parameter names are those of ggplot2). Groups reduced to a single row are
#' dropped, and a segment is two-way when the reverse segment is in the same
#' panel.
#'
#' @param self the flow geom (ggproto object)
#' @param data layer data of the panel, with the `x`, `y` and `group` columns,
#'   the aesthetics of the segments (`colour`, `linewidth`, `linetype` and
#'   `alpha`, taken from their start rows) and the optional `size` column, the
#'   size of the disk drawn at each end as mapped by the size scale (`NA`
#'   without disk)
#' @param panel_params parameters of the panel, computed by the coordinate
#'   system
#' @param coord coordinate system of the plot, used to transform the data into
#'   native units of the panel
#' @param arrow specification of the arrowheads of the thinnest lines
#'   (`ggplot2::arrow()`), or `NULL` for no arrowhead
#' @param arrow.fill fill colour of the closed arrowheads, `NULL` to use the
#'   colour of the lines
#' @param lineend,linejoin line end and line join styles of the segments
#' @param gap,separation lengths in mm, see `flow_segments_mm()`
#' @param exclusion_radius length in mm or grid unit, see `flow_grob()`
#' @param na.rm whether missing values are removed silently: they are handled
#'   by ggplot2 before drawing, so this parameter is not used here
#' @returns a flow grob (see `flow_grob()`), or a null grob when the panel has
#'   no segment
#' @noRd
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
      lwd = segment_data$linewidth * ggplot2::.pt,
      lty = segment_data$linetype,
      lineend = lineend,
      linejoin = linejoin
    )
  )
}

#' Flow geom, created on first use
#'
#' Returns the flow geom, created on first use (ggplot2 being only suggested)
#' and then kept in `ggproto_cache`. Its `size` aesthetic is the size of the
#' disks drawn at the ends of the segments, not the width of the lines, and
#' its `ink` aesthetic is the ink of the theme (see `ink_default_aes()`).
#'
#' @returns the ggproto object `GeomBlvimFlow`, a subclass of `ggplot2::Geom`
#' @noRd
flow_geom <- function() {
  if (is.null(ggproto_cache$flow_geom)) {
    ggproto_cache$flow_geom <- ggplot2::ggproto("GeomBlvimFlow", ggplot2::Geom,
      required_aes = c("x", "y"),
      non_missing_aes = c("linetype", "linewidth"),
      optional_aes = "size",
      default_aes = ink_default_aes(ggplot2::GeomSegment$default_aes),
      ## size is the size of the disks, not the width of the lines
      rename_size = FALSE,
      draw_key = ggplot2::draw_key_path,
      draw_panel = flow_draw_panel
    )
  }
  ggproto_cache$flow_geom
}
# nolint end

#' Layer of flow segments
#'
#' Creates a layer of flow segments, with the same interface as
#' `ggplot2::geom_segment()`, plus `gap`, `separation` and
#' `exclusion_radius`, see `flow_segments_mm()`. Unlike
#' `ggplot2::geom_segment()`, each segment is given by two rows of the data
#' (its start then its end) sharing the same `group`, see
#' `flow_segment_data()`.
#'
#' @param mapping,data,stat,position,show.legend,inherit.aes as in
#'   `ggplot2::geom_segment()`
#' @param ... other parameters of the layer, e.g. fixed aesthetics such as
#'   `colour` or `alpha`
#' @param arrow specification of the arrowheads of the thinnest lines
#'   (`ggplot2::arrow()`), or `NULL` (default) for no arrowhead
#' @param arrow.fill fill colour of the closed arrowheads, `NULL` (default) to
#'   use the colour of the lines
#' @param lineend,linejoin line end and line join styles of the segments
#' @param gap space in mm between the border of a disk and the visible end of
#'   a segment (0.75 by default)
#' @param separation space in mm between the two directions of a two-way flow
#'   (0.5 by default), `NULL` to draw them on top of each other
#' @param exclusion_radius radius of the space around each location that the
#'   segments do not enter: a length in mm (1.5 by default) or a grid unit
#'   (e.g. `grid::unit(0.03, "snpc")`, relative to the smaller side of the
#'   panel)
#' @param na.rm if `FALSE` (default), missing values are removed with a
#'   warning, if `TRUE`, they are removed silently
#' @returns a ggplot2 layer
#' @noRd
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

#' Layer data of the flow segments
#'
#' Turns the individual flows of `sim_data` into the layer data of
#' `geom_flow()`: two rows per segment of `sim_data` (start, given by the
#' first two columns, then end, given by `xend` and `yend`, see
#' `individual_flows_df()`), linked by a `.segment` column, keeping the `flow`
#' column, the `facet_var` column (if any) and the `.flow_colour` column (if
#' any, the values of `flow_colour_by`, see `add_flow_colour()`). When `disks` is not `NULL`, the
#' `size_name` column gives the value of the largest disk drawn at each end
#' (`NA` without disk).
#'
#' @param sim_data data frame of the individual flows with positions (see
#'   `individual_flows_df()`)
#' @param disks `NULL` (default) or a data frame whose first two columns are
#'   the positions of the disks, and the `size_name` column their values (plus
#'   the `facet_var` column when `facet_var` is not `NULL`)
#' @param size_name name of the column of `disks` that contains the values of
#'   the disks, also used for the column of the result
#' @param facet_var name of the facet column of `sim_data` (and of `disks`),
#'   `NULL` (default) without facets: the disks are matched to the ends of the
#'   segments within each facet
#' @returns a data frame with two rows per segment, its start followed by its
#'   end, and the columns: the coordinates (named as the first two columns of
#'   `sim_data`), `flow`, `.segment` (the index of the segment), the
#'   `facet_var` column (if any), the `.flow_colour` column (if any) and the
#'   `size_name` column (if `disks` is not `NULL`)
#' @noRd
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
  if (!is.null(sim_data[[".flow_colour"]])) {
    long$.flow_colour <- rep(sim_data$.flow_colour, 2)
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
