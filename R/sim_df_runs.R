#' Data frame of the individual runs of a multiple start blvim
#'
#' Combines the spatial interaction models produced by the individual runs of
#' [blvim()] (see [sim_runs()]) with their summaries (see [sim_logs()]) in a
#' [sim_df()].
#'
#' @inheritParams sim_runs
#' @inheritParams sim_df
#'
#' @returns A `sim_df` with one row per run (or per final configuration when
#'   `unique` is `TRUE`), restricted to the best ones when `top` or
#'   `max_loss` is given. In addition to the standard columns of
#'   [sim_df()], it contains the following columns, inserted before the
#'   `sim_list` column:
#'
#'   * `run`: index of the run (with `unique = TRUE`, the best run of the
#'     configuration);
#'   * `configuration`: identifier of the final configuration;
#'   * `n_runs`: number of runs that reach the configuration (only when
#'     `unique` is `TRUE`);
#'   * `n_active`: number of active destinations of the final configuration;
#'   * `selected`: whether the run is the one returned by [blvim()];
#'   * `status`, `gap`, `evaluations`: stopping status, final duality gap and
#'     number of evaluations reported by the algorithm (see [sim_logs()]).
#'
#'   The `potential`, `iterations` and `converged` values of [sim_logs()] are
#'   given by the standard columns of the `sim_df`.
#'
#' @details The rows are in the order of the runs when `unique` is `FALSE`,
#' and in the order of the final configurations when `unique` is `TRUE` (see
#' [sim_runs()]). The final configurations are identified as explained in
#' [sim_logs()], with the tolerances `configuration_tolerance` and
#' `active_tolerance`.
#'
#' Distinct but similar local maxima generally have different active
#' destinations, so that no tolerance can group them. `top` and
#' `max_loss` keep instead the best runs (or final configurations), by
#' decreasing potential, as explained in the Selection of the best runs
#' section of [sim_runs()]: `max_loss` keeps the runs whose potential
#' \eqn{P} satisfies \eqn{(P^* - P) / \sum_i X_i \leq} `max_loss`, where
#' \eqn{P^*} is the best potential and \eqn{\sum_i X_i} the total production
#' (the loss per unit of production, as in [sim_configurations()]), or
#' \eqn{(P^* - P) / |P^*| \leq} `max_loss` with `loss_type = "relative"`
#' (the absolute loss \eqn{P^* - P} is used when \eqn{P^* = 0}), then `top`
#' keeps the `top` first ones. The columns are the same, in particular
#' `n_runs` still counts all the runs of each configuration.
#'
#' As the complete models are needed, multiple runs must be retained with
#' `keep_runs = TRUE` in [blvim()].
#'
#' @seealso [sim_runs()], [sim_logs()], [sim_df()], [blvim()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000
#' production <- rep(1, 10)
#' set.seed(1)
#' model <- blvim(distances, production, 1.5, 1 / 50,
#'   blvim_initialise(n = 10),
#'   bipartite = FALSE, keep_runs = TRUE
#' )
#' sim_df_runs(model)
#' sim_df_runs(model, unique = TRUE)
#' # the final configurations within 0.2 per unit of production of the best
#' # one
#' sim_df_runs(model, unique = TRUE, max_loss = 0.2)
#' # the three best runs
#' sim_df_runs(model, top = 3)
sim_df_runs <- function(sim, unique = FALSE, configuration_tolerance = NULL,
                        active_tolerance = NULL, top = NULL,
                        max_loss = NULL,
                        loss_type = c("production", "relative"),
                        sim_column = "sim") {
  loss_type <- rlang::arg_match(loss_type)
  runs <- sim_runs(sim,
    unique = unique,
    configuration_tolerance = configuration_tolerance,
    active_tolerance = active_tolerance,
    top = top,
    max_loss = max_loss,
    loss_type = loss_type
  )
  if (is.null(runs)) {
    cli::cli_abort(c(
      "The models of the individual runs are not available",
      "i" = "Use {.code keep_runs = TRUE} in {.fn blvim} to keep them."
    ))
  }
  logs <- sim_logs(sim,
    configuration_tolerance = configuration_tolerance,
    active_tolerance = active_tolerance
  )
  run_columns <- c(
    "run", "configuration", "n_active", "selected", "status", "gap",
    "evaluations"
  )
  extra <- logs[
    selected_runs(logs, unique, top, max_loss, loss_type),
    run_columns
  ]
  if (unique) {
    n_runs <- tabulate(logs$configuration)
    extra <- cbind(
      extra[c("run", "configuration")],
      n_runs = n_runs[extra$configuration],
      extra[setdiff(run_columns, c("run", "configuration"))]
    )
  }
  if (sim_column %in% names(extra)) {
    cli::cli_abort(
      "{.arg sim_column} cannot be the column name {.str {sim_column}}"
    )
  }
  result <- sim_df(runs, sim_column)
  for (name in names(extra)) {
    result[[name]] <- extra[[name]]
  }
  standard <- setdiff(names(result), c(names(extra), sim_column))
  result[c(standard, names(extra), sim_column)]
}
