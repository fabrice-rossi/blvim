#' Create a complete ggplot of values attached to the destinations
#'
#' This function graphically represents any value attached to the destinations
#' of a spatial interaction model, for instance the difference between the
#' incoming flows of two models that share their locations, or a quantity
#' computed from the model. The locations (names and positions) are taken
#' from the model `sim`, and `value` gives one number per destination, in the
#' order of the destinations of the model.
#'
#' If `with_positions` is `FALSE` (default value), the values are displayed
#' with a bar plot (one bar per destination), as the `"destination"`
#' representation of [autoplot.sim()]: from left to right in the order of the
#' destinations, as the columns of the flow matrix. When `with_names` is
#' `TRUE`, the destination names are used to label the horizontal axis,
#' vertically when they would overlap otherwise.
#'
#' If `with_positions` is `TRUE`, the function draws a disk at each destination
#' location. When all the values are non negative, the area of a disk is
#' proportional to the value of its destination, as in the `"destination"`
#' and `"attractiveness"` maps of [autoplot.sim()]. When some
#' values are negative, the area of a disk is proportional to the absolute
#' value of its destination and its colour gives the sign of the value, as in
#' the maps of [autoplot.sim_stability()]. Only destinations whose absolute
#' value is above `cut_off` are drawn. When `with_names` is `TRUE`, the names
#' of the destinations are added to the map (as labels if `with_labels` is
#' `TRUE`, see [autoplot.sim()]). The largest value (in absolute value) gives
#' a disk of size `disk_size`, and `disk_alpha` sets the transparency of the
#' disks.
#' The colour of the disks is their fill: change the colours of the signs
#' with a fill scale, such as [ggplot2::scale_fill_manual()].
#'
#' @param sim a spatial interaction model object, which gives the names and
#'   the positions of the destinations
#' @param value a numeric vector with one value per destination of `sim`
#' @param with_names specifies whether the graphical representation includes
#'   destination names (`FALSE` by default)
#' @param with_positions specifies whether the graphical representation is a
#'   map based on the destination positions (`FALSE` by default)
#' @param cut_off destinations whose absolute value is below `cut_off` are not
#'   drawn on the map (`with_positions = TRUE`)
#' @inheritParams autoplot.sim
#' @param disk_alpha transparency of the disks of the map
#'   (`with_positions = TRUE`), a value between 0 (transparent) and 1 (opaque,
#'   the default)
#' @param disk_size size of the largest disk of the map
#'   (`with_positions = TRUE`), a positive number (6 by default), as with the
#'   `max_size` parameter of [ggplot2::scale_size_area()]
#' @returns a ggplot object
#' @seealso [autoplot.sim()] for the incoming flows and the attractivenesses,
#'   [destination_flow()], [attractiveness()]
#' @export
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' locations <- list(names = french_cities$name[1:10], positions = positions)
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
#' destination_autoplot(long_range, gain, with_names = TRUE)
#' destination_autoplot(long_range, gain,
#'   with_positions = TRUE,
#'   with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## a non negative value: the incoming flows from the other locations
#' external_flow <- destination_flow(long_range) - diag(flows(long_range))
#' destination_autoplot(long_range, external_flow,
#'   with_positions = TRUE,
#'   with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
destination_autoplot <- function(sim, value,
                                 with_names = FALSE,
                                 with_positions = FALSE,
                                 cut_off = 100 * .Machine$double.eps^0.5,
                                 adjust_limits = FALSE,
                                 with_labels = FALSE,
                                 disk_alpha = 1,
                                 disk_size = 6) {
  rlang::check_installed("ggplot2", reason = "to use `destination_autoplot()`")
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
  check_autoplot_params(
    NULL, with_names, with_positions, FALSE, FALSE, FALSE,
    cut_off, adjust_limits, with_labels
  )
  check_destination_value(sim, value)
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
  value <- unname(value)
  signed <- any(value < 0)
  if (with_positions) {
    positions <- destination_positions(sim)
    if (is.null(positions)) {
      cli::cli_abort("Missing destination location positions")
    }
    sim_data <- destination_values_df(value, "value", with_names, TRUE,
      positions = positions,
      dnames = destination_names(sim), cut_off = cut_off,
      cut_values = abs(value)
    )
    if (signed) {
      sim_data$abs_value <- abs(sim_data$value)
      signed_destination_pos(
        positions, sim_data, "value", "abs_value",
        with_names, adjust_limits, with_labels, disk_alpha, disk_size
      ) +
        ggplot2::labs(size = "|value|")
    } else {
      sim_autoplot_destination_pos(
        positions, sim_data, "value", with_names, adjust_limits,
        with_labels,
        disk_alpha = disk_alpha, disk_size = disk_size
      )
    }
  } else {
    sim_data <- destination_values_df(value, "value", with_names, FALSE)
    pre <- destination_bar_plot(
      sim_data, "value", with_names,
      bar_labels(destination_names(sim), nrow(sim_data))
    )
    if (signed) {
      pre + ggplot2::geom_hline(yintercept = 0, colour = "grey50")
    } else {
      pre
    }
  }
}
