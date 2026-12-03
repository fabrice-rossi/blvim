## Greedy search of the global maximum of the potential along beta
##
## For alpha > 1, a zero attractiveness is absorbing for the ascent of the
## potential and the potential has a combinatorial number of local maxima,
## one per face of the simplex: finding the global maximum means finding the
## right set of active destinations. The greedy search of grid_blvim()
## (search = "greedy") follows the betas of each alpha in decreasing order:
## at the largest beta, where the exchanges are local, it starts from the
## large beta configuration (each origin sends its production to its cheapest
## destination) and from the starting points of Z; at each smaller beta, it
## starts from the maximum found at the previous beta. From the best maximum,
## it then tries to kill an active destination or to reactivate an inactive
## one (and, when neither improves, to swap them), with an ascent from the
## modified configuration, and accepts the first move that increases the
## potential. After an accepted move, the moves in the same direction are
## tried first. Finally, each model is restarted from the maxima of its
## neighbours on the grid, until no restart improves a model (neighbour
## restarts). Each ascent is recorded as a run in the logs of the model.

#' Options of the greedy search of `grid_blvim()`
#'
#' This function collects the parameters of the greedy search of the global
#' maximum of the potential used by [grid_blvim()] with
#' `search = "greedy"` (see the Greedy search section of [grid_blvim()]).
#'
#' The moves of the search are tried from the current maximum by restarting
#' the ascent from a modified configuration of the rescaled attractivenesses
#' \eqn{U_j = \kappa_j Z_j / \sum_k \kappa_k Z_k}:
#'
#' - kill an active destination \eqn{j}: \eqn{U_j} is set to 0 (and the other
#'   values are rescaled to sum to 1). The active destinations with the
#'   smallest \eqn{U_j} are tried first;
#' - reactivate an inactive destination \eqn{j}: \eqn{U} is replaced by
#'   \eqn{(1 - w) U + w e_j}, where \eqn{w} is `activation_weight`. The
#'   inactive destinations that would receive the largest flow per unit of
#'   attractiveness are tried first;
#' - swap an active destination \eqn{i} and an inactive destination \eqn{j}:
#'   the value of \eqn{U_i} is moved to \eqn{U_j}. Swaps are only tried when
#'   no kill or reactivation improves the potential. The destinations
#'   \eqn{i} and \eqn{j} that are close in terms of costs (mean absolute
#'   difference of their costs from the origins) are tried first: a swap
#'   moves an active destination to a nearby inactive one.
#'
#' When there are more candidates than `max_trials`, the first half of the
#' trials uses the most promising candidates (in the order given above) and
#' the second half a random sample of the other ones: the results of the
#' search then depend on the state of the random number generator.
#'
#' @param max_trials maximum number of moves of each kind (kill, reactivation,
#'   swap) tried from a given maximum
#' @param activation_weight weight \eqn{w} of a reactivated destination in the
#'   modified configuration (in \eqn{(0, 1)})
#' @param swaps whether to try swaps when no kill or reactivation improves
#'   the potential
#' @param max_moves maximum number of accepted moves for each local search
#' @param neighbours whether to restart, once the greedy search of all the
#'   values of `alpha` is done, each model from the maxima of its neighbours
#'   on the grid (the previous and next values of `alpha` and of `beta`),
#'   followed by a local search when the potential increases. The restarts
#'   are repeated until no model improves.
#' @param tolerance minimal increase of the potential for a move to be
#'   accepted, relative to \eqn{\max(1, \sum_i X_i, |V|)} where \eqn{V} is the
#'   current potential. The default `NULL` uses ten times the `precision` of
#'   [grid_blvim()].
#'
#' @returns a list of class `blvim_greedy_control` with the parameters
#' @seealso [grid_blvim()]
#' @export
#' @examples
#' blvim_greedy_control(max_trials = 10, swaps = FALSE)
blvim_greedy_control <- function(max_trials = 20L,
                                 activation_weight = 0.1,
                                 swaps = TRUE,
                                 max_moves = 100L,
                                 neighbours = TRUE,
                                 tolerance = NULL) {
  if (!rlang::is_scalar_integerish(max_trials) || max_trials < 1) {
    cli::cli_abort(
      c("{.arg max_trials} must be a positive integer",
        "x" = "{.arg max_trials} is {.val {max_trials}}"
      )
    )
  }
  valid_weight <- is.numeric(activation_weight) &&
    length(activation_weight) == 1 && is.finite(activation_weight) &&
    activation_weight > 0 && activation_weight < 1
  if (!valid_weight) {
    cli::cli_abort(
      c("{.arg activation_weight} must be a number in (0, 1)",
        "x" = "{.arg activation_weight} is {.val {activation_weight}}"
      )
    )
  }
  if (!rlang::is_bool(swaps)) {
    cli::cli_abort("{.arg swaps} must be {.code TRUE} or {.code FALSE}.")
  }
  if (!rlang::is_bool(neighbours)) {
    cli::cli_abort("{.arg neighbours} must be {.code TRUE} or {.code FALSE}.")
  }
  if (!rlang::is_scalar_integerish(max_moves) || max_moves < 0) {
    cli::cli_abort(
      c("{.arg max_moves} must be a non negative integer",
        "x" = "{.arg max_moves} is {.val {max_moves}}"
      )
    )
  }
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
      max_trials = as.integer(max_trials),
      activation_weight = activation_weight,
      swaps = swaps,
      max_moves = as.integer(max_moves),
      neighbours = neighbours,
      tolerance = tolerance
    ),
    class = "blvim_greedy_control"
  )
}

#' Logarithms of the S_i terms of the origins, without underflow
#'
#' Computes the logarithm of `S_i = sum_j Z_j^alpha exp(-beta c_ij)` for each
#' origin `i`, without underflow at large `beta` (the largest term of each
#' row is factored out of the sum).
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination (the `c_ij`)
#' @param alpha the return to scale parameter
#' @param beta the inverse cost scale parameter
#' @param Z a vector of destination attractivenesses (one value per column of
#'   `costs`), possibly with zero values
#' @returns a numeric vector with one value `log(S_i)` per origin (`-Inf` for
#'   an origin whose terms all vanish)
#' @noRd
greedy_log_s <- function(costs, alpha, beta, Z) {
  A <- -beta * costs + rep(alpha * log(Z), each = nrow(costs))
  m <- apply(A, 1, max)
  log_s <- m + log(rowSums(exp(A - m)))
  log_s[m == -Inf] <- -Inf
  log_s
}

#' Potential of the model, without underflow
#'
#' Computes the potential of the model (as `internal_sim_potential()`),
#' without underflow: the logarithms of the `S_i` are computed by
#' `greedy_log_s()` and the origins with a zero production are left out of
#' the sum.
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param alpha the return to scale parameter
#' @param beta the inverse cost scale parameter
#' @param Z a vector of destination attractivenesses (one value per column of
#'   `costs`)
#' @param kappa a vector of conversion factors between attractivenesses and
#'   incoming flows (one value per destination)
#' @returns the potential, a numeric value
#' @noRd
greedy_potential <- function(costs, X, alpha, beta, Z, kappa) {
  log_s <- greedy_log_s(costs, alpha, beta, Z)
  sum((X * log_s)[X > 0]) / alpha - sum(kappa * Z)
}

#' Reactivation scores of the destinations
#'
#' Computes, for each destination, the flow it would receive per unit of
#' `Z_j^alpha`, divided by `kappa_j`: the score of the reactivation of an
#' inactive destination (the gradient of the potential with respect to `Z_j`,
#' up to the factor `Z_j^(alpha - 1)`, which vanishes for an inactive
#' destination). The scores are computed on the log scale, without underflow.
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
  log_s <- greedy_log_s(costs, alpha, beta, Z)
  B <- log(X) - log_s - beta * costs
  m <- apply(B, 2, max)
  log_score <- m + log(colSums(exp(sweep(B, 2, m))))
  log_score[m == -Inf] <- -Inf
  log_score - log(kappa)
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
#' @param setup the settings of the greedy search of one value of `alpha`, as
#'   built by `greedy_alpha()`
#' @param beta the inverse cost scale parameter
#' @param Z a vector of starting attractivenesses (one value per destination)
#' @returns a list describing the run, with components `pre` (the result of
#'   `one_blvim()`), `Z` (the final attractivenesses), `initial_Z` (the
#'   starting point `Z`), `U` (the final rescaled attractivenesses
#'   `U_j = kappa_j Z_j / sum_k kappa_k Z_k`) and `potential` (the final
#'   potential, computed by `greedy_potential()`)
#' @noRd
greedy_ascent <- function(setup, beta, Z) {
  pre <- one_blvim(
    setup$costs, setup$X, setup$alpha, beta, Z, setup$kappa,
    setup$epsilon, setup$iter_max, setup$precision, setup$algorithm,
    setup$control, setup$with_kappa
  )
  z_final <- pre$Z[, 1]
  list(
    pre = pre,
    Z = z_final,
    initial_Z = Z,
    U = rescaled_attractiveness(z_final, setup$kappa),
    potential = greedy_potential(
      setup$costs, setup$X, setup$alpha, beta, z_final, setup$kappa
    )
  )
}

#' Attractivenesses of a configuration of the rescaled attractivenesses
#'
#' Computes the attractivenesses `Z` of a configuration of the rescaled
#' attractivenesses `U`: `U` is normalised to sum to one, then
#' `Z_j = U_j sum_i X_i / kappa_j`, so that `sum_j kappa_j Z_j = sum_i X_i`.
#'
#' @param setup the settings of the greedy search (as built by
#'   `greedy_alpha()`), of which `X` and `kappa` are used
#' @param U a vector of non negative rescaled attractivenesses (one value per
#'   destination), not necessarily summing to one
#' @returns a numeric vector of attractivenesses, one per destination
#' @noRd
greedy_z <- function(setup, U) {
  U / sum(U) * sum(setup$X) / setup$kappa
}

#' Recorder of the ascents of one model
#'
#' Creates a recorder of the ascents of one model of the greedy search and of
#' the current best one. The recorder is an environment, so that the
#' functions of the search (`greedy_record()`, `greedy_try_moves()`,
#' `greedy_local_search()`, ...) modify it in place.
#'
#' @returns an environment (with an empty parent) with components `runs`, the
#'   list of the recorded runs (initially empty, see `greedy_record()`), and
#'   `best`, the index of the current best run in `runs` (initially
#'   `NA_integer_`)
#' @noRd
greedy_recorder <- function() {
  env <- new.env(parent = emptyenv())
  env$runs <- list()
  env$best <- NA_integer_
  env
}

greedy_record <- function(recorder, run, move, destinations) {
  run$move <- move
  run$destinations <- destinations
  run$accepted <- FALSE
  recorder$runs[[length(recorder$runs) + 1L]] <- run
  length(recorder$runs)
}

#' Acceptance threshold of a move
#'
#' Computes the minimal increase of the potential for a move to be accepted:
#' the `tolerance` of the search, relative to
#' `max(1, sum_i X_i, |potential|)`.
#'
#' @param setup the settings of the greedy search (as built by
#'   `greedy_alpha()`), of which `tolerance` and `X` are used
#' @param potential the potential of the current maximum
#' @returns the minimal increase of the potential, a non negative number
#' @noRd
greedy_threshold <- function(setup, potential) {
  setup$tolerance * max(1, sum(setup$X), abs(potential))
}

#' Trial moves of one kind from the current maximum
#'
#' Tries the moves of one kind from the current maximum (the best run of
#' `recorder`) and returns the index of the first improving run or `NA`. Each
#' move restarts the ascent from a modified configuration of the rescaled
#' attractivenesses `U` of the current maximum (see `blvim_greedy_control()`),
#' the candidates being limited by `greedy_candidates()`. A destination is
#' active when `U_j > default_active_tolerance`. Each ascent is recorded in
#' `recorder`: the first one whose potential exceeds the current one by more
#' than `greedy_threshold()` is marked as accepted and ends the trials.
#'
#' @param setup the settings of the greedy search of one value of `alpha`, as
#'   built by `greedy_alpha()`
#' @param beta the inverse cost scale parameter of the model
#' @param recorder the recorder of the model (see `greedy_recorder()`), whose
#'   best run is the current maximum; the trial runs are added to it in place
#' @param kind the kind of moves: `"kill"`, `"activate"` or `"swap"`
#' @returns the index in `recorder$runs` of the first improving run, or
#'   `NA_integer_` if no move improves the potential or no move of this kind
#'   is possible (no kill with fewer than two active destinations, no
#'   reactivation or swap without inactive destination); `recorder$best` is
#'   not changed
#' @noRd
greedy_try_moves <- function(setup, beta, recorder, kind) {
  current <- recorder$runs[[recorder$best]]
  U <- current$U
  active <- which(U > default_active_tolerance)
  inactive <- which(U <= default_active_tolerance)
  options <- setup$greedy
  if (kind == "kill") {
    if (length(active) < 2) {
      return(NA_integer_)
    }
    moves <- greedy_candidates(active[order(U[active])], options$max_trials)
    starts <- lapply(moves, function(j) {
      V <- U
      V[j] <- 0
      V
    })
    labels <- as.character(moves)
  } else {
    if (length(inactive) == 0) {
      return(NA_integer_)
    }
    scores <- greedy_activation_scores(
      setup$costs, setup$X, setup$alpha, beta, current$Z, setup$kappa
    )
    inactive <- inactive[order(scores[inactive], decreasing = TRUE)]
    if (kind == "activate") {
      moves <- greedy_candidates(inactive, options$max_trials)
      w <- options$activation_weight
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
      chosen <- greedy_candidates(seq_len(nrow(pairs)), options$max_trials)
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
  threshold <- greedy_threshold(setup, current$potential)
  for (k in seq_along(starts)) {
    run <- greedy_ascent(setup, beta, greedy_z(setup, starts[[k]]))
    index <- greedy_record(recorder, run, kind, labels[k])
    if (run$potential > current$potential + threshold) {
      recorder$runs[[index]]$accepted <- TRUE
      return(index)
    }
  }
  NA_integer_
}

#' Local search from the best run of the recorder
#'
#' Runs the local search from the best run of `recorder`: at each round, the
#' kills and the reactivations are tried with `greedy_try_moves()`, the
#' direction of the last accepted move first, then the swaps when neither
#' improves the potential (if the `swaps` option is `TRUE`). The first
#' improving run becomes the best run of `recorder`. The search stops when no
#' move improves the potential or after `max_moves` accepted moves (see
#' `blvim_greedy_control()`).
#'
#' @param setup the settings of the greedy search of one value of `alpha`, as
#'   built by `greedy_alpha()`
#' @param beta the inverse cost scale parameter of the model
#' @param recorder the recorder of the model (see `greedy_recorder()`),
#'   modified in place
#' @returns `recorder`, invisibly; called for its side effect of recording the
#'   trial runs in `recorder` and updating its best run
#' @noRd
greedy_local_search <- function(setup, beta, recorder) {
  options <- setup$greedy
  directions <- c("kill", "activate")
  n_moves <- 0L
  while (n_moves < options$max_moves) {
    improved <- NA_integer_
    for (kind in directions) {
      improved <- greedy_try_moves(setup, beta, recorder, kind)
      if (!is.na(improved)) {
        ## the same direction first at the next round
        directions <- c(kind, setdiff(directions, kind))
        break
      }
    }
    if (is.na(improved) && options$swaps) {
      improved <- greedy_try_moves(setup, beta, recorder, "swap")
    }
    if (is.na(improved)) {
      break
    }
    recorder$best <- improved
    n_moves <- n_moves + 1L
  }
  invisible(recorder)
}

#' Model of the greedy search with all its ascents as runs
#'
#' Builds the `sim_blvim` of one model of the greedy search, with all its
#' ascents as runs: the model is the one of the best run of `recorder` and
#' its logs describe all the recorded runs, in their order.
#'
#' @param setup the settings of the greedy search of one value of `alpha`, as
#'   built by `greedy_alpha()`
#' @param beta the inverse cost scale parameter of the model
#' @param recorder the recorder of the model (see `greedy_recorder()`)
#' @param keep_runs if `TRUE`, the models of all the runs are kept in the
#'   result as a `sim_list` (see `sim_runs()`)
#' @returns an object of class `sim_blvim` for the best run, whose logs (see
#'   `sim_logs()`) have one row per recorded run, with the columns of the logs
#'   of `blvim()` and the `move`, `destinations` and `accepted` columns of the
#'   greedy search
#' @noRd
greedy_sim <- function(setup, beta, recorder, keep_runs) {
  runs <- recorder$runs
  n <- length(runs)
  best <- recorder$best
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
      configuration_tolerance = configuration_tolerance
    ),
    selected = seq_len(n) == best
  )
  all_sims <- NULL
  if (keep_runs) {
    all_sims <- sim_list(lapply(runs, function(r) {
      new_sim_blvim(r$pre$Y, r$Z, setup$costs, setup$alpha, beta,
        setup$bipartite, setup$origin_data, setup$destination_data,
        iteration = r$pre$iter + 1L,
        converged = r$pre$converged,
        kappa = setup$kappa,
        algorithm = setup$algorithm,
        diagnostic = r$pre$diagnostic,
        logs = NULL,
        runs = NULL,
        initial_Z = r$initial_Z
      )
    }), validate = FALSE)
  }
  pre <- runs[[best]]$pre
  new_sim_blvim(pre$Y, runs[[best]]$Z, setup$costs, setup$alpha, beta,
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
    configuration_tolerance = configuration_tolerance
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
#' production to its cheapest destination (ties to the first one): the
#' attractiveness of a destination is the total production of the origins
#' for which it is the cheapest, divided by its conversion factor.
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
  closest <- apply(costs, 1, which.min)
  D <- vapply(seq_len(ncol(costs)), function(j) {
    sum(X[closest == j])
  }, numeric(1))
  D / kappa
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
#' is improved by `greedy_local_search()`. Returns the settings of the search
#' and the recorders of the models in the order of `betas`.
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
#' @param progress_update a function without argument, called after the
#'   search of each `beta` (to update a progress bar)
#' @returns a list with components `setup`, the settings of the search (a
#'   list with the data of the model, the parameters of the ascents with the
#'   resolved `algorithm`, the options `greedy`, the `destination_distances`
#'   computed by `greedy_destination_distances()`, `with_moves`, whether the
#'   local search is used, and the acceptance `tolerance`, by default ten
#'   times `precision`), and `recorders`, the list of the recorders of the
#'   models (see `greedy_recorder()`) in the order of `betas`
#' @noRd
greedy_alpha <- function(costs, X, alpha, betas, Z, kappa, bipartite,
                         origin_data, destination_data, epsilon, iter_max,
                         precision, algorithm, control, greedy,
                         progress_update = function() NULL) {
  context <- blvim_context(costs, X, alpha, max(betas), kappa, bipartite)
  all_kappa <- context$kappa
  algorithm <- resolve_algorithm(algorithm, alpha)
  setup <- list(
    costs = costs, X = X, alpha = alpha, kappa = all_kappa,
    with_kappa = !isTRUE(kappa == 1), bipartite = bipartite,
    origin_data = origin_data, destination_data = destination_data,
    epsilon = epsilon, iter_max = iter_max, precision = precision,
    algorithm = algorithm, control = control, greedy = greedy,
    destination_distances = greedy_destination_distances(costs),
    ## local maxima only for alpha > 1 (and not for the Newton method)
    with_moves = alpha > 1 && algorithm != "newton",
    tolerance = if (is.null(greedy$tolerance)) {
      10 * precision
    } else {
      greedy$tolerance
    }
  )
  recorders <- vector(mode = "list", length = length(betas))
  previous <- NULL
  for (k in order(betas, decreasing = TRUE)) {
    beta <- betas[k]
    recorder <- greedy_recorder()
    if (is.null(previous)) {
      ## largest beta: large beta configuration and starting points of Z
      starts <- resolve_greedy_starts(Z, X, kappa, bipartite, context)
      check_configuration(costs, X, alpha, beta, starts, kappa, bipartite)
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
      index <- greedy_record(recorder, run, r$move, NA_character_)
      better <- is.na(recorder$best) ||
        run$potential > recorder$runs[[recorder$best]]$potential
      if (better) {
        recorder$best <- index
      }
    }
    if (setup$with_moves) {
      greedy_local_search(setup, beta, recorder)
    }
    recorders[[k]] <- recorder
    previous <- recorder$runs[[recorder$best]]$Z
    progress_update()
  }
  list(setup = setup, recorders = recorders)
}

#' Neighbour restarts on the grid
#'
#' Restarts each model (with local maxima) from the current maxima of its
#' neighbours on the grid (previous and next `alpha`, previous and next
#' `beta`) that changed during the previous pass (all the neighbours for the
#' first pass). An improving restart (by more than `greedy_threshold()`) is
#' followed by a local search. The passes stop when no model changes.
#' `recorders` is indexed by the rows of `params` in `grid_blvim()` (`alpha`
#' varies first), `setups` by the index of `alpha`.
#'
#' @param setups the list of the settings of the search of each value of
#'   `alpha` (see `greedy_alpha()`), in the order of the alphas
#' @param betas the vector of the inverse cost scale parameters of the grid
#' @param recorders the list of the recorders of the models (see
#'   `greedy_recorder()`), in the order of the rows of
#'   `expand.grid(alpha = alphas, beta = betas)`; modified in place
#' @returns `recorders`, invisibly; called for its side effect of recording the
#'   restarts in the recorders and updating their best runs
#' @noRd
greedy_neighbour_restarts <- function(setups, betas, recorders) {
  n_alphas <- length(setups)
  n_models <- length(recorders)
  changed <- rep(TRUE, n_models)
  while (any(changed)) {
    new_changed <- rep(FALSE, n_models)
    for (k in seq_len(n_models)) {
      a <- (k - 1L) %% n_alphas + 1L
      b <- (k - 1L) %/% n_alphas + 1L
      setup <- setups[[a]]
      if (!setup$with_moves) {
        next
      }
      neighbours <- c(
        if (a > 1L) k - 1L,
        if (a < n_alphas) k + 1L,
        if (b > 1L) k - n_alphas,
        if (b < length(betas)) k + n_alphas
      )
      recorder <- recorders[[k]]
      for (l in neighbours[changed[neighbours]]) {
        current <- recorder$runs[[recorder$best]]
        neighbour <- recorders[[l]]
        start <- neighbour$runs[[neighbour$best]]$Z
        run <- greedy_ascent(setup, betas[b], start)
        index <- greedy_record(recorder, run, "neighbour", NA_character_)
        threshold <- greedy_threshold(setup, current$potential)
        if (run$potential > current$potential + threshold) {
          recorder$runs[[index]]$accepted <- TRUE
          recorder$best <- index
          greedy_local_search(setup, betas[b], recorder)
          new_changed[k] <- TRUE
        }
      }
    }
    changed <- new_changed
  }
  invisible(recorders)
}

#' Greedy search on the grid of parameters
#'
#' Runs the greedy search on the grid of parameters: `greedy_alpha()` for each
#' value of `alpha`, then `greedy_neighbour_restarts()` if the `neighbours`
#' option is `TRUE`. Returns the models in the order of
#' `expand.grid(alpha = alphas, beta = betas)`.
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
#' @param progress_update a function without argument, called after the
#'   search of each pair of parameters (to update a progress bar)
#' @returns a list of objects of class `sim_blvim` (see `greedy_sim()`), one
#'   per model, in the order of `expand.grid(alpha = alphas, beta = betas)`
#' @noRd
greedy_grid <- function(costs, X, alphas, betas, Z, kappa, bipartite,
                        origin_data, destination_data, epsilon, iter_max,
                        precision, algorithm, control, greedy, keep_runs,
                        progress_update = function() NULL) {
  setups <- vector(mode = "list", length = length(alphas))
  recorders <- vector(mode = "list", length = length(alphas) * length(betas))
  for (a in seq_along(alphas)) {
    search <- greedy_alpha(
      costs, X, alphas[a], betas, Z, kappa, bipartite,
      origin_data, destination_data, epsilon, iter_max, precision,
      algorithm, control, greedy, progress_update
    )
    setups[[a]] <- search$setup
    ## rows of params for this alpha, in the order of betas
    recorders[a + (seq_along(betas) - 1L) * length(alphas)] <- search$recorders
  }
  if (greedy$neighbours) {
    greedy_neighbour_restarts(setups, betas, recorders)
  }
  lapply(seq_along(recorders), function(k) {
    a <- (k - 1L) %% length(alphas) + 1L
    b <- (k - 1L) %/% length(alphas) + 1L
    greedy_sim(setups[[a]], betas[b], recorders[[k]], keep_runs)
  })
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
