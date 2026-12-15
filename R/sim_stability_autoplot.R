#' Sign of values, as a factor with fixed levels
#'
#' Returns the sign of values, as a factor with fixed levels (for stable
#' colours). Zero values are counted as positive.
#'
#' @param values a numeric vector
#' @returns a factor with levels `"+"` and `"-"`, `"+"` for the non negative
#'   values and `"-"` for the negative ones
#' @noRd
value_sign <- function(values) {
  factor(ifelse(values >= 0, "+", "-"), levels = c("+", "-"))
}

#' Disks at the positions of the destinations for signed values
#'
#' Draws disks at the positions of the destinations for signed values: their
#' area is proportional to `size_var` (`ggplot2::scale_size_area()`, as for all
#' the disks, see `sim_autoplot_destination_pos()`) and their
#' colour (their fill, see `disk_layer()`) is given by the sign of `value_var`
#' (see `value_sign()`), the legend keeping both signs.
#'
#' @param positions matrix of the positions of all the destinations, see
#'   `sim_autoplot_destination_pos()`
#' @param sim_data data frame of the destinations to draw, as for
#'   `sim_autoplot_destination_pos()`, with the `value_var` and `size_var`
#'   columns
#' @param value_var name of the column of `sim_data` whose sign gives the
#'   colour of the disks
#' @param size_var name of the column of `sim_data` to which the area of the
#'   disks is proportional (non negative values, e.g. the absolute values of
#'   the `value_var` column)
#' @param with_names,adjust_limits,with_labels,disk_alpha,disk_size as in
#'   `sim_autoplot_destination_pos()`
#' @param sign_colours the colours of the signs, named `"+"` and `"-"`, or
#'   `NULL` (default) for the default fill scale of ggplot2
#' @returns a ggplot object
#' @noRd
signed_destination_pos <- function(positions, sim_data, value_var, size_var,
                                   with_names, adjust_limits, with_labels,
                                   disk_alpha = 1, disk_size = 6,
                                   sign_colours = NULL) {
  sim_data$sign <- value_sign(sim_data[[value_var]])
  sim_autoplot_destination_pos(
    positions, sim_data, size_var, with_names,
    adjust_limits, with_labels,
    fill_var = "sign", disk_alpha = disk_alpha, disk_size = disk_size
  ) +
    discrete_scale_with_colours("fill", sign_colours)
}

#' Discrete scale with optional fixed colours
#'
#' @param aesthetic `"fill"` or `"colour"`
#' @param colours `NULL` for the default discrete scale of ggplot2, or the
#'   colours named after the levels of the mapped factor
#' @returns a discrete scale that keeps all the levels of the factor in the
#'   legend, even those that are not represented
#' @noRd
discrete_scale_with_colours <- function(aesthetic, colours = NULL) {
  if (is.null(colours)) {
    if (aesthetic == "fill") {
      ggplot2::scale_fill_discrete(drop = FALSE)
    } else {
      ggplot2::scale_colour_discrete(drop = FALSE)
    }
  } else {
    ggplot2::scale_discrete_manual(aesthetic, values = colours, drop = FALSE)
  }
}

#' Create a complete ggplot for the stability analysis of an equilibrium
#'
#' This function graphically represents the result of the stability analysis
#' of an equilibrium computed by [sim_stability()], either its spectrum or one
#' of its eigenvectors. It is based on the data frame representation produced by
#' [fortify.sim_stability()].
#'
#' With `type = "spectrum"` (default value), the function displays all the
#' rates of the linear dynamics around the equilibrium in decreasing order: the
#' eigenvalues associated to the active destinations and the transverse rates of
#' the inactive destinations, distinguished by colour. The equilibrium is
#' stable if all of them are negative (below the dashed line), and the
#' stability margin is the leftmost rate. `kind_colours` sets the colours of
#' the two kinds of rates.
#'
#' With `type = "eigenvector"`, the function displays the eigenvector of rank
#' `which`, that is the eigenvector associated to the `which`-th largest
#' eigenvalue. The default `which = 1` corresponds to the slowest direction of
#' return to the equilibrium: after a small perturbation, the deviation from
#' the equilibrium ends up along this eigenvector. An eigenvector describes a
#' transfer of attractiveness between the destinations: the eigenvectors are
#' only defined up to their sign, so only the relative signs of their
#' components are meaningful, the destinations with positive components gaining
#' attractiveness when the others lose some, and vice versa. The inactive
#' destinations have zero components. See `vignette("stability")` for an
#' interpretation of the eigenvectors.
#'
#' If `with_positions` is `FALSE` (default value), the components of the
#' eigenvector are displayed with a bar plot (one bar per destination, from
#' left to right in the order of the destinations, as the columns of the flow
#' matrix in [autoplot.sim()]). When `with_names` is `TRUE`, the destination
#' names are used to label the horizontal axis, vertically when they would
#' overlap otherwise.
#'
#' If `with_positions` is `TRUE`, the function draws a disk at the position of
#' each destination (see [destination_positions()]), whose area is
#' proportional to the absolute value of the component and whose colour is its
#' sign. Only destinations whose component is above `cut_off` times the
#' largest component in absolute value are included: as the scale of an
#' eigenvector is arbitrary, `cut_off` is relative, as for
#' [autoplot.sim_sensitivity()], and its default value of 0.01 removes the
#' negligible components. When
#' `with_names` is `TRUE`, the names of those destinations are added as in
#' [autoplot.sim()]. The largest component gives a disk of size `disk_size`,
#' and `disk_alpha` sets the transparency of the disks. `sign_colours` sets
#' the colours of the two signs.
#'
#' @param object the stability analysis of an equilibrium, an object of class
#'   `sim_stability` produced by [sim_stability()]
#' @param type the type of graphical representation, `"spectrum"` (default) or
#'   `"eigenvector"`, see details
#' @param which the rank of the eigenvector displayed when
#'   `type = "eigenvector"` (default: 1, the slowest direction)
#' @param with_names specifies whether the graphical representation of an
#'   eigenvector includes destination names (`FALSE` by default)
#' @param with_positions specifies whether the graphical representation of an
#'   eigenvector is based on destination positions (`FALSE` by default)
#' @param cut_off relative cut-off limit for inclusion of a destination in the
#'   position-based representation of an eigenvector (default: 0.01), see
#'   details
#' @inheritParams autoplot.sim
#' @param disk_alpha transparency of the disks of the position-based
#'   representation of an eigenvector, a value between 0 (transparent) and 1
#'   (opaque, the default)
#' @param disk_size size of the largest disk of the position-based
#'   representation of an eigenvector, a positive number (6 by default), as
#'   with the `max_size` parameter of [ggplot2::scale_size_area()]
#' @param kind_colours colours of the points of the spectrum
#'   (`type = "spectrum"`): a character vector of two colours named
#'   `"eigenvalue"` and `"transverse rate"`, e.g.
#'   `c(eigenvalue = "black", "transverse rate" = "grey60")`. The default
#'   `NULL` gives the colours of the default colour scale of ggplot2.
#' @param sign_colours colours of the disks of the position-based
#'   representation of an eigenvector: a character vector of two colours
#'   named `"+"` (positive components) and `"-"` (negative components), e.g.
#'   `c("+" = "darkred", "-" = "steelblue")`. The default `NULL` gives the
#'   colours of the default fill scale of ggplot2.
#' @param ... not used, must be empty (an error is raised otherwise, e.g.
#'   for a misspelled argument name)
#' @returns a ggplot object
#' @seealso [sim_stability()], [fortify.sim_stability()],
#'   [autoplot.sim_sensitivity()], [autoplot.sim()], and
#'   `vignette("graphics")` for an overview of the graphical
#'   representations of the package
#' @exportS3Method ggplot2::autoplot
#' @examplesIf rlang::is_installed(c("ggplot2", "sf"))
#' positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' locations <- list(names = french_cities$name[1:15], positions = positions)
#' model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
#'   origin_data = locations, destination_data = locations,
#'   bipartite = FALSE
#' )
#' stability <- sim_stability(model)
#' ggplot2::autoplot(stability)
#' ggplot2::autoplot(stability, "eigenvector", with_names = TRUE)
#' ggplot2::autoplot(stability, "eigenvector", with_positions = TRUE) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## other colours
#' ggplot2::autoplot(stability,
#'   kind_colours = c(eigenvalue = "black", "transverse rate" = "grey60")
#' )
#' ggplot2::autoplot(stability, "eigenvector",
#'   with_positions = TRUE,
#'   sign_colours = c("+" = "darkred", "-" = "steelblue")
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
autoplot.sim_stability <- function(object,
                                   type = c("spectrum", "eigenvector"),
                                   which = 1,
                                   with_names = FALSE,
                                   with_positions = FALSE,
                                   cut_off = 0.01,
                                   adjust_limits = FALSE,
                                   with_labels = FALSE,
                                   ...,
                                   disk_alpha = 1,
                                   disk_size = 6,
                                   kind_colours = NULL,
                                   sign_colours = NULL,
                                   background = NULL) {
  rlang::check_dots_empty()
  with_cut_off <- !missing(cut_off)
  with_adjust_limits <- !missing(adjust_limits)
  with_with_labels <- !missing(with_labels)
  check_autoplot_params(
    NULL, with_names, with_positions, FALSE, FALSE, FALSE,
    cut_off, adjust_limits, with_labels
  )
  type <- rlang::arg_match(type)
  check_disk_params(
    disk_alpha, !missing(disk_alpha), disk_size, !missing(disk_size),
    with_positions && type == "eigenvector"
  )
  kind_colours <- check_colour_param(kind_colours, "kind_colours",
    levels = c("eigenvalue", "transverse rate")
  )
  sign_colours <- check_colour_param(sign_colours, "sign_colours",
    levels = c("+", "-")
  )
  warn_unused_args(
    given = c(
      kind_colours = !is.null(kind_colours),
      sign_colours = !is.null(sign_colours)
    ),
    used = c(
      kind_colours = type == "spectrum",
      sign_colours = type == "eigenvector" && with_positions
    ),
    reasons = c(
      kind_colours = "for the spectrum, with {.code type = \"spectrum\"}",
      sign_colours = "for the map of an eigenvector, with
{.code type = \"eigenvector\"} and {.code with_positions = TRUE}"
    )
  )
  check_stability_plot_params(
    object, type, which, with_names, with_positions,
    cut_off
  )
  background <- check_background(background,
    type == "eigenvector" && with_positions,
    reason = "for the map of an eigenvector, with
{.code type = \"eigenvector\"} and {.code with_positions = TRUE}"
  )
  if (type == "eigenvector") {
    warn_unused_map_args(
      c(
        cut_off = with_cut_off, adjust_limits = with_adjust_limits,
        with_labels = with_with_labels
      ),
      with_names, with_positions
    )
  }
  sim_data <- fortify_stability_internal(
    object, type, which, with_names,
    with_positions, cut_off
  )
  if (type == "spectrum") {
    ggplot2::ggplot(sim_data, ggplot2::aes(.data$rank, .data$rate)) +
      ggplot2::geom_hline(
        yintercept = 0, linetype = "dashed", colour = "grey50"
      ) +
      ggplot2::geom_point(ggplot2::aes(colour = .data$kind)) +
      discrete_scale_with_colours("colour", kind_colours) +
      ggplot2::labs(x = "rank", y = "rate", colour = NULL)
  } else if (with_positions) {
    sim_data$abs_component <- abs(sim_data$component)
    pre <- signed_destination_pos(
      object$positions, sim_data, "component", "abs_component",
      with_names, adjust_limits, with_labels, disk_alpha, disk_size,
      sign_colours
    ) +
      ggplot2::labs(size = "|component|")
    add_background(pre, background)
  } else {
    destination_bar_plot(
      sim_data, "component", with_names,
      location_labels(names(object$active), nrow(sim_data))
    ) +
      ggplot2::geom_hline(yintercept = 0, colour = "grey50")
  }
}

#' Create a complete ggplot for the sensitivity of an equilibrium
#'
#' This function graphically represents the derivatives (or the
#' elasticities) of the attractivenesses at equilibrium with respect to the
#' parameters \eqn{\alpha} and \eqn{\beta} (or the cost parameter chosen in
#' [sim_sensitivity()]), with one panel per parameter selected by `parameter`
#' (both by default). It is based on the data frame representation produced
#' by [fortify.sim_sensitivity()].
#'
#' If `with_positions` is `FALSE` (default value), the derivatives are
#' displayed with bar plots (one bar per destination, from left to right in
#' the order of the destinations, as the columns of the flow matrix in
#' [autoplot.sim()]), one above the other with their own vertical scales, as
#' the two derivatives can have very different orders of magnitude. When
#' `with_names` is `TRUE`, the destination names are used to label the
#' horizontal axis, vertically when they would overlap otherwise.
#'
#' If `with_positions` is `TRUE`, the two panels are maps, side by side. The
#' function draws a disk at the position of each destination (see
#' [destination_positions()]), whose colour is the sign of the derivative:
#' positive derivatives correspond to destinations whose attractiveness
#' increases with the parameter. As the derivatives with respect to the two
#' parameters have different units, the area of the disks is proportional to
#' the absolute value of the derivative divided by the largest absolute value
#' for the same parameter (the size legend, from 0 to 1): the largest disk of
#' each panel is the destination most affected by its parameter, and the
#' panels compare the destinations, not the parameters. The elasticities
#' (`elasticity = TRUE` in [sim_sensitivity()]) have no unit: the area of the
#' disks is proportional to their absolute value, on the same scale in both
#' panels, which compares the parameters too. Only destinations whose
#' absolute value is above `cut_off` times the largest one of the panel are
#' included. When `with_names` is `TRUE`, the names of those destinations
#' are added as in [autoplot.sim()]. The largest value gives a disk of size
#' `disk_size`, and `disk_alpha` sets the transparency of the disks.
#' `sign_colours` sets the colours of the two signs.
#'
#' @param object the derivatives of the attractivenesses at equilibrium, an
#'   object of class `sim_sensitivity` produced by [sim_sensitivity()]
#' @param parameter the parameters with respect to which the derivatives are
#'   displayed: `"alpha"`, the cost parameter of `object` (`"beta"`,
#'   `"cost_scale"` or `"beta/alpha"`, see [sim_sensitivity()]) or both
#'   (`NULL`, the default)
#' @param with_names specifies whether the graphical representation includes
#'   destination names (`FALSE` by default)
#' @param with_positions specifies whether the graphical representation is
#'   based on destination positions (`FALSE` by default)
#' @param cut_off relative cut-off limit for inclusion of a destination in the
#'   position-based representation (default: 0.01), see details
#' @inheritParams autoplot.sim
#' @param disk_alpha transparency of the disks of the position-based
#'   representation, a value between 0 (transparent) and 1 (opaque, the
#'   default)
#' @param disk_size size of the largest disk of the position-based
#'   representation, a positive number (6 by default), as with the `max_size`
#'   parameter of [ggplot2::scale_size_area()]
#' @param sign_colours colours of the disks of the position-based
#'   representation: a character vector of two colours named `"+"` (positive
#'   derivatives) and `"-"` (negative derivatives), e.g.
#'   `c("+" = "darkred", "-" = "steelblue")`. The default `NULL` gives the
#'   colours of the default fill scale of ggplot2.
#' @param ... not used, must be empty (an error is raised otherwise, e.g.
#'   for a misspelled argument name)
#' @returns a ggplot object
#' @seealso [sim_sensitivity()], [fortify.sim_sensitivity()],
#'   [autoplot.sim_stability()], [autoplot.sim()], and
#'   `vignette("graphics")` for an overview of the graphical
#'   representations of the package
#' @exportS3Method ggplot2::autoplot
#' @examplesIf rlang::is_installed(c("ggplot2", "sf"))
#' positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' locations <- list(names = french_cities$name[1:15], positions = positions)
#' model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
#'   origin_data = locations, destination_data = locations,
#'   bipartite = FALSE
#' )
#' sensitivity <- sim_sensitivity(model)
#' ggplot2::autoplot(sensitivity, with_names = TRUE)
#' ggplot2::autoplot(sensitivity, with_positions = TRUE, with_names = TRUE) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## a single parameter
#' ggplot2::autoplot(sensitivity, "beta",
#'   with_positions = TRUE, with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## elasticities, on a common scale
#' elasticities <- sim_sensitivity(model,
#'   cost_parameter = "beta/alpha",
#'   elasticity = TRUE
#' )
#' ggplot2::autoplot(elasticities, with_positions = TRUE, with_names = TRUE) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
autoplot.sim_sensitivity <- function(object,
                                     parameter = NULL,
                                     with_names = FALSE,
                                     with_positions = FALSE,
                                     cut_off = 0.01,
                                     adjust_limits = FALSE,
                                     with_labels = FALSE,
                                     ...,
                                     disk_alpha = 1,
                                     disk_size = 6,
                                     sign_colours = NULL,
                                     background = NULL) {
  rlang::check_dots_empty()
  with_cut_off <- !missing(cut_off)
  with_adjust_limits <- !missing(adjust_limits)
  with_with_labels <- !missing(with_labels)
  check_autoplot_params(
    NULL, with_names, with_positions, FALSE, FALSE, FALSE,
    cut_off, adjust_limits, with_labels
  )
  check_disk_params(
    disk_alpha, !missing(disk_alpha), disk_size, !missing(disk_size),
    with_positions
  )
  sign_colours <- check_colour_param(sign_colours, "sign_colours",
    levels = c("+", "-")
  )
  warn_unused_args(
    given = c(sign_colours = !is.null(sign_colours)),
    used = c(sign_colours = with_positions),
    reasons = c(sign_colours = "for the maps, with
{.code with_positions = TRUE}")
  )
  parameter <- match_sensitivity_parameter(parameter, object)
  check_sensitivity(object)
  positions <- attr(object, "positions")
  if (with_positions && is.null(positions)) {
    cli::cli_abort("Missing destination location positions")
  }
  warn_unused_map_args(
    c(
      cut_off = with_cut_off, adjust_limits = with_adjust_limits,
      with_labels = with_with_labels
    ),
    with_names, with_positions
  )
  background <- check_background(background, with_positions)
  sim_data <- fortify_sensitivity_internal(
    object, parameter, with_names,
    with_positions, cut_off
  )
  value_name <- sensitivity_value_name(object)
  labeller <- sensitivity_labeller(colnames(object))
  if (with_positions) {
    magnitude <- abs(sim_data[[value_name]])
    if (value_name == "elasticity") {
      sim_data$magnitude <- magnitude
      size_title <- "|elasticity|"
    } else {
      sim_data$magnitude <- magnitude /
        stats::ave(magnitude, sim_data$parameter, FUN = max)
      size_title <- "|derivative| /\nlargest\n|derivative|"
    }
    pre <- signed_destination_pos(
      positions, sim_data, value_name, "magnitude",
      with_names, adjust_limits, with_labels, disk_alpha, disk_size,
      sign_colours
    ) +
      ggplot2::facet_wrap(
        ggplot2::vars(.data$parameter),
        nrow = 1, labeller = labeller
      ) +
      ggplot2::theme(panel.spacing.x = ggplot2::unit(1.5, "lines")) +
      ggplot2::labs(size = size_title)
    add_background(pre, background)
  } else {
    destination_bar_plot(
      sim_data, value_name, with_names,
      location_labels(rownames(object), nrow(object))
    ) +
      ggplot2::geom_hline(yintercept = 0, colour = "grey50") +
      ggplot2::facet_wrap(
        ggplot2::vars(.data$parameter),
        ncol = 1, scales = "free_y", labeller = labeller
      )
  }
}

#' Labels of the panels of the sensitivity plots
#'
#' The parameters of a sensitivity (see [sim_sensitivity()]) as plotmath
#' expressions: \eqn{\alpha}, \eqn{\beta}, \eqn{1/\beta} and
#' \eqn{\beta/\alpha}; with the cost parameter `"beta/alpha"`, the label of
#' \eqn{\alpha} says that its derivatives are taken at fixed
#' \eqn{\beta/\alpha}.
#'
#' @param parameters the parameters of the sensitivity, the column names of
#'   the `sim_sensitivity` object
#' @returns a ggplot2 labeller
#' @noRd
sensitivity_labeller <- function(parameters) {
  labels <- c(
    alpha = "alpha", beta = "beta", cost_scale = "1/beta",
    "beta/alpha" = "beta/alpha"
  )
  if ("beta/alpha" %in% parameters) {
    labels[["alpha"]] <- "alpha~(fixed~beta/alpha)"
  }
  ggplot2::as_labeller(labels, default = ggplot2::label_parsed)
}
