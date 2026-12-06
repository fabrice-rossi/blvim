#' Data frame of aggregated flows for mixed representations
#'
#' Builds a data frame version of aggregated flows specifically designed for
#' mixed representations (individual flows + aggregated ones). It is assumed
#' that validation of the parameters has already been done. When no
#' aggregated flow is requested, the destination flows are used: they position
#' the names of the destinations (`with_names = TRUE` without disks).
#'
#' @param sim a spatial interaction model with location positions
#' @param show_destination if `TRUE`, the destination flows are included
#' @param show_attractiveness if `TRUE`, the attractivenesses are included
#' @param show_production if `TRUE`, the productions are included
#' @param cut_off cut-off limit: the destinations whose destination flow or
#'   attractiveness is below it are removed (not used for the productions)
#' @param disk_colour `NULL` (default) or the values of `disk_colour_by`, one
#'   per location of the disks (a single kind of disks), added as the
#'   `.disk_colour` column
#' @returns a list with `data` and `flows`. `data` is a data frame whose first
#'   two columns are the coordinates of the locations and the third one their
#'   values, followed by a `name` column (names or indexes), the
#'   `.disk_colour` column (if `disk_colour` is given) and, when the
#'   productions are combined with destination values (bipartite models), a
#'   `type` column. `flows` is the name of the column of the values:
#'   `"destination"`, `"attractiveness"`, `"production"` or, in the combined
#'   case, `"production"` and the type of the destination values separated by
#'   a newline.
#' @noRd
fortify_sim_agg <- function(sim,
                            show_destination,
                            show_attractiveness,
                            show_production,
                            cut_off,
                            disk_colour = NULL) {
  if (!show_destination && !show_attractiveness && !show_production) {
    show_destination <- TRUE
  }
  if (show_destination || show_attractiveness) {
    flows <- ifelse(show_destination, "destination", "attractiveness")
    dest <- fortify_sim_internal(sim,
      flows = flows,
      with_names = TRUE,
      with_positions = TRUE,
      cut_off = cut_off,
      disk_colour = disk_colour
    )
    ## the values in the third column, as for the productions
    dest$destination_idx <- NULL
  }
  if (show_production) {
    prod <- positions_as_df(origin_positions(sim), NULL)
    prod$production <- production(sim)
    prod$name <- origin_names(sim)
    if (is.null(prod$name)) {
      prod$name <- seq_len(nrow(prod))
    }
    if (!is.null(disk_colour)) {
      prod$.disk_colour <- disk_colour
    }
  }
  if (!show_destination && !show_attractiveness) {
    sim_data <- prod
    flows <- "production"
  } else if (show_production) {
    ## combined case
    dest$type <- rep(flows, nrow(dest))
    prod$type <- rep("production", nrow(prod))
    flows <- paste("production", flows, sep = "\n")
    names(dest)[3] <- flows
    names(prod)[3] <- flows
    sim_data <- rbind(dest, prod)
  } else {
    sim_data <- dest
  }
  list(data = sim_data, flows = flows)
}

#' Data frame of values attached to the destinations
#'
#' Builds a data frame of values attached to the destinations (or to the
#' origins, see `location`), with one row per destination and the columns:
#' - with positions only, the coordinates of the destinations (named after
#'   the columns of `positions`, `"x"` and `"y"` by default);
#' - `destination_idx` (`origin_idx` for the origins), the integer index of
#'   the destination;
#' - the values, in the `value_name` column;
#' - `name`, the names of the destinations (`dnames`, or their indexes when
#'   `dnames` is `NULL`), if `with_names` is `TRUE`;
#' - the variables of the destinations, if `variables` is not `NULL`;
#' - with positions only, `.disk_colour`, if `disk_colour` is not `NULL`.
#'
#' With positions, the rows whose `cut_values` are below `cut_off` are
#' removed. The row names are always `1:nrow()`.
#'
#' @param values vector of the values, one per destination
#' @param value_name name of the column of the values
#' @param with_names if `TRUE`, a `name` column is added
#' @param with_positions if `TRUE`, the data frame is based on the positions
#'   of the destinations
#' @param positions matrix of the positions of the destinations, used when
#'   `with_positions` is `TRUE`
#' @param dnames names of the destinations (indexes when `NULL`),
#'   `names(values)` by default
#' @param cut_off cut-off limit applied to `cut_values` when `with_positions`
#'   is `TRUE` (0 by default)
#' @param cut_values values compared to `cut_off`, `values` by default
#' @param variables `NULL` or a data frame of variables of the destinations,
#'   added as columns prefixed by `destination_` (see
#'   `add_location_variables()`)
#' @param location `"destination"` (default) or `"origin"`: the prefix of the
#'   index column and of the variables
#' @param disk_colour `NULL` (default) or the values of `disk_colour_by`, one
#'   per destination, added as the `.disk_colour` column when `with_positions`
#'   is `TRUE` (see `disk_colour_values()`)
#' @returns a data frame, as described above
#' @noRd
destination_values_df <- function(values, value_name, with_names,
                                  with_positions, positions = NULL,
                                  dnames = names(values), cut_off = 0,
                                  cut_values = values, variables = NULL,
                                  location = "destination",
                                  disk_colour = NULL) {
  index <- seq_along(values)
  sim_data <- data.frame(index, unname(values))
  names(sim_data) <- c(paste(location, "idx", sep = "_"), value_name)
  if (with_names) {
    sim_data$name <- location_labels(dnames, length(values))
  }
  if (with_positions) {
    sim_data <- cbind(positions_as_df(positions, NULL), sim_data)
  }
  sim_data <- add_location_variables(sim_data, variables, index, location)
  if (with_positions) {
    if (!is.null(disk_colour)) {
      sim_data$.disk_colour <- disk_colour
    }
    sim_data <- sim_data[cut_values >= cut_off, , drop = FALSE]
  }
  rownames(sim_data) <- NULL
  sim_data
}

#' Add location variables to a data frame
#'
#' Adds to `sim_data` one column per location variable, named after the
#' variable prefixed by `prefix` and an underscore (e.g. `destination_region`
#' for the `region` variable of the destinations): the values of row `k` are
#' those of location `idx[k]`. The function aborts when a new column would
#' replace an existing one.
#'
#' @param sim_data a data frame
#' @param variables `NULL` or a data frame of location variables, with one row
#'   per location
#' @param idx the indexes of the locations of the rows of `sim_data`
#' @param prefix `"origin"` or `"destination"`
#' @param call caller environment for proper error reporting
#' @returns `sim_data` with the new columns (unchanged when `variables` is
#'   `NULL`)
#' @noRd
add_location_variables <- function(sim_data, variables, idx, prefix,
                                   call = rlang::caller_env()) {
  if (is.null(variables) || ncol(variables) == 0) {
    return(sim_data)
  }
  new_names <- paste(prefix, names(variables), sep = "_")
  clash <- new_names %in% names(sim_data)
  if (any(clash)) {
    vars <- names(variables)[clash]
    cols <- new_names[clash]
    setter <- paste0(prefix, "_variables<-")
    n_vars <- length(vars)
    cli::cli_abort(
      c(
        "Cannot add the {prefix} variable{cli::qty(n_vars)}{?s}
{.field {vars}}",
        "x" = "The data frame already contains {.field {cols}}.",
        "i" = "Rename the variable{cli::qty(n_vars)}{?s} with {.fn {setter}}."
      ),
      call = call
    )
  }
  ## column by column: indexing the rows of a data frame with repeated
  ## indexes would make its row names unique, which is slow
  variables <- as.data.frame(variables)
  for (k in seq_along(new_names)) {
    column <- variables[[k]]
    sim_data[[new_names[k]]] <- if (is.null(dim(column))) {
      column[idx]
    } else {
      column[idx, , drop = FALSE]
    }
  }
  sim_data
}

#' Location variables requested for a data frame
#'
#' Returns the location variables to include in a data frame when they are
#' requested, aborting when they are missing.
#'
#' @param variables `NULL` or a data frame of location variables
#' @param with_variables whether the variables are requested
#' @param what the locations concerned, for the error message
#' @param call caller environment for proper error reporting
#' @returns `variables` when `with_variables` is `TRUE`, `NULL` otherwise
#' @noRd
requested_variables <- function(variables, with_variables,
                                what = "destination",
                                call = rlang::caller_env()) {
  if (!with_variables) {
    return(NULL)
  }
  if (is.null(variables)) {
    cli::cli_abort("Missing {what} location variables", call = call)
  }
  variables
}

#' Add the variables of the origins and of the destinations of flows
#'
#' Adds to a data frame of individual flows (with `origin_idx` and
#' `destination_idx` columns) the variables of their origins and of their
#' destinations (see `add_location_variables()`). The function aborts when
#' neither the origins nor the destinations have variables.
#'
#' @param sim_data a data frame of individual flows
#' @param variables the location variables, a list with `origin` and
#'   `destination` components (see [location_variables()])
#' @param call caller environment for proper error reporting
#' @returns `sim_data` with the variables of the origins (columns prefixed by
#'   `origin_`) and of the destinations (prefixed by `destination_`)
#' @noRd
add_flow_variables <- function(sim_data, variables,
                               call = rlang::caller_env()) {
  if (is.null(variables$origin) && is.null(variables$destination)) {
    cli::cli_abort("Missing location variables", call = call)
  }
  sim_data <- add_location_variables(
    sim_data, variables$origin, sim_data$origin_idx, "origin", call
  )
  add_location_variables(
    sim_data, variables$destination, sim_data$destination_idx,
    "destination", call
  )
}

#' Data frame of the individual flows
#'
#' Builds the data frame of the individual flows (full flow matrix or its
#' restriction to the nodal or main flows, see `individual_flow_matrix()`),
#' one row per pair of locations in the
#' order of the flow matrix (`as.vector()`), with the `origin_idx`,
#' `destination_idx` and `flow` columns, as `flows_df()`, and, if
#' `with_names` is `TRUE`, `origin_name` and `destination_name` (indexes for
#' locations without names). With positions, the coordinates of the origins
#' (named after the columns of their positions, `"x"` and `"y"` by default)
#' and of the destinations (`xend` and `yend`) come first, in the first four
#' columns, and the rows whose flow is below `cut_off` are removed (the row
#' names are then reset to `1:nrow()`). The function aborts when positions
#' are requested and the positions of the origins or of the destinations are
#' missing. If `with_variables` is `TRUE`,
#' the variables of the origins and of the destinations come last (see
#' `add_flow_variables()`).
#'
#' @param model a spatial interaction model
#' @param flows `"full"`, `"nodal"` (non bipartite models only) or `"main"`
#' @param with_names if `TRUE`, the names of the locations are included
#' @param with_positions if `TRUE`, the coordinates of the locations are
#'   included and the small flows are removed
#' @param cut_off cut-off limit for inclusion of a flow when `with_positions`
#'   is `TRUE`
#' @param with_variables if `TRUE`, the variables of the locations are
#'   included
#' @param main_tolerance the tolerance of the main flows (see
#'   `main_flows()`), used when `flows` is `"main"`
#' @param call caller environment for proper error reporting
#' @returns a data frame, as described above
#' @noRd
individual_flows_df <- function(model, flows, with_names, with_positions,
                                cut_off, with_variables = FALSE,
                                main_tolerance = 0.1,
                                call = rlang::caller_env()) {
  full_f <- individual_flow_matrix(model, flows, main_tolerance, call)
  sim_data <- expand.grid(
    origin_idx = seq_len(nrow(full_f)),
    destination_idx = seq_len(ncol(full_f))
  )
  attr(sim_data, "out.attrs") <- NULL
  sim_data$flow <- as.vector(full_f)
  if (with_names) {
    sim_data$origin_name <-
      location_labels(origin_names(model), nrow(full_f))[sim_data$origin_idx]
    sim_data$destination_name <- location_labels(
      destination_names(model), ncol(full_f)
    )[sim_data$destination_idx]
  }
  if (with_variables) {
    sim_data <- add_flow_variables(sim_data, location_variables(model), call)
  }
  if (!with_positions) {
    return(sim_data)
  }
  positions <- location_positions(model)
  op <- positions[["origin"]]
  dp <- positions[["destination"]]
  if (is.null(op) || is.null(dp)) {
    cli::cli_abort("Missing location positions",
      call = call
    )
  }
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
  sim_data <- cbind(coordinates, sim_data)
  sim_data <- sim_data[sim_data$flow >= cut_off, ]
  rownames(sim_data) <- NULL
  sim_data
}

#' Names of the locations, or their indexes when they have no name
#'
#' @param location_names names of the locations, or `NULL`
#' @param n number of locations
#' @returns `location_names` if it is not `NULL`, `seq_len(n)` otherwise
#' @noRd
location_labels <- function(location_names, n) {
  if (is.null(location_names)) {
    seq_len(n)
  } else {
    location_names
  }
}

#' Data of the plots of a model
#'
#' Computes the data frame of [fortify.sim()] (see its documentation for the
#' columns) without validating the parameters: the individual flows (see
#' `individual_flows_df()`) or the values of the destinations (see
#' `destination_values_df()`).
#'
#' @param model the spatial interaction model
#' @param flows,with_names,with_positions,cut_off,with_variables,main_tolerance
#'   as in [fortify.sim()]
#' @param call caller environment for proper error reporting
#' @param disk_colour `NULL` or the values of `disk_colour_by` for the
#'   destinations (see `map_disk_colour()`), added in the `.disk_colour`
#'   column of the maps of the destination values
#' @returns a data frame
#' @noRd
fortify_sim_internal <- function(model,
                                 flows = c(
                                   "full", "destination", "attractiveness",
                                   "nodal", "main"
                                 ),
                                 with_names = FALSE,
                                 with_positions = FALSE,
                                 cut_off = 100 * .Machine$double.eps^0.5,
                                 with_variables = FALSE,
                                 call = rlang::caller_env(),
                                 disk_colour = NULL,
                                 main_tolerance = 0.1) {
  if (flows %in% individual_flow_types()) {
    return(individual_flows_df(
      model, flows, with_names, with_positions, cut_off, with_variables,
      main_tolerance, call
    ))
  }
  variables <- requested_variables(
    destination_variables(model), with_variables,
    call = call
  )
  if (flows == "destination") {
    value <- destination_flow(model)
  } else {
    value <- attractiveness(model)
  }
  if (with_positions) {
    positions <- destination_positions(model)
    if (is.null(positions)) {
      cli::cli_abort("Missing destination location positions",
        call = call
      )
    }
  } else {
    positions <- NULL
    disk_colour <- NULL
  }
  destination_values_df(value, flows, with_names, with_positions,
    positions = positions, dnames = destination_names(model),
    cut_off = cut_off, variables = variables, disk_colour = disk_colour
  )
}

#' Turn a spatial interaction model into a data frame
#'
#' This function extracts from a spatial interaction model different types of
#' data frames that can be used to produce graphical representations.
#' [autoplot.sim()] leverages this function to produce its graphical
#' representations.
#'
#' The data frame produced by the method depends on the values of `flows` and
#' `with_positions`. The general principle is to have one row per flow, either a
#' single flow from an origin location to a destination location, or an
#' aggregated flow to a destination location. Flows are stored in one column of
#' the data frame, while the other columns are used to identify origin and
#' destination.
#'
#' If `with_positions` is `FALSE` (default value), data frames are simple.
#' Depending on `flows`, the function extracts different data frames:
#'
#' -  `"full"`: this is the default case for which the full flow matrix is
#' extracted, with one row per pair of locations (including the flows of the
#' locations to themselves in non bipartite models), in the order of the
#' flow matrix (origins varying first). The data frame has three or five
#' columns, as the data frame produced by [flows_df()]:
#'    - `origin_idx`: identifies the origin location by its index from 1 to the
#' number of origin locations
#'    - `destination_idx`: identifies the destination location by its index
#' from 1 to the number of destination locations
#'    - `flow`: the flow between the corresponding locations
#'    - `origin_name` and `destination_name`: the names of the origin and of
#' the destination locations if `with_names` is `TRUE` (their indexes when
#' the locations have no names)
#'
#'    [flows_df()] gives more control over the extraction outside of simple
#'    graphical representations.
#' -  `"destination"`: the data frame has one row per destination location, in
#' their order, and two or three columns:
#'    - `destination_idx`: identifies the destination location by its index
#' from 1 to the number of destination locations
#'    - `destination`: the incoming flows (see [destination_flow()])
#'    - `name`: the name of the destination location if `with_names` is `TRUE`
#' (its index when the locations have no names)
#' -  `"attractiveness"`: the data frame also has two or three columns,
#' `destination_idx` and `name` as in the previous case and `attractiveness`
#' which contains the attractivenesses of the destinations (see
#' [attractiveness()]).
#' -  `"nodal"`: the data frame has the same structure as for `"full"`, but
#' only the nodal flows are kept, the other flows being set to zero. The nodal
#' flows are the largest flows of the locations that are not terminals,
#' according to Nystuen and Dacey's definition (see [nd_graph()] and
#' [terminals()]). They are only defined for non bipartite models.
#' -  `"main"`: the data frame has the same structure as for `"full"`, but
#' only the main flows are kept, the other flows being set to zero. The main
#' flows of an origin are its flows that are at least `1 - main_tolerance`
#' times its largest flow (see [main_flows()]), including the flow of a
#' location to itself in non bipartite models. They are defined for all the
#' models.
#'
#' When the  `with_positions` parameter is `TRUE`, the location positions
#' ([location_positions()]) are used to produce more "geographically informed"
#' extractions. Note that if no positions are known for the locations, using
#' `with_positions = TRUE` is an error. Depending on `flows` we have the
#' following representations:
#'
#' -  `"full"`: this is the default case for which the full flow matrix is
#' extracted. Positions for both origin and destination locations are needed.
#' The data frame contains the coordinates of the locations followed by the
#' columns of the case without positions, in seven or nine columns:
#'    - the first two columns are the coordinates of the origin locations.
#'    Their names are the names of the columns of the positions
#'    (`colnames(origin_positions(model))`) or `"x"` and `"y"`, when such
#'    names are not specified
#'    - `xend` and `yend` are the coordinates of the destination locations
#'    - `origin_idx`, `destination_idx`, `flow` and, if `with_names` is `TRUE`,
#'    `origin_name` and `destination_name`, as without positions
#'
#'    The flows of the locations to themselves are kept (as zero length
#'    segments) in non bipartite models, while [autoplot.sim()] does not draw
#'    them.
#' -  `"nodal"` and `"main"`: the data frame has the same structure as for
#' `"full"`, but contains only the nodal or main flows (see above). As the
#' other flows are zero, they are excluded by the `cut_off`. The main flows of
#' the locations to themselves are kept (as zero length segments), as for
#' `"full"`.
#' - `"destination"` and `"attractiveness"` both produce a data frame with four
#' or five columns: the first two columns are the coordinates of the
#' destination locations, named after the columns of their positions
#' (`colnames(destination_positions(model))`) or `"x"` and `"y"`, when such
#' names are not specified, followed by the columns of the case without
#' positions: `destination_idx`, the values (`destination` for the incoming
#' flows, `attractiveness` for the attractivenesses) and, if `with_names` is
#' `TRUE`, `name`.
#'
#' In the position-based data frames, rows are excluded from the returned data
#' frames when the flows they represent are small, i.e. when they are smaller
#' than the `cut_off` value. All the data frames have plain row names (from 1
#' to the number of rows), with and without positions: the locations are
#' identified by `origin_idx` and `destination_idx`.
#'
#' When `with_variables` is `TRUE`, the variables of the locations (see
#' [location_variables()]) are added as the last columns of the data frame,
#' named after the variables prefixed by `origin_` or `destination_`: for
#' `"full"`, `"nodal"` and `"main"`, the variables of the origin and of the
#' destination of each flow (e.g. `origin_region` and `destination_region` for a
#' `region` variable), for `"destination"` and `"attractiveness"`, the variables
#' of the destination (e.g. `destination_region`). The function aborts when the
#' locations have no variables (for the individual flows, when neither the
#' origins nor the destinations have variables), and when the column of a
#' variable would replace another column, for instance a `name` variable with
#' `with_names = TRUE` for `"full"` (`origin_name` and `destination_name`), or
#' an `idx` variable (`origin_idx` and `destination_idx`).
#'
#' @param model a spatial interaction model object
#' @param data not used
#' @param flows `"full"` (default), `"destination"`, `"attractiveness"`,
#'   `"nodal"` (non bipartite models only) or `"main"`, see details.
#' @param with_names specifies whether the extracted data frame includes
#'   location names (`FALSE` by default): the names of the destination
#'   locations for `"destination"` and `"attractiveness"`, the names of the
#'   origin and of the destination locations for `"full"`, `"nodal"` and
#'   `"main"`
#' @param with_positions specifies whether the extracted data frame is based on
#'   location positions (`FALSE` by default)
#' @param cut_off cut-off limit for inclusion of a flow row in the final data
#'   frame, absolute, in the unit of the extracted values. The default value,
#'   `100 * sqrt(.Machine$double.eps)` (about 1.5e-6), only removes the
#'   numerical zeros, such as the inactive destinations.
#' @param with_variables specifies whether the extracted data frame includes
#'   the variables of the locations (`FALSE` by default), see details
#' @param main_tolerance the relative tolerance of the main flows
#'   (`flows = "main"`), a single number in \eqn{[0, 1)} (0.1 by default): the
#'   main flows of an origin are its flows that are at least
#'   `1 - main_tolerance` times its largest flow, see [main_flows()]. A
#'   warning is issued when it is given for another representation.
#' @param ... not used, must be empty (an error is raised otherwise, e.g.
#'   for a misspelled argument name)
#'
#' @exportS3Method ggplot2::fortify
#' @seealso [autoplot.sim()], [flows_df()], [fortify.sim_list()],
#'   [nd_graph()], [main_flows()], [location_variables()]
#' @returns a data frame, see details
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' positions <- matrix(rnorm(10 * 2), ncol = 2)
#' colnames(positions) <- c("X", "Y")
#' distances <- as.matrix(dist(positions))
#' production <- rep(1, 10)
#' attractiveness <- c(2, rep(1, 9))
#' flows <- blvim(distances, production, 1.5, 4, attractiveness,
#'   origin_data =
#'     list(names = LETTERS[1:10], positions = positions),
#'   destination_data =
#'     list(names = LETTERS[1:10], positions = positions)
#' )
#' ggplot2::fortify(flows)
#' ggplot2::fortify(flows, flows = "destination")
#' ggplot2::fortify(flows, flows = "attractiveness")
#' ## positions
#' ggplot2::fortify(flows, flows = "attractiveness", with_positions = TRUE)
#' ## names and positions
#' ggplot2::fortify(flows,
#'   flows = "destination", with_positions = TRUE,
#'   with_names = TRUE
#' )
#' ggplot2::fortify(flows, with_positions = TRUE, cut_off = 0.1)
#' ggplot2::fortify(flows,
#'   with_positions = TRUE, with_names = TRUE,
#'   cut_off = 0.1
#' )
#' ## variables
#' destination_variables(flows) <- data.frame(
#'   group = rep(c("a", "b"), each = 5),
#'   size = 1:10
#' )
#' ggplot2::fortify(flows, flows = "destination", with_variables = TRUE)
#' ggplot2::fortify(flows, with_variables = TRUE)
#' ## main flows
#' ggplot2::fortify(flows, flows = "main", with_positions = TRUE)
fortify.sim <- function(model, data,
                        flows = c(
                          "full", "destination", "attractiveness",
                          "nodal", "main"
                        ),
                        with_names = FALSE,
                        with_positions = FALSE,
                        cut_off = 100 * .Machine$double.eps^0.5,
                        with_variables = FALSE,
                        main_tolerance = 0.1,
                        ...) {
  rlang::check_dots_empty()
  with_cut_off <- !missing(cut_off)
  flows <- rlang::arg_match(flows)
  check_with_variables(with_variables)
  check_main_tolerance(main_tolerance, !missing(main_tolerance), flows)
  warn_unused_map_args(c(cut_off = with_cut_off), with_names, with_positions)
  ## the fortify() generic of ggplot2 warns about the arguments that are
  ## never evaluated, as an unused cut_off without positions
  force(cut_off)
  fortify_sim_internal(
    model, flows, with_names, with_positions, cut_off,
    with_variables,
    main_tolerance = main_tolerance
  )
}
