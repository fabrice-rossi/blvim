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
##
## The options are in greedy_control.R, the local search of one model in
## greedy_local_search.R.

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

#' Greedy search for one alpha
#'
#' Runs the greedy search for one `alpha` over the betas, in decreasing order
#' (see the Greedy search section of `grid_blvim()`): at the largest `beta`,
#' the ascents start from the large `beta` configuration
#' (`greedy_large_beta_z()`) and from the starting points of `Z`, or, with the
#' algorithms of `alpha <= 1` (see `single_start_algorithm()`), only from the
#' first starting point of `Z`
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
      if (single_start_algorithm(algorithm)) {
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
