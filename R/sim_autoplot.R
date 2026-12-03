sim_autoplot_warning <- function(with_names, with_positions,
                                 with_show_dest, with_show_att, with_show_prod,
                                 show_destination,
                                 show_attractiveness,
                                 show_production,
                                 with_cut_off, cut_off,
                                 with_adjust_limits, adjust_limits,
                                 with_with_labels, with_labels,
                                 call = rlang::caller_env()) {
  if (!with_positions) {
    if (with_cut_off) {
      cli::cli_warn(
        c("{.arg cut_off} is not used when {.arg with_positions}
is {.val {FALSE}}",
          "!" = "{.arg cut_off} is {.val {cut_off}}"
        ),
        call = call
      )
    }
    if (with_adjust_limits) {
      cli::cli_warn(
        c("{.arg adjust_limits} is not used when {.arg with_positions}
is {.val {FALSE}}",
          "!" = "{.arg adjust_limits} is {.val {adjust_limits}}"
        ),
        call = call
      )
    }
    if (with_with_labels) {
      cli::cli_warn(
        c("{.arg with_labels} is not used when {.arg with_positions}
is {.val {FALSE}}",
          "!" = "{.arg with_labels} is {.val {with_labels}}"
        ),
        call = call
      )
    }
    if (with_show_dest) {
      cli::cli_warn(
        c("{.arg show_destination} is not used when {.arg with_positions}
is {.val {FALSE}}",
          "!" = "{.arg show_destination} is {.val {show_destination}}"
        ),
        call = call
      )
    }
    if (with_show_att) {
      cli::cli_warn(
        c("{.arg show_attractiveness} is not used when {.arg with_positions}
is {.val {FALSE}}",
          "!" = "{.arg show_attractiveness} is {.val {show_attractiveness}}"
        ),
        call = call
      )
    }
    if (with_show_prod) {
      cli::cli_warn(
        c("{.arg show_production} is not used when {.arg with_positions}
is {.val {FALSE}}",
          "!" = "{.arg show_production} is {.val {show_production}}"
        ),
        call = call
      )
    }
  }
  if (!with_names && with_positions) {
    if (with_with_labels) {
      cli::cli_warn(
        c("{.arg with_labels} is not used when {.arg with_names}
is {.val {FALSE}}",
          "!" = "{.arg with_labels} is {.val {with_labels}}"
        ),
        call = call
      )
    }
  }
}

sim_autoplot_flow_pos <- function(sim, sim_data, flows,
                                  sim_data_point,
                                  show_points,
                                  with_names,
                                  adjust_limits,
                                  with_labels,
                                  segment_parameters,
                                  facet_var = NULL,
                                  flow_transform = "identity",
                                  flow_linewidth = NULL) {
  ## coordinates of the origins (see individual_flows_df())
  sim_data_names <- names(sim_data)[1:2]
  if (!sim_is_bipartite(sim)) {
    ## we remove zero length segments
    sim_data <- sim_data[sim_data[[sim_data_names[1]]] != sim_data$xend |
      sim_data[[sim_data_names[2]]] != sim_data$yend, ]
  }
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
  if (!rlang::has_name(segment_parameters, "alpha")) {
    segment_parameters$alpha <- ifelse(!show_points, 1, 0.75)
  }
  if (show_points) {
    ## the segments stop at the border of the disks: their ends are mapped to
    ## the values of the disks, through the same size scale
    segment_data <- flow_segment_data(
      sim_data, sim_data_point$data, sim_data_point$flows, facet_var
    )
    segment_parameters$mapping <-
      ggplot2::aes(size = .data[[sim_data_point$flows]])
    if (!rlang::has_name(segment_parameters, "show.legend")) {
      segment_parameters$show.legend <- c(size = FALSE)
    }
  } else {
    segment_data <- flow_segment_data(sim_data, facet_var = facet_var)
  }
  pre <- ggplot2::ggplot(
    segment_data,
    ggplot2::aes(
      x = .data[[sim_data_names[1]]],
      y = .data[[sim_data_names[2]]],
      group = .data[[".segment"]],
      linewidth = .data[["flow"]]
    )
  ) +
    do.call(geom_flow, segment_parameters) +
    flow_linewidth_scale(flows, flow_transform, flow_linewidth)
  positions <- location_positions(sim)
  ranges <- list(
    x = range(
      positions[["destination"]][, 1],
      positions[["origin"]][, 1]
    ),
    y = range(
      positions[["destination"]][, 2],
      positions[["origin"]][, 2]
    )
  )
  if (show_points) {
    sim_data_pos_names <- names(sim_data_point$data)
    if (!is.null(sim_data_point$data[["type"]])) {
      pre <- pre +
        ggplot2::geom_point(
          data = sim_data_point$data,
          ggplot2::aes(
            x = .data[[sim_data_pos_names[1]]],
            y = .data[[sim_data_pos_names[2]]],
            size = .data[[sim_data_point$flows]],
            color = .data[["type"]]
          ),
          inherit.aes = FALSE,
          alpha = 0.75
        )
    } else {
      pre <- pre + ggplot2::geom_point(
        data = sim_data_point$data,
        ggplot2::aes(
          x = .data[[sim_data_pos_names[1]]],
          y = .data[[sim_data_pos_names[2]]],
          size = .data[[sim_data_point$flows]],
        ),
        inherit.aes = FALSE,
        alpha = 0.75
      )
    }
  }
  if (with_names) {
    plot_with_names <- sim_autoplot_add_names(
      sim_data_point$data, with_labels,
      pre, ranges,
      size_var = if (show_points) sim_data_point$flows
    )
    pre <- plot_with_names$plot
    ranges <- plot_with_names$ranges
  }
  if (!adjust_limits) {
    positions <- location_positions(sim)
    pre <- pre + ggplot2::lims(
      x = ranges$x,
      y = ranges$y
    )
  }
  pre
}

#' Add the names of the locations to a position-based plot
#'
#' With ggrepel, the names are repelled from each other and, when `size_var`
#' is not `NULL`, from the disks whose values are in the `size_var` column.
#' The values go through the size scale of the plot, as for the disks, and the
#' scaled size gives the size of the points avoided by ggrepel (`point.size`),
#' the names keeping the default font size. Without ggrepel, the names are
#' nudged to the top right of the locations (by 1/25 of the ranges), and the
#' upper limits of the ranges are extended accordingly.
#'
#' @param sim_data data frame whose first two columns are the coordinates of
#'   the locations, with their names in the `name` column (and the values of
#'   the disks in the `size_var` column)
#' @param with_labels if `TRUE`, the names are shown as labels instead of
#'   plain text
#' @param current_plot the ggplot object to which the names are added
#' @param ranges list with the ranges `x` and `y` of the coordinates of the
#'   plot, used for the nudges
#' @param size_var name of the column of `sim_data` that contains the values
#'   of the disks, `NULL` (default) without disks
#' @returns a list with `plot`, the plot with the names, and `ranges`, the
#'   ranges extended to include the nudged names (unchanged with ggrepel)
#' @noRd
sim_autoplot_add_names <- function(sim_data, with_labels, current_plot,
                                   ranges, size_var = NULL) {
  sim_data_pos_names <- names(sim_data)
  mapping <- ggplot2::aes(
    x = .data[[sim_data_pos_names[1]]],
    y = .data[[sim_data_pos_names[2]]],
    label = .data[["name"]]
  )
  if (has_ggrepel()) {
    if (!is.null(size_var)) {
      mapping$size <- rlang::quo(ggplot2::stage(
        .data[[!!size_var]],
        after_scale = 3.88
      ))
      mapping$point.size <- rlang::quo(ggplot2::after_scale(.data[["size"]]))
    }
    geom <- if (with_labels) {
      ggrepel::geom_label_repel
    } else {
      ggrepel::geom_text_repel
    }
    current_plot <- current_plot +
      geom(
        data = sim_data, mapping = mapping,
        inherit.aes = FALSE, show.legend = FALSE
      )
  } else {
    xnudge <- diff(ranges$x) / 25
    ynudge <- diff(ranges$y) / 25
    geom <- if (with_labels) ggplot2::geom_label else ggplot2::geom_text
    current_plot <- current_plot +
      geom(
        data = sim_data, mapping = mapping,
        inherit.aes = FALSE, show.legend = FALSE,
        position = ggplot2::position_nudge(x = xnudge, y = ynudge)
      )
    ranges$x[2] <- ranges$x[2] + xnudge
    ranges$y[2] <- ranges$y[2] + ynudge
  }
  list(plot = current_plot, ranges = ranges)
}

#' Disks at the positions of the destinations
#'
#' Draws disks at the positions of the destinations: the first two columns of
#' `sim_data` are the coordinates, `size_var` gives the size of the disks and
#' `colour_var` (if not `NULL`) their colour. The limits of the graph are
#' based on the positions of all the destinations (unless `adjust_limits` is
#' `TRUE`).
#'
#' @param positions matrix of the positions of all the destinations (one row
#'   per destination, coordinates in the first two columns)
#' @param sim_data data frame of the destinations to draw, with their
#'   coordinates in the first two columns, the `size_var` column, the
#'   `colour_var` column (if any) and, when `with_names` is `TRUE`, their
#'   names in the `name` column
#' @param size_var name of the column of `sim_data` mapped to the size of the
#'   disks
#' @param with_names if `TRUE`, the names of the destinations are added (see
#'   `sim_autoplot_add_names()`)
#' @param adjust_limits if `FALSE`, the limits of the graph are the ranges of
#'   `positions` (extended for the nudged names without ggrepel), if `TRUE`,
#'   they are adjusted to the data by ggplot2
#' @param with_labels if `TRUE`, the names are shown as labels instead of
#'   plain text
#' @param colour_var name of the column of `sim_data` mapped to the colour of
#'   the disks, `NULL` (default) for no colour mapping
#' @returns a ggplot object
#' @noRd
sim_autoplot_destination_pos <- function(positions, sim_data, size_var,
                                         with_names, adjust_limits,
                                         with_labels, colour_var = NULL) {
  sim_data_pos_names <- names(sim_data)
  if (is.null(colour_var)) {
    mapping <- ggplot2::aes(
      x = .data[[sim_data_pos_names[1]]],
      y = .data[[sim_data_pos_names[2]]],
      size = .data[[size_var]]
    )
  } else {
    mapping <- ggplot2::aes(
      x = .data[[sim_data_pos_names[1]]],
      y = .data[[sim_data_pos_names[2]]],
      size = .data[[size_var]],
      colour = .data[[colour_var]]
    )
  }
  pre <- ggplot2::ggplot(sim_data, mapping) +
    ggplot2::geom_point()
  ranges <- list(
    x = range(positions[, 1]),
    y = range(positions[, 2])
  )
  if (with_names) {
    plot_with_names <- sim_autoplot_add_names(
      sim_data, with_labels, pre, ranges,
      size_var = size_var
    )
    pre <- plot_with_names$plot
    ranges <- plot_with_names$ranges
  }
  if (!adjust_limits) {
    pre <- pre + ggplot2::lims(
      x = ranges$x,
      y = ranges$y
    )
  }
  pre
}

#' Bar plot of values attached to the destinations
#'
#' `sim_data` has a `destination` factor and a `var_name` column (with
#' possibly several rows per destination, e.g. one per facet). The bars are
#' vertical, from left to right in the order of the destinations, as the
#' columns of the flow matrix, and the names of the destinations are vertical
#' when they would overlap.
#'
#' @param sim_data data frame with a `destination` factor and a `var_name`
#'   column
#' @param var_name name of the column of `sim_data` that gives the heights of
#'   the bars
#' @param with_names if `TRUE`, the horizontal axis is labelled with
#'   `x_labels`, otherwise it has neither ticks nor labels
#' @param x_labels labels of the destinations (names or indexes), used when
#'   `with_names` is `TRUE`
#' @returns a ggplot object
#' @noRd
destination_bar_plot <- function(sim_data, var_name, with_names, x_labels) {
  pre <- ggplot2::ggplot(sim_data, ggplot2::aes(
    x = .data[["destination"]],
    y = .data[[var_name]]
  )) +
    ggplot2::geom_col()
  if (with_names) {
    pre +
      ggplot2::scale_x_discrete(labels = x_labels) +
      rotate_x_names(x_labels)
  } else {
    pre +
      ggplot2::theme(
        axis.ticks.x = ggplot2::element_blank(),
        axis.text.x = ggplot2::element_blank()
      )
  }
}

sim_autoplot <- function(sim, sim_data,
                         sim_data_point,
                         show_points,
                         flows,
                         with_names,
                         with_positions,
                         cut_off,
                         adjust_limits,
                         with_labels,
                         facet_var = NULL,
                         flow_transform = "identity",
                         flow_linewidth = NULL,
                         ...) {
  if (with_positions) {
    if (flows == "destination" || flows == "attractiveness") {
      sim_autoplot_destination_pos(
        destination_positions(sim), sim_data, flows, with_names,
        adjust_limits, with_labels
      )
    } else {
      sim_autoplot_flow_pos(
        sim, sim_data, flows, sim_data_point,
        show_points,
        with_names,
        adjust_limits,
        with_labels,
        list(...),
        facet_var,
        flow_transform,
        flow_linewidth
      )
    }
  } else {
    if (flows == "destination" || flows == "attractiveness") {
      var_name <- ifelse(flows == "destination", "flow", flows)
      x_labels <- destination_names(sim)
      if (is.null(x_labels)) {
        x_labels <- seq_len(nrow(sim_data))
      }
      destination_bar_plot(sim_data, var_name, with_names, x_labels)
    } else {
      full_f <- flows(sim)
      ## discrete axes, in the order of the locations
      sim_data$origin <- factor(sim_data$origin_idx,
        levels = seq_len(nrow(full_f))
      )
      sim_data$destination <- factor(sim_data$destination_idx,
        levels = seq_len(ncol(full_f))
      )
      pre <- ggplot2::ggplot(sim_data, ggplot2::aes(
        y = .data[["origin"]],
        x = .data[["destination"]],
        fill = .data[["flow"]]
      )) +
        ggplot2::geom_raster() +
        flow_fill_scale(flow_transform)
      if (with_names) {
        x_labels <- destination_names(sim)
        if (is.null(x_labels)) {
          x_labels <- seq_len(ncol(full_f))
        }
        y_labels <- origin_names(sim)
        if (is.null(y_labels)) {
          y_labels <- seq_len(nrow(full_f))
        }
        pre +
          ggplot2::scale_x_discrete(
            breaks = seq_along(x_labels),
            labels = x_labels,
            limits = levels(sim_data$destination)
          ) +
          ggplot2::scale_y_discrete(
            breaks = seq_along(y_labels),
            labels = y_labels,
            limits = rev(levels(sim_data$origin))
          ) +
          rotate_x_names(x_labels)
      } else {
        pre +
          ggplot2::theme(
            axis.ticks = ggplot2::element_blank(),
            axis.text = ggplot2::element_blank()
          ) +
          ggplot2::scale_x_discrete(limits = levels(sim_data$destination)) +
          ggplot2::scale_y_discrete(limits = rev(levels(sim_data$origin)))
      }
    }
  }
}

#' Create a complete ggplot for a spatial interaction model
#'
#' This function graphically represents the flows of a spatial interaction
#' model, in different direct or aggregated forms.
#'
#' The graphical representation depends on the values of `flows` and
#' `with_positions`. It is based on the data frame representation produced by
#' [fortify.sim()].
#'
#' If `with_positions` is `FALSE` (default value), the graphical representations
#' are "abstract". Depending on `flows` we have the following representations:
#'
#' -  `"full"`: this is the default case for which the full flow matrix is
#' represented. It is extracted from the spatial interaction model with
#' [flows()] and displayed using a matrix representation with origin locations
#' in rows and destination locations in columns. The colour of a cell
#' corresponds to the intensity of a flow between the corresponding locations.
#' To mimic the standard top-to-bottom reading order of a flow matrix, the top
#' row of the graphical representation corresponds to the first origin location.
#' -  `"destination"`: the function computes the
#' incoming flows for destination locations (using [destination_flow()]) and
#' represents them with a bar plot (each bar is proportional to the incoming
#' flow);
#' -  `"attractiveness"`: the function uses a bar plot to represent the
#' attractivenesses of the destination locations (as given by
#' [attractiveness()]). This is interesting for dynamic models where those
#' values are updated during the iterations (see [blvim()] for details). When
#' the calculation has converged (see [sim_converged()]), both `"destination"`
#' and `"attractiveness"` graphics should be almost identical.
#' -  `"nodal"`: as for `"full"`, the flow matrix is represented, but only
#' with the nodal flows, the other flows being set to zero. The nodal flows are
#' the largest flows of the locations that are not terminals, according to
#' Nystuen and Dacey's definition (see [nd_graph()] and [terminals()]). They
#' are only defined for non bipartite models.
#'
#' When the `with_names` parameter is `TRUE`, the location names
#' ([location_names()]) are used to label the axes of the graphical
#' representation. If names are not specified, they are replaced by indexes.
#' In the matrix representations of the flows and in the bar plots, the
#' destinations are shown from left to right in their order, and their names
#' are displayed vertically when they would overlap otherwise (adding a
#' complete theme such as [ggplot2::theme_light()] cancels this setting).
#'
#' When the  `with_positions` parameter is `TRUE`, the location positions
#' ([location_positions()]) are used to produce more "geographically informed"
#' representations. Note that if no positions are known for the locations,
#' using `with_positions = TRUE` is an error. Depending on `flows` we have the
#' following representations:
#'
#' -  `"full"`: this is the default case for which the full flow matrix is
#' represented. Positions for both origin and destination locations are needed.
#' The representation uses arrows from origin location positions to destination
#' location positions. The thickness of the lines (`linewidth` aesthetic) is
#' proportional to the flows, from 0 for the smallest flow to 1.5 for the
#' largest one (this can be changed with `flow_linewidth`). Only segments that
#' carry a flow above the `cut_off` value are included. When the spatial
#' interaction model is not bipartite (see [sim_is_bipartite()]), zero-length
#' segments corresponding to self-exchanges are removed. The segments are drawn
#' by a layer similar to [ggplot2::geom_segment()], to which the additional
#' parameters in `...` are passed (they must be named): `arrow` (see
#' [ggplot2::arrow()], `NULL` to remove the arrowheads), `arrow.fill`,
#' `lineend`, `linejoin` and fixed aesthetics such as `colour` or `alpha`. The
#' length of the arrowheads given by `arrow` (1.5 mm by default) is the one of
#' the thinnest lines: the arrowheads grow with the width of the lines (by this
#' width), but take at most half of the visible length of the segments. When the
#' flows in both directions between two locations are drawn (in non bipartite
#' models), the two segments are drawn side by side, separated by `separation`
#' mm (0.5 by default, `NULL` to draw them on top of each other). In addition to
#' the individual flows, the representation can include location-based
#' information. If `show_production` is `TRUE`, the production constraints
#' (obtained by [production()]) are shown as disks centred on the origin
#' locations. If `show_destination` is `TRUE`, incoming flows (obtained by
#' [destination_flow()]) are shown as disks centred on the destination
#' locations. If `show_attractiveness` is `TRUE`, attractivenesses (obtained by
#' [attractiveness()]) are shown as disks centred on the destination locations.
#' `show_destination` and `show_attractiveness` are not compatible (only one can
#' be `TRUE`). `show_production` is compatible with `show_destination` or
#' `show_attractiveness` for bipartite models only (see [sim_is_bipartite()]).
#' When disks are used, the segments stop at `gap` mm (0.75 by default) from
#' their border, so that the arrowheads remain visible. The radii of the disks
#' are given by the size scale, which can be replaced (e.g. with
#' [ggplot2::scale_size_continuous()]), assuming the default shape and stroke of
#' [ggplot2::geom_point()]. With or without disks, the segments are kept at
#' `exclusion_radius` mm (another parameter in `...`, 1.5 by default, 0 to
#' draw the segments up to the locations) from the locations, so that the
#' arrowheads that converge on a location without disk do not overlap: the
#' segments stop at the furthest of this distance and of `gap` mm from the
#' disk.
#' -  `"nodal"`: the representation is the one of `"full"` (including the
#' optional disks), restricted to the nodal flows (see above). Each location
#' that is not a terminal is linked to the location to which it sends its
#' largest flow: in a model where the terminals are the active destinations,
#' this shows the catchment areas of the destinations. As all the
#' nodal flows are significant, the thickness of the lines starts by default
#' at 0.25 instead of 0.
#' -  `"destination"`: the function draws a disk at each destination location
#' using for the `size` aesthetic the incoming flow at this destination
#' location (using [destination_flow()]). Only destinations with an incoming
#' flow above the `cut_off` value are included.
#' -  `"attractiveness"`: the function draws a disk at each destination location
#' using for the `size` aesthetic the attractiveness of the destination. When
#' the calculation has converged (see [sim_converged()]), both `"destination"`
#' and `"attractiveness"` graphics should be almost identical. Only destinations
#' with an attractiveness above the `cut_off` value are included.
#'
#' For the position-based representations and when `with_names` is `TRUE`, the
#' names of the destinations are added to the graphical representation. If
#' `with_labels` is `TRUE` the names are represented as labels instead of plain
#' text (see [ggplot2::geom_label()]). If the `ggrepel` package is installed,
#' its functions are used instead of `ggplot2` native functions, and the names
#' are kept away from the disks, whatever the size scale. When disks are
#' used to show aggregated flows, the names match the chosen locations: for
#' destination flow and attractiveness, destination locations are named, while
#' for production, origin locations are named (they can be both named when the
#' model is bipartite).
#'
#' @param object a spatial interaction model object
#' @param flows `"full"` (default), `"destination"`, `"attractiveness"` or
#'   `"nodal"` (non bipartite models only), see details.
#' @param with_names specifies whether the graphical representation includes
#'   location names (`FALSE` by default)
#' @param with_positions specifies whether the graphical representation is based
#'   on location positions (`FALSE` by default)
#' @param show_destination specifies whether the position-based `"full"` or
#'   `"nodal"` flow figure includes a representation of the destination flows
#'   (`FALSE` by default)
#' @param show_attractiveness specifies whether the position-based `"full"` or
#'   `"nodal"` flow figure includes a representation of the attractivenesses
#'   (`FALSE` by default)
#' @param show_production specifies whether the position-based `"full"` or
#'   `"nodal"` flow figure includes a representation of the productions
#'   (`FALSE` by default)
#' @param cut_off cut-off limit for inclusion of a graphical primitive when
#'   `with_positions = TRUE`. In the full flow matrix representation, segments
#'   are removed when their flow is smaller than the cut-off. In the
#'   attractiveness or destination representation, disks are removed when the
#'   corresponding value is below the cut-off.
#' @param adjust_limits if `FALSE` (default value), the limits of the
#'   position-based graph are not adjusted after removing graphical primitives.
#'   This eases comparison between graphical representations with different
#'   cut-off values. If `TRUE`, limits are adjusted to the data using the standard
#'   ggplot2 behaviour.
#' @param with_labels if `FALSE` (default value) names are displayed using plain
#'   text. If `TRUE`, names are shown using labels.
#' @param flow_transform transformation of the scale that represents the
#'   individual flows (`flows = "full"` or `"nodal"`): the width of the lines
#'   when `with_positions` is `TRUE`, the colour of the cells otherwise. It is
#'   the name of a transformation (e.g. `"sqrt"`, or `"log10"` for which zero
#'   flows are missing values) or a transformation object, as for the
#'   `transform` parameter of
#'   [ggplot2::scale_linewidth_continuous()]. The default `"identity"` makes the
#'   representation proportional to the flows. As the flows of the BLV models
#'   are often concentrated on a few destinations, `"sqrt"` can reveal the
#'   smaller flows, which are hardly visible otherwise.
#' @param flow_linewidth range of the widths of the lines that represent the
#'   individual flows when `with_positions` is `TRUE` (`flows = "full"` or
#'   `"nodal"`): two non negative values, the widths of the smallest and of the
#'   largest flows, as for the `range` parameter of
#'   [ggplot2::scale_linewidth_continuous()]. The default `NULL` uses
#'   `c(0, 1.5)` for `"full"` and `c(0.25, 1.5)` for `"nodal"`. Use this
#'   parameter rather than adding a linewidth scale to the plot, which would
#'   replace the scale built from `flow_transform` and `flow_linewidth`.
#' @param ... additional parameters, see details
#' @seealso [fortify.sim()] for the underlying data, [autoplot.sim_list()] for
#'   collections of models, [grid_autoplot()] for models in a data frame, and
#'   [nd_graph()] for the nodal flows.
#' @exportS3Method ggplot2::autoplot
#' @returns a ggplot object
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' flows <- blvim(distances, production, 1.5, 1 / 150, attractiveness,
#'   origin_data = list(
#'     names = french_cities$name[1:10],
#'     positions = positions
#'   ),
#'   destination_data = list(
#'     names = french_cities$name[1:10],
#'     positions = positions
#'   ),
#'   bipartite = FALSE
#' )
#' ggplot2::autoplot(flows)
#' ## bar plots should be almost identical if convergence occurred
#' sim_converged(flows)
#' ggplot2::autoplot(flows, "destination")
#' ggplot2::autoplot(flows, "attractiveness")
#' ## names inclusion
#' ggplot2::autoplot(flows, "destination", with_names = TRUE)
#' ggplot2::autoplot(flows, with_names = TRUE)
#' ## positions
#' ggplot2::autoplot(flows, "attractiveness", with_positions = TRUE) +
#'   ggplot2::scale_size_continuous(range = c(0, 6)) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ggplot2::autoplot(flows, "destination",
#'   with_positions = TRUE,
#'   with_names = TRUE
#' ) +
#'   ggplot2::scale_size_continuous(range = c(0, 6)) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ggplot2::autoplot(flows, "destination",
#'   with_positions = TRUE,
#'   with_names = TRUE, with_labels = TRUE
#' ) +
#'   ggplot2::scale_size_continuous(range = c(0, 6)) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ggplot2::autoplot(flows, with_positions = TRUE) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## line widths proportional to the square root of the flows
#' ggplot2::autoplot(flows, with_positions = TRUE, flow_transform = "sqrt") +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## thicker lines
#' ggplot2::autoplot(flows, with_positions = TRUE, flow_linewidth = c(0, 3)) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## longer and closed arrowheads
#' ggplot2::autoplot(flows,
#'   with_positions = TRUE,
#'   arrow = ggplot2::arrow(length = ggplot2::unit(2.5, "mm"), type = "closed")
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## individual flows combined with destination flows: the segments stop at
#' ## the border of the disks, whatever the size scale
#' ggplot2::autoplot(flows,
#'   with_positions = TRUE,
#'   show_destination = TRUE
#' ) +
#'   ggplot2::scale_size_continuous(range = c(2, 10)) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## more space around the locations for the arrowheads
#' ggplot2::autoplot(flows, with_positions = TRUE, exclusion_radius = 3) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## two-way flows, drawn side by side: a model with more active destinations,
#' ## without the smallest flows, with thicker lines and a wider separation
#' two_way <- blvim(distances, production, 1.2, 1 / 150, attractiveness,
#'   origin_data = list(
#'     names = french_cities$name[1:10],
#'     positions = positions
#'   ),
#'   destination_data = list(
#'     names = french_cities$name[1:10],
#'     positions = positions
#'   ),
#'   bipartite = FALSE
#' )
#' ggplot2::autoplot(two_way,
#'   with_positions = TRUE, show_destination = TRUE, cut_off = 0.05,
#'   flow_linewidth = c(0.5, 2.5), separation = 1
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## no arrowheads, two-way flows on top of each other
#' ggplot2::autoplot(flows,
#'   with_positions = TRUE,
#'   show_destination = TRUE,
#'   arrow = NULL, separation = NULL
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## nodal flows (largest flows of the non terminal locations) combined with
#' ## the attractivenesses
#' ggplot2::autoplot(flows, "nodal",
#'   with_positions = TRUE,
#'   show_attractiveness = TRUE, with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#'
autoplot.sim <- function(object,
                         flows = c(
                           "full", "destination", "attractiveness",
                           "nodal"
                         ),
                         with_names = FALSE,
                         with_positions = FALSE,
                         show_destination = FALSE,
                         show_attractiveness = FALSE,
                         show_production = FALSE,
                         cut_off = 100 * .Machine$double.eps^0.5,
                         adjust_limits = FALSE,
                         with_labels = FALSE,
                         ...,
                         flow_transform = "identity",
                         flow_linewidth = NULL) {
  with_cut_off <- !missing(cut_off)
  with_adjust_limits <- !missing(adjust_limits)
  with_with_labels <- !missing(with_labels)
  with_show_dest <- !missing(show_destination)
  with_show_att <- !missing(show_attractiveness)
  with_show_prod <- !missing(show_production)
  check_autoplot_params(
    object,
    with_names,
    with_positions,
    show_destination,
    show_attractiveness,
    show_production,
    cut_off,
    adjust_limits,
    with_labels
  )
  check_dots_named(list(...))
  flows <- rlang::arg_match(flows)
  check_flow_transform(flow_transform, !missing(flow_transform), flows)
  check_flow_linewidth(
    flow_linewidth, !is.null(flow_linewidth), flows, with_positions
  )
  sim_autoplot_warning(
    with_names, with_positions,
    with_show_dest, with_show_att, with_show_prod,
    show_destination,
    show_attractiveness,
    show_production,
    with_cut_off, cut_off,
    with_adjust_limits, adjust_limits, with_with_labels,
    with_labels
  )
  sim_data <- fortify_sim_internal(object,
    flows = flows,
    with_names = with_names,
    with_positions = with_positions,
    cut_off = cut_off
  )
  show_points <- show_destination || show_attractiveness || show_production
  if (with_positions && flows %in% c("full", "nodal") &&
    (show_points || with_names)) {
    ## without disks, the names of the destinations are shown
    sim_data_point <- fortify_sim_agg(
      object, show_destination,
      show_attractiveness, show_production,
      cut_off
    )
  } else {
    sim_data_point <- NULL
  }
  sim_autoplot(
    object, sim_data, sim_data_point, show_points, flows, with_names, with_positions,
    cut_off,
    adjust_limits, with_labels,
    flow_transform = flow_transform, flow_linewidth = flow_linewidth, ...
  )
}
