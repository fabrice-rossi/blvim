## Greedy search of the global maximum of the potential along beta
##
## For alpha > 1, a zero attractiveness is absorbing for the ascent of the
## potential, and the potential can have a combinatorial number of local
## maxima, most of them on faces of the simplex. Each face holds at least one
## equilibrium, but not necessarily a local maximum: one of its equilibria is
## a minimum of the potential on the face, and a face can hold no local
## maximum (for small beta, the only local maxima are the vertices) or
## several. Finding the global maximum means finding the right set of active
## destinations, then the right maximum on its face; an ascent started on a
## face can also end on a smaller face. The greedy search of grid_blvim()
## (search = "greedy") follows the betas of each alpha in decreasing order:
## at the largest beta, where the exchanges are local, it starts from the
## large beta configuration (each origin sends its production to its cheapest
## destination) and from the starting points of Z; at each smaller beta, it
## starts from the maximum found at the previous beta. From the best maximum,
## it then tries to kill an active destination or to reactivate an inactive
## one (and, when neither improves, to swap them), with an ascent from the
## modified configuration, and accepts the first move that increases the
## potential. After an accepted move, the moves in the same direction are
## tried first. Optionally, random restarts from the faces of the simplex with
## about as many active destinations as the best maximum follow the local
## search (iterated local search). Finally, each model is restarted from the
## maxima of its
## neighbours on the grid, until no restart improves a model (neighbour
## restarts). Each ascent is recorded as a run in the logs of the model.

#' Options of the greedy search of `grid_blvim()`
#'
#' This function collects the parameters of the greedy search of the global
#' maximum of the potential used by [grid_blvim()] with
#' `search = "greedy"` (see the Greedy search section of [grid_blvim()]), and
#' of its local search used alone by [blvim()] with `search = "local"` (see
#' the Local search section of [blvim()]), which uses all the options but
#' `neighbours`.
#'
#' The moves of the search are tried from the current maximum by restarting
#' the ascent from a modified configuration of the rescaled attractivenesses
#' \eqn{U_j = \kappa_j Z_j / \sum_k \kappa_k Z_k}:
#'
#' - kill an active destination \eqn{j}: \eqn{U_j} is set to 0 (and the other
#'   values are rescaled to sum to 1). The active destinations with the
#'   smallest \eqn{U_j} are tried first;
#' - reactivate an inactive destination \eqn{j}: \eqn{U} is replaced by
#'   \eqn{(1 - w) U + w e_j}, where \eqn{w} is `activation_weight`. By
#'   default (`"min"`), \eqn{w} is the smallest value of \eqn{U} among the
#'   active destinations (at most 1/2): the reactivated destination starts as
#'   the smallest active one. The inactive destinations with the largest score
#'   \eqn{g_j / \kappa_j} are tried first (see below);
#' - swap an active destination \eqn{i} and an inactive destination \eqn{j}:
#'   the value of \eqn{U_i} is moved to \eqn{U_j}. Swaps are only tried when
#'   no kill or reactivation improves the potential. The destinations
#'   \eqn{i} and \eqn{j} that are close in terms of costs (mean absolute
#'   difference of their costs from the origins) are tried first: a swap
#'   moves an active destination to a nearby inactive one.
#'
#' The score of the reactivation of destination \eqn{j} is based on
#'
#' \deqn{g_j = \sum_{i=1}^{n} \frac{X_i \exp(-\beta c_{ij})}{S_i},
#' \qquad S_i = \sum_{k=1}^{p} Z_k^{\alpha} \exp(-\beta c_{ik}),}{
#' g_j = sum_i X_i exp(-beta c_ij) / S_i, with
#' S_i = sum_k Z_k^alpha exp(-beta c_ik),}
#'
#' computed at the current maximum: \eqn{g_j} is the flow that destination
#' \eqn{j} would receive per unit of \eqn{Z_j^{\alpha}} (the flow it
#' receives is \eqn{D_j = Z_j^{\alpha} g_j}). The partial derivative of the
#' potential \eqn{f} (see [sim_potential()] and `vignette("potential")`) is
#'
#' \deqn{\frac{\partial f}{\partial Z_j} = Z_j^{\alpha - 1} g_j - \kappa_j.}{
#' df / dZ_j = Z_j^(alpha - 1) g_j - kappa_j.}
#'
#' For \eqn{\alpha > 1}, the factor \eqn{Z_j^{\alpha - 1}} vanishes for an
#' inactive destination, whose derivative is therefore \eqn{-\kappa_j}
#' whatever its location: the score \eqn{g_j / \kappa_j} is this derivative
#' without the vanishing factor, divided by \eqn{\kappa_j}. To first order,
#' giving the attractiveness \eqn{Z_j} to an inactive destination, the other
#' attractivenesses being fixed, changes the potential by
#' \eqn{Z_j^{\alpha} g_j / \alpha - \kappa_j Z_j}, which is
#' positive when \eqn{Z_j^{\alpha - 1} > \alpha \kappa_j / g_j}: the larger
#' the score, the smaller the attractiveness from which the reactivation
#' increases the potential.
#'
#' With `improvement = "first"`, the first move that increases the potential
#' is accepted: the kills and the reactivations are tried in this order (in
#' the direction of the last accepted move first), then the swaps when
#' neither improves the potential. With `improvement = "best"`, all the kills
#' and reactivations of a round are tried and the one that gives the largest
#' potential is accepted, if it increases the potential; otherwise, all the
#' swaps are tried and the best one is accepted in the same way. The best
#' improvement uses more ascents per accepted move, but can need fewer moves
#' and find better maxima.
#'
#' When there are more candidates than `max_trials`, the first half of the
#' trials uses the most promising candidates (in the order given above) and
#' the second half a random sample of the other ones: the results of the
#' search then depend on the state of the random number generator.
#'
#' The local search has two limits. `max_trials` sets its width: at each
#' round, at most `max_trials` moves of each kind are tried from the current
#' maximum (all of them with `improvement = "best"`), each trial being a
#' complete ascent. By default (`max_trials = NULL`), `max_trials` is the
#' number of destinations \eqn{p}, but at least 20 and at most 100: all the
#' kills and all the reactivations are tried for up to 100 destinations, and
#' at least 20 swaps. More trials find better maxima: on a grid of 2170 models
#' of the 109 sites of Geometric Greece of Rihll and Wilson (1987), also
#' studied by Evans and Rivers (2017), with travel costs that are not public
#' data, the search with 109 trials of each kind (all the kills and
#' reactivations) misses the best known maximum for about 80 models, against
#' about 510 with 20 trials, in a comparable time. The limit of 100 bounds the
#' cost of the search for large problems.
#' `max_moves` sets its depth:
#' the maximum number of accepted moves of one local search (one model, after
#' its warm start or after a neighbour restart), each accepted move starting a
#' new round from the new maximum. As each accepted move increases the
#' potential by more than `tolerance`, the local search ends anyway:
#' `max_moves` is a safeguard, and `max_moves = 0` disables the local search.
#' The ascent that follows a reactivation starts with a short step, of length
#' at most `activation_first_step` (see the `first_step` parameter of
#' [blvim_gradient_control()]): the long first step of the line search can
#' project the reactivated destination back to zero when its weight is above
#' its value at the nearby maximum, and for \eqn{\alpha > 1} an inactive
#' destination cannot recover. The kills and the swaps keep the line search of
#' the `control` of [grid_blvim()] (or [blvim()]): they need long first steps
#' to leave the basin of the current maximum.
#'
#' One local search therefore uses at most
#' `3 * max_trials * (max_moves + 1)` ascents
#' (`2 * max_trials * (max_moves + 1)` without swaps), where `max_trials` is
#' the resolved value (\eqn{\max(20, \min(p, 100))} by default), far fewer
#' in practice with `improvement = "first"`, as the first improving move ends
#' a round.
#'
#' When `random_restarts` is positive, the local search of each model of the
#' sweep over `beta` (or the local search of [blvim()]) is followed by
#' `random_restarts` random restarts (an iterated local search): each one is
#' an ascent from a random point of the simplex with \eqn{k} active
#' destinations, where \eqn{k} is the number of
#' active destinations of the current maximum plus a random integer between
#' `-random_spread` and `random_spread` (limited to the possible numbers of
#' destinations). The active destinations are drawn uniformly at random, as
#' well as the starting point on the corresponding face of the simplex (see
#' the `support_size` argument of [sample_weighted_simplex()]). A restart that
#' increases the potential is accepted and followed by a new local search. The
#' random restarts escape from maxima that no single move can improve, at the
#' cost of `random_restarts` ascents per model (plus the local searches of the
#' accepted restarts). They are not used after the neighbour restarts.
#'
#' @param max_trials `NULL` (default) or a positive integer: the maximum
#'   number of moves of each kind (kill, reactivation, swap) tried from a
#'   given maximum (width of the local search, see details). `NULL` uses the
#'   number of destinations, but at least 20 and at most 100.
#' @param activation_weight weight \eqn{w} of a reactivated destination in the
#'   modified configuration: `"min"` (default) for the smallest value of
#'   \eqn{U} among the active destinations (at most 1/2), or a number in
#'   \eqn{(0, 1)}
#' @param swaps whether to try swaps when no kill or reactivation improves
#'   the potential
#' @param max_moves maximum number of accepted moves for each local search
#'   (depth of the local search, see details); `0` disables the local search
#' @param neighbours whether to restart, once the greedy search of all the
#'   values of `alpha` is done, each model from the maxima of its neighbours
#'   on the grid (the previous and next values of `alpha` and of `beta`),
#'   followed by a local search when the potential increases. The restarts
#'   are repeated until no model improves.
#' @param tolerance minimal increase of the potential for a move to be
#'   accepted, relative to \eqn{\max(1, \sum_i X_i, |f|)} where \eqn{f} is the
#'   current potential. The default `NULL` uses ten times the `precision` of
#'   [grid_blvim()] (or [blvim()]).
#' @param improvement `"first"` (default) to accept the first move that
#'   increases the potential, or `"best"` to try all the moves of a round and
#'   accept the best one (see details)
#' @param random_restarts number of random restarts after the local search of
#'   each model (see details); `0` (default) disables them
#' @param random_spread maximal difference between the number of active
#'   destinations of a random restart and the one of the current maximum (a
#'   non negative integer, see details)
#' @param activation_first_step a positive number (default `0.01`) or `NULL`:
#'   the maximal length of the first step of the gradient ascents that follow
#'   a reactivation, as the `first_step` parameter of
#'   [blvim_gradient_control()], which it replaces for these ascents (see
#'   details). `NULL` uses the `control` of [grid_blvim()] (or [blvim()])
#'   unchanged.
#'
#' @returns a list of class `blvim_greedy_control` with the parameters
#' @references
#'   Evans, T.S., and Rivers, R.J. (2017). "Was Thebes necessary? Contingency
#'   in spatial modeling", Frontiers in Digital Humanities 4: 8.
#'   \doi{10.3389/fdigh.2017.00008}
#'
#'   Rihll, T.E., and Wilson, A.G. (1987). "Spatial interaction and structural
#'   models in historical analysis: some possibilities and an example", Histoire
#'   & Mesure 2: 5-32. \doi{10.3406/hism.1987.1300}
#'
#' @seealso [grid_blvim()], [blvim()]
#' @export
#' @examples
#' blvim_greedy_control(max_trials = 10, swaps = FALSE)
#' blvim_greedy_control(random_restarts = 5, random_spread = 1)
blvim_greedy_control <- function(max_trials = NULL,
                                 activation_weight = "min",
                                 swaps = TRUE,
                                 max_moves = 100L,
                                 neighbours = TRUE,
                                 tolerance = NULL,
                                 improvement = c("first", "best"),
                                 random_restarts = 0L,
                                 random_spread = 2L,
                                 activation_first_step = 0.01) {
  improvement <- rlang::arg_match(improvement)
  check_number_or_null(activation_first_step)
  valid_trials <- is.null(max_trials) ||
    (rlang::is_scalar_integerish(max_trials) && max_trials >= 1)
  if (!valid_trials) {
    cli::cli_abort(
      c("{.arg max_trials} must be {.code NULL} or a positive integer",
        "x" = "{.arg max_trials} is {.val {max_trials}}"
      )
    )
  }
  valid_weight <- identical(activation_weight, "min") ||
    (is.numeric(activation_weight) &&
      length(activation_weight) == 1 && is.finite(activation_weight) &&
      activation_weight > 0 && activation_weight < 1)
  if (!valid_weight) {
    cli::cli_abort(
      c("{.arg activation_weight} must be {.val min} or a number in (0, 1)",
        "x" = "{.arg activation_weight} is {.val {head(activation_weight)}}"
      )
    )
  }
  check_flag(swaps)
  check_flag(neighbours)
  check_count(max_moves)
  check_count(random_restarts)
  check_count(random_spread)
  valid_tolerance <- is.numeric(tolerance) && length(tolerance) == 1 &&
    is.finite(tolerance) && tolerance >= 0
  valid_tolerance <- is.null(tolerance) || valid_tolerance
  if (!valid_tolerance) {
    cli::cli_abort(
      c("{.arg tolerance} must be {.code NULL} or a non negative number",
        "x" = "{.arg tolerance} is {.val {tolerance}}"
      )
    )
  }
  structure(
    list(
      max_trials = if (is.null(max_trials)) NULL else as.integer(max_trials),
      activation_weight = if (is.character(activation_weight)) {
        activation_weight
      } else {
        as.double(activation_weight)
      },
      swaps = swaps,
      max_moves = as.integer(max_moves),
      neighbours = neighbours,
      tolerance = tolerance,
      improvement = improvement,
      random_restarts = as.integer(random_restarts),
      random_spread = as.integer(random_spread),
      activation_first_step = if (is.null(activation_first_step)) {
        NULL
      } else {
        as.double(activation_first_step)
      }
    ),
    class = "blvim_greedy_control"
  )
}

#' Reactivation scores of the destinations
#'
#' Computes, for each destination, the score `g_j / kappa_j` of its
#' reactivation (see `blvim_greedy_control()`), where
#' `g_j = sum_i X_i exp(-beta c_ij) / S_i` is the flow it would receive per
#' unit of `Z_j^alpha` (see `log_received_flow()`). As
#' `df/dZ_j = Z_j^(alpha - 1) g_j - kappa_j`, the score is the derivative of
#' the potential without the factor `Z_j^(alpha - 1)`, which vanishes for an
#' inactive destination when `alpha > 1`, divided by `kappa_j`. The scores are
#' computed on the log scale, without underflow.
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param alpha the return to scale parameter
#' @param beta the inverse cost scale parameter
#' @param Z a vector of destination attractivenesses (one value per column of
#'   `costs`), usually the current maximum
#' @param kappa a vector of conversion factors between attractivenesses and
#'   incoming flows (one value per destination)
#' @returns a numeric vector with the logarithm of the score of each
#'   destination (`-Inf` for a destination that can receive no flow)
#' @noRd
greedy_activation_scores <- function(costs, X, alpha, beta, Z, kappa) {
  log_s <- log_s_origins(costs, alpha, beta, Z)
  log_received_flow(costs, X, beta, log_s) - log(kappa)
}

#' Ordered candidates limited to a number of trials
#'
#' Limits ordered candidates to `max_trials`: the first half of the trials
#' (`ceiling(max_trials / 2)` candidates) goes to the first candidates, the
#' second half to a random sample of the other ones, drawn with the random
#' number generator. When there are at most `max_trials` candidates, they are
#' all kept in their order.
#'
#' @param ordered a vector of candidates, from the most to the least promising
#' @param max_trials the maximum number of candidates to keep (a positive
#'   integer)
#' @returns a vector of at most `max_trials` candidates taken from `ordered`:
#'   the first ones in their order, followed by the sampled ones
#' @noRd
greedy_candidates <- function(ordered, max_trials) {
  n <- length(ordered)
  if (n <= max_trials) {
    return(ordered)
  }
  n_first <- ceiling(max_trials / 2)
  rest <- ordered[-seq_len(n_first)]
  sampled <- rest[sample.int(length(rest), max_trials - n_first)]
  c(ordered[seq_len(n_first)], sampled)
}

#' Number of trials of each kind of move
#'
#' Resolves the `max_trials` option of `blvim_greedy_control()`: the default
#' `NULL` gives `p` trials, where `p` is the number of destinations, but at
#' least 20 and at most 100. All the kills and all the reactivations (at most
#' `p` candidates each) are therefore tried for up to 100 destinations, and
#' at least 20 swaps (whose number of candidates can exceed `p`) on small
#' problems.
#'
#' @param max_trials the `max_trials` option of `blvim_greedy_control()`:
#'   `NULL` or a positive integer
#' @param p the number of destinations
#' @returns the maximum number of trials of each kind of move, a positive
#'   integer: `max_trials` itself when it is not `NULL`
#' @noRd
greedy_max_trials <- function(max_trials, p) {
  if (is.null(max_trials)) {
    as.integer(max(20, min(p, 100)))
  } else {
    max_trials
  }
}

#' Ascent of the potential with the settings of the search
#'
#' Runs an ascent of the potential from `Z` at `beta` with `one_blvim()`,
#' with the settings of the search (algorithm, convergence parameters and
#' control).
#'
#' @param setup the settings of the greedy search of one value of `alpha` (see
#'   `greedy_setup()`)
#' @param beta the inverse cost scale parameter
#' @param Z a vector of starting attractivenesses (one value per destination)
#' @param first_step `NULL` or the `first_step` parameter of the gradient
#'   ascent (see `blvim_gradient_control()`), which replaces the one of the
#'   `control` of the search for this ascent
#' @returns a list describing the run, with components `pre` (the result of
#'   `one_blvim()`, without the flows, see `greedy_sim()`), `Z` (the final
#'   attractivenesses), `initial_Z` (the
#'   starting point `Z`), `U` (the final rescaled attractivenesses
#'   `U_j = kappa_j Z_j / sum_k kappa_k Z_k`) and `potential` (the final
#'   potential, computed by the solver)
#' @noRd
greedy_ascent <- function(setup, beta, Z, first_step = NULL) {
  control <- setup$control
  if (!is.null(first_step)) {
    control$first_step <- first_step
  }
  pre <- one_blvim(
    setup$costs, setup$X, setup$alpha, beta, Z, setup$kappa,
    setup$epsilon, setup$iter_max, setup$precision, setup$algorithm,
    control, setup$with_kappa, setup$active_tolerance,
    return_flows = FALSE
  )
  greedy_run(setup, beta, pre, Z)
}

#' Run of the greedy search from the result of an ascent
#'
#' @param setup the settings of the greedy search (see `greedy_setup()`)
#' @param beta the inverse cost scale parameter
#' @param pre the result of `one_blvim()`
#' @param Z the starting point of the ascent
#' @returns a list describing the run, as `greedy_ascent()`
#' @noRd
greedy_run <- function(setup, beta, pre, Z) {
  z_final <- pre$Z[, 1]
  list(
    pre = pre,
    Z = z_final,
    initial_Z = Z,
    U = rescaled_attractiveness(z_final, setup$kappa),
    potential = pre$potential
  )
}

#' Attractivenesses of a configuration of the rescaled attractivenesses
#'
#' Computes the attractivenesses `Z` of a configuration of the rescaled
#' attractivenesses `U`: `U` is normalised to sum to one, then
#' `Z_j = U_j sum_i X_i / kappa_j`, so that `sum_j kappa_j Z_j = sum_i X_i`.
#'
#' @param setup the settings of the greedy search (see `greedy_setup()`), of
#'   which `X` and `kappa` are used
#' @param U a vector of non negative rescaled attractivenesses (one value per
#'   destination), not necessarily summing to one
#' @returns a numeric vector of attractivenesses, one per destination
#' @noRd
greedy_z <- function(setup, U) {
  U / sum(U) * sum(setup$X) / setup$kappa
}

#' Runs of one model of the greedy search
#'
#' Creates the empty runs of one model of the greedy search: the ascents
#' recorded for the model and the index of the current best one. The functions
#' of the search (`greedy_add_run()`, `greedy_try_moves()`,
#' `greedy_local_search()`, ...) return updated copies of these runs.
#'
#' @returns a list with components `runs`, the list of the recorded runs
#'   (initially empty, see `greedy_add_run()`), and `best`, the index of the
#'   current best run in `runs` (initially `NA_integer_`)
#' @noRd
greedy_runs <- function() {
  list(runs = list(), best = NA_integer_)
}

#' Add a run to the runs of a model
#'
#' @param model_runs the runs of the model (see `greedy_runs()`)
#' @param run an ascent, as returned by `greedy_ascent()`
#' @param move the kind of move of the ascent (`"large beta"`, `"start"`,
#'   `"warm start"`, `"kill"`, `"activate"`, `"swap"`, `"random"` or
#'   `"neighbour"`)
#' @param destinations the destinations concerned by the move, as a character
#'   string, or `NA_character_`
#' @param accepted whether the move is accepted
#' @returns the runs of the model with `run` added at the end (its index is
#'   the new length of `model_runs$runs`); the best run is not changed
#' @noRd
greedy_add_run <- function(model_runs, run, move, destinations,
                           accepted = FALSE) {
  run$move <- move
  run$destinations <- destinations
  run$accepted <- accepted
  model_runs$runs[[length(model_runs$runs) + 1L]] <- run
  model_runs
}

#' Drop the histories of the runs of a model but the best one
#'
#' The logs of the greedy search use only the scalar results of the runs:
#' unless all the runs are kept as models, the iteration histories (when they
#' are recorded) of the runs other than the best one are dropped as soon as
#' the runs of a model are stored, so that the memory used does not grow with
#' the number of models times the number of ascents per model. The runs never
#' carry their flows (see `greedy_sim()`).
#'
#' @param model_runs the runs of the model (see `greedy_runs()`)
#' @param keep_runs if `TRUE`, the runs are kept as models (see
#'   `greedy_sim()`) and nothing is dropped
#' @returns `model_runs`, compacted
#' @noRd
greedy_compact_runs <- function(model_runs, keep_runs) {
  if (keep_runs) {
    return(model_runs)
  }
  for (k in seq_along(model_runs$runs)) {
    if (!isTRUE(k == model_runs$best)) {
      model_runs$runs[[k]]$pre$history <- NULL
      model_runs$runs[[k]]$pre$diagnostic$history <- NULL
    }
  }
  model_runs
}

#' Potential of a run of a model
#'
#' @param model_runs the runs of the model (see `greedy_runs()`)
#' @param index the index of the run in `model_runs$runs`
#' @returns the final potential of the run
#' @noRd
greedy_potential_of <- function(model_runs, index) {
  model_runs$runs[[index]]$potential
}

#' Best run of a model
#'
#' @param model_runs the runs of the model (see `greedy_runs()`), with at
#'   least one run
#' @returns the current best run of the model
#' @noRd
greedy_best_run <- function(model_runs) {
  model_runs$runs[[model_runs$best]]
}

#' Acceptance threshold of a move
#'
#' Computes the minimal increase of the potential for a move to be accepted:
#' the `tolerance` of the search, relative to
#' `max(1, sum_i X_i, |potential|)`.
#'
#' @param setup the settings of the greedy search (see `greedy_setup()`), of
#'   which `tolerance` and `X` are used
#' @param potential the potential of the current maximum
#' @returns the minimal increase of the potential, a non negative number
#' @noRd
greedy_threshold <- function(setup, potential) {
  setup$tolerance * max(1, sum(setup$X), abs(potential))
}

#' Weight of a reactivated destination
#'
#' @param activation_weight the `activation_weight` option of
#'   `blvim_greedy_control()`: `"min"` or a number in (0, 1)
#' @param active_U the rescaled attractivenesses of the active destinations of
#'   the current maximum (at least one value)
#' @returns the weight `w` of the reactivation `(1 - w) U + w e_j`: the
#'   number itself, or for `"min"` the smallest value of `active_U`, at most
#'   1/2 (a single active destination has `U = 1`)
#' @noRd
greedy_activation_weight <- function(activation_weight, active_U) {
  if (identical(activation_weight, "min")) {
    min(min(active_U), 0.5)
  } else {
    activation_weight
  }
}

#' Trial moves of one kind from the current maximum
#'
#' Tries the moves of one kind from the current maximum (the best run of
#' `model_runs`) and returns the index of the first improving run (`first =
#' TRUE`) or of the best improving run (`first = FALSE`), or `NA`. Each
#' move restarts the ascent from a modified configuration of the rescaled
#' attractivenesses `U` of the current maximum (see `blvim_greedy_control()`),
#' the candidates being limited by `greedy_candidates()`. A destination is
#' active when `U_j > active_tolerance` (see `active_destinations()`), with the
#' `active_tolerance` of the settings. Each ascent is added to the runs of
#' the model, without being marked as accepted. A run improves the potential
#' when its potential exceeds the current one by more than
#' `greedy_threshold()`: with `first = TRUE`, the first improving run ends the
#' trials; with `first = FALSE`, all the moves are tried.
#'
#' @param setup the settings of the greedy search of one value of `alpha` (see
#'   `greedy_setup()`)
#' @param beta the inverse cost scale parameter of the model
#' @param model_runs the runs of the model (see `greedy_runs()`), whose best
#'   run is the current maximum
#' @param kind the kind of moves: `"kill"`, `"activate"` or `"swap"`
#' @param first whether to stop at the first improving run
#' @returns a list with components `model_runs`, the runs of the model with
#'   the trial runs added (its best run is not changed), and `improved`, the
#'   index in `model_runs$runs` of the first (or best) improving run, or
#'   `NA_integer_` if no move improves the potential or no move of this kind
#'   is possible (no kill with fewer than two active destinations, no
#'   reactivation or swap without inactive destination)
#' @noRd
greedy_try_moves <- function(setup, beta, model_runs, kind, first = TRUE) {
  none <- list(model_runs = model_runs, improved = NA_integer_)
  current <- greedy_best_run(model_runs)
  U <- current$U
  is_active <- active_destinations(U, setup$active_tolerance)
  active <- which(is_active)
  inactive <- which(!is_active)
  options <- setup$greedy
  max_trials <- greedy_max_trials(options$max_trials, length(U))
  if (kind == "kill") {
    if (length(active) < 2) {
      return(none)
    }
    moves <- greedy_candidates(active[order(U[active])], max_trials)
    starts <- lapply(moves, function(j) {
      V <- U
      V[j] <- 0
      V
    })
    labels <- as.character(moves)
  } else {
    if (length(inactive) == 0) {
      return(none)
    }
    scores <- greedy_activation_scores(
      setup$costs, setup$X, setup$alpha, beta, current$Z, setup$kappa
    )
    inactive <- inactive[order(scores[inactive], decreasing = TRUE)]
    if (kind == "activate") {
      moves <- greedy_candidates(inactive, max_trials)
      w <- greedy_activation_weight(options$activation_weight, U[active])
      starts <- lapply(moves, function(j) {
        V <- (1 - w) * U
        V[j] <- V[j] + w
        V
      })
      labels <- as.character(moves)
    } else {
      ## swaps: a destination is moved to a close one first (in terms of
      ## costs from the origins), then the inactive destinations with the
      ## largest scores first
      pairs <- expand.grid(i = active, j = inactive)
      proximity <- setup$destination_distances[cbind(pairs$i, pairs$j)]
      rank_j <- match(pairs$j, inactive)
      pairs <- pairs[order(proximity, rank_j), , drop = FALSE]
      chosen <- greedy_candidates(seq_len(nrow(pairs)), max_trials)
      from <- pairs$i[chosen]
      to <- pairs$j[chosen]
      starts <- Map(function(i, j) {
        V <- U
        V[j] <- U[i]
        V[i] <- 0
        V
      }, from, to)
      labels <- paste(from, "->", to)
    }
  }
  ## a short first step for the reactivations only (see
  ## blvim_greedy_control())
  first_step <- if (kind == "activate") options$activation_first_step
  threshold <- greedy_threshold(setup, current$potential)
  improved <- NA_integer_
  best_potential <- current$potential + threshold
  for (k in seq_along(starts)) {
    run <- greedy_ascent(setup, beta, greedy_z(setup, starts[[k]]),
      first_step = first_step
    )
    model_runs <- greedy_add_run(model_runs, run, kind, labels[k])
    if (run$potential > best_potential) {
      improved <- length(model_runs$runs)
      best_potential <- run$potential
      if (first) {
        break
      }
    }
  }
  list(model_runs = model_runs, improved = improved)
}

#' Local search from the best run of a model
#'
#' Runs the local search from the best run of `model_runs`: at each round, the
#' kills and the reactivations are tried with `greedy_try_moves()`, then the
#' swaps when neither improves the potential (if the `swaps` option is
#' `TRUE`). With the `improvement` option `"first"`, the moves are tried in
#' the direction of the last accepted move first, and the first improving run
#' is accepted; with `"best"`, all the kills and reactivations are tried and
#' the best improving run is accepted (the best swap when none improves). The
#' accepted run is marked as such and becomes the best run of the model. The
#' search stops when no
#' move improves the potential or after `max_moves` accepted moves (see
#' `blvim_greedy_control()`).
#'
#' @param setup the settings of the greedy search of one value of `alpha` (see
#'   `greedy_setup()`)
#' @param beta the inverse cost scale parameter of the model
#' @param model_runs the runs of the model (see `greedy_runs()`)
#' @returns the runs of the model, with the trial runs added and the best run
#'   updated
#' @noRd
greedy_local_search <- function(setup, beta, model_runs) {
  options <- setup$greedy
  first <- options$improvement == "first"
  directions <- c("kill", "activate")
  n_moves <- 0L
  while (n_moves < options$max_moves) {
    improved <- NA_integer_
    for (kind in directions) {
      trials <- greedy_try_moves(setup, beta, model_runs, kind, first)
      model_runs <- trials$model_runs
      candidate <- trials$improved
      if (!is.na(candidate) && is.na(improved)) {
        improved <- candidate
      } else if (!is.na(candidate)) {
        gain <- greedy_potential_of(model_runs, candidate) -
          greedy_potential_of(model_runs, improved)
        if (gain > 0) {
          improved <- candidate
        }
      }
      if (first && !is.na(improved)) {
        ## the same direction first at the next round
        directions <- c(kind, setdiff(directions, kind))
        break
      }
    }
    if (is.na(improved) && options$swaps) {
      trials <- greedy_try_moves(setup, beta, model_runs, "swap", first)
      model_runs <- trials$model_runs
      improved <- trials$improved
    }
    if (is.na(improved)) {
      break
    }
    model_runs$runs[[improved]]$accepted <- TRUE
    model_runs$best <- improved
    n_moves <- n_moves + 1L
  }
  model_runs
}

#' Random restarts from the best run of a model
#'
#' Runs the `random_restarts` random restarts of the iterated local search
#' (see `blvim_greedy_control()`): each restart is an ascent from a point
#' drawn by `sample_weighted_simplex()` on a random face of the simplex whose
#' number of active destinations is the one of the current maximum (the best
#' run of `model_runs`, with the `active_tolerance` of the settings) plus a
#' random integer between `-random_spread` and `random_spread`, limited to
#' `[1, p]`. A restart that improves the potential by more than
#' `greedy_threshold()` is accepted, becomes the best run and is followed by
#' `greedy_local_search()`. The restarts are recorded as runs with the move
#' `"random"` and their number of active destinations as `destinations`. No
#' random number is drawn when `random_restarts` is `0`.
#'
#' @param setup the settings of the greedy search of one value of `alpha` (see
#'   `greedy_setup()`)
#' @param beta the inverse cost scale parameter of the model
#' @param model_runs the runs of the model (see `greedy_runs()`)
#' @returns the runs of the model, with the restarts (and the runs of the
#'   following local searches) added and the best run updated
#' @noRd
greedy_random_restarts <- function(setup, beta, model_runs) {
  options <- setup$greedy
  p <- length(setup$kappa)
  offsets <- seq(-options$random_spread, options$random_spread)
  for (r in seq_len(options$random_restarts)) {
    current <- greedy_best_run(model_runs)
    n_active <- sum(active_destinations(current$U, setup$active_tolerance))
    size <- n_active + offsets[sample.int(length(offsets), 1L)]
    size <- min(max(size, 1L), p)
    start <- sample_weighted_simplex(setup$kappa,
      C = sum(setup$X), n = 1L, support_size = size
    )$Z[1, ]
    run <- greedy_ascent(setup, beta, start)
    threshold <- greedy_threshold(setup, current$potential)
    accepted <- run$potential > current$potential + threshold
    model_runs <- greedy_add_run(
      model_runs, run, "random", as.character(size), accepted
    )
    if (accepted) {
      model_runs$best <- length(model_runs$runs)
      model_runs <- greedy_local_search(setup, beta, model_runs)
    }
  }
  model_runs
}

#' Model of the greedy search with all its ascents as runs
#'
#' Builds the `sim_blvim` of one model of the greedy search, with all its
#' ascents as runs: the model is the one of the best run of `model_runs` and
#' its logs describe all the recorded runs, in their order. The ascents do
#' not build their flows: those of the model and of the kept runs are
#' computed from their attractivenesses by `we_oc()`.
#'
#' @param setup the settings of the greedy search of one value of `alpha` (see
#'   `greedy_setup()`)
#' @param beta the inverse cost scale parameter of the model
#' @param model_runs the runs of the model (see `greedy_runs()`)
#' @param keep_runs if `TRUE`, the models of all the runs are kept in the
#'   result as a `sim_list` (see `sim_runs()`)
#' @returns an object of class `sim_blvim` for the best run, whose logs (see
#'   `sim_logs()`) have one row per recorded run, with the columns of the logs
#'   of `blvim()` and the `move`, `destinations` and `accepted` columns of the
#'   greedy search
#' @noRd
greedy_sim <- function(setup, beta, model_runs, keep_runs) {
  runs <- model_runs$runs
  n <- length(runs)
  best <- model_runs$best
  field <- function(f, type) {
    vapply(runs, function(r) as.vector(f(r), mode = typeof(type)), type)
  }
  logs <- data.frame(
    run = seq_len(n),
    potential = field(function(r) r$potential, numeric(1)),
    iterations = field(function(r) r$pre$iter + 1L, integer(1)),
    converged = field(function(r) r$pre$converged, logical(1)),
    status = field(function(r) r$pre$diagnostic$status, character(1)),
    gap = field(function(r) r$pre$diagnostic$duality_gap, numeric(1)),
    evaluations = field(function(r) r$pre$diagnostic$eval, integer(1)),
    move = field(function(r) r$move, character(1)),
    destinations = field(function(r) r$destinations, character(1)),
    accepted = field(function(r) r$accepted, logical(1))
  )
  final_u <- do.call(rbind, lapply(runs, function(r) r$U))
  configuration_tolerance <- default_configuration_tolerance(setup$precision)
  logs <- cbind(
    logs,
    run_configurations(final_u, logs$potential,
      active_tolerance = setup$active_tolerance,
      configuration_tolerance = configuration_tolerance
    ),
    selected = seq_len(n) == best
  )
  all_sims <- NULL
  if (keep_runs) {
    all_sims <- sim_list(lapply(runs, function(r) {
      new_sim_blvim(
        we_oc(setup$costs, setup$X, setup$alpha, beta, r$Z), r$Z,
        setup$costs, setup$alpha, beta,
        setup$bipartite, setup$origin_data, setup$destination_data,
        iteration = r$pre$iter + 1L,
        converged = r$pre$converged,
        kappa = setup$kappa,
        algorithm = setup$algorithm,
        diagnostic = r$pre$diagnostic,
        logs = NULL,
        runs = NULL,
        initial_Z = r$initial_Z,
        active_tolerance = setup$active_tolerance
      )
    }), validate = FALSE)
  }
  pre <- runs[[best]]$pre
  new_sim_blvim(
    we_oc(setup$costs, setup$X, setup$alpha, beta, runs[[best]]$Z),
    runs[[best]]$Z, setup$costs, setup$alpha, beta,
    setup$bipartite, setup$origin_data, setup$destination_data,
    iteration = pre$iter + 1L,
    converged = pre$converged,
    kappa = setup$kappa,
    algorithm = setup$algorithm,
    diagnostic = pre$diagnostic,
    logs = logs,
    runs = all_sims,
    initial_Z = runs[[best]]$initial_Z,
    final_U = final_u,
    configuration_tolerance = configuration_tolerance,
    active_tolerance = setup$active_tolerance
  )
}

#' Distances between the destinations in terms of costs
#'
#' Computes the mean absolute difference between the costs of the
#' destinations from the origins: the distance between destinations `j` and
#' `k` is the mean of `|c_ij - c_ik|` over the origins `i`. Infinite costs are
#' ignored (the mean is over the origins with finite costs to both
#' destinations), and a pair without common finite cost is at an infinite
#' distance.
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination
#' @returns a symmetric square matrix of distances, with one row and one
#'   column per destination
#' @noRd
greedy_destination_distances <- function(costs) {
  finite <- is.finite(costs)
  values <- ifelse(finite, costs, 0)
  p <- ncol(costs)
  distances <- matrix(Inf, p, p)
  for (j in seq_len(p)) {
    common <- finite & finite[, j]
    n_common <- colSums(common)
    total <- colSums(abs(values - values[, j]) * common)
    distances[, j] <- ifelse(n_common > 0, total / n_common, Inf)
  }
  distances
}

#' Large beta configuration
#'
#' Computes the large `beta` configuration, in which each origin sends its
#' production to its cheapest destination: the attractiveness of a
#' destination is the production it receives, divided by its conversion
#' factor. When several destinations share the smallest cost of an origin (up
#' to a relative tolerance of `sqrt(.Machine$double.eps)`), its production is
#' split equally between them: this is the limit of the flows when `beta`
#' tends to infinity with equal attractivenesses, and the configuration does
#' not depend on the order of the destinations (sending the production to the
#' first one could leave the others at zero, from which the ascents cannot
#' reactivate them for \eqn{\alpha > 1}).
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param kappa a vector of conversion factors between attractivenesses and
#'   incoming flows (one value per destination)
#' @returns a numeric vector of attractivenesses, one per destination (zero
#'   for a destination that is the cheapest of no origin)
#' @noRd
greedy_large_beta_z <- function(costs, X, kappa) {
  cheapest <- apply(costs, 1, min)
  tied <- costs <= cheapest + sqrt(.Machine$double.eps) * abs(cheapest)
  ## row i of tied * share is X_i / (number of cheapest destinations of i)
  ## on the cheapest destinations of i
  share <- X / rowSums(tied)
  as.vector(colSums(tied * share)) / kappa
}

#' Whether the potential has local maxima for the local search
#'
#' The local search of the greedy search is only used when the potential has
#' local maxima, i.e. for `alpha > 1`: for `alpha <= 1`, the potential is
#' concave and all its local maxima are global (and the Newton method, used
#' for `alpha < 1`, reaches the unique maximum).
#'
#' @param alpha the return to scale parameter (a single value)
#' @param algorithm the algorithm, resolved by `resolve_algorithm()`
#' @returns `TRUE` when the local search is used, `FALSE` otherwise
#' @noRd
greedy_with_moves <- function(alpha, algorithm) {
  alpha > 1 && algorithm != "newton"
}

#' Whether the greedy search of a grid uses the local search
#'
#' @param alphas a vector of return to scale parameters
#' @param algorithm the algorithm given to `grid_blvim()`, before its
#'   resolution by `resolve_algorithm()`
#' @returns `TRUE` when the search of at least one value of `alpha` uses the
#'   local search (see `greedy_with_moves()`), `FALSE` otherwise
#' @noRd
greedy_moves_used <- function(alphas, algorithm) {
  any(vapply(alphas, function(alpha) {
    greedy_with_moves(alpha, resolve_algorithm(algorithm, alpha))
  }, logical(1)))
}

#' Whether the greedy search of a grid uses swaps
#'
#' The swaps of the local search (see `greedy_try_moves()`) need the
#' distances between the destinations (see `greedy_destination_distances()`):
#' they are tried when the `swaps` option is `TRUE`, for the values of
#' `alpha` with local maxima (see `greedy_moves_used()`).
#'
#' @param alphas a vector of return to scale parameters
#' @param algorithm the algorithm given to `grid_blvim()`, before its
#'   resolution by `resolve_algorithm()`
#' @param greedy the options of the search, created by
#'   `blvim_greedy_control()`
#' @returns `TRUE` when the search of at least one value of `alpha` may use
#'   swaps, `FALSE` otherwise
#' @noRd
greedy_uses_swaps <- function(alphas, algorithm, greedy) {
  greedy$swaps && greedy_moves_used(alphas, algorithm)
}

#' Settings of the greedy search of one value of alpha
#'
#' Collects the data of the model and the parameters of the ascents used by
#' the functions of the greedy search (`greedy_ascent()`,
#' `greedy_try_moves()`, `greedy_local_search()`, ...), for one value of
#' `alpha`. Used by `greedy_alpha()` and by the local search of `blvim()`
#' (see `blvim_local_search()`).
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param alpha the return to scale parameter (a single value)
#' @param kappa the conversion factors, as given by the user (a scalar or one
#'   value per destination): only used to tell whether there are real
#'   conversion factors (`kappa` different from 1)
#' @param all_kappa the conversion factors, one value per destination
#' @param bipartite whether the origin and destination locations are distinct
#' @param origin_data,destination_data the data about the origin and
#'   destination locations, as in `grid_blvim()`
#' @param epsilon,iter_max,precision,control the parameters of the ascents, as
#'   in `grid_blvim()`
#' @param algorithm the algorithm, resolved for `alpha` by
#'   `resolve_algorithm()`
#' @param greedy the options of the search, created by
#'   `blvim_greedy_control()`
#' @param active_tolerance the threshold on the rescaled attractivenesses of
#'   the active destinations, as in `grid_blvim()`
#' @param keep_runs if `TRUE`, the runs will be kept as models (see
#'   `greedy_sim()`)
#' @param destination_distances `NULL` or the distances between the
#'   destinations computed by `greedy_destination_distances()`, used by the
#'   swaps: when `NULL`, they are computed if the search uses swaps (the
#'   `swaps` option, with local maxima)
#' @returns a list with the data of the model, the parameters of the ascents,
#'   the options `greedy`, the `active_tolerance`, `keep_runs`, the
#'   `destination_distances` (`NULL` without swaps),
#'   `with_moves`, whether the local search is used (see
#'   `greedy_with_moves()`), and the acceptance `tolerance`, by default ten
#'   times `precision`
#' @noRd
greedy_setup <- function(costs, X, alpha, kappa, all_kappa, bipartite,
                         origin_data, destination_data, epsilon, iter_max,
                         precision, algorithm, control, greedy,
                         active_tolerance, keep_runs,
                         destination_distances = NULL) {
  with_moves <- greedy_with_moves(alpha, algorithm)
  if (is.null(destination_distances) && with_moves && greedy$swaps) {
    destination_distances <- greedy_destination_distances(costs)
  }
  list(
    costs = costs, X = X, alpha = alpha, kappa = all_kappa,
    with_kappa = !isTRUE(kappa == 1), bipartite = bipartite,
    origin_data = origin_data, destination_data = destination_data,
    epsilon = epsilon, iter_max = iter_max, precision = precision,
    algorithm = algorithm, control = control, greedy = greedy,
    active_tolerance = active_tolerance, keep_runs = keep_runs,
    destination_distances = destination_distances,
    with_moves = with_moves,
    tolerance = if (is.null(greedy$tolerance)) {
      10 * precision
    } else {
      greedy$tolerance
    }
  )
}

#' Local search and random restarts from the best run of a model
#'
#' Improves the best run of a model with `greedy_local_search()` followed by
#' `greedy_random_restarts()`, when the potential has local maxima (the
#' `with_moves` component of the settings).
#'
#' @param setup the settings of the greedy search (see `greedy_setup()`)
#' @param beta the inverse cost scale parameter of the model
#' @param model_runs the runs of the model (see `greedy_runs()`), with at
#'   least one run
#' @returns the runs of the model, with the runs of the search added and the
#'   best run updated (unchanged without local maxima)
#' @noRd
greedy_improve <- function(setup, beta, model_runs) {
  if (!setup$with_moves) {
    return(model_runs)
  }
  model_runs <- greedy_local_search(setup, beta, model_runs)
  greedy_random_restarts(setup, beta, model_runs)
}

#' Greedy search for one alpha
#'
#' Runs the greedy search for one `alpha` over the betas, in decreasing order
#' (see the Greedy search section of `grid_blvim()`): at the largest `beta`,
#' the ascents start from the large `beta` configuration
#' (`greedy_large_beta_z()`) and from the starting points of `Z`, or, with the
#' Newton method (`alpha < 1`), only from the first starting point of `Z`
#' (with a message of class `blvim_single_start` when `Z` has several); at
#' each smaller `beta`, from the maximum found at the previous `beta`. When the
#' potential has local maxima (`alpha > 1`), the best maximum of each `beta`
#' is improved by `greedy_improve()` (local search followed by random
#' restarts). Returns the settings of the search and the runs of the models in
#' the order of `betas`.
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param alpha the return to scale parameter (a single value)
#' @param betas a vector of inverse cost scale parameters
#' @param Z the starting points of the largest `beta`, as the `Z` argument of
#'   `grid_blvim()` (see `resolve_greedy_starts()`)
#' @param kappa the conversion factors between attractivenesses and incoming
#'   flows, as the `kappa` argument of `grid_blvim()` (a scalar or one value
#'   per destination)
#' @param bipartite whether the origin and destination locations are distinct
#' @param origin_data,destination_data the data about the origin and
#'   destination locations, as in `grid_blvim()`
#' @param epsilon,iter_max,precision,control the parameters of the ascents, as
#'   in `grid_blvim()`
#' @param algorithm the algorithm given to `grid_blvim()`, resolved for
#'   `alpha` by `resolve_algorithm()`
#' @param greedy the options of the search, created by
#'   `blvim_greedy_control()`
#' @param active_tolerance the threshold on the rescaled attractivenesses of
#'   the active destinations, as in `grid_blvim()`
#' @param progress_update a function without argument, called after the
#'   search of each `beta` (to update a progress bar)
#' @param keep_runs if `TRUE`, the runs will be kept as models (see
#'   `greedy_sim()`): their histories are kept (see `greedy_compact_runs()`)
#' @param destination_distances `NULL` or the distances between the
#'   destinations used by the swaps, as in `greedy_setup()`
#' @returns a list with components `setup`, the settings of the search (see
#'   `greedy_setup()`, with the resolved `algorithm`), and `model_runs`, the
#'   list of the runs of the models (see `greedy_runs()`) in the order of
#'   `betas`
#' @noRd
greedy_alpha <- function(costs, X, alpha, betas, Z, kappa, bipartite,
                         origin_data, destination_data, epsilon, iter_max,
                         precision, algorithm, control, greedy,
                         active_tolerance,
                         progress_update = no_progress,
                         keep_runs = FALSE,
                         destination_distances = NULL) {
  context <- blvim_context(costs, X, alpha, max(betas), kappa, bipartite)
  all_kappa <- context$kappa
  setup <- greedy_alpha_setup(
    costs, X, alpha, betas, kappa, bipartite, origin_data, destination_data,
    epsilon, iter_max, precision, algorithm, control, greedy,
    active_tolerance, keep_runs, destination_distances
  )
  algorithm <- setup$algorithm
  all_runs <- vector(mode = "list", length = length(betas))
  previous <- NULL
  for (k in order(betas, decreasing = TRUE)) {
    beta <- betas[k]
    model_runs <- greedy_runs()
    if (is.null(previous)) {
      ## largest beta: large beta configuration and starting points of Z
      starts <- resolve_greedy_starts(Z, X, kappa, bipartite, context)
      if (algorithm == "newton") {
        ## unique maximum, reached from any starting point (as in blvim())
        if (nrow(starts) > 1) {
          signal_single_start(alpha, nrow(starts))
        }
        runs <- list(list(Z = starts[1, ], move = "start"))
      } else {
        seed <- greedy_large_beta_z(costs, X, all_kappa)
        runs <- c(
          list(list(Z = seed, move = "large beta")),
          lapply(seq_len(nrow(starts)), function(r) {
            list(Z = starts[r, ], move = "start")
          })
        )
      }
    } else {
      runs <- list(list(Z = previous, move = "warm start"))
    }
    for (r in runs) {
      run <- greedy_ascent(setup, beta, r$Z)
      better <- is.na(model_runs$best) ||
        run$potential > greedy_best_run(model_runs)$potential
      model_runs <- greedy_add_run(model_runs, run, r$move, NA_character_)
      if (better) {
        model_runs$best <- length(model_runs$runs)
      }
    }
    model_runs <- greedy_improve(setup, beta, model_runs)
    all_runs[[k]] <- greedy_compact_runs(model_runs, setup$keep_runs)
    previous <- greedy_best_run(model_runs)$Z
    progress_update()
  }
  list(setup = setup, model_runs = all_runs)
}

#' Settings of the greedy search of one value of alpha of a grid
#'
#' Calls `greedy_setup()` with the conversion factors of the model and the
#' algorithm resolved for `alpha`. Used by `greedy_alpha()` and by
#' `greedy_grid()`, which rebuilds the settings of each value of `alpha`
#' rather than receiving them from the parallel workers.
#'
#' @inheritParams greedy_alpha
#' @returns the settings of the search, see `greedy_setup()`
#' @noRd
greedy_alpha_setup <- function(costs, X, alpha, betas, kappa, bipartite,
                               origin_data, destination_data, epsilon,
                               iter_max, precision, algorithm, control,
                               greedy, active_tolerance, keep_runs,
                               destination_distances = NULL) {
  context <- blvim_context(costs, X, alpha, max(betas), kappa, bipartite)
  greedy_setup(
    costs, X, alpha, kappa, context$kappa, bipartite, origin_data,
    destination_data, epsilon, iter_max, precision,
    resolve_algorithm(algorithm, alpha), control, greedy, active_tolerance,
    keep_runs, destination_distances
  )
}

#' Neighbours of a model on the grid
#'
#' @param k the index of the model, a row of
#'   `expand.grid(alpha = alphas, beta = betas)`
#' @param n_alphas,n_betas the numbers of values of `alpha` and `beta`
#' @returns the indices of the models of the previous and next `alpha` and of
#'   the previous and next `beta`, when they exist
#' @noRd
greedy_grid_neighbours <- function(k, n_alphas, n_betas) {
  a <- (k - 1L) %% n_alphas + 1L
  b <- (k - 1L) %/% n_alphas + 1L
  c(
    if (a > 1L) k - 1L,
    if (a < n_alphas) k + 1L,
    if (b > 1L) k - n_alphas,
    if (b < n_betas) k + n_alphas
  )
}

#' Neighbour restarts on the grid
#'
#' Restarts each model (with local maxima) from the current maxima of its
#' neighbours on the grid (previous and next `alpha`, previous and next
#' `beta`) that changed during the previous pass (all the neighbours for the
#' first pass). An improving restart (by more than `greedy_threshold()`) is
#' followed by a local search. The passes stop when no model changes. Within
#' a pass, a model is restarted from the current maxima of its neighbours,
#' including the improvements of the same pass. `all_runs` is indexed by the
#' rows of `params` in `grid_blvim()` (`alpha` varies first), `setups` by the
#' index of `alpha`.
#'
#' @param setups the list of the settings of the search of each value of
#'   `alpha` (see `greedy_alpha()`), in the order of the alphas
#' @param betas the vector of the inverse cost scale parameters of the grid
#' @param all_runs the list of the runs of the models (see `greedy_runs()`),
#'   in the order of the rows of `expand.grid(alpha = alphas, beta = betas)`
#' @param progress the progress reporter of the calculation (see
#'   `grid_progress()`): the restarts are the second phase of the greedy
#'   search, shown with `passes()`; the steps of a pass are the models
#'   restarted during the pass
#' @returns `all_runs`, with the restarts added to the runs of the models and
#'   their best runs updated
#' @noRd
greedy_neighbour_restarts <- function(setups, betas, all_runs,
                                      progress = no_grid_progress()) {
  n_alphas <- length(setups)
  n_models <- length(all_runs)
  neighbours <- lapply(
    seq_len(n_models), greedy_grid_neighbours, n_alphas, length(betas)
  )
  with_moves <- vapply(seq_len(n_models), function(k) {
    setups[[(k - 1L) %% n_alphas + 1L]]$with_moves
  }, logical(1))
  progress$passes("Phase 2/2: neighbour restarts", function(start_pass) {
    changed <- rep(TRUE, n_models)
    pass <- 0L
    repeat {
      ## the models of the pass: with local maxima and a neighbour that
      ## changed during the previous pass
      restarted <- which(with_moves & vapply(neighbours, function(l) {
        any(changed[l])
      }, logical(1)))
      if (length(restarted) == 0L) {
        break
      }
      pass <- pass + 1L
      progress_update <- start_pass(pass, length(restarted))
      new_changed <- rep(FALSE, n_models)
      for (k in restarted) {
        setup <- setups[[(k - 1L) %% n_alphas + 1L]]
        beta <- betas[(k - 1L) %/% n_alphas + 1L]
        model_runs <- all_runs[[k]]
        for (l in neighbours[[k]][changed[neighbours[[k]]]]) {
          current <- greedy_best_run(model_runs)
          start <- greedy_best_run(all_runs[[l]])$Z
          run <- greedy_ascent(setup, beta, start)
          threshold <- greedy_threshold(setup, current$potential)
          accepted <- run$potential > current$potential + threshold
          model_runs <- greedy_add_run(
            model_runs, run, "neighbour", NA_character_, accepted
          )
          if (accepted) {
            model_runs$best <- length(model_runs$runs)
            model_runs <- greedy_local_search(setup, beta, model_runs)
            new_changed[k] <- TRUE
          }
        }
        all_runs[[k]] <- greedy_compact_runs(model_runs, setup$keep_runs)
        progress_update()
      }
      changed <- new_changed
    }
    all_runs
  })
}

#' Greedy search on the grid of parameters
#'
#' Runs the greedy search on the grid of parameters: `greedy_alpha()` for each
#' value of `alpha` (in parallel when a parallel plan is set, see
#' `blvim_lapply()`), then `greedy_neighbour_restarts()` if the `neighbours`
#' option is `TRUE`. Returns the models in the order of
#' `expand.grid(alpha = alphas, beta = betas)`.
#'
#' The search of each `alpha` draws its random numbers from its own stream
#' (see `rng_streams()`), and so do the neighbour restarts, with one more
#' stream, so that the results do not depend on the plan: the streams are
#' drawn before the parallel calculation, whose backend may use the
#' generator of the session (future.batchtools draws the seed of each of its
#' registries from it). The generator of the session is advanced by one draw.
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param alphas a vector of return to scale parameters
#' @param betas a vector of inverse cost scale parameters
#' @param Z the starting points of the largest `beta`, as the `Z` argument of
#'   `grid_blvim()` (see `resolve_greedy_starts()`)
#' @param kappa the conversion factors between attractivenesses and incoming
#'   flows, as the `kappa` argument of `grid_blvim()`
#' @param bipartite whether the origin and destination locations are distinct
#' @param origin_data,destination_data the data about the origin and
#'   destination locations, as in `grid_blvim()`
#' @param epsilon,iter_max,precision,algorithm,control the parameters of the
#'   ascents, as in `grid_blvim()`
#' @param greedy the options of the search, created by
#'   `blvim_greedy_control()`
#' @param keep_runs if `TRUE`, the models of all the runs are kept in each
#'   model (see `greedy_sim()`)
#' @param active_tolerance the threshold on the rescaled attractivenesses of
#'   the active destinations, as in `grid_blvim()`
#' @param progress the progress reporter of the calculation (see
#'   `grid_progress()`): the calculation of the models (the sweeps over
#'   `beta`) is its first phase, followed by the neighbour restarts when
#'   there are some (see `greedy_moves_used()`)
#' @param parallel whether to search the values of `alpha` in parallel, by
#'   default when a parallel plan is set (see `parallel_plan()`)
#' @returns a list with components `value`, a list of objects of class
#'   `sim_blvim` (see `greedy_sim()`), one per model, in the order of
#'   `expand.grid(alpha = alphas, beta = betas)`, and `single_starts`, the
#'   values of `alpha` of the models computed from their first starting point
#'   only (see `with_grid_conditions()`)
#' @noRd
greedy_grid <- function(costs, X, alphas, betas, Z, kappa, bipartite,
                        origin_data, destination_data, epsilon, iter_max,
                        precision, algorithm, control, greedy, keep_runs,
                        active_tolerance,
                        progress = no_grid_progress(),
                        parallel = parallel_plan()) {
  ## the distances between the destinations of the swaps, computed once for
  ## all the alphas
  destination_distances <- if (greedy_uses_swaps(alphas, algorithm, greedy)) {
    greedy_destination_distances(costs)
  }
  ## one stream per alpha, then one for the neighbour restarts
  streams <- rng_streams(length(alphas) + 1L)
  items <- Map(
    function(alpha, stream) list(alpha = alpha, stream = stream),
    alphas, streams[seq_along(alphas)]
  )
  ## the neighbour restarts follow, as a second phase, when some models have
  ## local maxima and neighbours on the grid
  with_restarts <- greedy$neighbours && length(alphas) * length(betas) > 1L &&
    greedy_moves_used(alphas, algorithm)
  searches <- progress$phase(
    length(alphas) * length(betas),
    if (with_restarts) "Phase 1/2: computing models" else "Computing models",
    function(progress_update) {
      task <- greedy_alpha_task(
        costs, X, betas, Z, kappa, bipartite, origin_data, destination_data,
        epsilon, iter_max, precision, algorithm, control, greedy,
        active_tolerance, keep_runs, destination_distances, progress_update
      )
      blvim_lapply(items, task, parallel = parallel)
    }
  )
  ## the settings of the searches are not sent back by the workers
  setups <- lapply(alphas, function(alpha) {
    greedy_alpha_setup(
      costs, X, alpha, betas, kappa, bipartite, origin_data,
      destination_data, epsilon, iter_max, precision, algorithm, control,
      greedy, active_tolerance, keep_runs, destination_distances
    )
  })
  all_runs <- vector(mode = "list", length = length(alphas) * length(betas))
  for (a in seq_along(alphas)) {
    ## rows of params for this alpha, in the order of betas
    all_runs[a + (seq_along(betas) - 1L) * length(alphas)] <-
      searches[[a]]$value
  }
  single_starts <- as.numeric(
    unlist(lapply(searches, `[[`, "single_starts"))
  )
  rm(searches)
  if (greedy$neighbours) {
    all_runs <- with_rng_stream(streams[[length(alphas) + 1L]], function() {
      greedy_neighbour_restarts(setups, betas, all_runs, progress)
    })
  }
  models <- lapply(seq_along(all_runs), function(k) {
    a <- (k - 1L) %% length(alphas) + 1L
    b <- (k - 1L) %/% length(alphas) + 1L
    greedy_sim(setups[[a]], betas[b], all_runs[[k]], keep_runs)
  })
  list(value = models, single_starts = single_starts)
}

#' Greedy search of one value of alpha
#'
#' Returns the function that runs `greedy_alpha()` for one value of `alpha`,
#' created in this function so that its environment contains only the data
#' of the calculation (it is sent to the parallel workers, see
#' `blvim_lapply()`).
#'
#' @inheritParams greedy_grid
#' @param destination_distances `NULL` or the distances between the
#'   destinations used by the swaps, as in `greedy_setup()`
#' @param progress_update a function without argument, called after the
#'   search of each `beta` (see `grid_progress()`)
#' @returns a function of a list with components `alpha` and `stream` (the
#'   random stream of the search, see `rng_streams()`), which returns a list
#'   with components `value`, the runs of the models (the `model_runs`
#'   component of the result of `greedy_alpha()`, without its settings, which
#'   `greedy_grid()` rebuilds), and `single_starts` (see
#'   `with_grid_conditions()`)
#' @noRd
greedy_alpha_task <- function(costs, X, betas, Z, kappa, bipartite,
                              origin_data, destination_data, epsilon,
                              iter_max, precision, algorithm, control,
                              greedy, active_tolerance, keep_runs,
                              destination_distances,
                              progress_update = no_progress) {
  force_arguments()
  function(item) {
    with_rng_stream(item$stream, function() {
      searched <- with_grid_conditions(greedy_alpha(
        costs, X, item$alpha, betas, Z, kappa, bipartite,
        origin_data, destination_data, epsilon, iter_max, precision,
        algorithm, control, greedy, active_tolerance, progress_update,
        keep_runs = keep_runs,
        destination_distances = destination_distances
      ))
      searched$value <- searched$value$model_runs
      searched
    })
  }
}

#' Starting points of the largest beta
#'
#' Returns the starting points of the largest `beta` of the greedy search as a
#' matrix (one row per start). When `Z` is `NULL`, the single starting point
#' is the automatic initialisation of `blvim()`: `sum_i X_i / (p kappa_j)`
#' in the bipartite case (where `p` is the number of destinations) and
#' `X_j / kappa_j` otherwise. Other values of `Z` are resolved by
#' `resolve_blvim_initialise()`.
#'
#' @param Z the starting points, as the `Z` argument of `grid_blvim()`:
#'   `NULL`, a numeric vector, a numeric matrix (one starting point per row)
#'   or a generator (a function or an object created by
#'   `blvim_initialise()`)
#' @param X a vector of origin productions
#' @param kappa the conversion factors, as the `kappa` argument of
#'   `grid_blvim()`; not used (the conversion factors are taken from
#'   `context`)
#' @param bipartite whether the origin and destination locations are distinct
#' @param context the model context given to the generators, as built by
#'   `blvim_context()`, whose `kappa` component has one conversion factor per
#'   destination
#' @returns a numeric matrix with one row per starting point and one column
#'   per destination
#' @noRd
resolve_greedy_starts <- function(Z, X, kappa, bipartite, context) {
  if (is.null(Z)) {
    if (bipartite) {
      Z <- (sum(X) / length(context$kappa)) / context$kappa
    } else {
      Z <- X / context$kappa
    }
  } else {
    Z <- resolve_blvim_initialise(Z, context)$Z
  }
  if (is.matrix(Z)) Z else matrix(Z, nrow = 1)
}

#' Check the options of the greedy search given to a function
#'
#' Aborts when `greedy_control` was not created by `blvim_greedy_control()`
#' and warns when it is given while the search that uses it is not selected.
#'
#' @param greedy_control the options of the greedy search, as the
#'   `greedy_control` argument of `blvim()` or `grid_blvim()`
#' @param given whether `greedy_control` was given in the call
#' @param search the search selected by the user
#' @param used_with the search that uses `greedy_control` (`"greedy"` for
#'   `grid_blvim()`, `"local"` for `blvim()`)
#' @param call caller environment for proper error and warning reporting
#' @returns `NULL`, invisibly; called for its side effects
#' @noRd
check_greedy_control <- function(greedy_control, given, search, used_with,
                                 call = rlang::caller_env()) {
  if (!inherits(greedy_control, "blvim_greedy_control")) {
    cli::cli_abort(
      "{.arg greedy_control} must be created by {.fn blvim_greedy_control}.",
      call = call
    )
  }
  if (given && search != used_with) {
    cli::cli_warn(
      "{.arg greedy_control} is only used when {.arg search} is
      {.val {used_with}}.",
      call = call
    )
  }
  invisible(NULL)
}

#' Local search of blvim()
#'
#' Computes the model of `blvim()` with `search = "local"`: the runs of the
#' starting points (in parallel when a parallel plan is set, see
#' `blvim_lapply()`), recorded with the move `"start"`, then the local search
#' of the greedy search from the best of them, followed by the random restarts
#' (see `greedy_improve()`). Only used when the potential has local maxima
#' (see `greedy_with_moves()`). The local search draws its random numbers
#' (some of the candidate moves, the random restarts) from its own stream
#' (see `rng_streams()`), drawn before the runs of the starting points, so
#' that the results do not depend on the plan: the backend of the parallel
#' runs may use the generator of the session (future.batchtools draws the
#' seed of each of its registries from it).
#'
#' @param costs,X,alpha,beta,kappa,bipartite,origin_data,destination_data the
#'   model, as in `blvim()`
#' @param Z the starting points, resolved by `blvim()`: a numeric vector or a
#'   numeric matrix with one starting point per row
#' @param all_kappa the conversion factors, one value per destination
#' @param epsilon,iter_max,precision,control,keep_runs,active_tolerance the
#'   parameters of the calculation, as in `blvim()`
#' @param algorithm the algorithm, resolved by `resolve_algorithm()`
#' @param greedy the options of the local search, created by
#'   `blvim_greedy_control()`
#' @returns an object of class `sim_blvim` for the best run (see
#'   `greedy_sim()`), whose logs describe the runs of the starting points and
#'   of the local search
#' @noRd
blvim_local_search <- function(costs, X, alpha, beta, Z, kappa, all_kappa,
                               bipartite, origin_data, destination_data,
                               epsilon, iter_max, precision, algorithm,
                               control, greedy, active_tolerance, keep_runs) {
  setup <- greedy_setup(
    costs, X, alpha, kappa, all_kappa, bipartite, origin_data,
    destination_data, epsilon, iter_max, precision, algorithm, control,
    greedy, active_tolerance, keep_runs
  )
  if (!is.matrix(Z)) {
    Z <- matrix(Z, nrow = 1)
  }
  starts <- lapply(seq_len(nrow(Z)), function(k) Z[k, ])
  parallel <- parallel_plan() && length(starts) > 1L
  run_task <- blvim_run_task(
    costs, X, alpha, beta, all_kappa, epsilon, iter_max, precision,
    algorithm, control, setup$with_kappa, active_tolerance
  )
  stream <- rng_streams(1L)[[1L]]
  pres <- blvim_lapply(starts, run_task, parallel = parallel)
  model_runs <- greedy_runs()
  for (k in seq_along(pres)) {
    run <- greedy_run(setup, beta, pres[[k]], starts[[k]])
    better <- is.na(model_runs$best) ||
      run$potential > greedy_best_run(model_runs)$potential
    model_runs <- greedy_add_run(model_runs, run, "start", NA_character_)
    if (better) {
      model_runs$best <- k
    }
  }
  rm(pres)
  model_runs <- with_rng_stream(stream, function() {
    greedy_improve(setup, beta, model_runs)
  })
  model_runs <- greedy_compact_runs(model_runs, keep_runs)
  greedy_sim(setup, beta, model_runs, keep_runs)
}

#' Inform that the local search is skipped for alpha <= 1
#'
#' For `alpha <= 1`, the potential is concave and all its local maxima are
#' global (for `alpha < 1`, its maximum is unique and reached by the Newton
#' method): the local search of `blvim()` (`search = "local"`) and of the
#' greedy search of `grid_blvim()` (`search = "greedy"`) is not used. This
#' function informs the user, once per call, with a message of class
#' `blvim_local_search_skipped`.
#'
#' @param alpha the values of `alpha` for which the local search is skipped
#'   (possibly empty)
#' @returns `NULL`, invisibly; called for its side effect of signalling the
#'   message when `alpha` is not empty
#' @noRd
report_local_search_skipped <- function(alpha) {
  if (length(alpha) == 0) {
    return(invisible(NULL))
  }
  alphas <- sort(unique(alpha))
  cli::cli_inform(
    c("The local search is skipped for {.code alpha <= 1}.",
      "i" = "The potential is concave and its local maxima are global (for
      {.code alpha < 1}, its maximum is unique).",
      "i" = "{.code alpha} {cli::qty(length(alphas))}value{?s}: {alphas}."
    ),
    class = "blvim_local_search_skipped",
    alpha = alphas
  )
}
