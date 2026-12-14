#' Extract spatial interaction models produced by individual runs
#'
#' Extracts the spatial interaction model objects produced by the individual
#' algorithm runs performed by [blvim()].
#'
#' @param sim A spatial interaction model object produced by [blvim()], i.e. an
#'   object of class `sim` and `sim_blvim`
#' @param unique A logical scalar. If `TRUE`, only one model is returned for
#'   each distinct final configuration, the one with the largest potential
#'   (see details).
#' @inheritParams sim_logs
#' @param top `NULL` (default) or a positive integer: the number of best runs
#'   to keep (the number of best distinct final configurations when `unique`
#'   is `TRUE`), see the Selection of the best runs section.
#' @param potential_gap `NULL` (default) or a non-negative number: the largest
#'   gap between the potential of a kept run and the best potential, per unit
#'   of production by default (see `gap_type` and the Selection of the best
#'   runs section).
#' @param gap_type the measure of the gap used by `potential_gap`:
#'   `"production"` (default), the gap per unit of production, or
#'   `"relative"`, the gap relative to the best potential (see the Selection
#'   of the best runs section).
#'
#' @returns A `sim_list` containing the available spatial interaction models
#'   produced by the algorithm runs.
#'
#'   For a single run, a one-element `sim_list` containing `sim` is returned. For
#'   multiple runs retained with `keep_runs = TRUE`, the models are returned in
#'   the order of the runs given by [sim_logs()] (the order of the starting
#'   points supplied to [blvim()] without local or greedy search) when `unique`
#'   is `FALSE`, and in the order of the final configurations when `unique` is
#'   `TRUE`. When `top` or `potential_gap` is given, the models are returned
#'   by decreasing potential.
#'
#'   When multiple runs were performed with `keep_runs = FALSE`, only the
#'   model associated with the largest final potential was retained: the
#'   function returns `NULL` when `unique` is `FALSE` and throws an error when
#'   `unique` is `TRUE`.
#'
#' @details See [blvim()] for details on how the `Z` and `keep_runs` arguments
#' determine the number of runs and whether the resulting spatial interaction
#' models are retained.
#'
#' With `unique = TRUE`, the runs are grouped by final configuration as in
#' [sim_logs()], using `configuration_tolerance` and `active_tolerance`. The
#' `k`-th element of the result is the best run of configuration `k`: the
#' first element is the model returned by [blvim()] and the potentials are
#' decreasing. The tolerances are not used when `unique` is `FALSE`.
#'
#' The location data of the returned models (names, positions and variables
#' of the origin and destination locations) are those of `sim`, including
#' modifications made after the call to [blvim()], for instance with
#' [`destination_positions<-()`] or [`location_names<-()`].
#'
#' Use [sim_logs()] to extract the summary information recorded for multiple
#' runs.
#'
#' @section Selection of the best runs:
#' Distinct local maxima of the potential can be very similar: they often
#' differ only by the activity of a few small destinations. As two runs reach
#' the same final configuration only when they have the same active
#' destinations (see [sim_logs()]), no value of `configuration_tolerance` can
#' group such maxima. `top` and `potential_gap` select instead the runs (or
#' the final configurations when `unique` is `TRUE`) by their potential, which
#' [blvim()] maximises.
#'
#' When `top` or `potential_gap` is given, the runs are sorted by decreasing
#' potential, the runs with the same potential being kept in their original
#' order. Let \eqn{P^*} be the largest potential of the runs. By default
#' (`gap_type = "production"`), `potential_gap` keeps the runs whose
#' potential \eqn{P} satisfies
#' \deqn{\frac{P^* - P}{\sum_i X_i} \leq \textrm{potential\_gap},}{(P* -
#' P) / sum(X) <= potential_gap,}
#' where \eqn{\sum_i X_i} is the total production of the model: the gap per
#' unit of production, as in [sim_configurations()]. It does not depend on
#' the scale of the productions nor on a shift of the costs, which both
#' change the potentials of all the runs by the same amount. Multiplied by
#' \eqn{\alpha/\beta}, it is in units of cost: the difference between the
#' mean accessibilities of the origins in the two configurations (see
#' [sim_configurations()] for details). For instance, with travel times in
#' minutes, `alpha = 1.5` and `beta = 0.25`, `potential_gap = 0.1` keeps the
#' runs whose mean accessibility is within 0.6 minutes of the best one.
#'
#' With `gap_type = "relative"`, `potential_gap` keeps instead the runs whose
#' potential satisfies
#' \deqn{\frac{P^* - P}{|P^*|} \leq \textrm{potential\_gap},}{(P* - P) /
#' |P*| <= potential_gap,}
#' a relative gap that does not depend on the sign of the potential (which is
#' often negative). When \eqn{P^* = 0}, the absolute gap \eqn{P^* - P} is
#' used instead. For instance, `potential_gap = 1e-3` keeps the runs whose
#' potential is within 0.1% of the best one. As the potential itself depends
#' on the scale of the productions and on a shift of the costs, so does the
#' relative gap.
#'
#' As all the runs of a model share its parameters and its data, both gaps
#' are proportional to \eqn{P^* - P}: they order the runs in the same way
#' and differ only by the meaning of `potential_gap`. In both cases,
#' `potential_gap = 0` keeps the runs that reach exactly the best potential.
#' `top` then keeps (at most) the `top` first runs.
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' attractiveness <- attractiveness / sum(attractiveness) * sum(production)
#'
#' # A single run produces a one-element sim_list
#' single <- blvim(
#'   distances,
#'   production,
#'   1.5,
#'   1 / 250,
#'   attractiveness
#' )
#' length(sim_runs(single))
#'
#' # Multiple runs, with all spatial interaction models retained
#' starts <- rbind(
#'   attractiveness,
#'   rev(attractiveness)
#' )
#'
#' multiple <- blvim(
#'   distances,
#'   production,
#'   1.5,
#'   1 / 250,
#'   starts,
#'   keep_runs = TRUE
#' )
#'
#' runs <- sim_runs(multiple)
#' length(runs)
#'
#' # One model per distinct final configuration
#' set.seed(1)
#' many <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 10),
#'   bipartite = FALSE, keep_runs = TRUE
#' )
#' distinct <- sim_runs(many, unique = TRUE)
#' length(distinct)
#' grid_sim_potential(distinct)
#'
#' # The three best runs, and the configurations within 0.2 per unit of
#' # production of the best one
#' grid_sim_potential(sim_runs(many, top = 3))
#' grid_sim_potential(sim_runs(many, unique = TRUE, potential_gap = 0.2))
#' # the configurations within 20% of the best potential
#' grid_sim_potential(sim_runs(many,
#'   unique = TRUE, potential_gap = 0.2,
#'   gap_type = "relative"
#' ))
#'
#' @seealso
#' [blvim()] for computing equilibrium spatial interaction models,
#' [sim_logs()] for summaries of the individual runs,
#' [sim_configurations()] to compare the final configurations with the best
#' one, and [sim_list()] for collections of spatial interaction models.
#'
#' @export
sim_runs <- function(sim, unique = FALSE, configuration_tolerance = NULL,
                     active_tolerance = NULL, top = NULL,
                     potential_gap = NULL,
                     gap_type = c("production", "relative")) {
  if (!inherits(sim, "sim_blvim")) {
    cli::cli_abort("{.arg sim} must be an object of class {.cls sim_blvim}")
  }
  if (!rlang::is_bool(unique)) {
    cli::cli_abort("{.arg unique} must be {.code TRUE} or {.code FALSE}")
  }
  check_number_or_null(configuration_tolerance)
  check_number_or_null(active_tolerance)
  check_top(top)
  check_potential_gap(potential_gap)
  gap_type <- rlang::arg_match(gap_type)
  if (is.null(sim$logs)) {
    ## single run (kept by any selection)
    return(sim_list(list(sim), validate = FALSE))
  }
  runs <- sim$runs
  if (is.null(runs)) {
    if (!unique) {
      return(NULL)
    }
    cli::cli_abort(c(
      "The models of the individual runs are not available",
      "i" = "Use {.code keep_runs = TRUE} in {.fn blvim} to keep them."
    ))
  }
  ## location data may have been modified after the call to blvim()
  attr(runs, "common")$origin <- sim$origin
  attr(runs, "common")$destination <- sim$destination
  if (!unique && is.null(top) && is.null(potential_gap)) {
    return(runs)
  }
  logs <- sim_logs(sim,
    configuration_tolerance = configuration_tolerance,
    active_tolerance = active_tolerance
  )
  runs[selected_runs(logs, unique, top, potential_gap, gap_type)]
}


#' Extract summaries of individual algorithm runs
#'
#' Extracts the summary information recorded for the individual algorithm runs
#' performed by [blvim()].
#'
#' @param sim A spatial interaction model object produced by [blvim()], i.e. an
#'   object of class `sim` and `sim_blvim`
#' @param configuration_tolerance `NULL` or a positive number: largest
#'   difference between the rescaled attractivenesses of two runs that reach
#'   the same final configuration (see details). The default `NULL` uses the
#'   value chosen by [blvim()], the square root of its `precision`.
#' @param active_tolerance `NULL` or a positive number: threshold on the
#'   rescaled attractivenesses above which a destination is active (see
#'   details). The default `NULL` uses the tolerance of the model (see the
#'   Tolerance of the active destinations section of [sim_active()]).
#'
#' @returns A data frame of class `blvim_logs` with one row per run (ascent)
#'   of the algorithm and the following columns:
#'
#'   * `run`: index of the run, from 1 to the number of runs;
#'   * `potential`: final value of the potential;
#'   * `iterations`: number of iterations;
#'   * `converged`: whether the run converged;
#'   * `status`: stopping status reported by the algorithm;
#'   * `gap`: final duality gap (see the Convergence section of [blvim()]);
#'   * `evaluations`: number of evaluations of the potential (gradient
#'     and sequential quadratic programming algorithms) or of the flows (Newton method, `"linear"` and
#'     `"quadratic"`);
#'   * `n_active`: number of active destinations of the final configuration;
#'   * `configuration`: identifier of the final configuration (see details);
#'   * `selected`: whether the run is the one returned by [blvim()].
#'
#'   With `search = "local"` in [blvim()] and for the models computed by the
#'   greedy search of [grid_blvim()], three additional columns describe the
#'   moves of the search:
#'
#'   * `move`: the kind of move that gave the starting point of the run
#'     (`"start"` for a starting point given by `Z`, `"large beta"`,
#'     `"warm start"`, `"kill"`, `"activate"`, `"swap"`, `"random"`,
#'     `"perturbation"` or `"neighbour"`, see the Local search section of
#'     [blvim()] and the Greedy search section of [grid_blvim()]);
#'   * `destinations`: the destinations concerned by the move, as a character
#'     string (for instance `"2 -> 12"` for a swap of the active destination 2
#'     and the inactive destination 12, `"-3 -7 +12"` for a perturbation that
#'     removes the active destinations 3 and 7 and adds the inactive
#'     destination 12), the number of active destinations of the starting
#'     point for `"random"`, `NA` for the other moves;
#'   * `accepted`: whether the move was accepted, i.e. whether the run
#'     improved the potential of the search and became its current maximum.
#'
#'   The data frame has a `production` attribute, the total production of
#'   the model \eqn{\sum_iX_i}, with which [summary.blvim_logs()] gives the
#'   gaps of the potentials per unit of production (see
#'   [sim_configurations()]).
#'
#' @details
#' Without local or greedy search, the rows are in the same order as the
#' starting points supplied to [blvim()]. With `search = "local"`, they give
#' the runs of the starting points, in their order, followed by those of the
#' local search, in the order in which they were computed; for a model of the
#' greedy search of [grid_blvim()], they give all its ascents, in the order in
#' which they were computed. Run summaries are retained independently of the
#' value of `keep_runs`.
#'
#' The final configuration of a run is described by its rescaled
#' attractivenesses \eqn{U_j = \kappa_j Z_j / \sum_k \kappa_k Z_k}. A
#' destination is active when \eqn{U_j} is larger than `active_tolerance`
#' (the tolerance of the model by default, see [sim_active()]). Two runs reach
#' the same configuration when they have the same active destinations and their
#' rescaled attractivenesses differ by at most `configuration_tolerance`
#' (maximum of the absolute differences). By default, this tolerance is the
#' square root of the `precision` used by [blvim()] (\eqn{10^{-3}} for the
#' default precision),
#' which leaves a safety margin with respect to the accuracy of the final
#' configurations, in particular when the potential is flat around a maximum.
#'
#' The configurations are numbered by decreasing best potential, so that
#' configuration 1 is the one of the selected run. They are identified
#' greedily: the runs are processed by decreasing potential and each run is
#' compared to the best run of each configuration found so far. With a large
#' `configuration_tolerance`, the result can therefore depend on the order of
#' the potentials. The number of runs that reach the best configuration
#' measures the reliability of the multiple starts: when it is reached by a
#' single run, more starting points might find a better one.
#'
#' The configurations are recomputed by `sim_logs()` from the final rescaled
#' attractivenesses of the runs, which [blvim()] always retains: changing the
#' tolerances does not require `keep_runs = TRUE`.
#'
#' The `summary()` and `autoplot()` methods of the result (see
#' [summary.blvim_logs()] and [autoplot.blvim_logs()]) describe and display
#' these summaries.
#'
#' See [blvim()] for details on how the nature of `Z` determines the number of
#' runs. Use [sim_runs()] to extract the complete spatial interaction models
#' produced by the runs when they are available.
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000
#' production <- rep(1, 15)
#'
#' # Multiple runs from random starting points
#' set.seed(1)
#' starts <- blvim_initialise(n = 20)
#' model <- blvim(distances, production, 1.5, 1 / 50, starts,
#'   bipartite = FALSE
#' )
#' logs <- sim_logs(model)
#' head(logs)
#'
#' # The run returned by blvim()
#' logs[logs$selected, ]
#'
#' # Number of runs reaching each final configuration
#' table(logs$configuration)
#'
#' # A single run gives a one-row data frame
#' single <- blvim(distances, production, 1.5, 1 / 50, rep(1, 15),
#'   bipartite = FALSE
#' )
#' sim_logs(single)
#'
#' @seealso [blvim()], [sim_runs()], [sim_diagnostic()],
#'   [summary.blvim_logs()], [autoplot.blvim_logs()],
#'   [sim_configurations()]
#'
#' @export
sim_logs <- function(sim, configuration_tolerance = NULL,
                     active_tolerance = NULL) {
  if (!inherits(sim, "sim_blvim")) {
    cli::cli_abort("{.arg sim} must be an object of class {.cls sim_blvim}")
  }
  check_number_or_null(configuration_tolerance)
  active_tolerance <- model_active_tolerance(sim, active_tolerance)
  if (is.null(sim$logs)) {
    sim_diag <- sim$diagnostic
    na_if_null <- function(x, na) if (is.null(x)) na else x
    logs <- data.frame(
      run = 1L,
      potential = sim_potential(sim),
      iterations = sim_iterations(sim),
      converged = sim_converged(sim),
      status = na_if_null(sim_diag$status, NA_character_),
      gap = na_if_null(sim_diag$duality_gap, NA_real_),
      evaluations = na_if_null(sim_diag$eval, NA_integer_),
      n_active = sum(active_destinations(
        rescaled_attractiveness(sim$Z, sim$kappa), active_tolerance
      )),
      configuration = 1L,
      selected = TRUE
    )
  } else {
    logs <- sim$logs
    if (is.null(configuration_tolerance)) {
      configuration_tolerance <- sim$configuration_tolerance
    }
    configurations <- run_configurations(
      sim$final_U, logs$potential,
      active_tolerance = active_tolerance,
      configuration_tolerance = configuration_tolerance
    )
    logs$n_active <- configurations$n_active
    logs$configuration <- configurations$configuration
  }
  new_blvim_logs(logs, production = sum(production(sim)))
}
