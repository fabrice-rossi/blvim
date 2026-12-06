#' Create a complete ggplot of values attached to the locations
#'
#' This function graphically represents any value attached to the
#' destinations or to the origins of a spatial interaction model, for
#' instance the difference between the incoming flows of two models that
#' share their locations, the productions of a bipartite model, or a variable
#' of the locations such as their region. The locations (names and positions)
#' are taken from the model `sim`.
#'
#' `value` is evaluated in the variables of the locations chosen by
#' `locations` (see [location_variables()]), with data masking as in dplyr:
#' it can be a variable, an expression based on the variables, or any vector
#' with one value per location, in the order of the locations of the model.
#' A variable of the locations takes precedence over an object of the same
#' name in the calling environment: use `.env$x` to designate the object and
#' `.data$x` the variable.
#'
#' `value` can be numeric (without missing or infinite values) or categorical
#' (a factor, a character vector or a logical vector, possibly with missing
#' values). As with [ggplot2::aes()], the expression gives the title of the
#' legend (between vertical bars for signed values) or of the vertical axis
#' of the bar and dot plots: change it with [ggplot2::labs()], e.g.
#' `labs(size = "...")` for the disks of numeric values,
#' `labs(fill = "...")` for categorical values and `labs(y = "...")` for the
#' bar and dot plots.
#'
#' If `with_positions` is `FALSE` (default value), numeric values are
#' displayed with a bar plot (one bar per location), as the `"destination"`
#' representation of [autoplot.sim()], and categorical values with a dot plot
#' (one point per location, at the level of its value): from left to right
#' in the order of the locations, as the columns (destinations) or the rows
#' (origins) of the flow matrix. When `with_names` is `TRUE`, the location
#' names are used to label the horizontal axis, vertically when they would
#' overlap otherwise.
#'
#' If `with_positions` is `TRUE`, the function draws a disk at each location.
#' When all the values are non negative, the area of a disk is
#' proportional to the value of its location, as in the `"destination"`
#' and `"attractiveness"` maps of [autoplot.sim()]. When some
#' values are negative, the area of a disk is proportional to the absolute
#' value of its location and its colour gives the sign of the value, as in
#' the maps of [autoplot.sim_stability()]. Only locations whose absolute
#' value is above `cut_off` are drawn. For categorical values, all the disks
#' have the same size, `disk_size`, and their colour gives the value; the
#' locations with a missing value are not drawn. When `with_names` is `TRUE`,
#' the names of the locations are added to the map (as labels if
#' `with_labels` is `TRUE`, see [autoplot.sim()]). The largest value (in
#' absolute value) gives a disk of size `disk_size`, and `disk_alpha` sets
#' the transparency of the disks.
#'
#' The disks of non negative values have the default colour of the theme
#' (black with the default theme), or the colour `disk_colour`. The colours of
#' the signs are set by `sign_colours`. The colour of the disks is their fill:
#' change the colours of the categories with a fill scale, such as
#' [ggplot2::scale_fill_manual()].
#' For categorical values, the default fill scale of ggplot2 applies (or the
#' palette of the theme): a hue palette for unordered values and viridis for
#' ordered factors. A palette distinguishable by colour blind readers is
#' obtained with
#' `ggplot2::scale_fill_manual(values = grDevices::palette.colors())`, the
#' Okabe-Ito palette, which has 9 colours. Beyond about 8 categories, the
#' colours become hard to tell apart whatever the palette.
#'
#' @param sim a spatial interaction model object, which gives the names and
#'   the positions of the locations
#' @param value a vector with one value per location of `sim`, numeric or
#'   categorical, evaluated with data masking in the variables of the
#'   locations (see Details)
#' @param locations the locations to which the values are attached,
#'   `"destination"` (default) or `"origin"` (the same locations for a non
#'   bipartite model)
#' @param with_names specifies whether the graphical representation includes
#'   location names (`FALSE` by default)
#' @param with_positions specifies whether the graphical representation is a
#'   map based on the location positions (`FALSE` by default)
#' @param cut_off locations whose absolute value is below `cut_off` are not
#'   drawn on the map (`with_positions = TRUE`, numeric values only). The
#'   cut-off is absolute, in the unit of the values. The default value,
#'   `100 * sqrt(.Machine$double.eps)` (about 1.5e-6), only removes the
#'   numerical zeros.
#' @inheritParams autoplot.sim
#' @param disk_alpha transparency of the disks of the map
#'   (`with_positions = TRUE`), a value between 0 (transparent) and 1 (opaque,
#'   the default)
#' @param disk_size size of the largest disk of the map
#'   (`with_positions = TRUE`), a positive number (6 by default), as with the
#'   `max_size` parameter of [ggplot2::scale_size_area()], or size of all the
#'   disks for categorical values
#' @param disk_colour colour of the disks of the map of non negative numeric
#'   values: a single colour, `NULL` (default) for the default colour of the
#'   theme
#' @param sign_colours colours of the disks of the map of numeric values with
#'   negative values: a character vector of two colours named `"+"`
#'   (non negative values) and `"-"` (negative values), e.g.
#'   `c("+" = "darkred", "-" = "steelblue")`. The default `NULL` gives the
#'   colours of the default fill scale of ggplot2.
#' @returns a ggplot object
#' @seealso [autoplot.sim()] for the incoming flows and the attractivenesses,
#'   [location_variables()], [destination_flow()], [attractiveness()],
#'   [production()]
#' @export
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' cities <- french_cities[1:10, ]
#' positions <- as.matrix(cities[c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(cities$area)
#' locations <- list(
#'   names = cities$name, positions = positions,
#'   variables = data.frame(
#'     region = factor(cities$region),
#'     population = cities$population
#'   )
#' )
#' short_range <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
#'   origin_data = locations, destination_data = locations,
#'   bipartite = FALSE
#' )
#' long_range <- blvim(distances, production, 1.5, 1 / 150, attractiveness,
#'   origin_data = locations, destination_data = locations,
#'   bipartite = FALSE
#' )
#' ## difference of the incoming flows of the two models
#' gain <- destination_flow(long_range) - destination_flow(short_range)
#' location_autoplot(long_range, gain, with_names = TRUE)
#' location_autoplot(long_range, gain,
#'   with_positions = TRUE,
#'   with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## other colours of the signs
#' location_autoplot(long_range, gain,
#'   with_positions = TRUE,
#'   sign_colours = c("+" = "darkred", "-" = "steelblue")
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## a non negative value: the incoming flows from the other locations
#' external_flow <- destination_flow(long_range) - diag(flows(long_range))
#' location_autoplot(long_range, external_flow,
#'   with_positions = TRUE,
#'   with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## variables of the locations
#' location_autoplot(long_range, population / 1000,
#'   with_positions = TRUE, with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' location_autoplot(long_range, region, with_names = TRUE)
#' location_autoplot(long_range, region,
#'   with_positions = TRUE, with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
location_autoplot <- function(sim, value,
                              locations = c("destination", "origin"),
                              with_names = FALSE,
                              with_positions = FALSE,
                              cut_off = 100 * .Machine$double.eps^0.5,
                              adjust_limits = FALSE,
                              with_labels = FALSE,
                              disk_alpha = 1,
                              disk_size = 6,
                              disk_colour = NULL,
                              sign_colours = NULL,
                              background = NULL) {
  rlang::check_installed("ggplot2", reason = "to use `location_autoplot()`")
  with_cut_off <- !missing(cut_off)
  with_adjust_limits <- !missing(adjust_limits)
  with_with_labels <- !missing(with_labels)
  if (!inherits(sim, "sim")) {
    cli::cli_abort(
      c("{.arg sim} must be a spatial interaction model",
        "x" = "{.arg sim} is {.obj_type_friendly {sim}}"
      )
    )
  }
  locations <- rlang::arg_match(locations)
  check_autoplot_params(
    NULL, with_names, with_positions, FALSE, FALSE, FALSE,
    cut_off, adjust_limits, with_labels
  )
  value_quo <- rlang::enquo(value)
  value_label <- rlang::as_label(value_quo)
  variables <- if (locations == "origin") {
    origin_variables(sim)
  } else {
    destination_variables(sim)
  }
  ## always a data mask, for the .env and .data pronouns without variables
  value <- rlang::eval_tidy(value_quo,
    data = if (is.null(variables)) list() else variables
  )
  n_locations <- if (locations == "origin") {
    nrow(flows(sim))
  } else {
    ncol(flows(sim))
  }
  check_location_value(value, n_locations, locations)
  check_disk_params(
    disk_alpha, !missing(disk_alpha), disk_size, !missing(disk_size),
    with_positions
  )
  sim_autoplot_warning(
    with_names, with_positions,
    FALSE, FALSE, FALSE, FALSE, FALSE, FALSE,
    with_cut_off, cut_off,
    with_adjust_limits, adjust_limits,
    with_with_labels, with_labels
  )
  categorical <- !is.numeric(value)
  check_colour_param(disk_colour, "disk_colour")
  sign_colours <- check_colour_param(sign_colours, "sign_colours",
    levels = c("+", "-")
  )
  signed <- !categorical && any(value < 0)
  warn_unused_colours(
    given = c(
      disk_colour = !is.null(disk_colour),
      sign_colours = !is.null(sign_colours)
    ),
    used = c(
      disk_colour = with_positions && !categorical && !signed,
      sign_colours = with_positions && signed
    ),
    reasons = c(
      disk_colour = "for the maps of non negative numeric values, with
{.code with_positions = TRUE}",
      sign_colours = "for the maps of numeric values with negative values,
with {.code with_positions = TRUE}"
    )
  )
  if (categorical && with_positions && with_cut_off) {
    cli::cli_warn(
      c("{.arg cut_off} is not used for categorical values",
        "!" = "{.arg cut_off} is {.val {cut_off}}"
      )
    )
  }
  background <- check_background(background, with_positions)
  value <- unname(value)
  if (locations == "origin") {
    positions <- origin_positions(sim)
    lnames <- origin_names(sim)
  } else {
    positions <- destination_positions(sim)
    lnames <- destination_names(sim)
  }
  if (with_positions) {
    if (is.null(positions)) {
      cli::cli_abort("Missing {locations} location positions")
    }
    pre <- if (categorical) {
      location_categorical_pos(
        positions, value, value_label, lnames, with_names,
        adjust_limits, with_labels, disk_alpha, disk_size
      )
    } else {
      location_numeric_pos(
        positions, value, value_label, lnames, with_names, cut_off,
        adjust_limits, with_labels, disk_alpha, disk_size,
        disk_colour, sign_colours
      )
    }
    add_background(pre, background)
  } else {
    sim_data <- destination_values_df(value, "value", with_names, FALSE,
      location = locations
    )
    x_labels <- bar_labels(lnames, nrow(sim_data))
    if (categorical) {
      destination_bar_plot(
        sim_data, "value", with_names, x_labels,
        location = locations, geom = ggplot2::geom_point(na.rm = TRUE)
      ) +
        ggplot2::scale_y_discrete(na.translate = FALSE) +
        ggplot2::labs(y = value_label)
    } else {
      pre <- destination_bar_plot(
        sim_data, "value", with_names, x_labels,
        location = locations
      ) +
        ggplot2::labs(y = value_label)
      if (any(value < 0)) {
        pre + ggplot2::geom_hline(yintercept = 0, colour = "grey50")
      } else {
        pre
      }
    }
  }
}

#' Map of numeric values attached to locations
#'
#' Disks at the positions of the locations whose absolute value is at least
#' `cut_off`: their area is proportional to the values when they are all non
#' negative (see `sim_autoplot_destination_pos()`), to their absolute values
#' otherwise, their colour giving then the sign (see
#' `signed_destination_pos()`).
#'
#' @param positions matrix of the positions of the locations
#' @param value numeric vector of the values, one per location
#' @param value_label title of the legend of the sizes (between vertical bars
#'   for signed values)
#' @param lnames names of the locations, or `NULL`
#' @param with_names,adjust_limits,with_labels,disk_alpha,disk_size as in
#'   `sim_autoplot_destination_pos()`
#' @param cut_off locations whose absolute value is below `cut_off` are not
#'   drawn
#' @param disk_colour the colour of the disks of non negative values, `NULL`
#'   for the default colour of the theme
#' @param sign_colours the colours of the signs (named `"+"` and `"-"`),
#'   `NULL` for the default fill scale of ggplot2
#' @returns a ggplot object
#' @noRd
location_numeric_pos <- function(positions, value, value_label, lnames,
                                 with_names, cut_off, adjust_limits,
                                 with_labels, disk_alpha, disk_size,
                                 disk_colour = NULL, sign_colours = NULL) {
  sim_data <- destination_values_df(value, "value", with_names, TRUE,
    positions = positions, dnames = lnames, cut_off = cut_off,
    cut_values = abs(value)
  )
  if (any(value < 0)) {
    sim_data$abs_value <- abs(sim_data$value)
    signed_destination_pos(
      positions, sim_data, "value", "abs_value",
      with_names, adjust_limits, with_labels, disk_alpha, disk_size,
      sign_colours
    ) +
      ggplot2::labs(size = paste0("|", value_label, "|"))
  } else {
    sim_autoplot_destination_pos(
      positions, sim_data, "value", with_names, adjust_limits,
      with_labels,
      disk_alpha = disk_alpha, disk_size = disk_size,
      disk_colour = disk_colour
    ) +
      ggplot2::labs(size = value_label)
  }
}

#' Map of categorical values attached to locations
#'
#' Disks of constant size `disk_size` at the positions of the locations whose
#' value is not missing, their colour (fill) giving the value.
#'
#' @param positions matrix of the positions of the locations
#' @param value categorical vector (factor, character or logical) of the
#'   values, one per location
#' @param value_label title of the legend of the colours
#' @param lnames names of the locations, or `NULL`
#' @param with_names,adjust_limits,with_labels,disk_alpha,disk_size as in
#'   `sim_autoplot_destination_pos()`
#' @returns a ggplot object
#' @noRd
location_categorical_pos <- function(positions, value, value_label, lnames,
                                     with_names, adjust_limits, with_labels,
                                     disk_alpha, disk_size) {
  sim_data <- destination_values_df(value, "value", with_names, TRUE,
    positions = positions, dnames = lnames, cut_off = 0.5,
    cut_values = as.numeric(!is.na(value))
  )
  sim_autoplot_destination_pos(
    positions, sim_data, NULL, with_names, adjust_limits, with_labels,
    fill_var = "value", disk_alpha = disk_alpha, disk_size = disk_size
  ) +
    ggplot2::labs(fill = value_label)
}
