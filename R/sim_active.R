#' Identify the active destinations of a spatial interaction model
#'
#' The function returns, for each destination location of a spatial
#' interaction model computed by [blvim()], whether it is active. A
#' destination \eqn{j} is active when its rescaled attractiveness
#'
#' \deqn{U_j=\frac{\kappa_j Z_j}{\sum_{k=1}^{p}\kappa_k Z_k}}
#'
#' is larger than `active_tolerance`, where \eqn{Z_j} is the attractiveness
#' ([attractiveness()]) and \eqn{\kappa_j} the conversion factor
#' ([sim_conversion()]) of destination \eqn{j}. The rescaling makes the
#' threshold independent of the scale of the attractivenesses.
#'
#' This is the definition used by [sim_logs()] (number of active destinations
#' and configurations of the runs), [sim_history()] (`n_active`),
#' [sim_stability()], [sim_sensitivity()] and [sim_residual_jacobian()] with
#' `active_only = TRUE`, which work on the model restricted to its active
#' destinations. For \eqn{\alpha\geq 1}, the gradient algorithms of [blvim()]
#' produce exact zeros for the inactive destinations, while the
#' Boltzmann-Lotka-Volterra algorithms make them only tend to zero. For
#' \eqn{\alpha<1}, all the attractivenesses are positive at the equilibrium,
#' but some can be astronomically small: counting the positive
#' attractivenesses or destination flows does not identify the destinations
#' that matter.
#'
#' The function returns `NA` values for spatial interaction models that are
#' not computed by [blvim()], such as those of [static_blvim()]. Applied to a
#' collection of spatial interaction models (an object of class `sim_list`),
#' it returns a logical matrix with one row per model and one column per
#' destination, as [grid_sim_active()].
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or
#'   a collection of spatial interaction models (an object of class
#'   `sim_list`)
#' @param active_tolerance threshold on the rescaled attractivenesses above
#'   which a destination is considered active (default `1e-5`)
#' @param ... additional parameters (not used)
#'
#' @returns a logical vector with one value per destination location, named
#'   by the names of the destinations when they are available. In the case of
#'   a `sim_list`, a logical matrix with one row per model and one column per
#'   destination location.
#' @seealso [grid_sim_active()], [attractiveness()], [sim_conversion()],
#'   [sim_logs()], [sim_stability()], [diversity()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' city_names <- list(names = french_cities$name[1:15])
#' model <- blvim(distances, production, 1.5, 1 / 100, attractiveness,
#'   bipartite = FALSE, origin_data = city_names, destination_data = city_names
#' )
#' sim_active(model)
#' ## for alpha < 1, all the attractivenesses are positive, but some are tiny
#' model <- blvim(distances, production, 0.999, 1 / 500, attractiveness,
#'   bipartite = FALSE, origin_data = city_names, destination_data = city_names
#' )
#' signif(attractiveness(model), 2)
#' sim_active(model)
sim_active <- function(sim, ...) {
  UseMethod("sim_active")
}

#' @export
#' @rdname sim_active
sim_active.sim <- function(sim, ...) {
  active <- rep(NA, length(attractiveness(sim)))
  names(active) <- destination_names(sim)
  active
}

#' @export
#' @rdname sim_active
sim_active.sim_blvim <- function(sim, active_tolerance = 1e-5, ...) {
  check_active_tolerance(active_tolerance)
  U <- rescaled_attractiveness(attractiveness(sim), sim_conversion(sim))
  active <- U > active_tolerance
  names(active) <- destination_names(sim)
  active
}

#' @export
#' @rdname sim_active
sim_active.sim_list <- function(sim, active_tolerance = 1e-5, ...) {
  check_active_tolerance(active_tolerance)
  n_destinations <- ncol(costs(sim))
  active <- vapply(sim, sim_active, logical(n_destinations),
    active_tolerance = active_tolerance, ...
  )
  matrix(active,
    nrow = length(sim), ncol = n_destinations, byrow = TRUE,
    dimnames = list(NULL, destination_names(sim))
  )
}

#' Identify the active destinations of a collection of spatial interaction
#' models
#'
#' The function identifies the active destinations of each spatial
#' interaction model of its `sim_list` parameter (see [sim_active()]) and
#' returns them in a logical matrix in which each row corresponds to a model
#' and each column to a destination location.
#'
#' Note that [sim_active()] is generic and can be applied directly to
#' `sim_list` objects. The current function is provided to be explicit in R
#' code about what is a single model and what is a collection of models (using
#' function names that start with `"grid_"`).
#'
#' @inheritParams sim_active
#' @param sim a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @param ... additional parameters for the [sim_active()] function
#'
#' @returns a logical matrix of activity statuses at the destination
#'   locations, with one row per model
#' @seealso [sim_active()], [grid_attractiveness()], [grid_diversity()] and
#'   [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- rep(1, 15)
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   bipartite = FALSE
#' )
#' g_active <- grid_sim_active(all_flows)
#' ## should be 12 rows (3 times 4 parameter pairs) and 15 columns (15
#' ## destination locations)
#' dim(g_active)
#' ## number of active destinations of each model
#' rowSums(g_active)
grid_sim_active <- function(sim, active_tolerance = 1e-5, ...) {
  if (!inherits(sim, "sim_list")) {
    cli::cli_abort("{.arg sim} must be an object of class {.cls sim_list}")
  }
  sim_active(sim, active_tolerance = active_tolerance, ...)
}
