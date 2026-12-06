#' Warnings about the unused parameters of the plots of a model
#'
#' Issues a warning for each parameter of [autoplot.sim()] (or of
#' [grid_autoplot()], [location_autoplot()] and the plots of the stability
#' and of the sensitivity) that was given but is not used by the requested
#' representation: without positions, `cut_off`, `adjust_limits`,
#' `with_labels` and the `show_*` parameters; with positions but without
#' names, `with_labels`.
#'
#' @param with_names,with_positions the corresponding parameters of the
#'   calling function
#' @param with_show_dest,with_show_att,with_show_prod `TRUE` when the
#'   corresponding parameter was given
#' @param with_cut_off,with_adjust_limits,with_with_labels `TRUE` when the
#'   corresponding parameter was given
#' @param show_destination,show_attractiveness,show_production the values of
#'   the corresponding parameters, for the messages
#' @param cut_off,adjust_limits,with_labels the values of the corresponding
#'   parameters, for the messages
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly
#' @noRd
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
  invisible(NULL)
}

#' Flow map of a model
#'
#' Draws the individual flows of `sim_data` as arrows (see `geom_flow()`),
#' without the zero length segments of non bipartite models, optionally with
#' the disks of `sim_data_point` (the segments then stop at their border) and
#' the names of the locations. The limits of the map are those of the
#' locations (extended by the names without ggrepel) unless `adjust_limits`
#' is `TRUE`.
#'
#' @param sim the spatial interaction model (only its positions and whether
#'   it is bipartite are used: for [grid_autoplot()], the first model of the
#'   collection)
#' @param sim_data the individual flows, see `individual_flows_df()` (with
#'   the facet column and the `.flow_colour` column of `flow_colour_by` when
#'   needed)
#' @param flows the represented flows (`"full"`, `"nodal"` or `"main"`)
#' @param sim_data_point `NULL` or a list with `data`, the data of the disks
#'   and of the names (see `fortify_sim_agg()`), and `flows`, the name of the
#'   column of the values of the disks
#' @param show_points `TRUE` when the disks are drawn
#' @param with_names,adjust_limits,with_labels as in [autoplot.sim()]
#' @param segment_parameters list of the parameters of the layer of the
#'   arrows given in `...` (see `check_flow_dots()`)
#' @param facet_var name of the facet column, `NULL` without facets
#' @param flow_transform,flow_linewidth,flow_alpha,disk_alpha,disk_size as in
#'   [autoplot.sim()] (validated)
#' @param flow_colour,disk_colour,location_colours as in [autoplot.sim()]
#'   (validated)
#' @param flow_colour_label,disk_colour_label the titles of the colour
#'   legends of `flow_colour_by` and `disk_colour_by`
#' @param name_avoid `NULL` when the names do not avoid the arrows, otherwise
#'   a list with the `threshold` and the `size` of the repulsion (see
#'   `check_name_params()`)
#' @param name_locations `"values"` (default) to name the destinations, `"all"`
#'   to name also the origins of the drawn flows
#' @returns a ggplot object
#' @noRd
sim_autoplot_flow_pos <- function(sim, sim_data, flows,
                                  sim_data_point,
                                  show_points,
                                  with_names,
                                  adjust_limits,
                                  with_labels,
                                  segment_parameters,
                                  facet_var = NULL,
                                  flow_transform = "identity",
                                  flow_linewidth = NULL,
                                  flow_alpha = 1,
                                  disk_alpha = 1,
                                  disk_size = 6,
                                  flow_colour = NULL,
                                  disk_colour = NULL,
                                  location_colours = NULL,
                                  flow_colour_label = NULL,
                                  disk_colour_label = NULL,
                                  name_avoid = NULL,
                                  name_locations = "values") {
  ## coordinates of the origins (see individual_flows_df())
  sim_data_names <- names(sim_data)[1:2]
  if (!sim_is_bipartite(sim)) {
    ## we remove zero length segments
    sim_data <- sim_data[sim_data[[sim_data_names[1]]] != sim_data$xend |
      sim_data[[sim_data_names[2]]] != sim_data$yend, ]
  }
  segment_parameters <- default_segment_parameters(segment_parameters)
  ## replaces the deprecated alpha of ... (see dots_flow_alpha())
  segment_parameters$alpha <- flow_alpha
  ## replaces the deprecated colour of ... (see dots_colour())
  segment_parameters$colour <- NULL
  segment_parameters$color <- NULL
  if (!is.null(flow_colour)) {
    segment_parameters$colour <- flow_colour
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
  segment_mapping <- ggplot2::aes(
    x = .data[[sim_data_names[1]]],
    y = .data[[sim_data_names[2]]],
    group = .data[[".segment"]],
    linewidth = .data[["flow"]]
  )
  if (!is.null(segment_data[[".flow_colour"]])) {
    ## flow_colour_by (see add_flow_colour())
    segment_mapping$colour <-
      ggplot2::aes(colour = .data[[".flow_colour"]])$colour
  }
  pre <- ggplot2::ggplot(segment_data, segment_mapping) +
    do.call(geom_flow, segment_parameters) +
    flow_linewidth_scale(flows, flow_transform, flow_linewidth)
  if (!is.null(segment_data[[".flow_colour"]])) {
    pre <- pre + ggplot2::labs(colour = flow_colour_label)
  }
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
      disk_mapping <- ggplot2::aes(
        x = .data[[sim_data_pos_names[1]]],
        y = .data[[sim_data_pos_names[2]]],
        size = .data[[sim_data_point$flows]],
        fill = .data[["type"]]
      )
    } else {
      disk_mapping <- ggplot2::aes(
        x = .data[[sim_data_pos_names[1]]],
        y = .data[[sim_data_pos_names[2]]],
        size = .data[[sim_data_point$flows]]
      )
      if (!is.null(sim_data_point$data[[".disk_colour"]])) {
        ## disk_colour_by (see disk_colour_values())
        disk_mapping$fill <-
          ggplot2::aes(fill = .data[[".disk_colour"]])$fill
        pre <- pre + ggplot2::labs(fill = disk_colour_label)
      }
    }
    pre <- pre + disk_layer(disk_mapping, disk_alpha,
      colour = disk_colour,
      data = sim_data_point$data, inherit.aes = FALSE
    )
    ## areas proportional to the values (the segments use the same scale)
    pre <- pre + ggplot2::scale_size_area(max_size = disk_size)
    if (!is.null(sim_data_point$data[["type"]]) &&
      !is.null(location_colours)) {
      pre <- pre + ggplot2::scale_fill_manual(values = c(
        production = location_colours[["origin"]],
        destination = location_colours[["destination"]],
        attractiveness = location_colours[["destination"]]
      ))
    }
  }
  if (with_names) {
    name_data <- sim_data_point$data
    if (name_locations == "all") {
      name_data <- add_arrow_end_names(name_data, sim_data, facet_var)
    }
    plot_with_names <- sim_autoplot_add_names(
      name_data, with_labels,
      pre, ranges,
      size_var = if (show_points) sim_data_point$flows,
      avoid_points = name_avoid_points(sim_data, name_avoid, ranges, facet_var),
      avoid_size = name_avoid$size
    )
    pre <- plot_with_names$plot
    ranges <- plot_with_names$ranges
  }
  if (!adjust_limits) {
    pre <- pre + map_limits(ranges)
  }
  pre
}

#' Add the names of the locations to a position-based plot
#'
#' With ggrepel, the names are repelled from each other and, when `size_var`
#' is not `NULL`, from the disks whose values are in the `size_var` column.
#' The values go through the size scale of the plot, as for the disks, and the
#' scaled size gives the size of the points avoided by ggrepel (`point.size`),
#' the names keeping the default font size. The locations whose value is `NA`
#' in the `size_var` column have no disk: their names avoid the zone of the
#' maps without disks (see `name_avoid_data()`). The names are also repelled
#' from the points of `avoid_points` (points along the arrows of the flow
#' maps, see `flow_avoid_points()`), added to the data of the layer as rows
#' with an empty name, which ggrepel avoids without drawing anything: the size
#' of their zones is `avoid_size`, and the labels are then never dropped
#' (`max.overlaps = Inf`). Without
#' `avoid_points` and without locations without disk, the layer is the one of
#' the names alone. Without ggrepel, the names are nudged to the top right of
#' the locations (by 1/25 of the ranges), the upper limits of the ranges are
#' extended accordingly, and `avoid_points` is not used.
#'
#' @param sim_data data frame whose first two columns are the coordinates of
#'   the locations, with their names in the `name` column (and the values of
#'   the disks in the `size_var` column, plus the facet column when the plot
#'   has facets)
#' @param with_labels if `TRUE`, the names are shown as labels instead of
#'   plain text
#' @param current_plot the ggplot object to which the names are added
#' @param ranges list with the ranges `x` and `y` of the coordinates of the
#'   plot, used for the nudges
#' @param size_var name of the column of `sim_data` that contains the values
#'   of the disks, `NULL` (default) without disks or with disks of constant
#'   size
#' @param point_size size of the disks when they all have the same size
#'   (`point.size` of ggrepel), `NULL` (default) otherwise
#' @param avoid_points `NULL` (default) or a data frame of the points avoided
#'   by the names, whose first two columns are their coordinates, followed by
#'   the facet column when the plot has facets
#' @param avoid_size size of the zones around `avoid_points` (`point.size` of
#'   ggrepel)
#' @returns a list with `plot`, the plot with the names, and `ranges`, the
#'   ranges extended to include the nudged names (unchanged with ggrepel)
#' @noRd
sim_autoplot_add_names <- function(sim_data, with_labels, current_plot,
                                   ranges, size_var = NULL,
                                   point_size = NULL, avoid_points = NULL,
                                   avoid_size = 1) {
  sim_data_pos_names <- names(sim_data)
  mapping <- ggplot2::aes(
    x = .data[[sim_data_pos_names[1]]],
    y = .data[[sim_data_pos_names[2]]],
    label = .data[["name"]]
  )
  if (has_ggrepel()) {
    with_avoid <- !is.null(avoid_points) && nrow(avoid_points) > 0
    without_disk <- !is.null(size_var) && anyNA(sim_data[[size_var]])
    params <- list(inherit.aes = FALSE, show.legend = FALSE)
    if (with_avoid || without_disk) {
      ## the point.size of each row is given by its .avoid column: NA for the
      ## locations with a disk (the scaled size of the disk is used), a
      ## constant size for the other locations, avoid_size for the points of
      ## the arrows
      sim_data <- name_avoid_data(
        sim_data, size_var, point_size, avoid_points, avoid_size
      )
      if (!is.null(size_var)) {
        mapping$size <- rlang::quo(ggplot2::stage(
          .data[[!!size_var]],
          after_scale = 3.88
        ))
        mapping$point.size <- rlang::quo(ggplot2::stage(
          .data[[".avoid"]],
          after_scale = ifelse(is.na(.data[["point.size"]]),
            .data[["size"]], .data[["point.size"]]
          )
        ))
      } else {
        mapping$point.size <- rlang::quo(.data[[".avoid"]])
      }
      if (with_avoid) {
        ## otherwise ggrepel drops most of the names
        params$max.overlaps <- Inf
      }
    } else {
      if (!is.null(size_var)) {
        mapping$size <- rlang::quo(ggplot2::stage(
          .data[[!!size_var]],
          after_scale = 3.88
        ))
        mapping$point.size <-
          rlang::quo(ggplot2::after_scale(.data[["size"]]))
      }
      if (!is.null(point_size)) {
        params$point.size <- point_size
      }
    }
    geom <- if (with_labels) {
      ggrepel::geom_label_repel
    } else {
      ggrepel::geom_text_repel
    }
    params <- c(list(data = sim_data, mapping = mapping), params)
    current_plot <- current_plot + do.call(geom, params)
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

#' Data of the names with the zones they avoid
#'
#' Adds to the data of the names (see `sim_autoplot_add_names()`) a `.avoid`
#' column, the `point.size` of ggrepel of each row (`NA` when it is the
#' scaled size of the disk), and the rows of the points avoided by the names,
#' with an empty name. The locations without disk (`NA` in the `size_var`
#' column) get the `point.size` of the maps without disks: `point_size`, or
#' the default of ggrepel (1), which keeps their names off the arrows that
#' start or end there.
#'
#' @param sim_data,size_var,point_size,avoid_points,avoid_size see
#'   `sim_autoplot_add_names()`
#' @returns `sim_data` with the `.avoid` column, followed by one row per
#'   point of `avoid_points` (`NA` in the columns that are not set, among
#'   which the `size_var` column), with its names as a character vector
#' @noRd
name_avoid_data <- function(sim_data, size_var, point_size, avoid_points,
                            avoid_size) {
  ## the default point.size of ggrepel
  location_size <- if (is.null(point_size)) 1 else point_size
  if (!is.null(size_var)) {
    sim_data$.avoid <- ifelse(is.na(sim_data[[size_var]]),
      location_size, NA_real_
    )
  } else {
    sim_data$.avoid <- location_size
  }
  if (is.null(avoid_points) || nrow(avoid_points) == 0) {
    return(sim_data)
  }
  sim_data$name <- as.character(sim_data$name)
  ## rows of missing values, with the types of the columns of sim_data
  extra <- sim_data[rep(NA_integer_, nrow(avoid_points)), , drop = FALSE]
  extra[[1]] <- avoid_points[[1]]
  extra[[2]] <- avoid_points[[2]]
  for (column in names(avoid_points)[-(1:2)]) {
    extra[[column]] <- avoid_points[[column]]
  }
  extra$name <- ""
  extra$.avoid <- avoid_size
  sim_data <- rbind(sim_data, extra)
  rownames(sim_data) <- NULL
  sim_data
}

#' Points of the arrows avoided by the names of a flow map
#'
#' Places points along the drawn arrows whose flow is at least the fraction
#' `threshold` of the largest drawn flow: the names of the map avoid them
#' (see `sim_autoplot_add_names()`). Each selected arrow, from its origin to
#' its destination, gets `m = max(1, floor(length / spacing))` points at the
#' fractions `(k - 0.5) / m` of its length, `k = 1, ..., m`, which exclude its
#' ends (the locations), with a spacing of 1/50 of the largest range of the
#' coordinates of the map. Each point carries the facet value of its arrow, so
#' that it is only avoided in its panel.
#'
#' @param segments data frame of the drawn arrows, with the coordinates of
#'   their origins in the first two columns, those of their destinations in
#'   the `xend` and `yend` columns, their flows in the `flow` column (and the
#'   facet column)
#' @param threshold the fraction of the largest drawn flow above which the
#'   arrows are avoided, between 0 and 1
#' @param ranges list with the ranges `x` and `y` of the coordinates of the
#'   map
#' @param facet_var name of the facet column of `segments`, `NULL` (default)
#'   without facets
#' @returns `NULL` when no arrow is drawn, otherwise a data frame of the
#'   points, whose first two columns are their coordinates (named as in
#'   `segments`), followed by the facet column (if any)
#' @noRd
flow_avoid_points <- function(segments, threshold, ranges, facet_var = NULL) {
  flows <- segments$flow
  if (nrow(segments) == 0 || all(is.na(flows))) {
    return(NULL)
  }
  selected <- segments[which(flows >= threshold * max(flows, na.rm = TRUE)), ,
    drop = FALSE
  ]
  spacing <- max(diff(ranges$x), diff(ranges$y)) / 50
  dx <- selected$xend - selected[[1]]
  dy <- selected$yend - selected[[2]]
  if (spacing > 0) {
    m <- pmax(1, floor(sqrt(dx^2 + dy^2) / spacing))
  } else {
    m <- rep(1, nrow(selected))
  }
  arrow <- rep(seq_len(nrow(selected)), m)
  fraction <- (sequence(m) - 0.5) / m[arrow]
  points <- data.frame(
    selected[[1]][arrow] + fraction * dx[arrow],
    selected[[2]][arrow] + fraction * dy[arrow]
  )
  names(points) <- names(segments)[1:2]
  if (!is.null(facet_var)) {
    points[[facet_var]] <- selected[[facet_var]][arrow]
  }
  points
}

#' Points avoided by the names of a flow map, if any
#'
#' @param segments,ranges,facet_var see `flow_avoid_points()`
#' @param name_avoid `NULL` when the names do not avoid the arrows, otherwise
#'   a list whose `threshold` is the fraction of the largest drawn flow above
#'   which the arrows are avoided (see `check_name_params()`)
#' @returns the points of `flow_avoid_points()`, or `NULL` when the names do
#'   not avoid the arrows or without ggrepel
#' @noRd
name_avoid_points <- function(segments, name_avoid, ranges, facet_var = NULL) {
  if (is.null(name_avoid) || !has_ggrepel()) {
    return(NULL)
  }
  flow_avoid_points(segments, name_avoid$threshold, ranges, facet_var)
}

#' Add the names of the ends of the drawn arrows
#'
#' Adds to the data of the names of a flow map the locations at an end
#' (origin or destination) of a drawn arrow that are not already named, each
#' location being named once (per panel with facets). The locations are
#' identified by their coordinates and their name.
#'
#' @param name_data data frame of the named locations, whose first two
#'   columns are their coordinates, with their names in the `name` column
#'   (and the facet column)
#' @param segments data frame of the drawn arrows, with the coordinates of
#'   their origins in the first two columns, those of their destinations in
#'   the `xend` and `yend` columns, the names of their ends in the
#'   `origin_name` and `destination_name` columns (and the facet column)
#' @param facet_var name of the facet column, `NULL` (default) without facets
#' @returns `name_data` followed by one row per added location, with `NA` in
#'   the columns other than the coordinates, the name and the facet column
#' @noRd
add_arrow_end_names <- function(name_data, segments, facet_var = NULL) {
  ends <- data.frame(
    x = c(segments[[1]], segments$xend),
    y = c(segments[[2]], segments$yend),
    name = c(segments$origin_name, segments$destination_name)
  )
  if (!is.null(facet_var)) {
    ends$facet <- rep(segments[[facet_var]], 2)
  }
  location_key <- function(x, y, name, facet) {
    paste(x, y, name, if (!is.null(facet_var)) facet, sep = "\r")
  }
  end_keys <- location_key(ends$x, ends$y, ends$name, ends$facet)
  named_keys <- location_key(
    name_data[[1]], name_data[[2]], name_data$name,
    if (!is.null(facet_var)) name_data[[facet_var]]
  )
  ends <- ends[!duplicated(end_keys) & !end_keys %in% named_keys, ,
    drop = FALSE
  ]
  if (nrow(ends) == 0) {
    return(name_data)
  }
  ## rows of missing values, with the types of the columns of name_data
  extra <- name_data[rep(NA_integer_, nrow(ends)), , drop = FALSE]
  extra[[1]] <- ends$x
  extra[[2]] <- ends$y
  extra$name <- ends$name
  if (!is.null(facet_var)) {
    extra[[facet_var]] <- ends$facet
  }
  name_data <- rbind(name_data, extra)
  rownames(name_data) <- NULL
  name_data
}

#' Layer of the disks of the maps
#'
#' Draws the disks of the position-based maps with `ggplot2::geom_point()` and
#' shape 21, a circle filled with the `fill` aesthetic and bordered with the
#' `colour` aesthetic. The colour of the disks is their fill and their border
#' has the same colour (`ggplot2::after_scale()`), so that the disks look as
#' with the default shape (19) while the colour scale remains available for
#' the segments of the flow maps (the layer is not part of the colour legend
#' when `mapping` maps `fill`). Unless `mapping` maps `fill`, the disks have
#' the default colour of the points, which follows the theme of the plot (its
#' `ink` with ggplot2 4, black with a light theme). The keys of the size
#' legend have no fill: they get the same colour as the disks without mapped
#' fill (a missing fill is replaced by the colour after the scales). With the
#' default stroke (0.5), the disks have the size of the default shape, which
#' `flow_point_radius()` uses to stop the segments at their border.
#'
#' @param mapping the aesthetic mapping of the layer, created by
#'   `ggplot2::aes()`
#' @param disk_alpha transparency of the disks (1 for opaque disks)
#' @param colour a fixed colour of the disks, `NULL` (default) for the
#'   default colour of the points; not used when `mapping` maps `fill`
#' @param ... other parameters of `ggplot2::geom_point()`, e.g. `data` and
#'   `inherit.aes`
#' @returns a ggplot2 layer
#' @noRd
disk_layer <- function(mapping, disk_alpha = 1, colour = NULL, ...) {
  if (rlang::has_name(mapping, "fill")) {
    fill <- mapping$fill
    mapping$fill <- ggplot2::aes(fill = ggplot2::stage(!!fill,
      after_scale = ifelse(is.na(.data$fill), .data$colour, .data$fill)
    ))$fill
    mapping$colour <- ggplot2::aes(colour = ggplot2::after_scale(
      ifelse(is.na(.data$fill), .data$colour, .data$fill)
    ))$colour
    ## the border follows the fill: the disks stay out of the colour legend,
    ## which belongs to the arrows of the flow maps (flow_colour_by)
    return(ggplot2::geom_point(mapping,
      shape = 21, alpha = disk_alpha,
      show.legend = c(colour = FALSE), ...
    ))
  } else {
    mapping$fill <- ggplot2::aes(
      fill = ggplot2::after_scale(.data$colour)
    )$fill
    if (!is.null(colour)) {
      ## a fixed colour: the fixed aesthetics are applied after the
      ## modifiers, so the fill is fixed too
      return(ggplot2::geom_point(mapping,
        shape = 21, alpha = disk_alpha,
        colour = colour, fill = colour, ...
      ))
    }
  }
  ggplot2::geom_point(mapping, shape = 21, alpha = disk_alpha, ...)
}

#' Disks at the positions of the destinations
#'
#' Draws disks at the positions of the destinations: the first two columns of
#' `sim_data` are the coordinates, `size_var` gives the size of the disks (their
#' area is proportional to `size_var`, see `ggplot2::scale_size_area()`) and
#' `fill_var` (if not `NULL`) their colour, the `fill` aesthetic of the disks
#' (see `disk_layer()`). The limits of the graph are based on the positions of
#' all the destinations (unless `adjust_limits` is `TRUE`).
#'
#' @param positions matrix of the positions of all the destinations (one row
#'   per destination, coordinates in the first two columns)
#' @param sim_data data frame of the destinations to draw, with their
#'   coordinates in the first two columns, the `size_var` column, the
#'   `fill_var` column (if any) and, when `with_names` is `TRUE`, their
#'   names in the `name` column
#' @param size_var name of the column of `sim_data` mapped to the size of the
#'   disks, or `NULL` for disks of constant size `disk_size`
#' @param with_names if `TRUE`, the names of the destinations are added (see
#'   `sim_autoplot_add_names()`)
#' @param adjust_limits if `FALSE`, the limits of the graph are the ranges of
#'   `positions` (extended for the nudged names without ggrepel), if `TRUE`,
#'   they are adjusted to the data by ggplot2
#' @param with_labels if `TRUE`, the names are shown as labels instead of
#'   plain text
#' @param fill_var name of the column of `sim_data` mapped to the colour of
#'   the disks (their `fill`), `NULL` (default) for disks of the default
#'   colour of the theme
#' @param disk_alpha transparency of the disks (default 1, opaque disks)
#' @param disk_size size of the largest disk (default 6), the `max_size`
#'   parameter of `ggplot2::scale_size_area()`
#' @param size_limits limits of the size scale, `NULL` (default) for the
#'   range of the values: the largest disk corresponds to the upper limit
#' @param size_breaks breaks of the size scale, `NULL` (default) for the
#'   default breaks of ggplot2
#' @param disk_colour the colour of the disks when `fill_var` is `NULL`,
#'   `NULL` (default) for the default colour of the theme
#' @returns a ggplot object
#' @noRd
sim_autoplot_destination_pos <- function(positions, sim_data, size_var,
                                         with_names, adjust_limits,
                                         with_labels, fill_var = NULL,
                                         disk_alpha = 1, disk_size = 6,
                                         size_limits = NULL,
                                         size_breaks = NULL,
                                         disk_colour = NULL) {
  sim_data_pos_names <- names(sim_data)
  mapping <- ggplot2::aes(
    x = .data[[sim_data_pos_names[1]]],
    y = .data[[sim_data_pos_names[2]]]
  )
  if (!is.null(size_var)) {
    mapping$size <- ggplot2::aes(size = .data[[size_var]])$size
  }
  if (!is.null(fill_var)) {
    mapping$fill <- ggplot2::aes(fill = .data[[fill_var]])$fill
  }
  if (is.null(size_breaks)) {
    size_breaks <- ggplot2::waiver()
  }
  if (is.null(size_var)) {
    pre <- ggplot2::ggplot(sim_data, mapping) +
      disk_layer(mapping, disk_alpha, colour = disk_colour, size = disk_size)
  } else {
    pre <- ggplot2::ggplot(sim_data, mapping) +
      disk_layer(mapping, disk_alpha, colour = disk_colour) +
      ggplot2::scale_size_area(
        max_size = disk_size, limits = size_limits, breaks = size_breaks
      )
  }
  ranges <- list(
    x = range(positions[, 1]),
    y = range(positions[, 2])
  )
  if (with_names) {
    plot_with_names <- sim_autoplot_add_names(
      sim_data, with_labels, pre, ranges,
      size_var = size_var,
      point_size = if (is.null(size_var)) disk_size
    )
    pre <- plot_with_names$plot
    ranges <- plot_with_names$ranges
  }
  if (!adjust_limits) {
    pre <- pre + map_limits(ranges)
  }
  pre
}

#' Bar plot of values attached to the destinations
#'
#' `sim_data` has an index column of the destinations and a `var_name` column
#' (with possibly several rows per destination, e.g. one per facet). The bars
#' are vertical, from left to right in the order of the destinations, as the
#' columns of the flow matrix, and the names of the destinations are vertical
#' when they would overlap. The horizontal axis is discrete: an integer index
#' column is converted to a factor.
#'
#' @param sim_data data frame with an index column of the destinations
#'   (integer or factor) and a `var_name` column
#' @param var_name name of the column of `sim_data` that gives the heights of
#'   the bars
#' @param with_names if `TRUE`, the horizontal axis is labelled with
#'   `x_labels`, otherwise it has neither ticks nor labels
#' @param x_labels labels of the destinations (names or indexes), used when
#'   `with_names` is `TRUE`
#' @param location the locations, `"destination"` by default (`"origin"` for
#'   values of the origins): the title of the horizontal axis
#' @param index name of the index column of `sim_data`, `location` followed
#'   by `"_idx"` by default (`destination_idx` or `origin_idx`)
#' @param geom the layer of the values, bars by default
#' @returns a ggplot object
#' @noRd
destination_bar_plot <- function(sim_data, var_name, with_names, x_labels,
                                 location = "destination",
                                 index = paste(location, "idx", sep = "_"),
                                 geom = ggplot2::geom_col()) {
  locations <- sim_data[[index]]
  if (!is.factor(locations)) {
    locations <- factor(locations)
  }
  sim_data$.location <- locations
  pre <- ggplot2::ggplot(sim_data, ggplot2::aes(
    x = .data[[".location"]],
    y = .data[[var_name]]
  )) +
    geom +
    ggplot2::labs(x = location)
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

#' Plot of a model from its data
#'
#' Builds the plot of [autoplot.sim()] (one panel of [grid_autoplot()])
#' from the data computed by `fortify_sim_internal()`: a map of the values
#' of the destinations or a flow map (see `sim_autoplot_flow_pos()`) with
#' positions, a bar plot of the destinations or a matrix of the flows
#' without positions.
#'
#' @param sim the spatial interaction model (for [grid_autoplot()], the first
#'   model of the collection, which gives the names and positions of the
#'   locations)
#' @param sim_data the data of the plot, see `fortify_sim_internal()`
#' @param sim_data_point,show_points the disks of the flow maps, see
#'   `sim_autoplot_flow_pos()`
#' @param flows,with_names,with_positions,cut_off,adjust_limits,with_labels
#'   as in [autoplot.sim()]
#' @param facet_var name of the facet column, `NULL` without facets
#' @param flow_transform,flow_linewidth,flow_alpha,disk_alpha,disk_size as in
#'   [autoplot.sim()] (validated)
#' @param flow_colour,disk_colour,location_colours as in [autoplot.sim()]
#'   (validated)
#' @param flow_colour_label,disk_colour_label,name_avoid,name_locations see
#'   `sim_autoplot_flow_pos()`
#' @param ... the parameters of the layer of the arrows (see
#'   `check_flow_dots()`)
#' @returns a ggplot object
#' @noRd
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
                         flow_alpha = 1,
                         disk_alpha = 1,
                         disk_size = 6,
                         flow_colour = NULL,
                         disk_colour = NULL,
                         location_colours = NULL,
                         flow_colour_label = NULL,
                         disk_colour_label = NULL,
                         name_avoid = NULL,
                         name_locations = "values",
                         ...) {
  if (with_positions) {
    if (flows == "destination" || flows == "attractiveness") {
      with_disk_colour <- !is.null(sim_data[[".disk_colour"]])
      pre <- sim_autoplot_destination_pos(
        destination_positions(sim), sim_data, flows, with_names,
        adjust_limits, with_labels,
        fill_var = if (with_disk_colour) ".disk_colour",
        disk_alpha = disk_alpha, disk_size = disk_size,
        disk_colour = disk_colour
      )
      if (with_disk_colour) {
        pre <- pre + ggplot2::labs(fill = disk_colour_label)
      }
      pre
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
        flow_linewidth,
        flow_alpha,
        disk_alpha,
        disk_size,
        flow_colour,
        disk_colour,
        location_colours,
        flow_colour_label,
        disk_colour_label,
        name_avoid = name_avoid,
        name_locations = name_locations
      )
    }
  } else {
    if (flows == "destination" || flows == "attractiveness") {
      x_labels <- destination_names(sim)
      if (is.null(x_labels)) {
        x_labels <- seq_len(nrow(sim_data))
      }
      pre <- destination_bar_plot(sim_data, flows, with_names, x_labels)
      if (flows == "destination") {
        ## the incoming flows are in the destination column
        pre + ggplot2::labs(y = "flow")
      } else {
        pre
      }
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

#' Validate the colour parameters of the maps of a model
#'
#' Validates `flow_colour`, `disk_colour` (single colours or `NULL`) and
#' `location_colours` (`NULL` or the colours named `"origin"` and
#' `"destination"`) of `autoplot.sim()` and `grid_autoplot()`, and warns
#' about those that the representation does not use: `flow_colour` and
#' `flow_colour_by` are used by the flow maps, `disk_colour` and
#' `disk_colour_by` when the disks have a single kind (the maps of the
#' destination values, or a flow map with a single kind of disks), and
#' `location_colours` when the productions and the destination values are
#' both shown as disks. The function aborts when a fixed colour and a
#' mapping are both given for the same elements, and when `disk_colour_by`
#' is given for disks of two kinds, whose colour gives their kind.
#'
#' @param flow_colour,disk_colour,location_colours the colour parameters
#' @param with_flow_colour `TRUE` when `flow_colour` (or the deprecated
#'   `colour` of `...`) was given
#' @param flows,with_positions the representation, as in `autoplot.sim()`
#' @param show_destination,show_attractiveness,show_production the disks of
#'   the flow maps, as in `autoplot.sim()`
#' @param with_flow_colour_by,with_disk_colour_by `TRUE` when
#'   `flow_colour_by` or `disk_colour_by` was given
#' @param call caller environment for proper error reporting
#' @returns `location_colours`, ordered as `c("origin", "destination")`
#' @noRd
check_sim_colours <- function(flow_colour, with_flow_colour,
                              disk_colour, location_colours,
                              flows, with_positions,
                              show_destination, show_attractiveness,
                              show_production,
                              with_flow_colour_by = FALSE,
                              with_disk_colour_by = FALSE,
                              call = rlang::caller_env()) {
  check_colour_param(flow_colour, "flow_colour", call = call)
  check_colour_param(disk_colour, "disk_colour", call = call)
  location_colours <- check_colour_param(location_colours, "location_colours",
    levels = c("origin", "destination"), call = call
  )
  if (with_flow_colour && with_flow_colour_by) {
    cli::cli_abort(
      c("{.arg flow_colour} and {.arg flow_colour_by} cannot be used together",
        "i" = "Use {.arg flow_colour} for a single colour of the arrows and
{.arg flow_colour_by} to colour them by a value."
      ),
      call = call
    )
  }
  if (!is.null(disk_colour) && with_disk_colour_by) {
    cli::cli_abort(
      c("{.arg disk_colour} and {.arg disk_colour_by} cannot be used together",
        "i" = "Use {.arg disk_colour} for a single colour of the disks and
{.arg disk_colour_by} to colour them by a value."
      ),
      call = call
    )
  }
  flow_lines <- with_positions && flows %in% individual_flow_types()
  disk_kinds <- show_production + (show_destination || show_attractiveness)
  if (with_disk_colour_by && flow_lines && disk_kinds == 2) {
    cli::cli_abort(
      c("{.arg disk_colour_by} cannot be used when the productions and the
destination values are both shown as disks",
        "i" = "The colour of the disks gives then their kind (see
{.arg location_colours})."
      ),
      call = call
    )
  }
  disk_used <- with_positions && (!flow_lines || disk_kinds == 1)
  warn_unused_colours(
    given = c(
      flow_colour = with_flow_colour,
      flow_colour_by = with_flow_colour_by,
      disk_colour = !is.null(disk_colour),
      disk_colour_by = with_disk_colour_by,
      location_colours = !is.null(location_colours)
    ),
    used = c(
      flow_colour = flow_lines,
      flow_colour_by = flow_lines,
      disk_colour = disk_used,
      disk_colour_by = disk_used,
      location_colours = flow_lines && disk_kinds == 2
    ),
    reasons = c(
      flow_colour = "when the individual flows are drawn as arrows, with
{.code with_positions = TRUE}",
      flow_colour_by = "when the individual flows are drawn as arrows, with
{.code with_positions = TRUE}",
      disk_colour = "when the disks have a single kind, with
{.code with_positions = TRUE}",
      disk_colour_by = "when the disks have a single kind, with
{.code with_positions = TRUE}",
      location_colours = "when the productions and the destination values
are both shown as disks (bipartite models)"
    ),
    call = call
  )
  location_colours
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
#' the calculation has converged (see [sim_converged()]), the incoming flow of
#' each destination is its attractiveness multiplied by its conversion factor
#' (see [sim_conversion()]): the `"destination"` and `"attractiveness"`
#' graphics are then almost identical when all the conversion factors are
#' equal to one (the default), identical up to scale when they are equal, and
#' different otherwise.
#' -  `"nodal"`: as for `"full"`, the flow matrix is represented, but only
#' with the nodal flows, the other flows being set to zero. The nodal flows are
#' the largest flows of the locations that are not terminals, according to
#' Nystuen and Dacey's definition (see [nd_graph()] and [terminals()]). They
#' are only defined for non bipartite models.
#' -  `"main"`: as for `"nodal"`, the flow matrix is represented, but only with
#' the main flows, the other flows being set to zero. The main flows of an
#' origin are the flows to its main destinations, those to which it sends at
#' least `1 - main_tolerance` times its largest flow (see [main_flows()]): each
#' row has at least one non zero cell, and several ones when the largest flows
#' of the origin are tied or almost tied. Contrarily to the nodal flows, the
#' main flows are defined for all the models, bipartite or not, and for all
#' the origins. In non bipartite models, the flow of a location to itself
#' competes as any other flow: the main destination of a location can be
#' itself (a cell of the diagonal).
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
#' `lineend` and `linejoin`. The segments have the default colour of the
#' theme (black with the default theme), the colour `flow_colour`, or
#' colours that show a value of the flows (`flow_colour_by`, see the section
#' "Colours mapped to values"). They
#' are opaque by default: `flow_alpha` sets their transparency (e.g. to keep
#' the names readable where they overlap the arrows). The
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
#' The areas of the disks are proportional to the values they represent
#' ([ggplot2::scale_size_area()]), the largest value giving a disk of size
#' `disk_size` (6 by default). The disks are opaque by default: `disk_alpha`
#' sets their transparency. They have the default colour of the points of the
#' theme (black with the default theme), the colour `disk_colour`, or colours
#' that show a value of the locations (`disk_colour_by`, see the section
#' "Colours mapped to values"). When
#' both productions and destination values are shown, the disks are coloured
#' by kind of location instead, with the colours of `location_colours` (by
#' default those of the default fill scale of ggplot2). When disks are used,
#' the
#' segments stop at `gap` mm (0.75 by default) from their border, so that the
#' arrowheads remain visible. Use `disk_size` rather than adding a size scale
#' to the plot, which would replace the scale built by the function (ggplot2
#' reports it): the segments still stop at the border of the disks with
#' another size scale, assuming the default stroke of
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
#' -  `"main"`: the representation is the one of `"nodal"` (including the
#' optional disks and the thickness of the lines starting at 0.25), restricted
#' to the main flows (see above): each origin is linked to its main
#' destinations, which shows where the trips of each location mainly go, also
#' in bipartite models. As the zero-length segments of `"full"`, the main flow
#' of a location to itself (in non bipartite models) is not drawn: a location
#' whose main destination is itself has no outgoing arrow (it has outgoing
#' arrows when other destinations are almost tied with itself).
#' -  `"destination"`: the function draws a disk at each destination location,
#' with an area proportional to the incoming flow at this destination
#' location (using [destination_flow()]). Only destinations with an incoming
#' flow above the `cut_off` value are included. As above, the disks are opaque
#' and of the colour of the theme by default (see `disk_alpha` and
#' `disk_colour`), and the size of the largest disk is given by `disk_size`.
#' -  `"attractiveness"`: the function draws a disk at each destination
#' location, with an area proportional to the attractiveness of the
#' destination. When the calculation has converged (see [sim_converged()]),
#' the `"destination"` and `"attractiveness"` graphics are almost identical
#' when all the conversion factors are equal to one (see [sim_conversion()]),
#' and differ by these factors otherwise. Only destinations
#' with an attractiveness above the `cut_off` value are included.
#'
#' For the position-based representations and when `with_names` is `TRUE`, the
#' names of the destinations are added to the graphical representation. If
#' `with_labels` is `TRUE` the names are represented as labels instead of plain
#' text (see [ggplot2::geom_label()]). If the `ggrepel` package is installed,
#' its functions are used instead of `ggplot2` native functions, and the names
#' are kept away from the disks, whatever their size. When disks are
#' used to show aggregated flows, the names match the chosen locations: for
#' destination flow and attractiveness, destination locations are named, while
#' for production, origin locations are named (they can be both named when the
#' model is bipartite). On the flow maps (`"full"`, `"nodal"` and `"main"`),
#' the named
#' locations are those whose represented value is above `cut_off` (the disks,
#' or the destinations whose destination flow is above `cut_off` without
#' disks): `name_locations = "all"` also names the locations at an end of a
#' drawn arrow. With ggrepel, the names of the flow maps are also kept away
#' from the largest arrows, those whose flow is at least the fraction
#' `name_avoid_flows` of the largest drawn flow (0.25 by default).
#'
#' @section Colours mapped to values:
#' On the maps, the colours of the disks and of the arrows can show a value
#' of the locations or of the flows, such as a region, while the sizes of the
#' disks and the widths of the arrows keep showing the flows:
#'
#' - `disk_colour_by` colours the disks by a value of their locations. It is
#'   evaluated in the variables of the locations of the disks
#'   ([location_variables()]), designated by their names, e.g.
#'   `disk_colour_by = region` for a `region` variable;
#' - `flow_colour_by` colours the arrows by a value of the flows. It is
#'   evaluated in the data frame of the individual flows (see
#'   [fortify.sim()]), where the variables of the locations are prefixed by
#'   the end of the flow: `flow_colour_by = destination_region` shows where
#'   each region draws its visitors from, `origin_region` where each region
#'   sends its trips, and `origin_region == destination_region` separates the
#'   flows within the regions from the flows between them. The indexes of the
#'   locations are always available, even without variables: with
#'   `flows = "nodal"`, `flow_colour_by = factor(destination_idx)` shows the
#'   catchment area of each terminal, and with `flows = "main"` the main
#'   destination of each origin.
#'
#' Both arguments use data masking, as in dplyr: they accept a name, an
#' expression of the names (computed values), or a vector with one value per
#' location or per flow. A name of the data takes precedence over an object
#' of the same name in the calling environment: use `.env$x` to designate the
#' object. An unknown name gives an error that lists the available names.
#' Run `fortify(object, with_positions = TRUE, with_names = TRUE,
#' with_variables = TRUE)` to see the columns available to `flow_colour_by`.
#'
#' The values can be categorical (a factor, a character or logical vector) or
#' numeric: convert numeric codes, such as the codes of the regions of
#' [french_cities], to factors with [factor()]. The disks use the fill scale
#' and the arrows the colour scale of ggplot2, with their default palettes,
#' so that both can be changed by adding a scale to the plot, e.g.
#' `ggplot2::scale_fill_manual()` and `ggplot2::scale_colour_manual()`, or
#' [ggplot2::scale_colour_viridis_c()] for numeric values. A palette
#' distinguishable by colour blind readers is obtained with
#' `values = grDevices::palette.colors()` (Okabe-Ito, 9 colours). Thin
#' arrows are hard to tell apart by colour: prefer a few categories, and
#' thicker lines (`flow_linewidth`). The titles of the legends are the
#' expressions, which can be changed with [ggplot2::labs()] (`fill` for the
#' disks, `colour` for the arrows).
#'
#' A mapping cannot be combined with the fixed colour of the same elements
#' (`disk_colour`, `flow_colour`), and `disk_colour_by` cannot be used when
#' the productions and the destination values are both shown, as the colour
#' of the disks gives then their kind (see `location_colours`).
#'
#' @param object a spatial interaction model object
#' @param flows `"full"` (default), `"destination"`, `"attractiveness"`,
#'   `"nodal"` (non bipartite models only) or `"main"`, see details.
#' @param with_names specifies whether the graphical representation includes
#'   location names (`FALSE` by default)
#' @param with_positions specifies whether the graphical representation is based
#'   on location positions (`FALSE` by default)
#' @param show_destination specifies whether the position-based `"full"` or
#'   `"nodal"` or `"main"` flow figure includes a representation of the
#'   destination flows
#'   (`FALSE` by default)
#' @param show_attractiveness specifies whether the position-based `"full"` or
#'   `"nodal"` or `"main"` flow figure includes a representation of the
#'   attractivenesses
#'   (`FALSE` by default)
#' @param show_production specifies whether the position-based `"full"` or
#'   `"nodal"` or `"main"` flow figure includes a representation of the
#'   productions
#'   (`FALSE` by default)
#' @param cut_off cut-off limit for inclusion of a graphical primitive when
#'   `with_positions = TRUE`. In the full flow matrix representation, segments
#'   are removed when their flow is smaller than the cut-off. In the
#'   attractiveness or destination representation, disks are removed when the
#'   corresponding value is below the cut-off. The cut-off is absolute, in
#'   the unit of the represented values. The default value,
#'   `100 * sqrt(.Machine$double.eps)` (about 1.5e-6), only removes the
#'   numerical zeros, such as the inactive destinations.
#' @param adjust_limits if `FALSE` (default value), the limits of the
#'   position-based graph are not adjusted after removing graphical primitives.
#'   This eases comparison between graphical representations with different
#'   cut-off values. If `TRUE`, limits are adjusted to the data using the standard
#'   ggplot2 behaviour.
#' @param with_labels if `FALSE` (default value) names are displayed using plain
#'   text. If `TRUE`, names are shown using labels.
#' @param flow_transform transformation of the scale that represents the
#'   individual flows (`flows = "full"`, `"nodal"` or `"main"`): the width of
#'   the lines
#'   when `with_positions` is `TRUE`, the colour of the cells otherwise. It is
#'   the name of a transformation (e.g. `"sqrt"`, or `"log10"` for which zero
#'   flows are missing values) or a transformation object, as for the
#'   `transform` parameter of
#'   [ggplot2::scale_linewidth_continuous()]. The default `"identity"` makes the
#'   representation proportional to the flows. As the flows of the BLV models
#'   are often concentrated on a few destinations, `"sqrt"` can reveal the
#'   smaller flows, which are hardly visible otherwise.
#' @param flow_linewidth range of the widths of the lines that represent the
#'   individual flows when `with_positions` is `TRUE` (`flows = "full"`,
#'   `"nodal"` or `"main"`): two non negative values, the widths of the
#'   smallest and of the largest flows, as for the `range` parameter of
#'   [ggplot2::scale_linewidth_continuous()]. The default `NULL` uses
#'   `c(0, 1.5)` for `"full"` and `c(0.25, 1.5)` for `"nodal"` and `"main"`.
#'   Use this parameter rather than adding a linewidth scale to the plot,
#'   which would replace the scale built from `flow_transform` and
#'   `flow_linewidth`.
#' @param flow_alpha transparency of the lines that represent the individual
#'   flows when `with_positions` is `TRUE` (`flows = "full"`, `"nodal"` or
#'   `"main"`), a value between 0 (transparent) and 1 (opaque, the default).
#'   It replaces the deprecated `alpha` parameter in `...`.
#' @param disk_alpha transparency of the disks when `with_positions` is `TRUE`
#'   (`flows = "destination"` or `"attractiveness"`, or disks added with
#'   `show_destination`, `show_attractiveness` or `show_production`), a value
#'   between 0 (transparent) and 1 (opaque, the default)
#' @param disk_size size of the largest disk when `with_positions` is `TRUE`
#'   (same cases as `disk_alpha`), a positive number (6 by default): the area
#'   of each disk is proportional to its value, the largest value giving a
#'   disk of this size, as with the `max_size` parameter of
#'   [ggplot2::scale_size_area()]
#' @param flow_colour colour of the lines that represent the individual flows
#'   when `with_positions` is `TRUE` (`flows = "full"`, `"nodal"` or
#'   `"main"`): a single colour, a name such as `"darkblue"` or a hexadecimal
#'   code such as `"#08519c"`. The default `NULL` gives the default colour of
#'   the theme of the plot (its ink, black with the default theme), even when
#'   the theme is added after the plot is built. It replaces the deprecated
#'   `colour` parameter in `...`.
#' @param disk_colour colour of the disks when `with_positions` is `TRUE` and
#'   the disks have a single kind: `flows = "destination"` or
#'   `"attractiveness"`, or disks of a single kind added with
#'   `show_destination`, `show_attractiveness` or `show_production`. A single
#'   colour, `NULL` (default) for the default colour of the theme.
#' @param location_colours colours of the disks when the productions and the
#'   destination values are both shown (`show_production = TRUE` with
#'   `show_destination` or `show_attractiveness`, bipartite models only): a
#'   character vector of two colours named `"origin"` (the productions) and
#'   `"destination"` (the incoming flows or the attractivenesses), e.g.
#'   `c(origin = "grey50", destination = "darkred")`. The default `NULL`
#'   gives the colours of the default fill scale of ggplot2.
#' @param disk_colour_by an expression whose value colours the disks, in the
#'   same cases as `disk_colour` (disks of a single kind), see "Colours mapped
#'   to values" below. It is evaluated with data masking in the **variables
#'   of the locations of the disks** (see [location_variables()]), with their
#'   names as is: the variables of the destinations for the incoming flows and
#'   the attractivenesses, those of the origins for the productions. It must
#'   give one value per location, e.g. `region` or `population > 1e5`.
#' @param flow_colour_by an expression whose value colours the arrows of the
#'   flow maps (`flows = "full"`, `"nodal"` or `"main"` with
#'   `with_positions = TRUE`), see "Colours mapped to values" below. It is
#'   evaluated with data masking in the **columns of the individual flows**,
#'   those of
#'   `fortify(object, flows, with_positions = TRUE, with_names = TRUE,
#'   with_variables = TRUE)`: `origin_idx`, `destination_idx`, `flow`,
#'   `origin_name`, `destination_name`, the coordinates and the variables of
#'   both ends of the flows **prefixed** by `origin_` and `destination_` (e.g.
#'   `destination_region`). It must give one value per drawn flow.
#' @param name_avoid_flows the arrows avoided by the names on the flow maps
#'   with names (`flows = "full"`, `"nodal"` or `"main"` with
#'   `with_positions = TRUE` and `with_names = TRUE`): a single number between 0
#'   and 1, the names avoid the drawn arrows whose flow is at least this
#'   fraction of the largest drawn flow (0 for all the drawn arrows). `NULL` or
#'   `NA` disables this repulsion. The default value is given by the package
#'   option `blvim.name_avoid_flows`, 0.25 when it is not set: use
#'   `options(blvim.name_avoid_flows = NA)` to disable the repulsion globally.
#'   The width of the zones avoided along the arrows is set by the
#'   option `blvim.name_avoid_size` (the `point.size` of ggrepel, 1 by
#'   default, see [blvim-package]). This argument has no effect without the
#'   ggrepel package, as the names are then placed next to the locations
#'   without repulsion.
#' @param name_locations the locations named on the flow maps with names
#'   (same cases as `name_avoid_flows`): `"values"` (default) names the
#'   locations whose represented value is above `cut_off`, that is the
#'   locations of the disks, or without disks the destinations whose
#'   destination flow is above `cut_off`, while `"all"` also names every
#'   location at an end (origin or destination) of a drawn arrow, each
#'   location being named once (in each panel of [grid_autoplot()]).
#' @param main_tolerance the relative tolerance of the main flows
#'   (`flows = "main"`), a single number in \eqn{[0, 1)} (0.1 by default): the
#'   main flows of an origin are its flows that are at least
#'   `1 - main_tolerance` times its largest flow, see [main_flows()]. With 0,
#'   only the largest flow of each origin is kept (all of them when they are
#'   exactly tied). A warning is issued when it is given for another
#'   representation.
#' @param background a background drawn below all the layers of the maps
#'   (`with_positions = TRUE`): a ggplot2 layer, such as
#'   `ggplot2::geom_sf(data = borders)` for the borders of regions (an sf
#'   object) or [ggplot2::annotation_raster()] for an image, or a list of
#'   layers, drawn in their order. The layers keep their own data and do not
#'   inherit the aesthetics of the map (`inherit.aes = FALSE`); they are
#'   repeated in all the panels. `NULL` (default) draws no background. A
#'   warning is issued when it is given for a figure that is not a map. With
#'   [ggplot2::geom_sf()], ggplot2 uses [ggplot2::coord_sf()] by default, and
#'   a coordinate system added to the plot, e.g.
#'   `coord_sf(crs = "epsg:4326")`, replaces it. Unless `adjust_limits` is
#'   `TRUE`, the limits of the map remain those of the locations, whatever
#'   the extent of the background; otherwise, they include the background
#'   (the limits of [ggplot2::coord_sf()], `xlim` and `ylim`, restrict them).
#' @param ... additional (named) parameters of the layer of the arrows of the
#'   flow maps (`flows = "full"`, `"nodal"` or `"main"` with positions):
#'   `arrow`, `arrow.fill`, `lineend`, `linejoin`, `gap`, `separation`,
#'   `exclusion_radius` and `show.legend`, see details. Any other name is an
#'   error, and a warning is issued when they are given for another
#'   representation.
#' @seealso [fortify.sim()] for the underlying data, [autoplot.sim_list()] for
#'   collections of models, [grid_autoplot()] for models in a data frame,
#'   [nd_graph()] for the nodal flows and [main_flows()] for the main flows.
#' @exportS3Method ggplot2::autoplot
#' @returns a ggplot object
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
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
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ggplot2::autoplot(flows, "destination",
#'   with_positions = TRUE,
#'   with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ggplot2::autoplot(flows, "destination",
#'   with_positions = TRUE,
#'   with_names = TRUE, with_labels = TRUE
#' ) +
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
#' ## the border of the disks, whatever their size (here larger disks)
#' ggplot2::autoplot(flows,
#'   with_positions = TRUE,
#'   show_destination = TRUE, disk_size = 10
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## colours of the arrows and of the disks
#' ggplot2::autoplot(flows,
#'   with_positions = TRUE, show_destination = TRUE,
#'   flow_colour = "grey40", disk_colour = "darkred"
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## semi-transparent arrows and disks, under the names
#' ggplot2::autoplot(flows,
#'   with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
#'   flow_alpha = 0.5, disk_alpha = 0.5
#' ) +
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
#' ## colours mapped to values (see the section "Colours mapped to values"):
#' ## variables of the locations, here the region of each city as a factor
#' destination_variables(two_way) <- data.frame(
#'   region = factor(french_cities$region[1:10]),
#'   population = french_cities$population[1:10]
#' )
#' ## the names available to flow_colour_by: the columns of the flows
#' names(ggplot2::fortify(two_way,
#'   with_positions = TRUE, with_names = TRUE, with_variables = TRUE
#' ))
#' ## disks coloured by the region of the destinations (unprefixed variable),
#' ## arrows by the region of the destination of the flows (prefixed column)
#' ggplot2::autoplot(two_way,
#'   with_positions = TRUE, show_destination = TRUE, cut_off = 0.05,
#'   disk_colour_by = region, flow_colour_by = destination_region
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## flows within a region or between regions, with chosen colours
#' ggplot2::autoplot(two_way,
#'   with_positions = TRUE, cut_off = 0.05,
#'   flow_colour_by = origin_region == destination_region
#' ) +
#'   ggplot2::scale_colour_manual(
#'     values = c("TRUE" = "darkred", "FALSE" = "grey60"),
#'     labels = c("TRUE" = "within", "FALSE" = "between")
#'   ) +
#'   ggplot2::labs(colour = "flows") +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## main flows: the destinations that receive at least 90% of the largest
#' ## flow of each city (the arrows of the cities whose main destination is
#' ## themselves are not drawn)
#' ggplot2::autoplot(two_way, "main",
#'   with_positions = TRUE, show_destination = TRUE, with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## only the largest flow of each city
#' ggplot2::autoplot(two_way, "main", main_tolerance = 0, with_names = TRUE)
#' ## catchment areas: each nodal flow coloured by its destination (no variable
#' ## needed), with a computed value for the disks
#' ggplot2::autoplot(two_way, "nodal",
#'   with_positions = TRUE, show_destination = TRUE,
#'   flow_colour_by = factor(destination_idx),
#'   disk_colour_by = population > 3e5
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#'
autoplot.sim <- function(object,
                         flows = c(
                           "full", "destination", "attractiveness",
                           "nodal", "main"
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
                         flow_linewidth = NULL,
                         flow_alpha = 1,
                         disk_alpha = 1,
                         disk_size = 6,
                         flow_colour = NULL,
                         disk_colour = NULL,
                         location_colours = NULL,
                         disk_colour_by = NULL,
                         flow_colour_by = NULL,
                         name_avoid_flows =
                           getOption("blvim.name_avoid_flows", 0.25),
                         name_locations = c("values", "all"),
                         main_tolerance = 0.1,
                         background = NULL) {
  disk_colour_by <- rlang::enquo(disk_colour_by)
  flow_colour_by <- rlang::enquo(flow_colour_by)
  with_name_avoid_flows <- !missing(name_avoid_flows)
  with_name_locations <- !missing(name_locations)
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
  flows <- rlang::arg_match(flows)
  flow_lines <- with_positions && flows %in% individual_flow_types()
  check_flow_dots(
    names(rlang::enquos(...)), flow_lines,
    deprecated = c("alpha", "colour", "color")
  )
  check_main_tolerance(main_tolerance, !missing(main_tolerance), flows)
  check_flow_transform(flow_transform, !missing(flow_transform), flows)
  check_flow_linewidth(
    flow_linewidth, !is.null(flow_linewidth), flows, with_positions
  )
  with_flow_alpha <- !missing(flow_alpha)
  flow_alpha <- dots_flow_alpha(
    list(...), flow_alpha, with_flow_alpha, "autoplot.sim"
  )
  show_points <- show_destination || show_attractiveness || show_production
  check_flow_alpha(
    flow_alpha, with_flow_alpha || rlang::has_name(list(...), "alpha"),
    flow_lines
  )
  check_disk_params(
    disk_alpha, !missing(disk_alpha), disk_size, !missing(disk_size),
    with_positions && (!flow_lines || show_points)
  )
  name_locations <- rlang::arg_match(name_locations)
  name_avoid <- check_name_params(
    name_avoid_flows, with_name_avoid_flows, with_name_locations,
    flow_lines && with_names
  )
  flow_colour <- dots_colour(
    list(...), flow_colour, !is.null(flow_colour), "autoplot.sim"
  )
  location_colours <- check_sim_colours(
    flow_colour, !is.null(flow_colour), disk_colour, location_colours,
    flows, with_positions, show_destination, show_attractiveness,
    show_production,
    with_flow_colour_by = !rlang::quo_is_null(flow_colour_by),
    with_disk_colour_by = !rlang::quo_is_null(disk_colour_by)
  )
  disk_values <- map_disk_colour(
    disk_colour_by, object, flows, with_positions,
    show_destination, show_attractiveness, show_production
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
  background <- check_background(background, with_positions)
  sim_data <- fortify_sim_internal(object,
    flows = flows,
    with_names = with_names,
    with_positions = with_positions,
    cut_off = cut_off,
    disk_colour = disk_values,
    main_tolerance = main_tolerance
  )
  if (flow_lines && !rlang::quo_is_null(flow_colour_by)) {
    sim_data <- add_flow_colour(
      sim_data, object, flows, cut_off, flow_colour_by, main_tolerance
    )
  }
  if (flow_lines && (show_points || with_names)) {
    ## without disks, the names of the destinations are shown
    sim_data_point <- fortify_sim_agg(
      object, show_destination,
      show_attractiveness, show_production,
      cut_off, disk_colour = disk_values
    )
  } else {
    sim_data_point <- NULL
  }
  pre <- sim_autoplot(
    object, sim_data, sim_data_point, show_points, flows, with_names, with_positions,
    cut_off,
    adjust_limits, with_labels,
    flow_transform = flow_transform, flow_linewidth = flow_linewidth,
    flow_alpha = flow_alpha, disk_alpha = disk_alpha, disk_size = disk_size,
    flow_colour = flow_colour, disk_colour = disk_colour,
    location_colours = location_colours,
    flow_colour_label = rlang::as_label(flow_colour_by),
    disk_colour_label = rlang::as_label(disk_colour_by),
    name_avoid = name_avoid, name_locations = name_locations,
    ...
  )
  add_background(pre, background)
}
