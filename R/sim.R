#' Validate the location data of one side of a spatial interaction model
#'
#' Checks the components of the location data that are interpreted (`names`,
#' `positions` and `variables`, see `location_field_check()`), converting the
#' names to a character vector.
#'
#' @param data `NULL` or a list of data about the locations
#' @param location_number the number of locations
#' @param side `"origin"` or `"destination"`, for the error messages
#' @param call caller environment for proper error reporting
#' @returns the validated location data (an empty list for `NULL`)
#' @noRd
check_side_location_data <- function(data, location_number, side,
                                     call = rlang::caller_env()) {
  if (is.null(data)) {
    return(list())
  }
  if (rlang::has_name(data, "names")) {
    data$names <- check_names(data$names, location_number,
      paste0(side, "_data$names"),
      call = call
    )
  }
  ## the positions and variables are not converted: a NULL component is kept
  for (field in c("positions", "variables")) {
    if (rlang::has_name(data, field)) {
      location_field_check(field)(data[[field]], location_number,
        paste0(side, "_data$", field),
        call = call
      )
    }
  }
  data
}

#' Validate the location data of a spatial interaction model
#'
#' Checks the components of the location data that are interpreted (`names`,
#' `positions` and `variables`), converting the names to a character vector,
#' and, for a non bipartite model, that the origin and destination data are
#' identical (only one of them can be given, see `share_location_data()`).
#'
#' @param bipartite whether the model is bipartite
#' @param origin_data,destination_data `NULL` or lists of data about the
#'   origin and destination locations
#' @param n_origins,n_destinations the numbers of origin and destination
#'   locations
#' @param call caller environment for proper error reporting
#' @returns a list with two components, `origin` and `destination`, the
#'   validated location data (empty lists for `NULL`)
#' @noRd
check_location_data <- function(bipartite, origin_data, destination_data,
                                n_origins, n_destinations,
                                call = rlang::caller_env()) {
  shared <- share_location_data(bipartite, origin_data, destination_data)
  origin_data <- check_side_location_data(shared$origin, n_origins, "origin",
    call = call
  )
  destination_data <- check_side_location_data(shared$destination,
    n_destinations, "destination",
    call = call
  )
  if (!bipartite && !identical(origin_data, destination_data)) {
    cli::cli_abort(
      paste(
        "If {.arg bipartite} is {.val FALSE}, {.arg origin_data} and",
        "{.arg destination_data} must be identical."
      ),
      call = call
    )
  }
  list(origin = origin_data, destination = destination_data)
}

#' Share the location data of a non bipartite model
#'
#' A non bipartite model has a single set of locations: when the data of one
#' side are missing (`NULL` or empty), those of the other side are used for
#' both.
#'
#' @param bipartite whether the model is bipartite
#' @param origin_data,destination_data `NULL` or lists of data about the
#'   origin and destination locations
#' @returns a list with two components, `origin` and `destination`, the
#'   location data, unchanged for a bipartite model
#' @noRd
share_location_data <- function(bipartite, origin_data, destination_data) {
  if (!bipartite) {
    if (length(origin_data) == 0) {
      origin_data <- destination_data
    } else if (length(destination_data) == 0) {
      destination_data <- origin_data
    }
  }
  list(origin = origin_data, destination = destination_data)
}

#' Create a sim object
#'
#' Low level constructor of the `sim` class. We make sure that the origin and
#' destination members of a sim are lists which can be empty if no data has
#' been provided for the corresponding locations. If the sim is not
#' bipartite, the origin and destination lists are identical and should
#' remain like this. The location data are checked and made consistent by
#' `check_location_data()`.
#'
#' @param Y the flow matrix, with one row per origin and one column per
#'   destination
#' @param Z the vector of destination attractivenesses
#' @param bipartite whether the origin and destination locations are distinct
#'   (if `FALSE`, origins and destinations are the same locations)
#' @param origin_data,destination_data `NULL` or lists of data about the
#'   origin and destination locations, with optional components `names` (a
#'   vector with one name per location), `positions` (a numeric matrix with
#'   one row per location and 2 or 3 columns) and `variables` (a data frame
#'   with one row per location). When `bipartite` is `FALSE`, they must be
#'   identical if both are given, and the one given is used for both
#' @param ... additional named components of the object (e.g. `costs`,
#'   `alpha` and `beta` for the subclasses)
#' @param class the subclasses of the object, placed before `"sim"`
#' @returns an object of class `c(class, "sim")`: a list with components `Y`,
#'   `Z`, `bipartite`, `origin`, `destination` and the components given in
#'   `...`
#' @noRd
new_sim <- function(Y,
                    Z,
                    bipartite,
                    origin_data,
                    destination_data,
                    ...,
                    class = character()) {
  location_data <- check_location_data(
    bipartite, origin_data, destination_data, nrow(Y), ncol(Y)
  )
  structure(
    list(
      Y = Y,
      Z = Z,
      bipartite = bipartite,
      origin = location_data$origin,
      destination = location_data$destination,
      ...
    ),
    class = c(class, "sim")
  )
}

#' Describe a spatial interaction model with cli
#'
#' Generic function used by the `format()` methods of the models (and by
#' `format.summary_sim_list()`): each method emits cli text describing the
#' model, in a `cli::cli_format_method()` context.
#'
#' @param sim a spatial interaction model, an object of class `sim`
#' @param ... additional parameters for the methods
#' @returns the value of the last cli call, used for its side effect
#' @noRd
sim_cli_rep <- function(sim, ...) {
  UseMethod("sim_cli_rep")
}

#' @export
sim_cli_rep.sim <- function(sim, ...) {
  cli::cli_text(
    "Spatial interaction model with ",
    "{.val {nrow(sim$Y)}} origin locations and ",
    "{.val {ncol(sim$Y)}} destination locations"
  )
}

#' @export
format.sim <- function(x, ...) {
  cli::cli_format_method({
    sim_cli_rep(x, ...)
  })
}

#' @export
print.sim <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}

#' Extract the flow matrix from a spatial interaction model object
#'
#' @param sim a spatial interaction model object
#' @param ... additional parameters
#'
#' @returns a matrix of flows between origin locations and destination locations
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' ## rescale to production
#' attractiveness <- attractiveness / sum(attractiveness) * sum(production)
#' model <- static_blvim(distances, production, 1.5, 1 / 500, attractiveness)
#' flows(model)
#' @seealso [flows_df()] for a data frame version of the flows,
#' [destination_flow()] for destination flows, [production()] and
#' [attractiveness()].
flows <- function(sim, ...) {
  UseMethod("flows")
}

#' @export
flows.sim <- function(sim, ...) {
  pre <- sim$Y
  colnames(pre) <- destination_names(sim)
  rownames(pre) <- origin_names(sim)
  pre
}

#' Extract the flow matrix from a spatial interaction model object in data frame
#' format
#'
#' @details This function extracts the flow matrix in a long format. Each row
#'   contains the flow between an origin location and a destination location.
#'   The resulting data frame has at least three columns:
#'  - `origin_idx`: identifies the origin location by its index from 1 to the number
#'   of origin locations
#'  - `destination_idx`: identifies the destination location by its index from 1
#'   to the number of destination locations
#'  - `flow`: the flow between the corresponding locations
#'
#'   In addition, if location information is available, it will be included in
#'   the data frame as follows:
#' - location names are included using columns `origin_name` or `destination_name`
#' - positions are included using 2 or 3 columns (per location type, origin or
#'   destination) depending on the number of dimensions used for the locations.
#'   The names of the columns are by default `origin_x`, `origin_y` and
#'   `origin_z` (and equivalent names for destination locations) unless
#'   coordinate names are specified in the location positions. In this latter
#'   case, the names are prefixed by `origin_` or `destination_`. For instance,
#'   if the destination location position coordinates are named `"longitude"`
#'   and `"latitude"`, the resulting columns will be `destination_longitude` and
#'   `destination_latitude`.
#'
#' @param sim a spatial interaction model object
#' @param ... additional parameters (not used currently)
#'
#' @returns a data frame of flows between origin locations and destination
#'   locations with additional content if available (see Details).
#' @seealso [flows()], [location_positions()], [location_names()],
#'   [fortify.sim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' ## rescale to production
#' attractiveness <- attractiveness / sum(attractiveness) * sum(production)
#' ## simple case (no positions and default names)
#' model <- static_blvim(distances, production, 1.5, 1 / 500, attractiveness)
#' head(flows_df(model))
#' ## with location data
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' model <- static_blvim(distances, production, 1.5, 1 / 500, attractiveness,
#'   origin_data = list(positions = positions),
#'   destination_data = list(positions = positions)
#' )
#' head(flows_df(model))
#' ## with names
#' origin_names(model) <- french_cities$name[1:10]
#' destination_names(model) <- french_cities$name[1:10]
#' head(flows_df(model))
flows_df <- function(sim, ...) {
  UseMethod("flows_df")
}

#' @export
flows_df.sim <- function(sim, ...) {
  indexes <- expand.grid(
    origin_idx = seq_len(nrow(sim$Y)),
    destination_idx = seq_len(ncol(sim$Y))
  )
  pre <- cbind(indexes, flow = as.vector(sim$Y))
  if (!is.null(origin_names(sim))) {
    pre <- cbind(pre,
      origin_name = origin_names(sim)[pre$origin_idx]
    )
  }
  if (!is.null(origin_positions(sim))) {
    pos_df <- positions_as_df(origin_positions(sim), "origin")
    pre <- cbind(
      pre,
      pos_df[pre$origin_idx, ]
    )
  }
  if (!is.null(destination_names(sim))) {
    pre <- cbind(pre,
      destination_name = destination_names(sim)[pre$destination_idx]
    )
  }
  if (!is.null(destination_positions(sim))) {
    pos_df <- positions_as_df(destination_positions(sim), "destination")
    pre <- cbind(
      pre,
      pos_df[pre$destination_idx, ]
    )
  }
  pre
}

#' Extract the production constraints from a spatial interaction model object
#'
#' @param sim a spatial interaction model object
#' @param ... additional parameters
#'
#' @returns a vector of production constraints at the origin locations
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' production(model)
#' ## the names of the production vector are set from the distance matrix
#' ## we remove them for testing equality
#' all.equal(as.numeric(production(model)), production)
#' @seealso [attractiveness()], [destination_flow()], [flows()]
production <- function(sim, ...) {
  UseMethod("production")
}

#' @export
production.sim <- function(sim, ...) {
  ## avoids the copy of the flow matrix made by flows() to name it
  pre <- rowSums(sim$Y)
  names(pre) <- origin_names(sim)
  pre
}

#' Extract the attractivenesses from a spatial interaction model object
#'
#' The attractivenesses are given for a static model ([static_blvim()]) and
#' computed by the dynamic model ([blvim()]). At an equilibrium of the latter,
#' the incoming flow of each destination ([destination_flow()]) is its
#' attractiveness multiplied by its conversion factor ([sim_conversion()]):
#' the attractivenesses equal the incoming flows only when the conversion
#' factors are equal to one (the default).
#'
#' @param sim a spatial interaction model object
#' @param ... additional parameters
#'
#' @returns a vector of attractivenesses at the destination locations
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' attractiveness(model)
#' ## the names of the attractiveness vector are set from the distance matrix
#' ## we remove them for testing equality
#' all.equal(as.numeric(attractiveness(model)), attractiveness)
#' @seealso [initial_attractiveness()], [production()], [destination_flow()]
attractiveness <- function(sim, ...) {
  UseMethod("attractiveness")
}

#' @export
attractiveness.sim <- function(sim, ...) {
  pre <- sim$Z
  names(pre) <- destination_names(sim)
  pre
}

#' Extract the initial attractivenesses from a spatial interaction model object
#'
#' Extracts the destination attractivenesses used to initialise the construction
#' of a spatial interaction model. For static models, this is identical to their
#' [attractiveness()]. For a spatial interaction model produced by an iterative
#' algorithm, this function returns the attractivenesses used to initialise the
#' algorithm. [attractiveness()] returns the final attractivenesses.
#'
#' @param sim a spatial interaction model object
#' @param ... additional parameters
#'
#' @returns a vector containing the initial destination
#'   attractivenesses
#'
#' @seealso [attractiveness()], [static_blvim()], [blvim()]
#'
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' initial_attractiveness(model)
#' identical(
#'   initial_attractiveness(model),
#'   attractiveness(model)
#' )
initial_attractiveness <- function(sim, ...) {
  UseMethod("initial_attractiveness")
}

#' @export
initial_attractiveness.sim <- function(sim, ...) {
  attractiveness(sim)
}

#' Compute the incoming flow at each destination location
#'
#' The incoming flow of a destination is the sum of the flows it receives from
#' all the origins (the column sums of [flows()]). At an equilibrium of the
#' dynamic model ([blvim()]), it is the attractiveness of the destination
#' ([attractiveness()]) multiplied by its conversion factor
#' ([sim_conversion()]).
#'
#' @param sim a spatial interaction model object
#' @param ... additional parameters
#'
#' @returns a vector of incoming flows, one per destination location
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' destination_flow(model)
#' ## should be different from the attractiveness as the model is static
#' attractiveness(model)
#' @seealso [flows()], [production()], [attractiveness()], [diversity()]
destination_flow <- function(sim, ...) {
  UseMethod("destination_flow")
}

#' @export
destination_flow.sim <- function(sim, ...) {
  ## avoids the copy of the flow matrix made by flows() to name it
  pre <- colSums(sim$Y)
  names(pre) <- destination_names(sim)
  pre
}

#' Return the number of iterations used to produce a spatial interaction model
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#' @param ... additional parameters
#'
#' @returns the number of iterations, which is one for a static model (see
#'   [static_blvim()]). In the case of a `sim_list` the function returns a
#'   vector with one number of iterations per model.
#' @export
#' @seealso [sim_converged()], [sim_diagnostic()], [blvim()],
#'   [grid_sim_iterations()]
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_iterations(model) ## must be one
#' dyn_model <- blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_iterations(dyn_model)
sim_iterations <- function(sim, ...) {
  UseMethod("sim_iterations")
}

#' @export
sim_iterations.sim <- function(sim, ...) {
  1L
}

#' Report whether the construction of a spatial interaction model converged
#'
#' Some spatial interaction models are the result of an iterative calculation,
#' see for instance [blvim()]. This calculation may have been interrupted before
#' convergence. This function returns `TRUE` if the calculation converged,
#' `FALSE` if this was not the case and `NA` if the spatial interaction model
#' is not the result of an iterative calculation. The function applies also to a
#' collection of spatial interaction models as represented by a `sim_list`.
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#' @param ... additional parameters
#'
#' @returns `TRUE`, `FALSE` or `NA`, as described above. In the case of a
#'   `sim_list` the function returns a logical vector with one value per model.
#' @export
#' @seealso [sim_iterations()], [sim_diagnostic()], [blvim()],
#'   [grid_sim_converged()]
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_converged(model) ## must be NA
#' dyn_model <- blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_converged(dyn_model)
sim_converged <- function(sim, ...) {
  UseMethod("sim_converged")
}

#' @export
sim_converged.sim <- function(sim, ...) {
  NA
}

#' Return a full diagnostic of the algorithm used to build a spatial
#' interaction model
#'
#' Some spatial interaction models are the result of an iterative calculation,
#' see for instance [blvim()]. This function returns a diagnostic object that
#' gives details about the behaviour of the iterative algorithm. For a
#' spatial interaction model that is not the result of an iterative
#' calculation, the diagnostic object is essentially empty.
#'
#' The printed representation of the diagnostic object summarises it.
#' `summary()` returns the object itself, so that it prints the same summary.
#'
#' @param sim a spatial interaction model object (an object of class `sim`)
#' @param ... additional parameters
#'
#' @returns a diagnostic object whose class inherits from `sim_diagnostic`
#' @export
#' @seealso [sim_iterations()], [sim_converged()], [sim_logs()], [blvim()],
#'   [blvim_gradient_control()]
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_diagnostic(model)
#' dyn_model <- blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_diagnostic(dyn_model)
sim_diagnostic <- function(sim, ...) {
  UseMethod("sim_diagnostic")
}

#' @export
sim_diagnostic.sim <- function(sim, ...) {
  new_sim_diagnostic(...)
}


#' Return the iteration history of the algorithm used to build a spatial
#' interaction model
#'
#' Some spatial interaction models are the result of an iterative calculation,
#' see for instance [blvim()]. This function returns the history of the
#' iterations of this calculation when it has been recorded, and `NULL` when
#' this is not the case, in particular when the spatial interaction model is
#' not the result of an iterative calculation. The function applies also to a
#' collection of spatial interaction models as represented by a `sim_list`.
#'
#' Currently, only the algorithms of [blvim()] can record their iteration
#' history, when asked to do so with the `history` parameter of
#' [blvim_gradient_control()]. For all other spatial interaction models, the
#' function returns `NULL`.
#'
#' The history is a data frame with one row per iteration, including the
#' initial point (iteration 0) and the final one, and the following columns:
#'
#' * `iteration`: iteration number;
#' * `gap`: duality gap at the current point;
#' * `potential`: potential at the current point (see [sim_potential()]);
#' * `step`: accepted step in the line search, or `epsilon` for the `"linear"`
#'   and `"quadratic"` algorithms of [blvim()] (0 for the final point). For
#'   the Newton method (`"automatic"` algorithm with \eqn{\alpha<1}), it is
#'   the accepted fraction of the Newton step, and for the sequential
#'   quadratic programming method (\eqn{\alpha=1}), the accepted fraction of
#'   the step towards the solution of the quadratic subproblem; it is 1 for a
#'   fixed-point step taken when the line search fails;
#' * `step_norm`: Euclidean norm of the accepted step in the rescaled
#'   attractivenesses (0 for the final point);
#' * `line_search_reductions`: number of step reductions in the line search
#'   (0 for the `"linear"` and `"quadratic"` algorithms, 10 for a
#'   fixed-point step of the Newton method, 50 for one of the sequential
#'   quadratic programming method);
#' * `n_active`: number of active destinations at the current point, those
#'   whose rescaled attractiveness is larger than the `active_tolerance` of
#'   [blvim()] (see [sim_active()]), which changes when the algorithm moves
#'   from one face of the simplex to another;
#' * `min_U`: smallest rescaled attractiveness at the current point.
#'
#' When multiple starting points are used in [blvim()], the history is
#' available only for the retained models, that is the selected one and, if
#' `keep_runs = TRUE`, the ones returned by [sim_runs()].
#'
#' Applied to a `sim_list`, the function returns the histories of all its
#' models in a single data frame; see [grid_sim_history()].
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#' @param ... additional parameters
#'
#' @returns a data frame of class `blvim_history` describing the iterations of
#'   the algorithm, or `NULL` if no history was recorded, as described above.
#'   Use [summary.blvim_history()] and [autoplot.blvim_history()] to describe
#'   and display it. In the case of a
#'   `sim_list` the function returns a single data frame gathering the
#'   histories of all models (see [grid_sim_history()]), or `NULL` if no
#'   history was recorded for any of them.
#' @export
#' @seealso [blvim_gradient_control()], [sim_diagnostic()], [blvim()],
#'   [grid_sim_history()]
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 100, attractiveness)
#' sim_history(model) ## must be NULL
#' model <- blvim(distances, production, 1.5, 1 / 100, attractiveness,
#'   control = blvim_gradient_control(history = TRUE)
#' )
#' sim_diagnostic(model)
#' history <- sim_history(model)
#' head(history)
#' summary(history)
#' plot(history$iteration, history$gap, log = "y", type = "b")
sim_history <- function(sim, ...) {
  UseMethod("sim_history")
}

#' @export
sim_history.sim <- function(sim, ...) {
  NULL
}

#' Report whether a spatial interaction model is bipartite
#'
#' The function returns `TRUE` if the spatial interaction model (SIM) is
#' bipartite, that is if the origin locations are distinct from the destination
#' locations (at least from the analysis point of view). The function returns
#' `FALSE` when the SIM uses the same locations for origin and destination.
#'
#' @param sim a spatial interaction model object
#'
#' @returns `TRUE` if the spatial interaction model is bipartite, `FALSE` if
#'   not.
#' @seealso [static_blvim()] and [blvim()] (parameter `bipartite`), and
#'   [terminals()] and [nd_graph()] for functions specific to non-bipartite
#'   models.
#' @export
#'
#' @examples
#' positions <- matrix(rnorm(10 * 2), ncol = 2)
#' distances <- as.matrix(dist(positions))
#' production <- rep(1, 10)
#' attractiveness <- c(2, rep(1, 9))
#' model <- static_blvim(distances, production, 1.5, 1, attractiveness)
#' ## returns TRUE despite the use of a single set of positions
#' sim_is_bipartite(model)
#' ## now we are explicit about the non-bipartite nature of the model
#' model <- static_blvim(distances, production, 1.5, 1, attractiveness,
#'   bipartite = FALSE
#' )
#' sim_is_bipartite(model)
sim_is_bipartite <- function(sim) {
  UseMethod("sim_is_bipartite")
}

#' @export
sim_is_bipartite.sim <- function(sim) {
  sim$bipartite
}

#' Return the conversion factors between attractivenesses and incoming flows
#'
#' Some spatial interaction models use conversion factors between
#' attractivenesses and incoming flows to check whether they are at equilibrium
#' (see for instance [blvim()]). This function returns the conversion factors
#' used to build the spatial interaction model when applicable, and `NA`
#' otherwise.
#'
#' @param sim a spatial interaction model object (an object of class `sim`)
#' @param ... additional parameters
#'
#' @returns `NA` or a vector of conversion factors (one per destination
#'   location), see above.
#' @export
#' @seealso [blvim()], [sim_potential()], [sim_residual_jacobian()]
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_conversion(model) ## must be NA
#' dyn_model <- blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_conversion(dyn_model) ## the default value 1, for each destination
sim_conversion <- function(sim, ...) {
  UseMethod("sim_conversion")
}

#' @export
sim_conversion.sim <- function(sim, ...) {
  NA
}

#' Compute the potential of a spatial interaction model
#'
#' The potential is a measure of stability introduced by Osawa, Akamatsu, and
#' Kogure. It is only defined for spatial interaction models produced by the
#' BLV framework. The function returns `NA` when applied to spatial interaction
#' models for which a potential cannot be computed. The function applies also to
#' a collection of spatial interaction models as represented by a `sim_list`.
#'
#' The potential of a spatial interaction model is given by
#'
#' \deqn{\frac{1}{\alpha}\sum_{i=1}^n X_i \log\left(\sum_{j=1}^p Z_j^{\alpha}\,
#' \exp(-\beta c_{ij})\right)-\sum_{j=1}^p\kappa_jZ_j,}
#'
#' where:
#' * \eqn{c} is the cost matrix ([costs()])
#' * \eqn{X} is the production constraint vector ([production()])
#' * \eqn{\alpha} is the return to scale parameter ([return_to_scale()])
#' * \eqn{\beta} is the inverse of a cost scale parameter ([inverse_cost()])
#' * \eqn{Z} is the attractiveness vector ([attractiveness()])
#' * \eqn{\kappa} is the conversion factor vector ([sim_conversion()])
#'
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#' @param ... additional parameters
#'
#' @references Osawa, M., Akamatsu, T., & Kogure, Y. (2025). "Most likely retail
#'   agglomeration patterns: Potential maximization and stochastic stability of
#'   spatial equilibria". <https://arxiv.org/abs/2011.06778v2>
#' @returns the scalar value of the potential, or `NA` when it cannot be
#'   computed. In the case of a `sim_list` the function returns a numeric
#'   vector with one value per model.
#' @seealso [blvim()], [grid_sim_potential()], [sim_residual_jacobian()],
#'   [sim_conversion()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_potential(model) ## must be NA
#' dyn_model <- blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_potential(dyn_model)
sim_potential <- function(sim, ...) {
  UseMethod("sim_potential")
}

#' @export
sim_potential.sim <- function(sim, ...) {
  NA
}

#' Compute the Jacobian of the residual map G
#'
#' The function computes the Jacobian matrix of the residual map with respect to
#' the attractivenesses. The function returns `NA` when applied to spatial
#' interaction models for which the map is not defined.
#'
#' The residual map \eqn{\mathbf{G}} is given by
#'
#' \deqn{G_j=D_j-\kappa_j Z_j,}
#'
#' where \eqn{D_j} is the destination flow ([destination_flow()]),
#' \eqn{Z_j} the attractiveness ([attractiveness()]) and \eqn{\kappa_j} the
#' conversion factor ([sim_conversion()]), all attached to destination \eqn{j}.
#' The equilibria of the Harris and Wilson model (see [blvim()]) are the zeros
#' of \eqn{\mathbf{G}}.
#'
#' The derivatives of \eqn{\mathbf{G}} w.r.t. \eqn{\mathbf{Z}} can be used to
#' analyse the stability of the solutions (see [sim_stability()]), among other
#' applications.
#'
#' When the solution has inactive destinations, the stability analysis must be
#' done on the model restricted to its active destinations. With
#' `active_only = TRUE`, the function returns the Jacobian of this restricted
#' model, computed directly on the active destinations (this avoids non finite
#' values for \eqn{\alpha<1}). A destination \eqn{j} is active when its
#' rescaled attractiveness \eqn{\kappa_j Z_j/\sum_k \kappa_k Z_k} is larger
#' than `active_tolerance` (see [sim_active()]). The gradient algorithms of
#' [blvim()] produce exact zeros for the inactive destinations, while the
#' Boltzmann-Lotka-Volterra algorithms make them only tend to zero. For
#' \eqn{\alpha<1}, the attractivenesses are positive at the equilibrium, but
#' some can be smaller than `active_tolerance`.
#'
#' @param sim a spatial interaction model, an object of class `sim`
#' @param active_only if `TRUE`, the Jacobian is computed for the model
#'   restricted to the active destinations (default `FALSE`)
#' @param active_tolerance `NULL` (default) or a positive number: threshold on
#'   the rescaled attractivenesses above which a destination is considered
#'   active. `NULL` uses the tolerance of the model (see the Tolerance of the
#'   active destinations section of [sim_active()])
#' @param ... additional parameters
#'
#' @returns a \eqn{p\times p} matrix, where \eqn{p} is the number of destination
#'   locations (or the number of active destinations when `active_only = TRUE`),
#'   with the destination names as dimnames, or `NA` when the residual map is
#'   not defined
#' @seealso [sim_potential()], [sim_conversion()], [destination_flow()],
#'   [sim_stability()], [sim_sensitivity()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- log(french_cities$area[1:10])
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_residual_jacobian(model) ## must be NA
#' dyn_model <- blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' sim_residual_jacobian(dyn_model)
#' sim_residual_jacobian(dyn_model, active_only = TRUE)
sim_residual_jacobian <- function(sim, ...) {
  UseMethod("sim_residual_jacobian")
}

#' @export
sim_residual_jacobian.sim <- function(sim, ...) {
  NA
}
