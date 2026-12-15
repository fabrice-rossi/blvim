#' Compare the final configurations of the runs of a model with the selected one
#'
#' Lists the distinct final configurations reached by the runs of [blvim()]
#' (the starting points, and the moves of the local search with
#' `search = "local"` or of the greedy search of [grid_blvim()]), as
#' identified by [sim_logs()], and compares each one with the configuration
#' of the selected model, the best one: how much potential it loses, how much
#' of the attractiveness it moves and which destinations it activates or
#' deactivates. For \eqn{\alpha>1}, the potential has in general several local
#' maxima: the configurations close to the best one in potential are its
#' competitors, and the selected model is only as trustworthy as its lead over
#' them.
#'
#' The loss of a configuration is the potential (see [sim_potential()]) that
#' it loses relative to the best one, per unit of production,
#' \eqn{(P^*-P)/\sum_iX_i}, where \eqn{P^*} is the potential of the selected
#' model. It does not depend on the scale of the productions, nor on a shift
#' of the costs. As \eqn{\sum_j\kappa_jZ_j=\sum_iX_i} at every equilibrium, it
#' is the difference between the means of \eqn{\frac{1}{\alpha}\log S_i} over
#' the origins, weighted by the productions, where
#' \eqn{S_i=\sum_jZ_j^\alpha\exp(-\beta c_{ij})}. Multiplied by
#' \eqn{\alpha/\beta}, it is therefore in units of cost: the difference
#' between the mean accessibilities \eqn{\frac{1}{\beta}\log S_i} of the
#' origins (the expected maximum utility of a trip in a logit model of the
#' choice of the destination, in units of cost) in the two configurations.
#'
#' The attractiveness moved by a configuration is half the sum of the absolute
#' differences between its rescaled attractivenesses
#' \eqn{U_j=\kappa_jZ_j/\sum_k\kappa_kZ_k} and those of the best one: the
#' share of the total attractiveness (equivalently, of the incoming flows)
#' that is not at the same destinations, between 0 and 1.
#'
#' @param sim a spatial interaction model produced by [blvim()], an object of
#'   class `sim_blvim`
#' @param max_loss `NULL` (default) or a non-negative number: the largest
#'   loss (potential lost relative to the best configuration, per unit of
#'   production, see details) of the configurations returned
#' @param top `NULL` (default) or a positive integer: the number of best
#'   configurations returned
#' @inheritParams sim_logs
#' @returns a data frame with one row per final configuration, by decreasing
#'   potential (the first row is the configuration of the selected model),
#'   and the columns:
#'
#'   - `configuration`: the identifier of the configuration in [sim_logs()];
#'   - `potential`: the potential of its best run;
#'   - `loss`: the potential it loses relative to the best one, per unit of
#'     production (see details);
#'   - `n_active`: its number of active destinations;
#'   - `runs`: the number of runs that reach it;
#'   - `moved`: the share of the attractiveness at other destinations than in
#'     the best configuration (see details);
#'   - `lost`: the destinations active in the best configuration but not in
#'     this one;
#'   - `gained`: the destinations active in this configuration but not in the
#'     best one.
#'
#'   `lost` and `gained` are list columns, with the names of the destinations
#'   (see [destination_names()]) or their indexes when the model has no
#'   destination names.
#' @seealso [sim_logs()], [summary.blvim_logs()], [sim_runs()],
#'   [sim_distance()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000
#' production <- rep(1, 15)
#' set.seed(1)
#' model <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 20),
#'   bipartite = FALSE,
#'   destination_data = list(names = french_cities$name[1:15])
#' )
#' sim_configurations(model)
#' ## the competitors within 0.01 per unit of production
#' sim_configurations(model, max_loss = 0.01)
sim_configurations <- function(sim, max_loss = NULL, top = NULL,
                               configuration_tolerance = NULL,
                               active_tolerance = NULL) {
  if (!inherits(sim, "sim_blvim")) {
    cli::cli_abort("{.arg sim} must be an object of class {.cls sim_blvim}")
  }
  check_top(top)
  check_max_loss(max_loss)
  active_tolerance <- model_active_tolerance(sim, active_tolerance)
  logs <- sim_logs(sim, configuration_tolerance, active_tolerance)
  final_U <- sim$final_U
  if (is.null(final_U)) {
    final_U <- matrix(rescaled_attractiveness(sim$Z, sim$kappa), nrow = 1)
  }
  ## the best run of each configuration, by decreasing potential
  best <- best_configuration_runs(logs)
  best <- best[order(-logs$potential[best])]
  reference <- best[1]
  active <- active_destinations(final_U[best, , drop = FALSE], active_tolerance)
  destinations <- destination_names(sim)
  if (is.null(destinations)) {
    destinations <- seq_len(ncol(final_U))
  }
  runs <- tabulate(match(logs$configuration, logs$configuration[best]),
    nbins = length(best)
  )
  result <- data.frame(
    configuration = logs$configuration[best],
    potential = logs$potential[best],
    loss = (logs$potential[reference] - logs$potential[best]) /
      sum(production(sim)),
    n_active = as.integer(rowSums(active)),
    runs = runs,
    moved = rowSums(abs(sweep(
      final_U[best, , drop = FALSE], 2, final_U[reference, ]
    ))) / 2
  )
  result$lost <- lapply(seq_along(best), function(k) {
    destinations[active[1, ] & !active[k, ]]
  })
  result$gained <- lapply(seq_along(best), function(k) {
    destinations[active[k, ] & !active[1, ]]
  })
  keep <- seq_len(nrow(result))
  if (!is.null(max_loss)) {
    keep <- keep[result$loss[keep] <= max_loss]
  }
  if (!is.null(top)) {
    keep <- utils::head(keep, top)
  }
  result <- result[keep, , drop = FALSE]
  rownames(result) <- NULL
  result
}
