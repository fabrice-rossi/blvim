## Local search of the greedy search: the moves (kill, reactivate, swap), the
## random restarts and the restarts around the best maximum of one model, the
## runs recorded in its logs, and blvim(search = "local"). The options are in
## greedy_control.R, the search along the (alpha, beta) grid in
## greedy_search.R.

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
#'   `"warm start"`, `"kill"`, `"activate"`, `"swap"`, `"random"`,
#'   `"perturbation"` or `"neighbour"`)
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

#' Perturbation of the active destinations of a maximum
#'
#' Draws the destinations removed from and added to the active destinations
#' of a maximum by a restart around it (see `blvim_greedy_control()`): the
#' numbers `r` of removed and `a` of added destinations are drawn uniformly
#' among the pairs of integers such that `0 <= r <= min(size, n_active - 1)`,
#' `0 <= a <= min(size, n_inactive)` and `a + r >= 2`, then the destinations
#' uniformly among the active and the inactive ones.
#'
#' @param active,inactive the indices of the active and of the inactive
#'   destinations of the maximum
#' @param size the maximal number of removed (and of added) destinations, the
#'   `perturbation_size` option of `blvim_greedy_control()`
#' @returns `NULL` when no pair `(r, a)` is possible (no random number is then
#'   drawn), otherwise a list with components `removed` and `added`, the
#'   sorted indices of the removed and of the added destinations (possibly
#'   empty)
#' @noRd
greedy_perturbation <- function(active, inactive, size) {
  pairs <- expand.grid(
    r = seq.int(0L, min(size, length(active) - 1L)),
    a = seq.int(0L, min(size, length(inactive)))
  )
  pairs <- pairs[pairs$r + pairs$a >= 2L, , drop = FALSE]
  if (nrow(pairs) == 0L) {
    return(NULL)
  }
  pair <- pairs[sample.int(nrow(pairs), 1L), ]
  list(
    removed = sort(active[sample.int(length(active), pair$r)]),
    added = sort(inactive[sample.int(length(inactive), pair$a)])
  )
}

#' Restarts around the best run of a model
#'
#' Runs the `perturbation_restarts` restarts around the current maximum (see
#' `blvim_greedy_control()`): each restart removes active destinations of the
#' current maximum (the best run of `model_runs`, with the `active_tolerance`
#' of the settings) and adds inactive ones, drawn by `greedy_perturbation()`,
#' and starts an ascent from the rescaled attractivenesses `U` of the
#' maximum, with zero on the removed destinations and the weight of a
#' reactivation (see `greedy_activation_weight()`, computed on the remaining
#' active destinations) on the added ones, rescaled to the simplex. As after
#' a reactivation, the first step of the ascent is limited by the
#' `activation_first_step` option when destinations are added. A restart that
#' improves the potential by more than `greedy_threshold()` is accepted,
#' becomes the best run and is followed by `greedy_local_search()`. The
#' restarts are recorded as runs with the move `"perturbation"` and the
#' removed and added destinations as `destinations` (e.g. `"-3 -7 +12"`). The
#' restarts stop when no perturbation of the current maximum is possible. No
#' random number is drawn when `perturbation_restarts` is `0`.
#'
#' @param setup the settings of the greedy search of one value of `alpha` (see
#'   `greedy_setup()`)
#' @param beta the inverse cost scale parameter of the model
#' @param model_runs the runs of the model (see `greedy_runs()`)
#' @returns the runs of the model, with the restarts (and the runs of the
#'   following local searches) added and the best run updated
#' @noRd
greedy_perturbation_restarts <- function(setup, beta, model_runs) {
  options <- setup$greedy
  for (r in seq_len(options$perturbation_restarts)) {
    current <- greedy_best_run(model_runs)
    U <- current$U
    is_active <- active_destinations(U, setup$active_tolerance)
    change <- greedy_perturbation(
      which(is_active), which(!is_active), options$perturbation_size
    )
    if (is.null(change)) {
      break
    }
    V <- U
    V[change$removed] <- 0
    first_step <- NULL
    if (length(change$added) > 0) {
      kept <- setdiff(which(is_active), change$removed)
      V[change$added] <- greedy_activation_weight(
        options$activation_weight, U[kept]
      )
      first_step <- options$activation_first_step
    }
    run <- greedy_ascent(setup, beta, greedy_z(setup, V),
      first_step = first_step
    )
    threshold <- greedy_threshold(setup, current$potential)
    accepted <- run$potential > current$potential + threshold
    ## paste0() gives "-" for an empty vector
    label <- paste(
      c(
        if (length(change$removed) > 0) paste0("-", change$removed),
        if (length(change$added) > 0) paste0("+", change$added)
      ),
      collapse = " "
    )
    model_runs <- greedy_add_run(
      model_runs, run, "perturbation", label, accepted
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

#' Whether the potential has local maxima for the local search
#'
#' The local search of the greedy search is only used when the potential has
#' local maxima, i.e. for `alpha > 1`: for `alpha <= 1`, the potential is
#' concave and all its local maxima are global (and the algorithms of
#' `"automatic"` reach the maximum, see `single_start_algorithm()`).
#'
#' @param alpha the return to scale parameter (a single value)
#' @param algorithm the algorithm, resolved by `resolve_algorithm()`
#' @returns `TRUE` when the local search is used, `FALSE` otherwise
#' @noRd
greedy_with_moves <- function(alpha, algorithm) {
  alpha > 1 && !single_start_algorithm(algorithm)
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

#' Local search and restarts from the best run of a model
#'
#' Improves the best run of a model with `greedy_local_search()` followed by
#' `greedy_random_restarts()` and `greedy_perturbation_restarts()`, when the
#' potential has local maxima (the `with_moves` component of the settings).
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
  model_runs <- greedy_random_restarts(setup, beta, model_runs)
  greedy_perturbation_restarts(setup, beta, model_runs)
}

#' Local search of blvim()
#'
#' Computes the model of `blvim()` with `search = "local"`: the runs of the
#' starting points (in parallel when a parallel plan is set, see
#' `blvim_lapply()`), recorded with the move `"start"`, then the local search
#' of the greedy search from the best of them, followed by the random restarts
#' and the restarts around the maximum (see `greedy_improve()`). Only used
#' when the potential has local maxima (see `greedy_with_moves()`). The local
#' search draws its random numbers (some of the candidate moves, the
#' restarts) from its own stream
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
#' method, for `alpha = 1` by the sequential quadratic programming method):
#' the local search of `blvim()` (`search = "local"`) and of the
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
