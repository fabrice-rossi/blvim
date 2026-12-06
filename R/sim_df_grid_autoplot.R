#' Create a complete ggplot for spatial interaction models in a data frame
#'
#' This function combines spatial interaction model representations similar to
#' the ones produced by [autoplot.sim()] into a single ggplot. It provides an
#' alternative graphical representation to the one produced by
#' [autoplot.sim_df()] for collections of spatial interaction models in a
#' `sim_df` object.
#'
#' The rationale of [autoplot.sim_df()] is to display a single value for each
#' spatial interaction model (SIM) in the `sim_df` data frame. On the contrary,
#' this function produces a full graphical representation of each SIM. It is
#' therefore limited to small collections of SIMs (as specified by the `max_sims`
#' parameter, which defaults to 25).
#'
#' Under the hood, the function uses [fortify.sim()] and shares code with
#' [autoplot.sim()] to have identical representations. It is simply based on
#' the facet wrapping facility of ggplot2. In particular, the `key` parameter is used
#' as the wrapping variable in the call to [ggplot2::facet_wrap()]. If not
#' specified, the function generates an `id` variable which ranges from 1 to the
#' number of SIMs in the `sim_df` data frame. If specified, it is evaluated in
#' the context of the data frame and used for wrapping. Note that if the
#' expression evaluates to identical values for different SIMs, they will be
#' drawn on the same panel of the final figure, which may produce meaningless
#' representations. Parameters of [ggplot2::facet_wrap()] can be set
#' using the `fw_params` parameter (in a list).
#'
#' The colours of the maps can show values of the locations
#' (`disk_colour_by`) or of the flows (`flow_colour_by`), as in
#' [autoplot.sim()] (see its section "Colours mapped to values"): the
#' expressions are evaluated for each model, in its variables of the
#' locations (common to the models of the collection, see
#' [location_variables()]) or in its individual flows, and all the panels
#' share the same colour scales.
#'
#' On the maps of neighbouring panels, the labels of the longitudes can
#' overlap, and `ggplot2::guide_axis(check.overlap = TRUE)` has no effect
#' with [ggplot2::coord_sf()]. Fewer breaks avoid the overlap, e.g.
#' `ggplot2::scale_x_continuous(n.breaks = 3)`, which works with
#' [ggplot2::coord_sf()]: this scale replaces the one that holds the limits
#' of the maps (ggplot2 reports it), whose limits are then adjusted to the
#' drawn elements, as with `adjust_limits = TRUE`. Alternatively,
#' `ggplot2::theme(axis.text = ggplot2::element_blank(),
#' axis.ticks = ggplot2::element_blank())` removes the graduations of the
#' axes.
#'
#' @param sim_df a data frame of spatial interaction models, an object of class
#'   `sim_df`
#' @param key the wrapping variable which acts as an identifier for spatial
#'   interaction models
#' @inheritParams autoplot.sim
#' @inheritSection autoplot.sim Arrows of the flow maps
#' @inheritSection autoplot.sim Names
#' @param max_sims the maximum number of spatial interaction models allowed in
#'   the `sim_df` data frame
#' @param fw_params parameters for the [ggplot2::facet_wrap()] call (if
#'   non-`NULL`)
#' @param ... additional (named) parameters of the layer of the arrows of the
#'   flow maps, see [autoplot.sim()]
#' @export
#' @returns a ggplot object
#' @seealso [autoplot.sim()], [autoplot.sim_df()], [grid_var_autoplot()],
#'   [sim_df()], and `vignette("graphics")` for a presentation of the
#'   graphical representations.
#' @examplesIf rlang::is_installed(c("ggplot2", "sf"))
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(distances, production, seq(1.05, 1.35, by = 0.1),
#'   seq(1, 2.5, by = 0.5) / 400,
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
#' all_flows_df <- sim_df(all_flows)
#' ## default display (flows as matrices) with a custom wrapping variable
#' grid_autoplot(all_flows_df, paste(alpha, "~", beta))
#' ## with positions
#' grid_autoplot(all_flows_df,
#'   with_positions = TRUE, show_destination = TRUE,
#'   flow_linewidth = c(0, 1), disk_size = 2
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' ## catchment areas: nodal flows coloured by their destination, disks by
#' ## the region of the destinations (a variable of the locations)
#' destination_variables(all_flows_df$sim) <- data.frame(
#'   region = factor(french_cities$region[1:10])
#' )
#' grid_autoplot(all_flows_df,
#'   flows = "nodal", with_positions = TRUE, show_destination = TRUE,
#'   flow_colour_by = factor(destination_idx), disk_colour_by = region,
#'   disk_size = 2
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' \donttest{
#' ## bar plots
#' grid_autoplot(all_flows_df, flows = "attractiveness")
#' ## main flows (the destinations that receive at least 90% of the largest
#' ## flow of each city)
#' grid_autoplot(all_flows_df,
#'   flows = "main", with_positions = TRUE, show_destination = TRUE,
#'   disk_size = 2
#' ) +
#'   ggplot2::coord_sf(crs = "epsg:4326")
#' }
grid_autoplot <- function(sim_df, key,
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
                          max_sims = 25,
                          fw_params = NULL,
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
  rlang::check_installed("ggplot2", reason = "to use `grid_autoplot()`")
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
    sim_column(sim_df)[[1]],
    with_names,
    with_positions,
    show_destination,
    show_attractiveness,
    show_production,
    cut_off,
    adjust_limits,
    with_labels
  )
  if (!is.numeric(max_sims) || max_sims <= 0) {
    cli::cli_abort(
      c("{.arg max_sims} must be a positive number",
        "x" = "{.arg max_sims} is {.val {max_sims}}"
      )
    )
  }
  if (!inherits(sim_df, "sim_df")) {
    cli::cli_abort("{.arg sim_df} must be a {.cls sim_df} object")
  }
  if (nrow(sim_df) > max_sims) {
    cli::cli_abort("Too many spatial interaction models
({.val {nrow(sim_df)}} > {.arg max_sims} = {.val {max_sims}})")
  }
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
    list(...), flow_alpha, with_flow_alpha, "grid_autoplot"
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
    list(...), flow_colour, !is.null(flow_colour), "grid_autoplot"
  )
  location_colours <- check_sim_colours(
    flow_colour, !is.null(flow_colour), disk_colour, location_colours,
    flows, with_positions, show_destination, show_attractiveness,
    show_production,
    with_flow_colour_by = !rlang::quo_is_null(flow_colour_by),
    with_disk_colour_by = !rlang::quo_is_null(disk_colour_by)
  )
  ## the location variables are common to the models of a sim_list
  disk_values <- map_disk_colour(
    disk_colour_by, sim_column(sim_df)[[1]], flows, with_positions,
    show_destination, show_attractiveness, show_production
  )
  if (flows == "nodal") {
    check_nodal(sim_column(sim_df)[[1]])
  }
  warn_unused_map_args(
    c(
      cut_off = with_cut_off, adjust_limits = with_adjust_limits,
      with_labels = with_with_labels, show_destination = with_show_dest,
      show_attractiveness = with_show_att, show_production = with_show_prod
    ),
    with_names, with_positions
  )
  background <- check_background(background, with_positions)
  expr <- rlang::enquo(key)
  if (rlang::quo_is_missing(expr)) {
    val <- seq_len(nrow(sim_df))
    val_name <- "id"
  } else {
    val <- rlang::eval_tidy({{ expr }}, sim_df)
    val_name <- rlang::as_label(expr)
  }
  pre_data <- lapply(
    sim_column(sim_df), fortify_sim_internal,
    flows,
    with_names,
    with_positions, cut_off,
    disk_colour = disk_values,
    main_tolerance = main_tolerance
  )
  if (flow_lines && !rlang::quo_is_null(flow_colour_by)) {
    pre_data <- Map(
      function(sim_data, model) {
        add_flow_colour(sim_data, model, flow_colour_by)
      },
      pre_data, as.list(sim_column(sim_df))
    )
  }
  final_df <- combine_df(pre_data, val, val_name)
  if (flow_lines && (show_points || with_names)) {
    pre_data_point <- lapply(
      sim_column(sim_df),
      function(x) {
        fortify_sim_agg(
          x,
          show_destination,
          show_attractiveness, show_production,
          cut_off,
          disk_colour = disk_values
        )$data
      }
    )
    final_point <- list(
      data = combine_df(pre_data_point, val, val_name),
      flows = colnames(pre_data_point[[1]])[3]
    )
    ## fix the name if needed
    colnames(final_point$data)[3] <- final_point$flows
  } else {
    final_point <- NULL
  }
  pre <- sim_autoplot(
    sim_column(sim_df)[[1]], final_df, final_point, show_points, flows, with_names,
    with_positions, cut_off, adjust_limits,
    with_labels,
    facet_var = val_name, flow_transform = flow_transform,
    flow_linewidth = flow_linewidth, flow_alpha = flow_alpha,
    disk_alpha = disk_alpha, disk_size = disk_size,
    flow_colour = flow_colour, disk_colour = disk_colour,
    location_colours = location_colours,
    flow_colour_label = rlang::as_label(flow_colour_by),
    disk_colour_label = rlang::as_label(disk_colour_by),
    name_avoid = name_avoid, name_locations = name_locations, ...
  )
  pre <- add_facets(pre, val, val_name, fw_params)
  add_background(pre, background)
}
