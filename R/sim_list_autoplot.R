#' Warnings about the unused parameters of the variability plots
#'
#' Issues a warning for each parameter of [autoplot.sim_list()] (or
#' [grid_var_autoplot()], or [fortify.sim_list()] for `normalisation`) that
#' was given but is not used by the requested representation. Without
#' positions, `cut_off` is used by the matrices of the flows and of the
#' shares of the nodal or main flows, not by the bar plots and the
#' crossbars of the destinations.
#'
#' @param flows the represented quantity
#' @param with_names,with_positions the corresponding parameters of the
#'   calling function
#' @param with_cut_off,with_adjust_limits,with_with_labels,with_normalisation
#'   `TRUE` when the corresponding parameter was given
#' @param cut_off,adjust_limits,with_labels,normalisation the values of the
#'   corresponding parameters, for the messages
#' @param with_quantiles `TRUE` when `qmin` or `qmax` was given (not used
#'   for the activity of the destinations and the shares of the nodal or main
#'   flows)
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly
#' @noRd
sim_list_autoplot_warning <- function(flows, with_names, with_positions,
                                      with_cut_off, cut_off,
                                      with_adjust_limits, adjust_limits,
                                      with_with_labels, with_labels,
                                      with_normalisation, normalisation,
                                      with_quantiles = FALSE,
                                      call = rlang::caller_env()) {
  if (!with_positions) {
    ## the bar plots and the crossbars have no cut-off, contrarily to the
    ## matrices of the flows and of the shares
    bars <- flows %in% c("destination", "attractiveness", "activity")
    if (with_cut_off && bars) {
      cli::cli_warn(
        c("{.arg cut_off} is not used when {.arg with_positions}
is {.val {FALSE}} and {.arg flows} is {.str {flows}}",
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
  if (flows != "full" && with_normalisation) {
    cli::cli_warn(
      c("{.arg normalisation} is not used when {.arg flows}
is not {.str full}",
        "!" = "{.arg flows} is {.val {flows}} and
{.arg normalisation} is {.val {normalisation}}"
      ),
      call = call
    )
  }
  if (flows %in% c("activity", "nodal", "main") && with_quantiles) {
    cli::cli_warn(
      "{.arg qmin} and {.arg qmax} are not used when {.arg flows} is
{.str {flows}}",
      call = call
    )
  }
  invisible(NULL)
}

#' Validate the parameters of the flow maps of collections
#'
#' Validates `flow_transform`, `flow_linewidth` and `flow_alpha` (see
#' `check_flow_transform()`, `check_flow_linewidth()` and
#' `check_flow_alpha()`), which are only used by the flow maps of the
#' variability plots (`flows = "full"`, `"nodal"` or `"main"` with positions):
#' a warning is issued for each of them that was given for another
#' representation, and for `flow_transform` on the maps of the shares of the
#' nodal or main flows, whose scale is fixed from 0 to 1. The deprecated
#' `alpha` of the flow maps of single models is not accepted in `...`, and
#' the other parameters in `...` are checked by `check_flow_dots()`.
#'
#' @param dot_names the names of the additional parameters of the calling
#'   function, obtained without evaluating them
#' @param flow_transform,flow_linewidth,flow_alpha the parameters of the flow
#'   maps
#' @param with_flow_transform,with_flow_linewidth,with_flow_alpha `TRUE` when
#'   the corresponding parameter was given
#' @param with_flow_lines `TRUE` when the representation is a flow map
#' @param flows the represented quantity
#' @param single_fn the name of the plot of single models that corresponds
#'   to the calling function, `"autoplot.sim"` (default, for
#'   `autoplot.sim_list()`) or `"grid_autoplot"` (for `grid_var_autoplot()`),
#'   for the hint about its parameters given to the calling function
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly
#' @noRd
check_sim_list_flow_params <- function(dot_names,
                                       flow_transform, with_flow_transform,
                                       flow_linewidth, with_flow_linewidth,
                                       flow_alpha, with_flow_alpha,
                                       with_flow_lines, flows = "full",
                                       single_fn = "autoplot.sim",
                                       call = rlang::caller_env()) {
  if ("alpha" %in% dot_names) {
    cli::cli_abort(
      c("{.arg alpha} is not a parameter of the flow maps",
        "i" = "Use {.arg flow_alpha} for the transparency of the arrows."
      ),
      call = call
    )
  }
  collection_fn <- c(
    autoplot.sim = "autoplot.sim_list", grid_autoplot = "grid_var_autoplot"
  )[[single_fn]]
  check_flow_dots(dot_names, with_flow_lines,
    deprecated = c("colour", "color"),
    single_parameters = setdiff(
      names(formals(single_fn)), names(formals(collection_fn))
    ),
    single_fn = single_fn, call = call
  )
  check_flow_transform(flow_transform, FALSE, "full", call = call)
  check_flow_linewidth(flow_linewidth, FALSE, "full", TRUE, call = call)
  check_flow_alpha(flow_alpha, with_flow_alpha, with_flow_lines, call = call)
  given <- c(
    flow_transform = with_flow_transform,
    flow_linewidth = with_flow_linewidth
  )
  if (!with_flow_lines) {
    for (arg in names(given)[given]) {
      cli::cli_warn(
        "{.arg {arg}} is only used when the individual flows are drawn as
arrows, with {.code with_positions = TRUE}",
        call = call
      )
    }
  } else if (with_flow_transform && flows != "full") {
    cli::cli_warn(
      c("{.arg flow_transform} is not used when {.arg flows} is {.val {flows}}",
        "i" = "The widths of the arrows show shares, on a fixed scale from 0
to 1."
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Data of the variability plots
#'
#' Computes the data represented by the variability plots of a collection of
#' spatial interaction models. For `flows = "activity"`, the share of the
#' models in which each destination is active (see `activity_sim_data()`).
#' For `flows = "nodal"` or `"main"`, the share of the models in which each flow
#' is a nodal or a main flow (see `flow_link_shares()`). Otherwise, the
#' quantiles of the flows (normalised according to `normalisation` for
#' `flows = "full"`), see `quantile_sim_data()`, in the columns `min`, `Q_min`
#' (quantile `qmin`), `flow` or `attractiveness` (the median), `Q_max`
#' (quantile `qmax`) and `max`.
#'
#' @param sim_list a collection of spatial interaction models
#' @param flows the represented quantity
#' @param normalisation the normalisation of the flows, for `flows = "full"`
#' @param qmin,qmax the levels of the lower and upper quantiles
#' @param call caller environment for proper error reporting
#' @param main_tolerance the tolerance of the main flows, for
#'   `flows = "main"`
#' @returns a data frame with one row per destination (`destination_idx`
#'   column) or per pair of locations (`origin_idx` and `destination_idx`
#'   columns)
#' @noRd
sim_list_plot_data <- function(sim_list, flows, normalisation, qmin, qmax,
                               call = rlang::caller_env(),
                               main_tolerance = 0.1) {
  if (flows == "activity") {
    return(activity_sim_data(sim_list, call = call))
  }
  if (flows %in% c("nodal", "main")) {
    return(flow_link_shares(sim_list, flows, main_tolerance, call = call))
  }
  if (flows == "full") {
    sim_data <- fortify.sim_list(sim_list,
      data = NULL, flows = flows,
      with_names = FALSE, normalisation = normalisation
    )
  } else {
    sim_data <- fortify.sim_list(sim_list,
      data = NULL, flows = flows,
      with_names = FALSE
    )
  }
  sim_data_stat <- quantile_sim_data(sim_data, flows,
    probs = c(0, qmin, 0.5, qmax, 1)
  )
  flow_name <- ifelse(flows == "attractiveness", "attractiveness", "flow")
  n_index <- ifelse(flows == "full", 2, 1)
  names(sim_data_stat) <- c(
    names(sim_data_stat)[seq_len(n_index)],
    c("min", "Q_min", flow_name, "Q_max", "max")
  )
  sim_data_stat
}

#' Share of the models in which each destination is active
#'
#' @param sim_list a collection of spatial interaction models computed by
#'   [blvim()]
#' @param call caller environment for proper error reporting
#' @returns a data frame with one row per destination, its index in the
#'   `destination_idx` column and the share of the models in which it is active
#'   (see [sim_active()]) in the `activity` column
#' @noRd
activity_sim_data <- function(sim_list, call = rlang::caller_env()) {
  active <- grid_sim_active(sim_list)
  if (anyNA(active)) {
    cli::cli_abort(
      c("{.code flows = \"activity\"} needs models computed by
{.fn blvim}",
        "x" = "The activity of the destinations is not defined for some
models."
      ),
      call = call
    )
  }
  data.frame(
    destination_idx = seq_len(ncol(active)),
    activity = colMeans(active)
  )
}

#' Label of a quantile level
#'
#' @param prob the level of the quantile, between 0 and 1
#' @returns the level as a percentage, e.g. `"5%"` for 0.05
#' @noRd
quantile_label <- function(prob) {
  paste0(format(100 * prob, trim = TRUE), "%")
}

#' Scales of the quantiles of the variability plots
#'
#' Builds manual scales for the `quantile` factor of the variability plots
#' (levels `"upper"`, `"median"` and `"lower"`), with a common name and common
#' labels so that ggplot2 merges their legends: the upper quantile is light,
#' the lower quantile dark and the median, by default, of the ink of the
#' theme (black with the default theme: the layers must map `colour` with
#' `ink_colour()`), and the median
#' is not filled (only an outline for the nested disks and squares).
#'
#' @param qmin,qmax the levels of the lower and upper quantiles, for the
#'   labels
#' @param breaks the represented quantiles, in the order of the legend
#' @param aesthetics the aesthetics mapped to the quantiles, among `"fill"`
#'   and `"colour"`
#' @param colours the colours of the quantiles, named `"upper"`, `"median"`
#'   and `"lower"` (see the `quantile_colours` parameter of
#'   `autoplot.sim_list()`), `NA` for the median giving the ink of the theme
#' @param override aesthetics of the keys of the legend (`override.aes` of
#'   `ggplot2::guide_legend()`), given to the guide of the first aesthetic
#'   only, as ggplot2 ignores those of the merged guides
#' @returns a list of scales
#' @noRd
quantile_scales <- function(qmin, qmax,
                            breaks = c("upper", "median", "lower"),
                            aesthetics = c("fill", "colour"),
                            colours,
                            override = list()) {
  labels <- c(
    upper = quantile_label(qmax), median = "median",
    lower = quantile_label(qmin)
  )
  colours <- colours[c("upper", "median", "lower")]
  colours[is.na(colours)] <- NA_character_
  values <- list(fill = c(colours[c("upper", "lower")], median = NA))
  values$colour <- colours
  lapply(aesthetics, function(aesthetic) {
    guide_override <- if (aesthetic == aesthetics[1]) override else list()
    ggplot2::scale_discrete_manual(
      aesthetic,
      name = "quantile",
      values = values[[aesthetic]][breaks],
      breaks = breaks,
      ## all the quantiles in the legend, even when some are not drawn
      limits = breaks,
      labels = unname(labels[breaks]),
      guide = ggplot2::guide_legend(override.aes = guide_override)
    )
  })
}

#' Quantiles of the variability plots in long format
#'
#' Turns the quantiles of `sim_data` into a long data frame, with one row per
#' quantile and per row of `sim_data`, in the order of drawing: the upper
#' quantiles, then the lower quantiles, then the medians. The values below
#' `cut_off` are removed, so that zero quantiles are not drawn.
#'
#' @param sim_data data frame with the `Q_min`, `Q_max` and `flow_name`
#'   columns, see `sim_list_plot_data()`
#' @param flow_name name of the column of the medians
#' @param cut_off the smallest value represented
#' @returns `sim_data` repeated three times, with the `value` and the
#'   `quantile` (a factor with levels `"upper"`, `"median"` and `"lower"`) of
#'   each row
#' @noRd
quantile_long_data <- function(sim_data, flow_name, cut_off) {
  columns <- c(upper = "Q_max", lower = "Q_min", median = flow_name)
  parts <- lapply(names(columns), function(level) {
    part <- sim_data
    part$value <- part[[columns[[level]]]]
    part$quantile <- factor(rep(level, nrow(part)),
      levels = c("upper", "median", "lower")
    )
    part
  })
  long <- do.call(rbind, parts)
  rownames(long) <- NULL
  long[long$value >= cut_off, , drop = FALSE]
}

#' Positions of the destinations attached to their data
#'
#' @param sim_list a collection of spatial interaction models with
#'   destination positions
#' @param sim_data data frame with a `destination_idx` column, possibly
#'   with several rows per destination (e.g. one per facet)
#' @param with_names if `TRUE`, the names of the destinations (or their
#'   indexes) are added in a `name` column
#' @returns `sim_data` preceded by the coordinates of the destinations (see
#'   `positions_as_df()`)
#' @noRd
destination_positions_data <- function(sim_list, sim_data, with_names) {
  positions <- destination_positions(sim_list)
  pos_data <- positions_as_df(positions, NULL)
  full_data <- cbind(
    pos_data[sim_data$destination_idx, , drop = FALSE],
    sim_data
  )
  rownames(full_data) <- NULL
  if (with_names) {
    full_data$name <- location_labels(
      destination_names(sim_list), nrow(positions)
    )[full_data$destination_idx]
  }
  full_data
}

#' Limits of a position-based plot
#'
#' @param current_plot a ggplot object
#' @param ranges list with the ranges `x` and `y` of the plot
#' @param adjust_limits if `FALSE`, the limits of the plot are set to
#'   `ranges`, if `TRUE`, they are left to ggplot2
#' @returns the plot, with its limits
#' @noRd
position_limits <- function(current_plot, ranges, adjust_limits) {
  if (adjust_limits) {
    current_plot
  } else {
    current_plot + map_limits(ranges)
  }
}

#' Matrix of the quantiles of the flows of a collection
#'
#' Each pair of an origin (row) and a destination (column) is represented by
#' nested squares whose areas are proportional to the quantiles of its flow:
#' a light square for the upper quantile, a dark one for the lower quantile
#' and the outline of the median.
#'
#' @param sim_list a collection of spatial interaction models
#' @param sim_data_stat quantiles of the flows, see `sim_list_plot_data()`
#' @param with_names if `TRUE`, the axes are labelled by the names of the
#'   locations
#' @param cut_off the smallest value represented, after normalisation
#' @param normalisation the normalisation of the flows: unless it is
#'   `"origin"`, the quantiles are divided by their maximum
#' @param qmin,qmax the levels of the lower and upper quantiles
#' @param quantile_colours the colours of the quantiles, see
#'   `quantile_scales()`
#' @returns a ggplot object
#' @noRd
sim_list_flow_matrix <- function(sim_list, sim_data_stat, with_names, cut_off,
                                 normalisation, qmin, qmax,
                                 quantile_colours) {
  one_flow <- flows(sim_list[[1]])
  if (normalisation != "origin") {
    ## we rescale everything globally
    the_max <- max(sim_data_stat$Q_max)
    for (column in c("Q_min", "flow", "Q_max")) {
      sim_data_stat[[column]] <- sim_data_stat[[column]] / the_max
    }
  }
  long <- quantile_long_data(sim_data_stat, "flow", cut_off)
  ## areas proportional to the quantiles, the largest square leaving a gap
  ## between the cells
  long$side <- 0.9 * sqrt(long$value)
  ## the first origin at the top
  long$origin_idx <- nrow(one_flow) + 1 - long$origin_idx
  ggplot2::ggplot(
    long,
    ggplot2::aes(
      x = .data[["destination_idx"]],
      y = .data[["origin_idx"]]
    )
  ) +
    ggplot2::layer(
      geom = ink_geom("tile"), stat = "identity", position = "identity",
      mapping = ggplot2::aes(
        height = .data[["side"]],
        width = .data[["side"]],
        fill = .data[["quantile"]],
        colour = !!ink_colour(.data[["quantile"]])
      ),
      params = list(linewidth = 0.4),
      ## keys for all the quantiles, even those that are not drawn
      show.legend = TRUE
    ) +
    quantile_scales(qmin, qmax, colours = quantile_colours) +
    collection_matrix_axes(sim_list, with_names)
}

#' Axes of the matrices of a collection
#'
#' Builds the axes of the matrix representations of the collections, with
#' the origins in rows and the destinations in columns: the layers place each
#' pair at `x = destination_idx` and `y = n + 1 - origin_idx`, where `n` is
#' the number of origins, so that the first origin is at the top. The cells
#' are square (`ggplot2::coord_fixed()`). With names, the axes are labelled
#' by the names of the locations (vertical names of the destinations when
#' they would overlap), otherwise they have neither ticks nor labels.
#'
#' @param sim_list a collection of spatial interaction models
#' @param with_names if `TRUE`, the axes are labelled by the names of the
#'   locations
#' @returns a list of ggplot2 components, to add to a plot
#' @noRd
collection_matrix_axes <- function(sim_list, with_names) {
  dims <- dim(costs(sim_list))
  x_pos <- seq_len(dims[2])
  y_pos <- seq_len(dims[1])
  x_labels <- as.character(x_pos)
  y_labels <- as.character(y_pos)
  if (with_names) {
    x_labels <- location_labels(destination_names(sim_list), dims[2])
    y_labels <- location_labels(origin_names(sim_list), dims[1])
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
      limits = rev(as.character(y_pos))
    ),
    ggplot2::coord_fixed()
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

#' Matrix of the shares of the nodal or main flows of a collection
#'
#' Each pair of an origin (row) and a destination (column) whose share is at
#' least `cut_off` is a tile whose colour gives the share of the models in
#' which the flow is nodal or main, on a fixed scale from 0 to 1, from light
#' blue to dark blue; the other cells are empty.
#'
#' @param sim_list a collection of spatial interaction models
#' @param sim_data the shares, see `flow_link_shares()` (and the facet column)
#' @param with_names if `TRUE`, the axes are labelled by the names of the
#'   locations
#' @param cut_off the smallest share represented
#' @returns a ggplot object
#' @noRd
sim_list_share_matrix <- function(sim_list, sim_data, with_names, cut_off) {
  sim_data <- sim_data[sim_data$share >= cut_off, , drop = FALSE]
  ## the first origin at the top
  sim_data$origin_idx <- nrow(costs(sim_list)) + 1 - sim_data$origin_idx
  ggplot2::ggplot(
    sim_data,
    ggplot2::aes(
      x = .data[["destination_idx"]],
      y = .data[["origin_idx"]],
      fill = .data[["share"]]
    )
  ) +
    ggplot2::geom_tile() +
    ggplot2::scale_fill_gradient("share",
      low = "#9ecae1", high = "#08306b", limits = c(0, 1)
    ) +
    collection_matrix_axes(sim_list, with_names)
}

#' Map of the quantiles of the flows of a collection
#'
#' Each individual flow whose upper quantile is above `cut_off` is drawn as
#' an arrow from its origin to its destination, whose width is proportional
#' to its median (of the ink of the theme by default, see `ink_colour()`),
#' over a light line whose width is proportional to its upper quantile. The medians below `cut_off` are not
#' drawn, but they keep their place: both layers have the same segments, so
#' that the two-way flows are shifted in the same way.
#'
#' @param sim_list a collection of spatial interaction models with location
#'   positions
#' @param sim_data_stat quantiles of the flows, see `sim_list_plot_data()`
#' @param with_names if `TRUE`, the names of the destinations of the drawn
#'   flows are added (see `sim_autoplot_add_names()`)
#' @param cut_off the smallest upper quantile represented
#' @param adjust_limits,with_labels as in `sim_autoplot_flow_pos()`
#' @param qmin,qmax the levels of the lower and upper quantiles
#' @param facet_var name of the facet column of `sim_data_stat`, `NULL`
#'   without facets
#' @param flow_transform,flow_linewidth,flow_alpha parameters of the scale and
#'   of the transparency of the lines, see `autoplot.sim()`
#' @param segment_parameters list of the parameters of the segments (see
#'   `geom_flow()`), without colour (the deprecated `colour` of `...` is
#'   removed)
#' @param quantile_colours the colours of the quantiles, see
#'   `quantile_scales()`
#' @param name_avoid `NULL` when the names do not avoid the arrows, otherwise
#'   a list with the `threshold` and the `size` of the repulsion from the
#'   drawn arrows of the medians (see `check_name_params()` and
#'   `flow_avoid_points()`)
#' @param name_locations `"values"` (default) to name the destinations of the
#'   drawn flows, `"all"` to name also their origins
#' @returns a ggplot object
#' @noRd
sim_list_flow_pos <- function(sim_list, sim_data_stat, with_names, cut_off,
                              adjust_limits, with_labels, qmin, qmax,
                              facet_var, flow_transform, flow_linewidth,
                              flow_alpha, segment_parameters,
                              quantile_colours, name_avoid = NULL,
                              name_locations = "values") {
  segments <- collection_segment_data(sim_list, sim_data_stat)
  sim_data <- segments$data
  coordinate_names <- names(sim_data)[1:2]
  sim_data <- sim_data[sim_data$Q_max >= cut_off, , drop = FALSE]
  ## the destinations of the represented flows (including self flows)
  name_data <- sim_data[
    !duplicated(sim_data[c("destination_idx", facet_var)]), ,
    drop = FALSE
  ]
  ## zero length segments (self flows of non bipartite models)
  sim_data <- sim_data[sim_data[[1]] != sim_data$xend |
    sim_data[[2]] != sim_data$yend, , drop = FALSE]
  segment_parameters <- default_segment_parameters(segment_parameters)
  ## the colours are given by quantile_colours (see dots_colour())
  segment_parameters$colour <- NULL
  segment_parameters$color <- NULL
  upper_data <- sim_data
  upper_data$flow <- upper_data$Q_max
  upper_params <- segment_parameters
  upper_params$data <- flow_segment_data(upper_data, facet_var = facet_var)
  ## both layers draw the keys of both quantiles: the key of the median drawn
  ## by this layer also has the ink of the theme
  upper_params$mapping <- ggplot2::aes(colour = !!ink_colour("upper"))
  upper_params$alpha <- flow_alpha
  ## keys for both quantiles, even when no median is drawn
  if (!rlang::has_name(segment_parameters, "show.legend")) {
    segment_parameters$show.legend <- TRUE
    upper_params$show.legend <- TRUE
  }
  median_params <- segment_parameters
  median_params$data <- flow_segment_data(sim_data, facet_var = facet_var)
  ## the medians below the cut-off are transparent
  median_alpha <- ifelse(sim_data$flow >= cut_off, flow_alpha, 0)
  median_params$data$.alpha <- median_alpha[median_params$data$.segment]
  median_params$mapping <- ggplot2::aes(
    colour = !!ink_colour("median"),
    alpha = .data[[".alpha"]]
  )
  pre <- ggplot2::ggplot(mapping = ggplot2::aes(
    x = .data[[coordinate_names[1]]],
    y = .data[[coordinate_names[2]]],
    group = .data[[".segment"]],
    linewidth = .data[["flow"]]
  )) +
    do.call(geom_flow, upper_params) +
    do.call(geom_flow, median_params) +
    flow_linewidth_scale("full", flow_transform, flow_linewidth) +
    ggplot2::scale_alpha_identity() +
    quantile_scales(qmin, qmax,
      breaks = c("upper", "median"), aesthetics = "colour",
      colours = quantile_colours,
      override = list(linewidth = c(2, 0.75))
    )
  ranges <- segments$ranges
  if (with_names) {
    ## the names avoid the drawn arrows of the medians
    plot_with_names <- add_collection_flow_names(
      pre, ranges, sim_list, name_data, sim_data,
      sim_data[sim_data$flow >= cut_off, , drop = FALSE],
      with_labels, facet_var, name_avoid, name_locations
    )
    pre <- plot_with_names$plot
    ranges <- plot_with_names$ranges
  }
  position_limits(pre, ranges, adjust_limits)
}

#' Map of the shares of the nodal or main flows of a collection
#'
#' Each pair of locations whose share (of the models of the collection in
#' which the flow is nodal or main) is at least `cut_off` is drawn as an arrow
#' from the origin to the destination, whose width gives the share on a fixed
#' scale from 0 to 1 (see `share_linewidth_scale()`), of the ink of the theme.
#' The pairs of a location with itself (main flows of non bipartite models)
#' are not drawn.
#'
#' @param sim_list a collection of spatial interaction models with location
#'   positions
#' @param sim_data the shares, see `flow_link_shares()` (and the facet column)
#' @param with_names if `TRUE`, the names of the destinations of the drawn
#'   flows are added (see `add_collection_flow_names()`)
#' @param cut_off the smallest share represented
#' @param adjust_limits,with_labels as in `sim_autoplot_flow_pos()`
#' @param facet_var name of the facet column of `sim_data`, `NULL` without
#'   facets
#' @param flow_linewidth,flow_alpha range of the widths and transparency of
#'   the lines, see `autoplot.sim_list()`
#' @param segment_parameters list of the parameters of the segments (see
#'   `geom_flow()`)
#' @param name_avoid `NULL` when the names do not avoid the arrows, otherwise
#'   a list with the `threshold` and the `size` of the repulsion from the
#'   drawn arrows, whose "flow" is the share (see `check_name_params()`)
#' @param name_locations `"values"` (default) to name the destinations of the
#'   drawn flows, `"all"` to name also their origins
#' @returns a ggplot object
#' @noRd
sim_list_share_pos <- function(sim_list, sim_data, with_names, cut_off,
                               adjust_limits, with_labels, facet_var,
                               flow_linewidth, flow_alpha,
                               segment_parameters, name_avoid = NULL,
                               name_locations = "values") {
  segments <- collection_segment_data(sim_list, sim_data)
  sim_data <- segments$data
  coordinate_names <- names(sim_data)[1:2]
  sim_data <- sim_data[sim_data$share >= cut_off, , drop = FALSE]
  ## the shares are the "flows" of the arrows (see flow_avoid_points())
  sim_data$flow <- sim_data$share
  ## the destinations of the represented flows (including self flows)
  name_data <- sim_data[
    !duplicated(sim_data[c("destination_idx", facet_var)]), ,
    drop = FALSE
  ]
  ## zero length segments (self flows of non bipartite models)
  sim_data <- sim_data[sim_data[[1]] != sim_data$xend |
    sim_data[[2]] != sim_data$yend, , drop = FALSE]
  segment_parameters <- default_segment_parameters(segment_parameters)
  ## the deprecated colour of ... is the colour of the medians, not used here
  segment_parameters$colour <- NULL
  segment_parameters$color <- NULL
  segment_parameters$alpha <- flow_alpha
  segment_parameters$data <- flow_segment_data(sim_data, facet_var = facet_var)
  pre <- ggplot2::ggplot(mapping = ggplot2::aes(
    x = .data[[coordinate_names[1]]],
    y = .data[[coordinate_names[2]]],
    group = .data[[".segment"]],
    linewidth = .data[["flow"]]
  )) +
    do.call(geom_flow, segment_parameters) +
    share_linewidth_scale(flow_linewidth)
  ranges <- segments$ranges
  if (with_names) {
    plot_with_names <- add_collection_flow_names(
      pre, ranges, sim_list, name_data, sim_data, sim_data,
      with_labels, facet_var, name_avoid, name_locations
    )
    pre <- plot_with_names$plot
    ranges <- plot_with_names$ranges
  }
  position_limits(pre, ranges, adjust_limits)
}

#' Segments of the flow maps of a collection
#'
#' @param sim_list a collection of spatial interaction models with location
#'   positions
#' @param sim_data data frame with `origin_idx` and `destination_idx` columns
#' @returns a list with `data`, `sim_data` preceded by the coordinates of the
#'   origins (named after the columns of their positions, `"x"` and `"y"` by
#'   default) and of the destinations (`xend` and `yend`), and `ranges`, the
#'   ranges `x` and `y` of the positions of all the locations
#' @noRd
collection_segment_data <- function(sim_list, sim_data) {
  positions <- location_positions(sim_list)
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
  list(
    data = cbind(coordinates, sim_data),
    ranges = list(
      x = range(dp[, 1], op[, 1]),
      y = range(dp[, 2], op[, 2])
    )
  )
}

#' Default parameters of the arrows of the flow maps
#'
#' @param segment_parameters list of the parameters of the segments (see
#'   `geom_flow()`)
#' @returns `segment_parameters` completed with the default `arrow` (heads of
#'   1.5 mm for the thinnest lines, which grow with the line width),
#'   `lineend` and `linejoin` (both `"round"`), when they are not given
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
  segment_parameters
}

#' Add the names of the locations to a flow map of a collection
#'
#' Names the destinations of `name_data` and, with `name_locations = "all"`,
#' the ends of the segments of `segments` (see `add_arrow_end_names()`). With
#' ggrepel, the names avoid the arrows of `avoided` (see
#' `name_avoid_points()`).
#'
#' @param pre the ggplot object of the map
#' @param ranges list with the ranges `x` and `y` of the map
#' @param sim_list a collection of spatial interaction models with location
#'   positions
#' @param name_data data frame of the named destinations (`destination_idx`
#'   column, and the facet column)
#' @param segments data frame of the represented segments (see
#'   `collection_segment_data()`), whose ends are named with
#'   `name_locations = "all"`
#' @param avoided data frame of the drawn arrows avoided by the names, with
#'   their values in the `flow` column
#' @param with_labels if `TRUE`, the names are shown as labels
#' @param facet_var name of the facet column, `NULL` without facets
#' @param name_avoid `NULL` or the parameters of the repulsion from the arrows
#'   (see `check_name_params()`)
#' @param name_locations `"values"` or `"all"`
#' @returns a list with `plot` and `ranges` (see `sim_autoplot_add_names()`)
#' @noRd
add_collection_flow_names <- function(pre, ranges, sim_list, name_data,
                                      segments, avoided, with_labels,
                                      facet_var, name_avoid, name_locations) {
  positions <- location_positions(sim_list)
  op <- positions[["origin"]]
  dp <- positions[["destination"]]
  name_positions <- data.frame(
    dp[name_data$destination_idx, 1], dp[name_data$destination_idx, 2]
  )
  names(name_positions) <- names(segments)[1:2]
  name_positions$name <- location_labels(
    destination_names(sim_list), nrow(dp)
  )[name_data$destination_idx]
  if (!is.null(facet_var)) {
    name_positions[[facet_var]] <- name_data[[facet_var]]
  }
  if (name_locations == "all") {
    segments$origin_name <- location_labels(
      origin_names(sim_list), nrow(op)
    )[segments$origin_idx]
    segments$destination_name <- location_labels(
      destination_names(sim_list), nrow(dp)
    )[segments$destination_idx]
    name_positions <- add_arrow_end_names(
      name_positions, segments, facet_var
    )
  }
  sim_autoplot_add_names(
    name_positions, with_labels, pre, ranges,
    avoid_points = name_avoid_points(avoided, name_avoid, ranges, facet_var),
    avoid_size = name_avoid$size
  )
}

#' Map of the quantiles of the destination values of a collection
#'
#' Each destination whose upper quantile is above `cut_off` is represented by
#' nested disks whose areas are proportional to the quantiles of its
#' destination flow or attractiveness: a light disk for the upper quantile, a
#' dark one for the lower quantile and the outline of the median.
#'
#' @param sim_list a collection of spatial interaction models with
#'   destination positions
#' @param sim_data_stat quantiles of the destination values, see
#'   `sim_list_plot_data()`
#' @param flow_name name of the column of the medians, `"flow"` or
#'   `"attractiveness"`
#' @param with_names if `TRUE`, the names of the represented destinations are
#'   added, away from their largest disk (see `sim_autoplot_add_names()`)
#' @param cut_off the smallest value represented
#' @param adjust_limits,with_labels as in `sim_autoplot_destination_pos()`
#' @param qmin,qmax the levels of the lower and upper quantiles
#' @param disk_alpha,disk_size transparency of the disks and size of the
#'   largest one
#' @param quantile_colours the colours of the quantiles, see
#'   `quantile_scales()`
#' @returns a ggplot object
#' @noRd
sim_list_destination_pos <- function(sim_list, sim_data_stat, flow_name,
                                     with_names, cut_off, adjust_limits,
                                     with_labels, qmin, qmax,
                                     disk_alpha, disk_size,
                                     quantile_colours) {
  positions <- destination_positions(sim_list)
  full_data <- destination_positions_data(sim_list, sim_data_stat, with_names)
  full_data <- full_data[full_data$Q_max >= cut_off, , drop = FALSE]
  coordinate_names <- names(full_data)[1:2]
  pre <- ggplot2::ggplot(
    quantile_long_data(full_data, flow_name, cut_off),
    ggplot2::aes(
      x = .data[[coordinate_names[1]]],
      y = .data[[coordinate_names[2]]],
      size = .data[["value"]],
      fill = .data[["quantile"]]
    )
  ) +
    ggplot2::layer(
      geom = ink_geom("point"), stat = "identity", position = "identity",
      mapping = ggplot2::aes(colour = !!ink_colour(.data[["quantile"]])),
      params = list(shape = 21, stroke = 0.8, alpha = disk_alpha),
      ## keys for all the quantiles, even those that are not drawn
      show.legend = TRUE
    ) +
    ## areas proportional to the quantiles
    ggplot2::scale_size_area(max_size = disk_size) +
    quantile_scales(qmin, qmax,
      colours = quantile_colours,
      override = list(size = 4)
    ) +
    ggplot2::labs(size = flow_name)
  ranges <- list(x = range(positions[, 1]), y = range(positions[, 2]))
  if (with_names) {
    plot_with_names <- sim_autoplot_add_names(
      full_data, with_labels, pre, ranges,
      size_var = "Q_max"
    )
    pre <- plot_with_names$plot
    ranges <- plot_with_names$ranges
  }
  position_limits(pre, ranges, adjust_limits)
}

#' Variability plot of a collection from its data
#'
#' Builds the plot of [autoplot.sim_list()] (the panels of
#' [grid_var_autoplot()]) from the data computed by `sim_list_plot_data()`:
#' the flow maps, the maps of the shares, the maps of the destination values
#' and the activity map with positions; the matrices of the flows and of
#' the shares, the crossbars and the bar plots of the destinations without
#' positions.
#'
#' @param sim_list the collection of spatial interaction models
#' @param sim_data_stat the data of the plot, see `sim_list_plot_data()`
#'   (with the facet column for [grid_var_autoplot()])
#' @param flows,with_names,with_positions,cut_off,adjust_limits as in
#'   [autoplot.sim_list()]
#' @param with_labels,normalisation,qmin,qmax as in [autoplot.sim_list()]
#' @param facet_var name of the facet column, `NULL` without facets
#' @param flow_transform,flow_linewidth,flow_alpha,disk_alpha,disk_size as in
#'   [autoplot.sim_list()] (validated)
#' @param quantile_colours,disk_colour,name_locations as in
#'   [autoplot.sim_list()] (validated)
#' @param name_avoid `NULL` when the names do not avoid the arrows, otherwise
#'   a list with the `threshold` and the `size` of the repulsion (see
#'   `check_name_params()`)
#' @param ... the parameters of the layer of the arrows (see
#'   `check_flow_dots()`)
#' @returns a ggplot object
#' @noRd
sim_list_autoplot <- function(sim_list,
                              sim_data_stat,
                              flows,
                              with_names,
                              with_positions,
                              cut_off,
                              adjust_limits,
                              with_labels,
                              normalisation,
                              qmin = 0.05,
                              qmax = 0.95,
                              facet_var = NULL,
                              flow_transform = "identity",
                              flow_linewidth = NULL,
                              flow_alpha = 1,
                              disk_alpha = 1,
                              disk_size = 6,
                              quantile_colours,
                              disk_colour = NULL,
                              name_avoid = NULL,
                              name_locations = "values",
                              ...) {
  n_destinations <- ncol(costs(sim_list))
  if (flows %in% c("nodal", "main")) {
    if (with_positions) {
      sim_list_share_pos(
        sim_list, sim_data_stat, with_names, cut_off, adjust_limits,
        with_labels, facet_var, flow_linewidth, flow_alpha, list(...),
        name_avoid = name_avoid, name_locations = name_locations
      )
    } else {
      sim_list_share_matrix(sim_list, sim_data_stat, with_names, cut_off)
    }
  } else if (flows == "full") {
    if (with_positions) {
      sim_list_flow_pos(
        sim_list, sim_data_stat, with_names, cut_off, adjust_limits,
        with_labels, qmin, qmax, facet_var, flow_transform, flow_linewidth,
        flow_alpha, list(...), quantile_colours,
        name_avoid = name_avoid, name_locations = name_locations
      )
    } else {
      sim_list_flow_matrix(
        sim_list, sim_data_stat, with_names, cut_off, normalisation,
        qmin, qmax, quantile_colours
      )
    }
  } else if (flows == "activity") {
    if (with_positions) {
      full_data <- destination_positions_data(
        sim_list, sim_data_stat, with_names
      )
      full_data <- full_data[full_data$activity >= cut_off, , drop = FALSE]
      sim_autoplot_destination_pos(
        destination_positions(sim_list), full_data, "activity",
        with_names, adjust_limits, with_labels,
        disk_alpha = disk_alpha, disk_size = disk_size,
        size_limits = c(0, 1), size_breaks = c(0.25, 0.5, 0.75, 1),
        disk_colour = disk_colour
      )
    } else {
      destination_bar_plot(
        sim_data_stat, "activity", with_names,
        bar_labels(destination_names(sim_list), n_destinations)
      ) +
        ggplot2::expand_limits(y = c(0, 1))
    }
  } else {
    flow_name <- ifelse(flows == "destination", "flow", "attractiveness")
    if (with_positions) {
      sim_list_destination_pos(
        sim_list, sim_data_stat, flow_name, with_names, cut_off,
        adjust_limits, with_labels, qmin, qmax, disk_alpha, disk_size,
        quantile_colours
      )
    } else {
      ## discrete axis, in the order of the destinations
      sim_data_stat$destination <- factor(sim_data_stat$destination_idx,
        levels = seq_len(n_destinations)
      )
      pre <- ggplot2::ggplot(
        sim_data_stat,
        ggplot2::aes(
          x = .data[["destination"]],
          y = .data[[flow_name]],
          ymin = .data[["Q_min"]],
          ymax = .data[["Q_max"]]
        )
      ) +
        ggplot2::geom_crossbar()
      if (with_names) {
        x_labels <- bar_labels(destination_names(sim_list), n_destinations)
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
  }
}

#' Create a complete variability plot for a collection of spatial interaction
#' models
#'
#' This function graphically represents the variability of the flows represented
#' by the spatial interaction models contained in a collection (a `sim_list`
#' object).
#'
#' The graphical representation depends on the values of `flows` and
#' `with_positions`. Except for `flows = "activity"`, `"nodal"` and `"main"`,
#' it is based on the data frame representation produced by
#' [fortify.sim_list()]: the variations of
#' the flows are represented via quantiles of their distribution over the
#' collection of models (computed with [quantile.sim_list()]). For instance,
#' when `flows` is `"destination"`, the function computes the quantiles of the
#' incoming flows observed in the collection at each destination. We consider
#' three quantiles:
#' - a lower quantile `qmin` defaulting to 0.05;
#' - the median;
#' - an upper quantile `qmax` defaulting to 0.95.
#'
#' The nested squares and disks described below use the same encoding of the
#' three quantiles: a light blue square or disk for the upper quantile, a dark
#' blue one for the lower quantile, and the outline of a square or disk for
#' the median, in the ink of the theme of the plot (black with the default
#' theme). Their areas are proportional to the represented values, and a
#' zero quantile gives no square or disk: a destination with no dark
#' disk receives no flow in some of the models, and a destination with only a
#' light disk in most of them. A legend explains the encoding. Its colours
#' are set by `quantile_colours` (use it rather than adding a fill or colour
#' scale, which would replace the manual scales built by the function,
#' ggplot2 reports it).
#'
#' If `with_positions` is `FALSE` (default value), the graphical representations
#' are "abstract". Depending on `flows` we have the following representations:
#'
#' -  `"full"`: the function displays the quantiles over the collection of
#' models of the flows using nested squares ([flows()]). The graph is organised
#' as a matrix with origin locations on rows and destination locations on columns.
#' At each row and column intersection, three nested squares represent
#' respectively the lower quantile, the median and the upper quantile of the
#' distribution of the flows between the corresponding origin and destination
#' locations over the collection of models, as described above. The quantiles
#' are divided by their maximal value (unless `normalisation = "origin"`), so
#' that the largest square almost fills its cell.
#' -  `"destination"`: the function displays the quantiles over the collection
#' of models of the incoming flows for each destination location (using
#' [destination_flow()]). Quantiles are represented using
#' [ggplot2::geom_crossbar()]: each location is represented by a rectangle that
#' spans from its lower quantile to its upper quantile. An intermediate thicker
#' bar represents the median.
#' -  `"attractiveness"`: the function displays the quantiles over the
#' collection of models of the attractiveness of each destination location (as
#' given by [attractiveness()]). The graphical representation is the same as for
#' `"destination"`. This is interesting for dynamic models where those values
#' are updated during the iterations (see [blvim()] for details). When the
#' calculations have converged (see [sim_converged()]), the `"destination"` and
#' `"attractiveness"` graphics are almost identical when all the conversion
#' factors are equal to one (the default, see [sim_conversion()]), and differ
#' by these factors otherwise.
#' -  `"activity"`: the function displays with a bar plot the share of the
#' models of the collection in which each destination is active (see
#' [sim_active()], the share is computed with [grid_sim_active()]), from 0 to
#' 1. The activity of the destinations is only defined for models computed
#' by [blvim()]. In the collections of models of the
#' Boltzmann-Lotka-Volterra model, the main variation of the destinations is
#' often whether they are active: this representation shows it directly.
#' -  `"nodal"`: for each pair of an origin and a destination, the function
#' computes the share of the models of the collection in which the flow from
#' the origin to the destination is a nodal flow (see [nd_graph()] and the
#' `"nodal"` representation of [autoplot.sim()]), and displays these shares as
#' a matrix with origin locations in rows and destination locations in
#' columns. The colour of a cell gives the share, on a fixed scale from 0 to
#' 1, from light blue to dark blue (the legend is titled "share"), and the
#' pairs whose share is below `cut_off` give empty cells: with the default
#' `cut_off`, every flow that is nodal in at least one model is shown. The
#' nodal flows are only defined for non bipartite models.
#' -  `"main"`: the same representation for the main flows (see [main_flows()]
#' and the `"main"` representation of [autoplot.sim()]): the share of the
#' models in which the flow is a main flow of its origin, i.e. is at least
#' `1 - main_tolerance` times its largest flow. The main flows are defined for
#' all the collections, bipartite or not. In non bipartite collections, the
#' diagonal cells show the share of the models in which a location is a main
#' destination of itself.
#'
#' The quantiles are not used by `"activity"`, `"nodal"` and `"main"`: a
#' warning is issued when `qmin` or `qmax` is given for them, as for
#' `normalisation` with any representation but `"full"`.
#'
#' When the `with_names` parameter is `TRUE`, the location names
#' ([location_names()]) are used to label the axes of the graphical
#' representation. If names are not specified, they are replaced by indexes.
#' In the matrix representations of the flows, with the crossbars and in the
#' bar plots, the destinations are shown from left to right in their order,
#' and their names are displayed vertically when they would overlap otherwise
#' (adding a complete theme such as [ggplot2::theme_light()] cancels this
#' setting).
#'
#' When the `with_positions` parameter is `TRUE`, the location positions
#' ([location_positions()]) are used to produce more "geographically informed"
#' representations. Note that if no positions are known for the locations,
#' using `with_positions = TRUE` is an error. Depending on `flows` we have the
#' following representations:
#'
#' -  `"full"`: the individual flows are drawn as arrows from the origin
#' locations to the destination locations, as in [autoplot.sim()]. The width
#' of each arrow is proportional to the median of the flow (from 0 to 1.5 by
#' default, see `flow_linewidth`), and the arrow is drawn over a light blue
#' line whose width is proportional to the upper quantile of the flow: this
#' line shows how large the flow can be in the collection. Only the flows
#' whose upper quantile is above `cut_off` are drawn (without their arrow when
#' their median is below `cut_off`). The arrows are drawn by the layer used by
#' [autoplot.sim()], with the same parameters: `flow_transform`,
#' `flow_linewidth` and `flow_alpha`, and the parameters in `...` (they must
#' be named), such as `arrow`, `separation`, `gap` or `exclusion_radius`.
#' The light lines and the arrows have the colours of the upper quantile and
#' of the median given by `quantile_colours`. The flows can be normalised as
#' in the matrix representation (`normalisation`).
#' -  `"destination"` and `"attractiveness"`: each destination location is
#' represented by three nested disks centred on its position, representing
#' respectively the lower quantile, the median and the upper quantile of the
#' incoming flows or of the attractivenesses, as described above. Only the
#' destinations whose upper quantile is above `cut_off` are drawn, and the
#' quantiles below `cut_off` give no disk.
#' -  `"activity"`: the function draws at each destination location a disk
#' (of the default colour of the theme, or of the colour `disk_colour`) whose
#' area is proportional to the share of the models in which the destination
#' is active. The scale goes from 0 to 1, so that a destination
#' active in all the models has the largest disk, and the maps of different
#' collections can be compared. Only the destinations whose share is above
#' `cut_off` are drawn.
#' -  `"nodal"` and `"main"`: each pair of locations whose share (see above)
#' is at least `cut_off` is drawn as an arrow from the origin to the
#' destination, as in [autoplot.sim()], whose width gives the share on a fixed
#' scale from 0 to 1 (from 0.25 to 1.5 by default, see `flow_linewidth`), so
#' that the maps of different collections can be compared; the legend of the
#' widths is titled "share". The arrows have the ink of the theme (black with
#' the default theme), the transparency `flow_alpha` and the parameters in
#' `...` (`flow_transform` is not used, as the scale of the shares is fixed).
#' As the zero-length segments of the other flow maps, the main flows of the
#' locations to themselves are not drawn. With the default `cut_off`, every
#' flow that is nodal (or main) in at least one model is drawn: a larger
#' `cut_off`, e.g. 0.5, keeps only the flows that are nodal (or main) in a
#' given share of the models.
#'
#' The size of the largest disk is given by `disk_size` (6 by default), and
#' their transparency by `disk_alpha` (1, opaque disks, by default): use these
#' parameters rather than adding a size scale, which would replace the area
#' scale built by the function ([ggplot2::scale_size_area()], ggplot2 reports
#' it).
#'
#' When both `with_positions` and `with_names` are `TRUE`, the names of the
#' destinations are added to the graphical representation (the destinations of
#' the drawn flows for `flows = "full"`, `"nodal"` and `"main"`). If
#' `with_labels` is `TRUE` the names are represented as labels instead of plain
#' text (see [ggplot2::geom_label()]). If the `ggrepel` package is installed,
#' its functions are used instead of `ggplot2` native functions, and the names
#' are kept away from the disks, whatever their size. On the flow maps, they are
#' also kept away from the largest arrows of the medians (see
#' `name_avoid_flows`), or of the shares for `"nodal"` and `"main"`, and
#' `name_locations = "all"` also names the origins of the drawn flows.
#'
#' @param object a collection of spatial interaction models, a `sim_list`
#' @param flows `"full"` (default), `"destination"`, `"attractiveness"`,
#'   `"activity"`, `"nodal"` (non bipartite models only) or `"main"`, see
#'   details.
#' @param with_names specifies whether the graphical representation includes
#'   location names (`FALSE` by default)
#' @param with_positions specifies whether the graphical representation is based
#'   on location positions (`FALSE` by default)
#' @param cut_off cut-off limit for inclusion of a graphical primitive, see
#'   details. In the flow representations, the flows are removed when their
#'   upper quantile is below the cut-off (after normalisation). In the
#'   destination flow or attractiveness maps, the disks are removed when the
#'   corresponding upper quantile is below the cut-off, and in the activity
#'   map when the share of the models in which the destination is active is
#'   below it. In the representations of the nodal and main flows, the pairs
#'   of locations are removed when their share is below the cut-off. The
#'   cut-off is absolute, in the unit of the represented values. The default
#'   value, `100 * sqrt(.Machine$double.eps)` (about 1.5e-6), only removes the
#'   numerical zeros: all the flows that are nodal (or main) in at least one
#'   model are represented. The bar plots and the crossbars of the
#'   destinations (without positions) do not use the cut-off: a warning is
#'   issued when it is given for them.
#' @param adjust_limits if `FALSE` (default value), the limits of the
#'   position-based graph are not adjusted after removing graphical primitives.
#'   This eases comparison between graphical representations with different
#'   cut-off values. If `TRUE`, limits are adjusted to the data using the standard
#'   ggplot2 behaviour.
#' @param with_labels if `FALSE` (default value) names are displayed using plain
#'   text. If `TRUE`, names are shown using labels.
#' @param qmin lower quantile, see details (default: 0.05)
#' @param qmax upper quantile, see details (default: 0.95)
#' @param normalisation when `flows="full"`, the flows can be normalised to sum
#'   to one for each origin location (`normalisation="origin"`, the default
#'   value), normalised to sum to one globally (`normalisation="full"`) or
#'   reported without normalisation (`normalisation="none"`). The default
#'   shows the variability of the flows of each origin whatever its
#'   production: without it, the origins with large productions set the scale
#'   of the figure and can hide the variability of the other ones.
#'   [fortify.sim_list()] returns the flows without normalisation by default.
#' @param ... additional (named) parameters of the layer of the arrows, for
#'   `flows = "full"`, `"nodal"` or `"main"` with positions, see details and
#'   [autoplot.sim()]. Any other name is an error (in particular the
#'   parameters of [autoplot.sim()] that this function does not have, such as
#'   `show_destination` or `flow_colour`), and a warning is issued when they
#'   are given for another representation.
#' @param flow_transform transformation of the scale of the widths of the
#'   lines that represent the individual flows (`flows = "full"` with
#'   positions), see [autoplot.sim()]
#' @param flow_linewidth range of the widths of the lines that represent the
#'   individual flows (`flows = "full"`, `"nodal"` or `"main"` with
#'   positions), see [autoplot.sim()]: two non negative values, `NULL`
#'   (default) for `c(0, 1.5)` for `"full"`, and for `c(0.25, 1.5)` for
#'   `"nodal"` and `"main"` (whose widths go from a share of 0 to a share
#'   of 1)
#' @param flow_alpha transparency of the lines that represent the individual
#'   flows (`flows = "full"`, `"nodal"` or `"main"` with positions), a value
#'   between 0 (transparent) and 1 (opaque, the default)
#' @param disk_alpha transparency of the disks of the maps
#'   (`flows = "destination"`, `"attractiveness"` or `"activity"`, with
#'   positions), a value between 0 (transparent) and 1 (opaque, the default)
#' @param disk_size size of the largest disk of the maps (same cases as
#'   `disk_alpha`), a positive number (6 by default), as with the `max_size`
#'   parameter of [ggplot2::scale_size_area()]
#' @param quantile_colours colours of the quantiles, in the representations
#'   of the flows (`flows = "full"`) and in the maps of the destination
#'   values (`flows = "destination"` or `"attractiveness"` with
#'   `with_positions = TRUE`): a character vector of three colours named
#'   `"upper"`, `"median"` and `"lower"`, in any order. The median can be
#'   `NA` (default) for the ink of the theme of the plot (black with the
#'   default theme), even when the theme is added after the plot is built.
#'   The default is light blue for the upper quantile and dark blue for the
#'   lower one. With positions and `flows = "full"`, the median colour is the
#'   colour of the arrows: it replaces the deprecated `colour` parameter in
#'   `...`.
#' @param disk_colour colour of the disks of the activity map
#'   (`flows = "activity"` with `with_positions = TRUE`): a single colour,
#'   `NULL` (default) for the default colour of the theme
#' @param name_avoid_flows the arrows avoided by the names on the flow maps
#'   with names (`flows = "full"`, `"nodal"` or `"main"` with
#'   `with_positions = TRUE` and `with_names = TRUE`): a single number between
#'   0 and 1, the names avoid the drawn arrows of the medians whose median is
#'   at least this fraction of the largest drawn median (of the shares whose
#'   share is at least this fraction of the largest drawn share for `"nodal"`
#'   and `"main"`; 0 for all the drawn arrows). `NULL` or `NA`
#'   disables this repulsion. The default value is given by the package
#'   option `blvim.name_avoid_flows`, 0.25 when it is not set: use
#'   `options(blvim.name_avoid_flows = NA)` to disable the repulsion
#'   globally. The width of the zones avoided along the arrows is set by the
#'   option `blvim.name_avoid_size` (the `point.size` of ggrepel, 1 by
#'   default, see [blvim-package]). This argument has no effect without the
#'   ggrepel package, as the names are then placed next to the locations
#'   without repulsion.
#' @param name_locations the locations named on the flow maps with names
#'   (same cases as `name_avoid_flows`): `"values"` (default) names the
#'   destinations of the drawn flows, while `"all"` also names their origins,
#'   each location being named once (in each panel of
#'   [grid_var_autoplot()]).
#' @param main_tolerance the relative tolerance of the main flows
#'   (`flows = "main"`), a single number in \eqn{[0, 1)} (0.1 by default): the
#'   main flows of an origin are its flows that are at least
#'   `1 - main_tolerance` times its largest flow, see [main_flows()]. A
#'   warning is issued when it is given for another representation.
#' @inheritParams autoplot.sim
#'
#' @returns a ggplot object
#' @seealso [fortify.sim_list()], [quantile.sim_list()], [grid_sim_active()],
#'   [nd_graph()], [main_flows()], [autoplot.sim()], [grid_var_autoplot()],
#'   and `vignette("graphics")` and `vignette("grid")` for presentations of
#'   the graphical representations.
#' @exportS3Method ggplot2::autoplot
#'
#' @examplesIf rlang::is_installed(c("ggplot2", "sf"))
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.1),
#'   seq(1, 3, by = 0.5) / 400,
#'   attractiveness,
#'   bipartite = FALSE,
#'   epsilon = 0.1, iter_max = 1000,
#'   destination_data = list(
#'     names = french_cities$name[1:10],
#'     positions = positions
#'   ),
#'   origin_data = list(
#'     names = french_cities$name[1:10],
#'     positions = positions
#'   )
#' )
#' ggplot2::autoplot(all_flows, with_names = TRUE)
#' ggplot2::autoplot(all_flows, with_names = TRUE, normalisation = "none")
#' ggplot2::autoplot(all_flows,
#'   flows = "destination", with_names = TRUE,
#'   qmin = 0, qmax = 1
#' )
#' ## share of the models in which each destination is active
#' ggplot2::autoplot(all_flows, flows = "activity", with_names = TRUE)
#' ggplot2::autoplot(all_flows,
#'   flows = "destination", with_positions = TRUE,
#'   qmin = 0, qmax = 1
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ggplot2::autoplot(all_flows,
#'   flows = "destination", with_positions = TRUE,
#'   qmin = 0, qmax = 1,
#'   cut_off = 1.1
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ggplot2::autoplot(all_flows,
#'   flows = "destination", with_positions = TRUE,
#'   with_names = TRUE,
#'   with_labels = TRUE,
#'   qmin = 0, qmax = 1,
#'   cut_off = 1.1
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## median flows over their 95% quantile
#' ggplot2::autoplot(all_flows,
#'   with_positions = TRUE, with_names = TRUE,
#'   cut_off = 0.05
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## other colours of the quantiles
#' ggplot2::autoplot(all_flows,
#'   with_positions = TRUE, cut_off = 0.05,
#'   quantile_colours = c(
#'     upper = "grey80", median = "darkred", lower = "grey40"
#'   )
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## activity map, with smaller disks
#' ggplot2::autoplot(all_flows,
#'   flows = "activity", with_positions = TRUE,
#'   with_names = TRUE, disk_size = 4
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## share of the models in which each flow is a nodal flow
#' ggplot2::autoplot(all_flows, flows = "nodal", with_names = TRUE)
#' ggplot2::autoplot(all_flows,
#'   flows = "nodal", with_positions = TRUE, with_names = TRUE
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## main flows present in at least half of the models
#' ggplot2::autoplot(all_flows,
#'   flows = "main", with_positions = TRUE, with_names = TRUE,
#'   cut_off = 0.5
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
autoplot.sim_list <- function(object,
                              flows = c(
                                "full", "destination",
                                "attractiveness", "activity",
                                "nodal", "main"
                              ),
                              with_names = FALSE,
                              with_positions = FALSE,
                              cut_off = 100 * .Machine$double.eps^0.5,
                              adjust_limits = FALSE,
                              with_labels = FALSE,
                              qmin = 0.05,
                              qmax = 0.95,
                              normalisation = c("origin", "none", "full"),
                              ...,
                              flow_transform = "identity",
                              flow_linewidth = NULL,
                              flow_alpha = 1,
                              disk_alpha = 1,
                              disk_size = 6,
                              quantile_colours = c(
                                upper = "#9ecae1", median = NA,
                                lower = "#3182bd"
                              ),
                              disk_colour = NULL,
                              name_avoid_flows =
                                getOption("blvim.name_avoid_flows", 0.25),
                              name_locations = c("values", "all"),
                              main_tolerance = 0.1,
                              background = NULL) {
  with_name_avoid_flows <- !missing(name_avoid_flows)
  with_name_locations <- !missing(name_locations)
  with_cut_off <- !missing(cut_off)
  with_adjust_limits <- !missing(adjust_limits)
  with_with_labels <- !missing(with_labels)
  with_normalisation <- !missing(normalisation)
  check_autoplot_params(
    object,
    with_names, with_positions,
    FALSE, FALSE, FALSE,
    cut_off, adjust_limits,
    with_labels
  )
  check_quantiles(qmin, qmax)
  flows <- rlang::arg_match(flows)
  check_main_tolerance(main_tolerance, !missing(main_tolerance), flows)
  if (flows == "nodal") {
    check_nodal(object[[1]])
  }
  normalisation <- rlang::arg_match(normalisation)
  if (with_positions) {
    check_sim_list_positions(location_positions(object), flows)
  }
  flow_lines <- with_positions && flows %in% individual_flow_types()
  check_sim_list_flow_params(
    names(rlang::enquos(...)),
    flow_transform, !missing(flow_transform),
    flow_linewidth, !is.null(flow_linewidth),
    flow_alpha, !missing(flow_alpha),
    flow_lines, flows
  )
  check_disk_params(
    disk_alpha, !missing(disk_alpha), disk_size, !missing(disk_size),
    with_positions && !flows %in% individual_flow_types()
  )
  name_locations <- rlang::arg_match(name_locations)
  name_avoid <- check_name_params(
    name_avoid_flows, with_name_avoid_flows, with_name_locations,
    flow_lines && with_names
  )
  quantile_colours <- check_sim_list_colours(
    list(...), quantile_colours, !missing(quantile_colours), disk_colour,
    flows, with_positions, "autoplot.sim_list"
  )
  sim_list_autoplot_warning(
    flows,
    with_names, with_positions, with_cut_off, cut_off,
    with_adjust_limits, adjust_limits, with_with_labels,
    with_labels, with_normalisation, normalisation,
    with_quantiles = !missing(qmin) || !missing(qmax)
  )
  background <- check_background(background, with_positions)
  sim_data_stat <- sim_list_plot_data(object, flows, normalisation, qmin, qmax,
    main_tolerance = main_tolerance
  )
  pre <- sim_list_autoplot(
    object, sim_data_stat, flows, with_names, with_positions,
    cut_off, adjust_limits, with_labels, normalisation,
    qmin = qmin, qmax = qmax,
    flow_transform = flow_transform, flow_linewidth = flow_linewidth,
    flow_alpha = flow_alpha, disk_alpha = disk_alpha, disk_size = disk_size,
    quantile_colours = quantile_colours, disk_colour = disk_colour,
    name_avoid = name_avoid, name_locations = name_locations,
    ...
  )
  add_background(pre, background)
}

#' Validate the colour parameters of the variability plots
#'
#' Validates `quantile_colours` (colours named `"upper"`, `"median"` and
#' `"lower"`, only the median can be `NA`) and `disk_colour` (`NULL` or a
#' single colour), handles the deprecated `colour` of `...` (the colour of
#' the medians, see `dots_colour()`) and warns about the parameters that the
#' representation does not use: the quantile colours are used by the flow
#' matrix, the flow map and the maps of the destination values, `disk_colour`
#' by the activity map.
#'
#' @param dots the list of the additional parameters of the calling function
#' @param quantile_colours,disk_colour the colour parameters
#' @param with_quantile_colours `TRUE` when `quantile_colours` was given
#' @param flows,with_positions the representation, as in
#'   `autoplot.sim_list()`
#' @param fn the name of the calling function, for the deprecation message
#' @param call caller environment for proper error reporting
#' @param user_env environment of the code that called the calling function
#' @returns `quantile_colours`, ordered as `c("upper", "median", "lower")`,
#'   with the colour of the medians given by the deprecated `colour`
#' @noRd
check_sim_list_colours <- function(dots, quantile_colours,
                                   with_quantile_colours, disk_colour,
                                   flows, with_positions, fn,
                                   call = rlang::caller_env(),
                                   user_env = rlang::caller_env(2)) {
  levels <- c("upper", "median", "lower")
  quantile_colours <- check_colour_param(quantile_colours, "quantile_colours",
    levels = levels, na_levels = "median", null_ok = FALSE, call = call
  )
  median_colour <- dots_colour(dots, quantile_colours[["median"]],
    with_quantile_colours, fn,
    new_arg = "quantile_colours", call = call, user_env = user_env
  )
  quantile_colours[["median"]] <- median_colour
  check_colour_param(quantile_colours, "quantile_colours",
    levels = levels, na_levels = "median", null_ok = FALSE, call = call
  )
  check_colour_param(disk_colour, "disk_colour", call = call)
  with_quantiles <- flows == "full" ||
    (with_positions && flows %in% c("destination", "attractiveness"))
  warn_unused_colours(
    given = c(
      quantile_colours = with_quantile_colours ||
        any(c("colour", "color") %in% names(dots)),
      disk_colour = !is.null(disk_colour)
    ),
    used = c(
      quantile_colours = with_quantiles,
      disk_colour = with_positions && flows == "activity"
    ),
    reasons = c(
      quantile_colours = "for the individual flows ({.code flows = \"full\"})
and for the maps of the destination values (with
{.code with_positions = TRUE})",
      disk_colour = "for the map of the activity of the destinations, with
{.code flows = \"activity\"} and {.code with_positions = TRUE}"
    ),
    call = call
  )
  quantile_colours
}

#' Check the positions needed by a variability plot
#'
#' The flow maps (`flows = "full"`, `"nodal"` or `"main"`) need the positions
#' of the origins and of the destinations, the other maps the positions of
#' the destinations: the function aborts when they are missing.
#'
#' @param positions the positions of the locations (see
#'   [location_positions()])
#' @param flows the represented quantity
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the positions are available
#' @noRd
check_sim_list_positions <- function(positions, flows,
                                     call = rlang::caller_env()) {
  if (flows %in% individual_flow_types()) {
    if (is.null(positions[["origin"]]) || is.null(positions[["destination"]])) {
      cli::cli_abort("Missing location positions", call = call)
    }
  } else if (is.null(positions[["destination"]])) {
    cli::cli_abort("Missing destination location positions", call = call)
  }
  invisible(NULL)
}
