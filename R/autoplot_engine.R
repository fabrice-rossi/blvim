## Engines of the plots of the models: autoplot.sim() and grid_autoplot() are
## thin wrappers of sim_plot(), autoplot.sim_list() and grid_var_autoplot()
## of sim_list_plot().

#' Parameters given in the call of a plot
#'
#' Must be called by the exported plot function before it modifies any of
#' its parameters (e.g. with `rlang::arg_match()`), as `missing()` is not
#' reliable afterwards.
#'
#' @param env the environment of the exported plot function
#' @param fn the exported plot function
#' @returns a named logical vector with one element per parameter of `fn`
#'   (but `...`): `TRUE` when the parameter was given (not missing) in the
#'   call
#' @noRd
given_args <- function(env = rlang::caller_env(), fn = rlang::caller_fn()) {
  arg_names <- setdiff(rlang::fn_fmls_names(fn), "...")
  vapply(arg_names, function(arg) {
    !eval(call("missing", as.name(arg)), env)
  }, logical(1))
}

#' Values of the parameters of a plot
#'
#' The parameters evaluated with data masking (`key`, `disk_colour_by`,
#' `flow_colour_by`) must have been replaced by their quosures (see
#' `rlang::enquo()`) before the call, as all the parameters are evaluated.
#'
#' @param env the environment of the exported plot function
#' @param fn the exported plot function
#' @returns a named list of the values of the parameters of `fn` (but `...`)
#' @noRd
plot_args <- function(env = rlang::caller_env(), fn = rlang::caller_fn()) {
  mget(setdiff(rlang::fn_fmls_names(fn), "..."), envir = env)
}

#' Values of the facets of a grid plot
#'
#' @param facet `NULL` without facets, otherwise a list with `data`, the
#'   `sim_df` object, and `key`, the quosure of the `key` parameter of the
#'   grid function (a missing quosure for the row numbers)
#' @returns `NULL` without facets, otherwise a list with `values`, the value
#'   of the key for each row of `data`, and `name`, the name of the facet
#'   column (the label of the key, `"id"` for the row numbers)
#' @noRd
facet_values <- function(facet) {
  if (is.null(facet)) {
    return(NULL)
  }
  if (rlang::quo_is_missing(facet$key)) {
    list(values = seq_len(nrow(facet$data)), name = "id")
  } else {
    list(
      values = rlang::eval_tidy(facet$key, facet$data),
      name = rlang::as_label(facet$key)
    )
  }
}

#' Facets of a grid plot
#'
#' Wraps `plot` by its facet column, one panel per value of `values`. A blank
#' layer carries all the values: a panel without data (e.g. a model whose
#' flows are all below the cut-off, or whose main flows all stay at their
#' origin) is drawn empty rather than dropped, and a figure whose panels are
#' all empty is still valid.
#'
#' @param plot the plot of the models
#' @param values the values of the panels
#' @param facet_var name of the facet column of the data of `plot`
#' @param fw_params `NULL` or a list of additional parameters of
#'   [ggplot2::facet_wrap()]
#' @returns the plot wrapped by the facet column
#' @noRd
add_facets <- function(plot, values, facet_var, fw_params) {
  panels <- data.frame(unique(values))
  names(panels) <- facet_var
  fw_parameters <- c(
    list(facets = ggplot2::vars(.data[[facet_var]])), fw_params
  )
  plot + ggplot2::geom_blank(data = panels, inherit.aes = FALSE) +
    do.call(ggplot2::facet_wrap, fw_parameters)
}

#' Plot of one or several models
#'
#' The engine of [autoplot.sim()] (one model, no facet) and of
#' [grid_autoplot()] (one panel per model): validates the parameters, warns
#' about those that are not used, computes the data of the models and builds
#' the plot (see `sim_autoplot()`).
#'
#' @param sims a list of spatial interaction models (a `sim_list`): the first
#'   one gives the locations (names, positions, variables) and whether they
#'   are bipartite
#' @param args the values of the parameters of the exported function (see
#'   `plot_args()`), with `flows` and `name_locations` matched and
#'   `disk_colour_by` and `flow_colour_by` as quosures
#' @param given the parameters given in the call of the exported function
#'   (see `given_args()`)
#' @param dots the quosures of the `...` of the exported function
#' @param fn the name of the exported function, for the deprecation messages
#' @param facet `NULL` (default) for a single model, otherwise a list with
#'   `data`, `key` (see `facet_values()`) and `fw_params` (see `add_facets()`)
#' @param call the environment of the exported function, for proper error
#'   reporting
#' @param user_env environment of the code that called the exported function,
#'   see `lifecycle::deprecate_soft()`
#' @returns a ggplot object
#' @noRd
sim_plot <- function(sims, args, given, dots, fn, facet = NULL,
                     call = rlang::caller_env(),
                     user_env = rlang::caller_env(2)) {
  first <- sims[[1]]
  flows <- args$flows
  with_names <- args$with_names
  with_positions <- args$with_positions
  show_destination <- args$show_destination
  show_attractiveness <- args$show_attractiveness
  show_production <- args$show_production
  cut_off <- args$cut_off
  check_autoplot_params(
    first, with_names, with_positions,
    show_destination, show_attractiveness, show_production,
    cut_off, args$adjust_limits, args$with_labels,
    call = call
  )
  flow_lines <- with_positions && flows %in% individual_flow_types()
  check_flow_dots(names(dots), flow_lines,
    deprecated = c("alpha", "colour", "color"), call = call
  )
  dots <- lapply(dots, rlang::eval_tidy)
  check_main_tolerance(args$main_tolerance, given[["main_tolerance"]], flows,
    call = call
  )
  check_flow_transform(args$flow_transform, given[["flow_transform"]], flows,
    call = call
  )
  check_flow_linewidth(args$flow_linewidth, !is.null(args$flow_linewidth),
    flows, with_positions,
    call = call
  )
  flow_alpha <- dots_flow_alpha(dots, args$flow_alpha, given[["flow_alpha"]],
    fn,
    call = call, user_env = user_env
  )
  show_points <- show_destination || show_attractiveness || show_production
  check_flow_alpha(flow_alpha,
    given[["flow_alpha"]] || rlang::has_name(dots, "alpha"), flow_lines,
    call = call
  )
  check_disk_params(
    args$disk_alpha, given[["disk_alpha"]],
    args$disk_size, given[["disk_size"]],
    with_positions && (!flow_lines || show_points),
    call = call
  )
  name_avoid <- check_name_params(
    args$name_avoid_flows, given[["name_avoid_flows"]],
    given[["name_locations"]], flow_lines && with_names,
    call = call
  )
  flow_colour <- dots_colour(dots, args$flow_colour, !is.null(args$flow_colour),
    fn,
    call = call, user_env = user_env
  )
  location_colours <- check_sim_colours(
    flow_colour, !is.null(flow_colour), args$disk_colour,
    args$location_colours, flows, with_positions,
    show_destination, show_attractiveness, show_production,
    with_flow_colour_by = !rlang::quo_is_null(args$flow_colour_by),
    with_disk_colour_by = !rlang::quo_is_null(args$disk_colour_by),
    call = call
  )
  ## the location variables are common to the models of a sim_list
  disk_values <- map_disk_colour(
    args$disk_colour_by, first, flows, with_positions,
    show_destination, show_attractiveness, show_production,
    call = call
  )
  if (flows == "nodal") {
    check_nodal(first, call = call)
  }
  warn_unused_map_args(
    given[c(
      "cut_off", "adjust_limits", "with_labels", "show_destination",
      "show_attractiveness", "show_production"
    )],
    with_names, with_positions,
    call = call
  )
  background <- check_background(args$background, with_positions,
    call = call
  )
  facets <- facet_values(facet)
  sim_data <- lapply(sims, function(sim) {
    sim_data <- fortify_sim_internal(sim,
      flows = flows, with_names = with_names,
      with_positions = with_positions, cut_off = cut_off,
      call = call, disk_colour = disk_values,
      main_tolerance = args$main_tolerance
    )
    if (flow_lines && !rlang::quo_is_null(args$flow_colour_by)) {
      sim_data <- add_flow_colour(sim_data, sim, args$flow_colour_by,
        call = call
      )
    }
    sim_data
  })
  if (flow_lines && (show_points || with_names)) {
    ## without disks, the names of the destinations are shown
    sim_data_point <- lapply(sims, fortify_sim_agg,
      show_destination, show_attractiveness, show_production,
      cut_off,
      disk_colour = disk_values
    )
  } else {
    sim_data_point <- NULL
  }
  if (is.null(facets)) {
    sim_data <- sim_data[[1]]
    sim_data_point <- sim_data_point[[1]]
  } else {
    sim_data <- combine_df(sim_data, facets$values, facets$name)
    if (!is.null(sim_data_point)) {
      ## the values of the disks in the third column, whose name depends
      ## on the kinds of disks
      point_data <- lapply(sim_data_point, `[[`, "data")
      sim_data_point <- list(
        data = combine_df(point_data, facets$values, facets$name),
        flows = colnames(point_data[[1]])[3]
      )
      colnames(sim_data_point$data)[3] <- sim_data_point$flows
    }
  }
  pre <- sim_autoplot(
    first, sim_data, sim_data_point, show_points, flows, with_names,
    with_positions, cut_off, args$adjust_limits, args$with_labels,
    facet_var = facets$name, flow_transform = args$flow_transform,
    flow_linewidth = args$flow_linewidth, flow_alpha = flow_alpha,
    disk_alpha = args$disk_alpha, disk_size = args$disk_size,
    flow_colour = flow_colour, disk_colour = args$disk_colour,
    location_colours = location_colours,
    flow_colour_label = rlang::as_label(args$flow_colour_by),
    disk_colour_label = rlang::as_label(args$disk_colour_by),
    name_avoid = name_avoid, name_locations = args$name_locations,
    segment_parameters = dots
  )
  if (!is.null(facets)) {
    pre <- add_facets(pre, facets$values, facets$name, facet$fw_params)
  }
  add_background(pre, background)
}

#' Variability plot of one or several collections of models
#'
#' The engine of [autoplot.sim_list()] (one collection, no facet) and of
#' [grid_var_autoplot()] (one panel per group of models): validates the
#' parameters, warns about those that are not used, computes the data of the
#' collections and builds the plot (see `sim_list_autoplot()`).
#'
#' @param sim_list a collection of spatial interaction models
#' @param args the values of the parameters of the exported function (see
#'   `plot_args()`), with `flows`, `normalisation`, `name_locations` and
#'   `coactivation_measure` matched
#' @param given the parameters given in the call of the exported function
#'   (see `given_args()`)
#' @param dots the quosures of the `...` of the exported function
#' @param fn the name of the exported function, for the messages
#' @param facet `NULL` (default) for a single collection, otherwise a list
#'   with `data`, `key` (see `facet_values()`, the models are grouped by the
#'   values of the key) and `fw_params` (see `add_facets()`)
#' @param call the environment of the exported function, for proper error
#'   reporting
#' @param user_env environment of the code that called the exported function,
#'   see `lifecycle::deprecate_soft()`
#' @returns a ggplot object
#' @noRd
sim_list_plot <- function(sim_list, args, given, dots, fn, facet = NULL,
                          call = rlang::caller_env(),
                          user_env = rlang::caller_env(2)) {
  flows <- args$flows
  with_names <- args$with_names
  with_positions <- args$with_positions
  check_autoplot_params(
    sim_list, with_names, with_positions, FALSE, FALSE, FALSE,
    args$cut_off, args$adjust_limits, args$with_labels,
    call = call
  )
  check_quantiles(args$qmin, args$qmax, call = call)
  check_main_tolerance(args$main_tolerance, given[["main_tolerance"]], flows,
    call = call
  )
  check_presence_threshold(args$presence_threshold,
    given[["presence_threshold"]], flows,
    call = call
  )
  check_min_variation(args$coactivation_min_variation,
    given[["coactivation_min_variation"]], given[["coactivation_measure"]],
    given[["coactivation_values"]], flows,
    arg = "coactivation_min_variation", call = call
  )
  check_coactivation_values(args$coactivation_values, call = call)
  if (flows == "nodal") {
    check_nodal(sim_list[[1]], call = call)
  }
  if (flows == "coactivation" && with_positions) {
    cli::cli_abort(
      c("The co-activation of the destinations has no map",
        "i" = "Use {.code with_positions = FALSE} for its heatmap."
      ),
      call = call
    )
  }
  if (with_positions) {
    check_sim_list_positions(location_positions(sim_list), flows, call = call)
  }
  flow_lines <- with_positions && flows %in% individual_flow_types()
  check_sim_list_flow_params(
    names(dots),
    args$flow_transform, given[["flow_transform"]],
    args$flow_linewidth, !is.null(args$flow_linewidth),
    args$flow_alpha, given[["flow_alpha"]],
    flow_lines, flows,
    single_fn = c(
      autoplot.sim_list = "autoplot.sim", grid_var_autoplot = "grid_autoplot"
    )[[fn]],
    call = call
  )
  dots <- lapply(dots, rlang::eval_tidy)
  check_disk_params(
    args$disk_alpha, given[["disk_alpha"]],
    args$disk_size, given[["disk_size"]],
    with_positions && !flows %in% individual_flow_types(),
    call = call
  )
  name_avoid <- check_name_params(
    args$name_avoid_flows, given[["name_avoid_flows"]],
    given[["name_locations"]], flow_lines && with_names,
    call = call
  )
  quantile_colours <- check_sim_list_colours(
    dots, args$quantile_colours, given[["quantile_colours"]],
    args$disk_colour, flows, with_positions, fn,
    call = call, user_env = user_env
  )
  warn_unused_sim_list_args(
    given[c(
      "cut_off", "adjust_limits", "with_labels", "normalisation", "qmin",
      "qmax"
    )],
    flows, with_names, with_positions,
    call = call
  )
  background <- check_background(args$background, with_positions,
    call = call
  )
  plot_data <- function(models) {
    sim_list_plot_data(models, flows, args$normalisation, args$qmin,
      args$qmax,
      call = call, main_tolerance = args$main_tolerance,
      presence_threshold = args$presence_threshold,
      coactivation_measure = args$coactivation_measure,
      coactivation_min_variation = args$coactivation_min_variation
    )
  }
  facets <- facet_values(facet)
  if (is.null(facets)) {
    sim_data_stat <- plot_data(sim_list)
  } else {
    val <- facets$values
    if (is.factor(val)) {
      ## an unused level would give an empty group (a NULL cell of tapply())
      val <- droplevels(val)
    }
    pre_data <- tapply(sim_list, val, plot_data)
    if (is.factor(val)) {
      groups <- factor(levels(val), levels(val))
    } else {
      groups <- sort(unique(val))
    }
    sim_data_stat <- combine_df(pre_data, groups, facets$name)
  }
  pre <- sim_list_autoplot(
    sim_list, sim_data_stat, flows, with_names, with_positions,
    args$cut_off, args$adjust_limits, args$with_labels, args$normalisation,
    qmin = args$qmin, qmax = args$qmax, facet_var = facets$name,
    flow_transform = args$flow_transform,
    flow_linewidth = args$flow_linewidth, flow_alpha = args$flow_alpha,
    disk_alpha = args$disk_alpha, disk_size = args$disk_size,
    quantile_colours = quantile_colours, disk_colour = args$disk_colour,
    name_avoid = name_avoid, name_locations = args$name_locations,
    segment_parameters = dots,
    coactivation_measure = args$coactivation_measure,
    coactivation_min_variation = args$coactivation_min_variation,
    coactivation_values = args$coactivation_values,
    call = call
  )
  if (!is.null(facets)) {
    pre <- add_facets(pre, groups, facets$name, facet$fw_params)
  }
  add_background(pre, background)
}
