#' Compute a collection of Boltzmann-Lotka-Volterra model solutions
#'
#' This function computes a collection of flows between origin locations and
#' destination locations using [blvim()] on a grid of parameters. The models
#' share the costs, the production constraints, the conversion factors and the
#' specification of the starting points `Z` (see the Initial attractivenesses
#' section). One model is computed for each combination of an alpha value from
#' `alphas` and a beta value from `betas`. The function returns an object of
#' class `sim_list` which contains the resulting models, in the order of the
#' rows of `expand.grid(alpha = alphas, beta = betas)` (the values of `alphas`
#' vary fastest).
#'
#' ## Initial attractivenesses
#'
#' The `Z` argument is handled as in [blvim()]. When `Z` is `NULL`, a numeric
#' vector or a numeric matrix, all the models of the grid use the same starting
#' points. When `Z` is a generator (a function or an object created by
#' [blvim_initialise()]), it is by default evaluated anew for each pair of
#' parameters, so that each model uses its own (possibly random) starting
#' points. This can introduce spurious variations between neighbouring models
#' of the grid, for instance when several local maxima of the potential are
#' reached from different starting points. With `shared_start = TRUE`, the
#' generator is evaluated only once and the resulting starting points are used
#' for all the models. In this case, the `alpha` and `beta` components of the
#' context given to the generator contain all the values of `alphas` and
#' `betas` rather than a single pair of parameters. With `search = "greedy"`,
#' the starting points are only used for the largest value of `beta` (see the
#' Greedy search section): a generator is evaluated once for each value of
#' `alpha` (unless `shared_start = TRUE`), with the largest value of `betas`
#' in its context.
#'
#' For \eqn{\alpha \leq 1}, the default algorithm uses only the first of
#' several starting points, as the maximum of the potential does not depend on
#' the starting point (see [blvim()]). Rather than one message per model, `grid_blvim()`
#' gives a single message (of class `blvim_single_start`) for the whole grid,
#' after the calculation. Similarly, the warning about the slow convergence of
#' the `"linear"` and `"quadratic"` algorithms for \eqn{\alpha} close to 1
#' (of class `blvim_slow_algorithm`) is given once, before the calculation.
#'
#' ## Greedy search
#'
#' For \eqn{\alpha > 1}, the potential maximised by [blvim()] has in general
#' many local maxima, most often with different sets of active destinations
#' (see `vignette("potential")`), and the starting points can miss the global
#' maximum. With `search = "greedy"`, the models of each value of `alpha` are
#' computed in decreasing order of `beta`, each one from the maximum found for
#' the previous value of `beta`:
#'
#' - for the largest `beta`, where the exchanges are local, the ascents start
#'   from the large `beta` configuration, in which each origin sends its
#'   production to its cheapest destination (split equally between its
#'   cheapest destinations in case of ties), and from the starting points
#'   given by `Z` (for \eqn{\alpha \leq 1}, with the default algorithm, a
#'   single ascent starts from the first starting point);
#' - for each smaller `beta`, the ascent starts from the attractivenesses of
#'   the model of the previous `beta` (warm start);
#' - from the best maximum, a local search tries to kill an active
#'   destination or to reactivate an inactive one, with an ascent from the
#'   modified configuration, and accepts the first move that increases the
#'   potential (or the best move, with the `improvement` option of
#'   [blvim_greedy_control()]). After an accepted move, the moves in the same
#'   direction are tried first. When neither kind of move improves the
#'   potential, swaps of
#'   an active and an inactive destination are tried, a destination being
#'   preferably moved to a nearby one. The search stops when no move improves
#'   the potential;
#' - optionally (`random_restarts` option of [blvim_greedy_control()]), the
#'   local search is followed by ascents from random starting points with
#'   about as many active destinations as the best maximum, and
#'   (`perturbation_restarts` option) by ascents from the best maximum with a
#'   few active destinations removed and a few inactive ones added at random,
#'   each improvement being followed by a new local search;
#' - once all the values of `alpha` are done, each model is restarted from the
#'   maxima of its neighbours on the grid (previous and next values of `alpha`
#'   and of `beta`), with a local search after each improvement, until no
#'   restart improves a model.
#'
#' This search finds better maxima than many random starts, at a lower cost:
#' in our runs on the grids of 900 models of the European cities of
#' `vignette("grid")` and of the French cities article of the package
#' website, 100 random starting points per model gave a lower potential than
#' the greedy search for 12 % to 16 % of the models, and took about twice as
#' long on the European cities. The greedy search is not guaranteed to find
#' the global maximum
#' either: the random starting points found a slightly better maximum for
#' about 1 % of the models.
#'
#' The moves and their number are set by `greedy_control` (see
#' [blvim_greedy_control()], which also describes the order in which they are
#' tried, based on the derivatives of the potential for the reactivations):
#' by default, all the kills and all the reactivations are tried for up to 100
#' destinations, but when the possible moves of a kind (often the swaps) are
#' more numerous than `max_trials`, only a part of them is tried, partly at
#' random. The local search alone is available in [blvim()]
#' (`search = "local"`). The active and inactive
#' destinations of the moves are defined by `active_tolerance` (see
#' [sim_active()]). The local search is only used for
#' \eqn{\alpha > 1}: for \eqn{\alpha \leq 1}, the potential is concave and
#' all its local maxima are global, so that the warm start only speeds up the
#' calculation. A single message (of class `blvim_local_search_skipped`) then
#' lists the values of `alpha` for which the local search is skipped. Each
#' ascent is recorded as a run of the model: [sim_logs()] gives them in order,
#' with the kind of `move`
#' (`"large beta"`, `"start"`, `"warm start"`, `"kill"`, `"activate"`,
#' `"swap"`, `"random"`, `"perturbation"` or `"neighbour"`), the
#' `destinations` concerned (the number of active destinations of the
#' starting point for `"random"`, the removed and added destinations for
#' `"perturbation"`) and
#' whether the move was `accepted`, and `keep_runs = TRUE` keeps the
#' corresponding models.
#'
#' @section Parallel computation:
#'
#' The calculations are spread over the workers of the plan set with
#' [future::plan()], when the \pkg{future.apply} package is installed and
#' the plan has several workers, for instance:
#'
#' ```r
#' future::plan(future::multisession, workers = 4)
#' models <- grid_blvim(costs, X, alphas, betas, blvim_initialise(n = 20))
#' future::plan(future::sequential)
#' ```
#'
#' With `search = "independent"`, each model is computed by one worker, with
#' all its starting points. A generator of starting points
#' ([blvim_initialise()] or a function) is evaluated for each model in the
#' main process, before the parallel calculation, exactly as in a sequential
#' calculation: with `shared_start = FALSE`, the starting points of all the
#' models are therefore held in memory at once.
#'
#' With `search = "greedy"`, the models of each value of `alpha` (its sweep
#' over `beta`) are computed by one worker: this phase uses at most as many
#' workers as there are values of `alpha`. The neighbour restarts are then
#' computed in the main process. The random numbers of the search (the
#' starting points, some of the candidate moves, the restarts) come from
#' independent random streams, one for each value of `alpha` and one for the
#' neighbour restarts, created from the seed of the session before the
#' parallel calculation.
#'
#' In both cases, the results do not depend on the plan. With
#' `progress = TRUE`, the progress of the calculation of the models by the
#' workers is reported with the \pkg{progressr} package, if it is installed,
#' with the handlers set by [progressr::handlers()], or a cli progress bar
#' when none is set (without \pkg{progressr}, a message says that no
#' progress is shown). In a non-interactive session (a script run with
#' `Rscript`, for instance), \pkg{progressr} shows the progress only when
#' `options(progressr.enable = TRUE)` is set. The neighbour restarts of the
#' greedy search, computed in the main process, are shown with a cli progress
#' bar, as in a sequential calculation.
#'
#' The section "Parallel computation" of [blvim-package] describes what
#' holds for all the parallel calculations of the package: the threads of the
#' workers, the calls of `grid_blvim()` by the workers of another parallel
#' calculation and the workers on other machines.
#'
#' @inheritSection blvim Threads
#' @inheritSection static_blvim Location data
#' @inheritParams blvim
#' @param alphas A numeric vector of return to scale parameters.
#' @param betas A numeric vector of inverse cost scale parameters.
#' @param shared_start A logical scalar. If `TRUE` and `Z` is a generator,
#'   the generator is evaluated once and the same starting points are used
#'   for all the models (defaults to `FALSE`, see the Initial
#'   attractivenesses section).
#' @param keep_runs A logical scalar. If `TRUE` and multiple starting points
#'   are used, the complete fitted models of all the runs are kept in each
#'   model of the grid (see [blvim()] and [sim_runs()], defaults to `FALSE`).
#' @param progress A logical scalar. If `TRUE`, a progress bar is shown during
#'   the calculation (defaults to `FALSE`). With `search = "greedy"`, the
#'   calculation of the models is the first of two phases: the progress bar of
#'   the neighbour restarts (see the Greedy search section) follows, started
#'   again at each pass, as their number is not known in advance. For a
#'   parallel calculation, see the section "Parallel computation".
#' @param search A character string: `"independent"` (default) to compute
#'   each model from the starting points given by `Z`, or `"greedy"` to follow
#'   the values of `beta` in decreasing order for each `alpha`, with warm
#'   starts and a local search over the active destinations (see the Greedy
#'   search section).
#' @param greedy_control The options of the greedy search, created by
#'   [blvim_greedy_control()] (only used with `search = "greedy"`).
#' @returns an object of class `sim_list` containing one spatial interaction
#'   model per pair of parameters, in the order of the rows of
#'   `expand.grid(alpha = alphas, beta = betas)`: the first model uses
#'   `alphas[1]` and `betas[1]`, the second one `alphas[2]` and `betas[1]`,
#'   and so on.
#' @seealso [blvim()] for the underlying model, [blvim_greedy_control()] for
#'   the options of the greedy search, [sim_df()] to turn the result into a
#'   data frame, [grid_attractiveness()], [grid_sim_converged()] or
#'   [grid_diversity()] for extracting information from the collection,
#'   [grid_autoplot()] to represent its models, and `vignette("grid")` for a
#'   systematic exploration of the parameter space.
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness
#' )
#' all_flows
#' length(all_flows)
#' all_flows[[2]]
#'
#' # Same random starting points for all the models
#' shared_flows <- grid_blvim(
#'   distances, production, c(1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, blvim_initialise(n = 5),
#'   shared_start = TRUE
#' )
#'
#' # Greedy search: warm starts along beta and local search (some candidate
#' # moves can be drawn at random)
#' set.seed(1)
#' greedy_flows <- grid_blvim(
#'   distances, production, c(1.25, 1.5),
#'   c(1, 2, 3, 4) / 500,
#'   bipartite = FALSE, search = "greedy"
#' )
#' grid_sim_potential(greedy_flows)
grid_blvim <- function(costs, X, alphas, betas, Z = NULL,
                       kappa = 1,
                       bipartite = TRUE, origin_data = NULL,
                       destination_data = NULL,
                       epsilon = 0.01,
                       iter_max = 50000,
                       conv_check = lifecycle::deprecated(),
                       precision = 1e-6,
                       algorithm = c(
                         "automatic", "gradient_z", "linear", "quadratic"
                       ),
                       control = blvim_gradient_control(),
                       shared_start = FALSE,
                       keep_runs = FALSE,
                       progress = FALSE,
                       search = c("independent", "greedy"),
                       greedy_control = blvim_greedy_control(),
                       active_tolerance = getOption(
                         "blvim.active_tolerance", 1e-5
                       )) {
  check_model_inputs(costs, X, alphas, betas, Z, kappa, bipartite,
    model = "grid"
  )
  location <- model_location_data(
    costs, bipartite, origin_data, destination_data
  )
  origin_data <- location$origin
  destination_data <- location$destination
  check_run_parameters(
    epsilon, iter_max, precision, keep_runs, active_tolerance
  )
  check_flag(shared_start)
  check_flag(progress)
  if (lifecycle::is_present(conv_check)) {
    lifecycle::deprecate_soft(
      "0.2.0", "grid_blvim(conv_check)",
      details = "Convergence is now checked at each iteration."
    )
  }
  algorithm <- match.arg(algorithm)
  search <- match.arg(search)
  check_algorithm_alpha(algorithm, alphas, epsilon, precision, iter_max)
  check_greedy_control(
    greedy_control, !missing(greedy_control), search, "greedy"
  )
  if (shared_start && (inherits(Z, "blvim_initialise") || is.function(Z))) {
    context <- blvim_context(costs, X, alphas, betas, kappa, bipartite)
    Z <- resolve_blvim_initialise(Z, context)$Z
  }
  local_blas_threads(NCOL(costs))
  if (search == "greedy") {
    check_preconditioner(algorithm, control, costs)
    report_local_search_skipped(alphas[alphas <= 1])
  }
  parallel <- parallel_plan()
  report <- grid_progress(progress, parallel)
  if (search == "greedy") {
    computed <- greedy_grid(
      costs, X, alphas, betas, Z, kappa, bipartite,
      origin_data, destination_data, epsilon, iter_max, precision,
      algorithm, control, greedy_control, keep_runs, active_tolerance,
      progress = report,
      parallel = parallel
    )
  } else {
    computed <- report$phase(
      length(alphas) * length(betas), "Computing models",
      function(progress_update) {
        grid_independent(
          costs, X, alphas, betas, Z, kappa, bipartite,
          origin_data, destination_data, epsilon, iter_max, precision,
          algorithm, control, keep_runs, active_tolerance,
          progress_update = progress_update,
          parallel = parallel
        )
      }
    )
  }
  report_single_starts(computed$single_starts)
  new_sim_list(computed$value)
}

#' Independent search on the grid of parameters
#'
#' Computes each model of the grid with `blvim()` from its starting points,
#' in parallel when `parallel` is `TRUE` (see `blvim_lapply()`).
#'
#' @param costs,X,alphas,betas,Z,kappa,bipartite,origin_data,destination_data
#'   the models, as in `grid_blvim()`
#' @param epsilon,iter_max,precision,algorithm,control,keep_runs
#'   the parameters of the calculation, as in `grid_blvim()`
#' @param active_tolerance the threshold on the rescaled attractivenesses of
#'   the active destinations, as in `grid_blvim()`
#' @param progress_update a function without argument, called after the
#'   calculation of each model (see `grid_progress()`)
#' @param parallel whether to compute the models in parallel
#' @returns a list with components `value`, the list of the models in the
#'   order of `expand.grid(alpha = alphas, beta = betas)`, and
#'   `single_starts`, the values of `alpha` of the models computed from their
#'   first starting point only (see `with_grid_conditions()`)
#' @noRd
grid_independent <- function(costs, X, alphas, betas, Z, kappa, bipartite,
                             origin_data, destination_data, epsilon,
                             iter_max, precision, algorithm, control,
                             keep_runs, active_tolerance, progress_update,
                             parallel) {
  params <- expand.grid(alpha = alphas, beta = betas)
  model_starts <- grid_model_starts(
    costs, X, params, Z, kappa, bipartite,
    resolve = parallel
  )
  items <- lapply(seq_len(nrow(params)), function(k) {
    list(
      alpha = params$alpha[k], beta = params$beta[k], Z = model_starts[[k]]
    )
  })
  rm(model_starts)
  task <- grid_independent_task(
    costs, X, kappa, bipartite, origin_data, destination_data,
    epsilon, iter_max, precision, algorithm, control, keep_runs,
    active_tolerance, progress_update
  )
  computed <- blvim_lapply(items, task, parallel = parallel)
  common <- grid_common(costs, bipartite, origin_data, destination_data)
  list(
    value = lapply(computed, function(model) {
      grid_restore_model(model$value, common)
    }),
    single_starts = as.numeric(
      unlist(lapply(computed, `[[`, "single_starts"))
    )
  )
}

#' Common content of the models of a grid
#'
#' Computes the content shared by all the models of a grid, the cost matrix
#' and the origin and destination location data, as stored in a model (see
#' `sims_compress()`): the models computed by the independent search are
#' returned without it (see `grid_independent_task()`). It is extracted from
#' a model built with the same data, whose flows and attractivenesses are
#' placeholders.
#'
#' @param costs,bipartite,origin_data,destination_data the models, as in
#'   `grid_blvim()`
#' @returns a list with components `costs`, `origin` and `destination`, as
#'   the `common` attribute of a `sim_list`
#' @noRd
grid_common <- function(costs, bipartite, origin_data, destination_data) {
  template <- new_sim_wpc(costs, rep(1, ncol(costs)), costs, 1, 1, bipartite,
    origin_data, destination_data
  )
  sims_compress(list(template))$common
}

#' Remove the common content of a model of a grid
#'
#' Removes from a model computed by `blvim()` the content shared by all the
#' models of a grid (see `grid_common()`), also from its runs when they are
#' kept: the model is then sent by a parallel worker without the costs and
#' the location data, which the main process already has.
#'
#' @param sim an object of class `sim_blvim`
#' @returns `sim` without its `costs`, `origin` and `destination` elements and
#'   without the `common` attribute of its `runs` (if any)
#' @noRd
grid_strip_model <- function(sim) {
  sim <- sims_compress(list(sim))$sims[[1]]
  if (!is.null(sim$runs)) {
    attr(sim$runs, "common") <- NULL
  }
  sim
}

#' Restore the common content of a model of a grid
#'
#' Reverse of `grid_strip_model()`.
#'
#' @param sim a model stripped by `grid_strip_model()`
#' @param common the common content of the models (see `grid_common()`)
#' @returns the model, with its common content and the one of its runs
#' @noRd
grid_restore_model <- function(sim, common) {
  sim <- sim_restore(sim, common)
  if (!is.null(sim$runs)) {
    attr(sim$runs, "common") <- common
  }
  sim
}

#' Progress update that does nothing
#'
#' The progress update of a calculation without progress bar. It is defined
#' in the package, so that it is sent to the workers of a parallel
#' calculation without data (a function created during the calculation would
#' carry the frames of its creation).
#'
#' @returns `NULL`
#' @noRd
no_progress <- function() NULL

#' No progress of a grid calculation
#'
#' The progress reporter of a calculation without progress bar (see
#' `grid_progress()`), the default of the functions of the greedy search.
#'
#' @returns a progress reporter (see `grid_progress()`) that shows nothing
#' @noRd
no_grid_progress <- function() {
  list(
    phase = function(total, label, compute) compute(no_progress),
    passes = function(label, compute) {
      compute(function(pass, total) no_progress)
    }
  )
}

#' Progress of the calculation of a grid of models
#'
#' Returns a progress reporter, which shows the progress of the phases of the
#' calculation of a grid of models: the calculation of the models, then, with
#' the greedy search, the neighbour restarts (see
#' `greedy_neighbour_restarts()`), computed by the main process in passes
#' whose number is not known in advance. When `progress` is `TRUE`, the
#' calculation of the models of a sequential calculation is shown with a cli
#' progress bar (see `cli_phase()`), the one of a parallel calculation with
#' \pkg{progressr} (see `progressr_phase()`), whose conditions are relayed by
#' \pkg{future} from the workers, by default with a cli progress bar too
#' (see `progressr_cli_handler()`). The neighbour restarts are shown with a
#' single cli progress bar, started again at each pass (see `cli_passes()`):
#' a bar per pass would blink, each bar being cleared at its end. Without
#' \pkg{progressr}, a parallel calculation shows no progress, and a message
#' says so, once, when the reporter is created.
#'
#' @param progress whether to show the progress of the calculation
#' @param parallel whether the calculation of the models is parallel. The
#'   progress update given to the `compute()` function of `phase()` (see
#'   below) is then sent to the workers (as part of the tasks): it is a
#'   progressor of \pkg{progressr}, which does not hold the data of the
#'   calculation
#' @returns a list of two functions, which return the value of their
#'   `compute()` function:
#'   - `phase(total, label, compute)` shows the progress of a phase of `total`
#'     steps, named `label`; `compute` is a function of one argument, the
#'     function without argument to call after each step. A phase without
#'     steps shows no progress bar;
#'   - `passes(label, compute)` shows the progress of a phase computed by the
#'     main process in passes, named `label`; `compute` is a function of one
#'     argument, `start_pass()`, to call at the start of each pass with the
#'     number of the pass and its number of steps: it returns the function
#'     without argument to call after each step of the pass.
#' @noRd
grid_progress <- function(progress, parallel) {
  use_progressr <- progress && parallel && has_progressr()
  if (progress && parallel && !use_progressr) {
    cli::cli_inform(
      c(
        "No progress bar during a parallel calculation without the
        {.pkg progressr} package.",
        "i" = "Install it to follow the progress of the calculation."
      ),
      class = "blvim_progress_parallel"
    )
  }
  if (!progress || (parallel && !use_progressr)) {
    return(no_grid_progress())
  }
  list(
    phase = function(total, label, compute) {
      if (total == 0) {
        return(compute(no_progress))
      }
      if (use_progressr) {
        progressr_phase(total, label, compute)
      } else {
        cli_phase(total, label, compute)
      }
    },
    passes = cli_passes
  )
}

#' Format of the progress bar of a phase
#'
#' @param label the name of the phase
#' @returns the format of a cli progress bar (see [cli::cli_progress_bar()])
#'   that shows the name of the phase from its start, then the bar, the
#'   percentage and the estimated remaining time. The braces of the name are
#'   doubled, as cli interpolates the format
#' @noRd
phase_format <- function(label) {
  paste(
    gsub("([{}])", "\\1\\1", label),
    "{cli::pb_bar} {cli::pb_percent} | ETA: {cli::pb_eta}"
  )
}

#' Progress bar of a phase with progressr
#'
#' Shows the progress of a phase of a parallel calculation with
#' \pkg{progressr}, with the handlers set by [progressr::handlers()], or the
#' cli progress bar of `progressr_cli_handler()` when none is set.
#'
#' @param total,label,compute see `phase()` in the value of
#'   `grid_progress()`
#' @returns the value of `compute()`
#' @noRd
progressr_phase <- function(total, label, compute) {
  handlers <- if (is.null(getOption("progressr.handlers"))) {
    list(progressr_cli_handler(label))
  } else {
    progressr::handlers()
  }
  progressr::with_progress(
    {
      update <- progressr::progressor(steps = total, message = label)
      compute(update)
    },
    handlers = handlers
  )
}

#' Progressr handler of the progress bar of a phase
#'
#' Returns a \pkg{progressr} handler that shows the progress of a phase with
#' a cli progress bar, with the format of `phase_format()`, updated in place.
#' The cli handler of \pkg{progressr} ([progressr::handler_cli()]) is not
#' used: it erases its bar (with a line of spaces) and draws it again each
#' time \pkg{progressr} hides it, around the output relayed by \pkg{future}
#' from the workers, so that the bar blinks in the RStudio console, which
#' shows the erased line; it also shows the label of the phase only from the
#' first step. This handler does not hide its bar. As
#' [progressr::handler_cli()], it draws the bar with the colours of the
#' console, counted when the handler is created: during the calculation,
#' \pkg{progressr} diverts the standard output, and cli would draw the bar
#' without colours.
#'
#' @param label the name of the phase
#' @returns a progression handler (see
#'   [progressr::make_progression_handler()])
#' @noRd
progressr_cli_handler <- function(label) {
  ## the environment of the cli progress bar, which outlives the calls of
  ## the reporter
  envir <- new.env()
  started <- FALSE
  n_colors <- cli::num_ansi_colors()
  with_colors <- function(code) {
    old <- options(cli.num_colors = n_colors)
    on.exit(options(old))
    code
  }
  reporter <- list(
    initiate = function(config, state, ...) {
      if (!state$enabled || started) {
        return()
      }
      with_colors(cli::cli_progress_bar(
        total = config$max_steps, format = phase_format(label),
        auto_terminate = FALSE, .auto_close = FALSE, .envir = envir
      ))
      started <<- TRUE
    },
    update = function(config, state, ...) {
      if (started) {
        with_colors(cli::cli_progress_update(set = state$step, .envir = envir))
      }
    },
    finish = function(config, state, ...) {
      if (started) {
        with_colors(cli::cli_progress_done(.envir = envir))
        started <<- FALSE
      }
    }
  )
  progressr::make_progression_handler("blvim_cli", reporter)
}

#' Progress bar of a phase with cli
#'
#' Shows the progress of a phase of a sequential calculation with a cli
#' progress bar, with the format of `phase_format()`.
#'
#' @param total,label,compute see `phase()` in the value of
#'   `grid_progress()`
#' @returns the value of `compute()`
#' @noRd
cli_phase <- function(total, label, compute) {
  frame <- environment()
  cli::cli_progress_bar(
    total = total, format = phase_format(label), .envir = frame
  )
  compute(function() cli::cli_progress_update(.envir = frame))
}

#' Progress bar of a phase in passes
#'
#' Shows the progress of a phase computed by the main process in passes whose
#' number is not known in advance (the neighbour restarts of the greedy
#' search) with a single cli progress bar, created at the start of the first
#' pass and started again at each pass: its text gives the label of the phase
#' and the number of the pass, then the bar and the steps of the pass (an
#' estimate of the remaining time would count the time of the previous
#' passes). The bar is kept at the end of each pass (`auto_terminate =
#' FALSE`) and closed at the end of the phase.
#'
#' @param label,compute see `passes()` in the value of `grid_progress()`
#' @returns the value of `compute()`
#' @noRd
cli_passes <- function(label, compute) {
  frame <- environment()
  started <- FALSE
  compute(function(pass, total) {
    status <- paste0(label, ", pass ", pass)
    if (started) {
      cli::cli_progress_update(
        set = 0, total = total, status = status, .envir = frame
      )
    } else {
      cli::cli_progress_bar(
        total = total, status = status,
        format = paste0(
          "{cli::pb_status}{cli::pb_bar} ",
          "{cli::pb_current}/{cli::pb_total}"
        ),
        auto_terminate = FALSE, .envir = frame
      )
      started <<- TRUE
    }
    function() cli::cli_progress_update(.envir = frame)
  })
}

#' Starting points of the models of the independent search
#'
#' Returns the starting points of each model of `grid_blvim()` with the
#' independent search. When `resolve` is `TRUE` and `Z` is a generator (a
#' `blvim_initialise` object or a function), the generator is evaluated for
#' each model, in the order of the models and with the context of each model,
#' as `blvim()` does: the random numbers are drawn as in the sequential
#' calculation, so that the parallel calculation gives the same results.
#' Otherwise, `Z` is used as is for all the models (and evaluated by
#' `blvim()` if it is a generator).
#'
#' @param costs,X,kappa,bipartite the model, as in `grid_blvim()`
#' @param params the data frame of the parameters of the models (columns
#'   `alpha` and `beta`)
#' @param Z the starting points given to `grid_blvim()` (a generator only when
#'   `shared_start` is `FALSE`)
#' @param resolve whether to evaluate a generator
#' @returns a list with the starting points of each model
#' @noRd
grid_model_starts <- function(costs, X, params, Z, kappa, bipartite, resolve) {
  if (!resolve || !(inherits(Z, "blvim_initialise") || is.function(Z))) {
    return(rep(list(Z), nrow(params)))
  }
  lapply(seq_len(nrow(params)), function(k) {
    context <- blvim_context(
      costs, X, params$alpha[k], params$beta[k], kappa, bipartite
    )
    resolve_blvim_initialise(Z, context)$Z
  })
}

#' Calculation of a model of the independent search
#'
#' Returns the function that computes a model of `grid_blvim()` with the
#' independent search, created in this function so that its environment
#' contains only the data of the calculation (it is sent to the parallel
#' workers, see `blvim_lapply()`).
#'
#' @param costs,X,kappa,bipartite,origin_data,destination_data the model, as
#'   in `grid_blvim()`
#' @param epsilon,iter_max,precision,algorithm,control the parameters of the
#'   calculation, as in `grid_blvim()`
#' @param keep_runs,active_tolerance the other parameters of the calculation,
#'   as in `grid_blvim()`
#' @param progress_update a function without argument, called after the
#'   calculation of the model (see `grid_progress()`)
#' @returns a function of a list with components `alpha`, `beta` and `Z` (the
#'   parameters and the starting points of a model), which returns the result
#'   of `grid_one_blvim()`, whose model is stripped of the content common to
#'   all the models (see `grid_strip_model()`)
#' @noRd
grid_independent_task <- function(costs, X, kappa, bipartite, origin_data,
                                  destination_data, epsilon, iter_max,
                                  precision, algorithm, control, keep_runs,
                                  active_tolerance,
                                  progress_update = no_progress) {
  force_arguments()
  function(item) {
    on.exit(progress_update())
    computed <- grid_one_blvim(
      costs, X, item$alpha, item$beta, item$Z, kappa, bipartite,
      origin_data, destination_data,
      epsilon = epsilon,
      iter_max = iter_max,
      precision = precision,
      algorithm = algorithm,
      control = control,
      keep_runs = keep_runs,
      active_tolerance = active_tolerance
    )
    computed$value <- grid_strip_model(computed$value)
    computed
  }
}

#' Compute a model with blvim() without its grid conditions
#'
#' Calls `blvim()` with `with_grid_conditions()`, so that its warning about
#' the slow algorithms and its message about the single starting point are
#' replaced by single conditions given by `grid_blvim()` for all the models.
#'
#' @param ... arguments passed to `blvim()`
#' @returns a list with components `value`, the model computed by `blvim()`
#'   (an object of class `sim_blvim`), and `single_starts`, the value of
#'   `alpha` of the model if it was computed from its first starting point only
#'   (see `with_grid_conditions()`)
#' @noRd
grid_one_blvim <- function(...) {
  with_grid_conditions(blvim(...))
}

#' Evaluate an expression with the conditions of grid_blvim() muted
#'
#' Evaluates `expr` (calls to `blvim()` or the greedy search) and mutes the
#' conditions of class `blvim_grid_condition` that it signals: they concern
#' a single model while `grid_blvim()` gives a single condition for the whole
#' grid. The warning about the slow algorithms (class `blvim_slow_algorithm`)
#' is given before the calculation by `check_algorithm_alpha()`. The message
#' about the single starting point used for `alpha <= 1` (class
#' `blvim_single_start`, see `signal_single_start()`) is collected and
#' returned, to be reported after the calculation by `report_single_starts()`,
#' as the number of starting points given by a generator is only known once
#' it is evaluated.
#'
#' @param expr the expression to evaluate
#' @returns a list with components `value`, the value of `expr`, and
#'   `single_starts`, a numeric vector with the value of `alpha` of each
#'   `blvim_single_start` message, in their order
#' @noRd
with_grid_conditions <- function(expr) {
  single_starts <- numeric()
  value <- withCallingHandlers(
    expr,
    blvim_grid_condition = function(cnd) {
      if (inherits(cnd, "blvim_single_start")) {
        ## the handler collects the values in the frame of this call
        single_starts <<- c(single_starts, cnd$alpha)
      }
      rlang::cnd_muffle(cnd)
    }
  )
  list(value = value, single_starts = single_starts)
}

#' Report the models computed from their first starting point only
#'
#' Gives the single message of `grid_blvim()` (of class `blvim_single_start`)
#' about the models with `alpha <= 1` computed from the first of their
#' starting points only (see `signal_single_start()`), if any.
#'
#' @param alpha the values of `alpha` of these models, one per model
#' @returns `NULL`, invisibly; called for its side effect of signalling the
#'   message
#' @noRd
report_single_starts <- function(alpha) {
  if (length(alpha) == 0) {
    return(invisible(NULL))
  }
  n_models <- length(alpha)
  alphas <- sort(unique(alpha))
  cli::cli_inform(
    c("For {.code alpha <= 1}, the maximum of the potential does not depend on
      the starting point.",
      "i" = "Only the first starting point is used for {n_models} model{?s}
      with {.code alpha <= 1} ({.code alpha} {cli::qty(length(alphas))}
      value{?s} {alphas})."
    ),
    class = "blvim_single_start",
    alpha = alphas,
    n_models = n_models
  )
}

#' Is progressr installed?
#'
#' @returns `TRUE` when \pkg{progressr} is installed, `FALSE` otherwise
#' @noRd
has_progressr <- function() {
  requireNamespace("progressr", quietly = TRUE)
}
