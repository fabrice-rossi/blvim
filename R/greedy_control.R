## Options of the greedy search of grid_blvim() and of the local search of
## blvim(search = "local"): blvim_greedy_control() and their checks. The
## search itself is in greedy_local_search.R and greedy_search.R.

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
#' When `perturbation_restarts` is positive, the random restarts (if any) are
#' followed by `perturbation_restarts` restarts around the current maximum,
#' which explore the faces of the simplex close to its activation pattern
#' rather than all of them: each one removes \eqn{r} active destinations and
#' adds \eqn{a} inactive ones, drawn uniformly at random, where the pair
#' \eqn{(r, a)} is drawn uniformly among the pairs of integers between 0 and
#' `perturbation_size` such that \eqn{r + a \geq 2} (the single changes are
#' the moves of the local search), at least one destination remaining active.
#' The ascent starts from the current maximum, with the removed destinations
#' set to zero and the weight of a reactivation (see `activation_weight`) on
#' each added destination, rescaled to the simplex; as after a reactivation,
#' its first step is limited by `activation_first_step` when destinations are
#' added. A restart that increases the potential is accepted and followed by a
#' new local search. These restarts cost `perturbation_restarts` ascents per
#' model (plus the local searches of the accepted restarts) and are not used
#' after the neighbour restarts either. No restart is possible when no pair
#' \eqn{(r, a)} is (for instance with two destinations).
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
#' @param perturbation_restarts number of restarts around the current maximum
#'   after the local search and the random restarts of each model (see
#'   details); `0` (default) disables them
#' @param perturbation_size maximal number of destinations removed from (and
#'   of destinations added to) the active destinations of the current maximum
#'   by a restart around it (a positive integer, see details)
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
#' blvim_greedy_control(perturbation_restarts = 5, perturbation_size = 3)
blvim_greedy_control <- function(max_trials = NULL,
                                 activation_weight = "min",
                                 swaps = TRUE,
                                 max_moves = 100L,
                                 neighbours = TRUE,
                                 tolerance = NULL,
                                 improvement = c("first", "best"),
                                 random_restarts = 0L,
                                 random_spread = 2L,
                                 activation_first_step = 0.01,
                                 perturbation_restarts = 0L,
                                 perturbation_size = 2L) {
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
  check_count(perturbation_restarts)
  check_count(perturbation_size, positive = TRUE)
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
      },
      perturbation_restarts = as.integer(perturbation_restarts),
      perturbation_size = as.integer(perturbation_size)
    ),
    class = "blvim_greedy_control"
  )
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
