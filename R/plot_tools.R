## tools for graphical representations

#' Turn a collection of values into a collection of intervals
#'
#' If the sorted unique values in `x` are a, b, c, the bounds of the
#' intervals are x_0, (a+b)/2, (b+c)/2, x_1 with x_0=a-(b-a)/2 and
#' x_1=c+(c-b)/2. When `x` contains a single unique value a, its interval
#' goes from a-|a|/2 to a+|a|/2.
#'
#' @param x a numeric vector, possibly with repeated values
#' @param inverse if `TRUE`, the intervals are computed for `1 / x` instead of
#'   `x` (`FALSE` by default)
#' @returns a list with `min` and `max`, the lower and upper bounds of the
#'   interval of each element of `x` (or of `1 / x`), two vectors of the same
#'   length as `x`
#' @noRd
to_rect <- function(x, inverse = FALSE) {
  if (inverse) {
    x <- 1 / x
  }
  xu <- sort(unique(x))
  xi <- match(x, xu)
  if (length(xu) == 1) {
    delta <- abs(xu) * 0.5
    list(min = rep(xu - delta, length(x)), max = rep(xu + delta, length(x)))
  } else {
    xcenter <- (xu[-length(xu)] + xu[2:length(xu)]) / 2
    xmin <- c(2 * xu[1] - xcenter[1], xcenter)
    xmax <- c(xcenter, 2 * xu[length(xu)] - xcenter[length(xcenter)])
    list(min = xmin[xi], max = xmax[xi])
  }
}

#' Is ggrepel installed?
#'
#' This function is introduced only to ease mocking in tests.
#'
#' @returns `TRUE` when the ggrepel package is installed
#' @noRd
has_ggrepel <- function() {
  rlang::is_installed("ggrepel")
}

#' Vertical names on the horizontal axis when needed
#'
#' Displays the names vertically on the horizontal axis when they would
#' overlap if displayed horizontally (estimated from the number and the length
#' of the names: they are rotated when the number of names times the length of
#' the longest one exceeds `max_chars`).
#'
#' @param labels the names displayed on the horizontal axis (converted to
#'   character)
#' @param max_chars maximal number of names times the length of the longest
#'   one for a horizontal display (60 by default)
#' @returns a ggplot2 theme that displays the texts of the horizontal axis
#'   vertically, or `NULL` when the names can be displayed horizontally
#' @noRd
rotate_x_names <- function(labels, max_chars = 60) {
  labels <- as.character(labels)
  if (length(labels) * max(nchar(labels), 0L) > max_chars) {
    ggplot2::theme(axis.text.x = ggplot2::element_text(
      angle = 90, hjust = 1, vjust = 0.5
    ))
  } else {
    NULL
  }
}

#' Transformation argument of the continuous scales of ggplot2
#'
#' Builds the transformation argument of the continuous scales of ggplot2,
#' named `transform` since ggplot2 3.5.0 (`trans` before ggplot2 3.5.0).
#'
#' @param transform a transformation, given by name or as a transformation
#'   object of the scales package
#' @returns a list with a single element, `transform`, named `transform` or
#'   `trans` according to the installed version of ggplot2, to be added to the
#'   arguments of a scale function called with `do.call()`
#' @noRd
transform_arg <- function(transform) {
  if (rlang::is_installed("ggplot2", version = "3.5.0")) {
    list(transform = transform)
  } else {
    list(trans = transform)
  }
}

#' Test whether a transformation is the identity
#'
#' Returns `TRUE` for the identity transformation, given by name or as a
#' transformation object of the scales package.
#'
#' @param transform a transformation, given by name or as a transformation
#'   object of the scales package
#' @returns `TRUE` if `transform` is the identity transformation, `FALSE`
#'   otherwise
#' @noRd
is_identity_transform <- function(transform) {
  if (is.character(transform)) {
    identical(transform, "identity")
  } else {
    identical(transform$name, "identity")
  }
}

#' Linewidth scale for flows represented by segments
#'
#' Builds the linewidth scale for flows represented by segments, with the
#' transformation `flow_transform` and the range of widths `flow_linewidth`:
#' by default, the smallest flows vanish (widths from 0 to 1.5), except for
#' the nodal and main flows which are all significant (widths from 0.25 to
#' 1.5).
#'
#' @param flows type of the individual flows, `"full"`, `"nodal"` or
#'   `"main"`
#' @param flow_transform transformation of the scale, given by name or as a
#'   transformation object of the scales package (`"identity"` by default)
#' @param flow_linewidth range of the widths of the lines, two non negative
#'   values, or `NULL` (default) for the default range of `flows`
#' @returns a continuous linewidth scale of ggplot2
#'   (`ggplot2::scale_linewidth_continuous()`)
#' @noRd
flow_linewidth_scale <- function(flows, flow_transform = "identity",
                                 flow_linewidth = NULL) {
  if (!is.null(flow_linewidth)) {
    linewidth_range <- flow_linewidth
  } else if (flows %in% c("nodal", "main")) {
    linewidth_range <- c(0.25, 1.5)
  } else {
    linewidth_range <- c(0, 1.5)
  }
  do.call(
    ggplot2::scale_linewidth_continuous,
    c(list(range = linewidth_range), transform_arg(flow_transform))
  )
}

#' Linewidth scale of the shares of the nodal or main flows of a collection
#'
#' Builds the linewidth scale of the arrows of the maps of the shares of the
#' models of a collection in which each flow is nodal or main: the scale goes
#' from 0 to 1, so that the maps of different collections can be compared,
#' and all the drawn shares are visible (widths from 0.25 to 1.5 by default).
#'
#' @param flow_linewidth range of the widths of the lines, two non negative
#'   values, or `NULL` (default) for `c(0.25, 1.5)`
#' @returns a continuous linewidth scale of ggplot2
#'   (`ggplot2::scale_linewidth_continuous()`)
#' @noRd
share_linewidth_scale <- function(flow_linewidth = NULL) {
  if (is.null(flow_linewidth)) {
    flow_linewidth <- c(0.25, 1.5)
  }
  ggplot2::scale_linewidth_continuous("share",
    range = flow_linewidth, limits = c(0, 1),
    breaks = c(0.25, 0.5, 0.75, 1)
  )
}

#' Fill scale for flows represented by a matrix
#'
#' Builds the fill scale for flows represented by a matrix, with the
#' transformation `flow_transform`. For the identity transformation, the
#' function returns `NULL`, to keep the default scale of ggplot2.
#'
#' @param flow_transform transformation of the scale, given by name or as a
#'   transformation object of the scales package (`"identity"` by default)
#' @returns `NULL` for the identity transformation, otherwise a continuous
#'   fill scale of ggplot2 (`ggplot2::scale_fill_continuous()`) with this
#'   transformation
#' @noRd
flow_fill_scale <- function(flow_transform = "identity") {
  if (is_identity_transform(flow_transform)) {
    NULL
  } else {
    do.call(ggplot2::scale_fill_continuous, transform_arg(flow_transform))
  }
}

#' Limits of a map
#'
#' Position scales with the limits of a map, which keep the values outside
#' the limits (instead of the default censoring of ggplot2): the elements of
#' the map are within the limits, but the layers of a background (see
#' `add_background()`) can extend beyond them, and are clipped by the panel
#' instead of being removed.
#'
#' @param ranges list with the ranges `x` and `y` of the map
#' @returns a list of two continuous position scales
#' @noRd
map_limits <- function(ranges) {
  keep <- function(x, range) x
  list(
    ggplot2::scale_x_continuous(limits = ranges$x, oob = keep),
    ggplot2::scale_y_continuous(limits = ranges$y, oob = keep)
  )
}

#' Axes of the matrices of the flows
#'
#' Builds the axes of the matrix representations of a model or of a
#' collection, with the origins in rows and the destinations in columns: the
#' layers place each pair at `x = destination_idx` and `y = origin_idx`, on
#' discrete scales whose limits put the first origin at the top (for numeric
#' coordinates, the layers use `y = n + 1 - origin_idx`, where `n` is the
#' number of origins). With `fixed = TRUE`, the cells are square
#' (`ggplot2::coord_fixed()`). With names, the axes are labelled by the names
#' of the locations (vertical names of the destinations when they would
#' overlap), otherwise they have neither ticks nor labels.
#'
#' Without names, the matrices of the single models (`fixed = FALSE`) keep
#' the default breaks of the discrete scales, which give the same grid lines
#' as the breaks of the locations, drawn from the top.
#'
#' @param x a spatial interaction model or a collection of models
#' @param with_names if `TRUE`, the axes are labelled by the names of the
#'   locations (their indexes without names)
#' @param dims the numbers of origins and of destinations
#' @param fixed if `TRUE` (default), the cells are square
#' @returns a list of ggplot2 components, to add to a plot
#' @noRd
matrix_axes <- function(x, with_names, dims = dim(costs(x)), fixed = TRUE) {
  x_pos <- seq_len(dims[2])
  y_pos <- seq_len(dims[1])
  x_labels <- as.character(x_pos)
  y_labels <- as.character(y_pos)
  if (with_names) {
    x_labels <- location_labels(destination_names(x), dims[2])
    y_labels <- location_labels(origin_names(x), dims[1])
  } else if (!fixed) {
    y_pos <- ggplot2::waiver()
    y_labels <- ggplot2::waiver()
  }
  axes <- list(
    ggplot2::scale_x_discrete("destination",
      breaks = x_pos,
      labels = x_labels,
      limits = as.character(x_pos)
    ),
    ggplot2::scale_y_discrete("origin",
      breaks = y_pos,
      labels = y_labels,
      limits = rev(as.character(seq_len(dims[1])))
    ),
    if (fixed) ggplot2::coord_fixed()
  )
  if (with_names) {
    c(axes, list(rotate_x_names(x_labels)))
  } else {
    c(axes, list(ggplot2::theme(
      axis.ticks = ggplot2::element_blank(),
      axis.text = ggplot2::element_blank()
    )))
  }
}

#' Names and limits of a map
#'
#' Finishes a map: replaces it by its version with the names of the
#' locations (see `sim_autoplot_add_names()`), if any, and sets its limits to
#' the ranges of the locations, extended by the names without ggrepel,
#' unless `adjust_limits` is `TRUE`.
#'
#' @param plot a ggplot object, a map
#' @param ranges list with the ranges `x` and `y` of the locations of the map
#' @param adjust_limits if `FALSE`, the limits of the map are set to the
#'   ranges, if `TRUE`, they are left to ggplot2
#' @param named `NULL` (default) for a map without names, otherwise the result
#'   of `sim_autoplot_add_names()` applied to `plot` and `ranges`
#' @returns the map, with its names and its limits
#' @noRd
finish_map <- function(plot, ranges, adjust_limits, named = NULL) {
  if (!is.null(named)) {
    plot <- named$plot
    ranges <- named$ranges
  }
  if (adjust_limits) {
    plot
  } else {
    plot + map_limits(ranges)
  }
}

#' Coordinates of the ends of the individual flows
#'
#' @param positions the positions of the locations, a list with `origin` and
#'   `destination` matrices (see [location_positions()])
#' @param sim_data data frame with `origin_idx` and `destination_idx` columns
#' @returns `sim_data` preceded by the coordinates of the origins (named after
#'   the columns of their positions, `"x"` and `"y"` by default) and of the
#'   destinations (`xend` and `yend`)
#' @noRd
segment_coordinates <- function(positions, sim_data) {
  op <- positions[["origin"]]
  dp <- positions[["destination"]]
  coordinates <- data.frame(
    op[sim_data$origin_idx, 1], op[sim_data$origin_idx, 2],
    xend = dp[sim_data$destination_idx, 1],
    yend = dp[sim_data$destination_idx, 2]
  )
  coordinate_names <- colnames(op)
  if (is.null(coordinate_names)) {
    coordinate_names <- c("x", "y")
  }
  names(coordinates)[1:2] <- coordinate_names[1:2]
  cbind(coordinates, sim_data)
}

#' Ranges of the positions of all the locations
#'
#' @param positions the positions of the locations, a list with `origin` and
#'   `destination` matrices (see [location_positions()])
#' @returns a list with the ranges `x` and `y` of the positions of the
#'   origins and of the destinations
#' @noRd
location_ranges <- function(positions) {
  op <- positions[["origin"]]
  dp <- positions[["destination"]]
  list(x = range(dp[, 1], op[, 1]), y = range(dp[, 2], op[, 2]))
}

#' Remove the zero length segments of a flow map
#'
#' @param sim_data data frame of the segments, see `segment_coordinates()`
#' @returns `sim_data` without the segments whose ends have the same
#'   coordinates (the flows of the locations to themselves in non bipartite
#'   models)
#' @noRd
drop_self_segments <- function(sim_data) {
  self <- sim_data[[1]] == sim_data$xend & sim_data[[2]] == sim_data$yend
  sim_data[!self, , drop = FALSE]
}

#' Aesthetic mapping of the segments of the flow maps
#'
#' @param sim_data data frame of the segments, whose first two columns are
#'   the coordinates of their origins, see `segment_coordinates()`
#' @returns the mapping of the coordinates, of the segments (`group`, see
#'   `flow_segment_data()`) and of their widths (`linewidth`, the `flow`
#'   column)
#' @noRd
segment_mapping <- function(sim_data) {
  coordinate_names <- names(sim_data)[1:2]
  ggplot2::aes(
    x = .data[[coordinate_names[1]]],
    y = .data[[coordinate_names[2]]],
    group = .data[[".segment"]],
    linewidth = .data[["flow"]]
  )
}

#' Default parameters of the arrows of the flow maps
#'
#' @param segment_parameters list of the parameters of the segments (see
#'   `geom_flow()`)
#' @returns `segment_parameters` completed with the default `arrow` (heads of
#'   1.5 mm for the thinnest lines, which grow with the line width),
#'   `lineend` and `linejoin` (both `"round"`), when they are not given, and
#'   without the deprecated `colour` (or `color`) of `...`, which the calling
#'   function replaces (see `dots_colour()`)
#' @noRd
default_segment_parameters <- function(segment_parameters) {
  if (!rlang::has_name(segment_parameters, "arrow")) {
    ## heads of the thinnest lines, they grow with the line width
    segment_parameters$arrow <-
      ggplot2::arrow(length = ggplot2::unit(1.5, "mm"))
  }
  if (!rlang::has_name(segment_parameters, "lineend")) {
    segment_parameters$lineend <- "round"
  }
  if (!rlang::has_name(segment_parameters, "linejoin")) {
    segment_parameters$linejoin <- "round"
  }
  segment_parameters$colour <- NULL
  segment_parameters$color <- NULL
  segment_parameters
}

#' Validate the background of a map
#'
#' Validates the `background` argument of the maps: `NULL`, a ggplot2 layer
#' or a list of layers (possibly nested). The coordinate systems of the list
#' are accepted too, as `ggplot2::geom_sf()` returns a layer and a default
#' `ggplot2::coord_sf()`. The function warns when a background is given to a
#' figure that is not a map.
#'
#' @param background the background, see `autoplot.sim()`
#' @param used `TRUE` when the figure is a map
#' @param reason the condition under which the figure is a map, for the
#'   warning (cli markup)
#' @param call caller environment for proper error reporting
#' @returns `NULL` when there is no background or when it is not used,
#'   otherwise the flat list of its components (layers and coordinate
#'   systems)
#' @noRd
check_background <- function(background, used,
                             reason = "for the maps, with
{.code with_positions = TRUE}",
                             call = rlang::caller_env()) {
  if (is.null(background)) {
    return(NULL)
  }
  components <- flatten_background(background)
  is_layer <- vapply(components, inherits, logical(1), what = "Layer")
  is_coord <- vapply(components, inherits, logical(1), what = "Coord")
  if (!any(is_layer) || !all(is_layer | is_coord)) {
    cli::cli_abort(
      c("{.arg background} must be a ggplot2 layer or a list of layers",
        "x" = "{.arg background} is {.obj_type_friendly {background}}.",
        "i" = "For instance {.code geom_sf(data = borders)} or
{.code annotate(\"rect\", ...)}."
      ),
      call = call
    )
  }
  if (!used) {
    warn_unused_args(
      given = c(background = TRUE), used = c(background = FALSE),
      reasons = c(background = reason), call = call
    )
    return(NULL)
  }
  components
}

#' Flatten a background into a list of ggplot2 components
#'
#' @param background a ggplot2 object or a (nested) list of such objects
#' @returns a flat list of the objects; the elements of `background` that are
#'   neither lists nor ggproto objects are kept as is (for the validation)
#' @noRd
flatten_background <- function(background) {
  if (is.list(background) && !inherits(background, "ggproto")) {
    do.call(c, c(list(list()), lapply(background, flatten_background)))
  } else {
    list(background)
  }
}

#' Draw a background under the layers of a map
#'
#' Adds the layers of `background` to `plot` and moves them below its own
#' layers, in their order. The layers of the background do not inherit the
#' aesthetics of the map (`inherit.aes = FALSE`), as they have their own data.
#' The coordinate systems of the background are added as is (the default
#' `coord_sf()` of `ggplot2::geom_sf()` is replaced by a coordinate system
#' added later to the plot).
#'
#' @param plot a ggplot object, a map
#' @param background `NULL` or the components of the background, as returned
#'   by `check_background()`
#' @returns the plot with its background
#' @noRd
add_background <- function(plot, background) {
  if (is.null(background)) {
    return(plot)
  }
  n_layers <- length(plot$layers)
  components <- lapply(background, function(component) {
    if (inherits(component, "Layer")) {
      ## a child of the layer, so that the object of the user is unchanged
      ggplot2::ggproto(NULL, component, inherit.aes = FALSE)
    } else {
      component
    }
  })
  plot <- plot + components
  layers <- plot$layers
  new_layers <- seq_len(length(layers) - n_layers) + n_layers
  plot$layers <- c(layers[new_layers], layers[seq_len(n_layers)])
  plot
}

#' Parameters of the layer of the arrows accepted in `...`
#'
#' @returns the names of the parameters of `geom_flow()` that the plots of
#'   the models (`autoplot.sim()`, `grid_autoplot()`, `autoplot.sim_list()`
#'   and `grid_var_autoplot()`) pass from their `...` to the layer of the
#'   arrows of the flow maps
#' @noRd
flow_layer_parameters <- function() {
  c(
    "arrow", "arrow.fill", "lineend", "linejoin", "gap", "separation",
    "exclusion_radius", "show.legend"
  )
}

#' Validate the additional parameters of the plots of the models
#'
#' The `...` of `autoplot.sim()`, `grid_autoplot()`, `autoplot.sim_list()`
#' and `grid_var_autoplot()` contains the parameters of the layer of the
#' arrows of the flow maps (see `flow_layer_parameters()`) and deprecated
#' aliases (`deprecated`, handled by the calling function). The parameters
#' must be named, and the function aborts on any other name, with a hint
#' for the parameters of the plots of single models given to a plot of
#' collections (`single_parameters`). It warns when parameters of the layer
#' are given for a figure that is not a flow map (the deprecated aliases are
#' checked by the calling function).
#'
#' The names must be obtained without evaluating the parameters (e.g. with
#' `names(rlang::enquos(...))`), so that a misplaced argument evaluated in
#' the data, such as `disk_colour_by = region`, gives this error rather than
#' "object not found".
#'
#' @param dot_names the names of the parameters in `...` (`NULL` or `""`
#'   for the unnamed ones)
#' @param with_flow_lines `TRUE` when the representation is a flow map
#' @param deprecated the names of the deprecated aliases accepted in `...`
#' @param single_parameters the names of the parameters of the plot of
#'   single models that the plot of collections does not have
#' @param single_fn the name of the plot of single models, for the hint
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly
#' @noRd
check_flow_dots <- function(dot_names, with_flow_lines,
                            deprecated = character(),
                            single_parameters = character(),
                            single_fn = NULL,
                            call = rlang::caller_env()) {
  if (length(dot_names) == 0) {
    return(invisible(NULL))
  }
  if (any(dot_names == "")) {
    cli::cli_abort(
      "all arguments in ... must be named",
      call = call
    )
  }
  layer <- flow_layer_parameters()
  unknown <- setdiff(dot_names, c(layer, deprecated))
  if (length(unknown) > 0) {
    single <- intersect(unknown, single_parameters)
    hint_single <- if (length(single) > 0) {
      c("i" = "{.arg {single}} {?is a parameter/are parameters} of
{.fn {single_fn}}, not supported for collections.")
    }
    cli::cli_abort(
      c("{.arg {unknown}} {?is not a parameter/are not parameters} of the
plot",
        hint_single,
        "i" = "The additional parameters ({.arg ...}) are those of the layer of
the arrows: {.arg {layer}}."
      ),
      call = call
    )
  }
  unused <- intersect(dot_names, layer)
  if (length(unused) > 0 && !with_flow_lines) {
    cli::cli_warn(
      paste("{.arg {unused}} {?is/are} only used", flow_lines_reason()),
      call = call
    )
  }
  invisible(NULL)
}
