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

## log of S_i = sum_j Z_j^alpha exp(-beta c_ij) for each origin, computed
## without underflow at large beta
greedy_log_s <- function(costs, alpha, beta, Z) {
  A <- -beta * costs + rep(alpha * log(Z), each = nrow(costs))
  m <- apply(A, 1, max)
  log_s <- m + log(rowSums(exp(A - m)))
  log_s[m == -Inf] <- -Inf
  log_s
}

## potential of the model (as internal_sim_potential()), without underflow
greedy_potential <- function(costs, X, alpha, beta, Z, kappa) {
  log_s <- greedy_log_s(costs, alpha, beta, Z)
  sum((X * log_s)[X > 0]) / alpha - sum(kappa * Z)
}

## flow that each destination would receive per unit of Z_j^alpha, divided by
## kappa_j: the score of the reactivation of an inactive destination (the
## gradient of the potential with respect to Z_j, up to the factor
## Z_j^(alpha - 1), which vanishes for an inactive destination)
greedy_activation_scores <- function(costs, X, alpha, beta, Z, kappa) {
  log_s <- greedy_log_s(costs, alpha, beta, Z)
  B <- log(X) - log_s - beta * costs
  m <- apply(B, 2, max)
  log_score <- m + log(colSums(exp(sweep(B, 2, m))))
  log_score[m == -Inf] <- -Inf
  log_score - log(kappa)
}

## ordered candidates limited to max_trials: the first half of the trials
## goes to the first candidates, the second half to a random sample of the
## other ones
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

## ascent of the potential from Z at beta, with the settings of the search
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

## Z of a configuration of the rescaled attractivenesses U
greedy_z <- function(setup, U) {
  U / sum(U) * sum(setup$X) / setup$kappa
}

## records the ascents of one model and the current best one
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

## minimal increase of the potential for a move to be accepted
greedy_threshold <- function(setup, potential) {
  setup$tolerance * max(1, sum(setup$X), abs(potential))
}

## trial moves of one kind from the current maximum: returns the index of the
## first improving run or NA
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

## local search from the best run of the recorder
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

## the sim_blvim of one model of the greedy search, with all its ascents as
## runs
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

## mean absolute difference between the costs of the destinations from the
## origins (infinite costs are ignored, a pair without common finite cost is
## at an infinite distance)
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

## large beta configuration: each origin sends its production to its
## cheapest destination (ties to the first one)
greedy_large_beta_z <- function(costs, X, kappa) {
  closest <- apply(costs, 1, which.min)
  D <- vapply(seq_len(ncol(costs)), function(j) {
    sum(X[closest == j])
  }, numeric(1))
  D / kappa
}

## greedy search for one alpha over the betas, in decreasing order: returns
## the settings of the search (setup) and the recorders of the models in the
## order of betas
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
      seed <- greedy_large_beta_z(costs, X, all_kappa)
      runs <- c(
        list(list(Z = seed, move = "large beta")),
        lapply(seq_len(nrow(starts)), function(r) {
          list(Z = starts[r, ], move = "start")
        })
      )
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

## neighbour restarts on the grid: each model (with local maxima) is
## restarted from the current maxima of its neighbours on the grid (previous
## and next alpha, previous and next beta) that changed during the previous
## pass (all the neighbours for the first pass). An improving restart is
## followed by a local search. The passes stop when no model changes.
## recorders and setups are indexed by the rows of params (alpha varies
## first), setups by the index of alpha.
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

## greedy search on the grid of parameters: returns the models in the order
## of expand.grid(alpha = alphas, beta = betas)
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

## starting points of the largest beta as a matrix (one row per start)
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
