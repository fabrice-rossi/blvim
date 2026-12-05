## Shared code of the benchmarks of the global maximum search of grid_blvim():
## the methods compared, the parallel runner and the summary. Sourced by
## benchmarks/greedy-search.R (open data) and by local benchmarks on other
## data, after devtools::load_all(); it defines functions only.
##
## A problem is a list with the components costs, X, bipartite, alphas,
## betas and iter_max (and optionally kappa). A method is a list of arguments
## of grid_blvim(), where Z is the number of random starts of
## blvim_initialise() (NULL: the greedy search builds its own starting
## points).

#' Methods of the benchmark
#'
#' @param max_trials,improvement,random_restarts values of the options of
#'   blvim_greedy_control() crossed to define the variants of the greedy
#'   search
#' @param independent number of random starts of the independent search (0
#'   for none)
#' @param no_neighbours whether to add the default greedy search without
#'   neighbour restarts (the difference of time with the default greedy
#'   search is the time of the neighbour restarts)
#' @returns a named list of methods
#' @noRd
greedy_benchmark_methods <- function(max_trials = c(20L, 60L),
                                     improvement = c("first", "best"),
                                     random_restarts = c(0L, 5L),
                                     independent = 100L,
                                     no_neighbours = TRUE) {
  methods <- list()
  if (independent > 0) {
    methods[[paste0("independent_", independent)]] <- list(
      Z = independent, search = "independent", shared_start = TRUE
    )
  }
  if (no_neighbours) {
    methods$greedy_no_neighbours <- list(
      search = "greedy",
      greedy_control = blvim_greedy_control(neighbours = FALSE)
    )
  }
  variants <- expand.grid(
    improvement = improvement, max_trials = max_trials,
    random_restarts = random_restarts, stringsAsFactors = FALSE
  )
  for (v in seq_len(nrow(variants))) {
    name <- paste0(
      "greedy_", variants$improvement[v], "_", variants$max_trials[v],
      if (variants$random_restarts[v] > 0) {
        paste0("_random", variants$random_restarts[v])
      }
    )
    methods[[name]] <- list(
      search = "greedy",
      greedy_control = blvim_greedy_control(
        max_trials = variants$max_trials[v],
        improvement = variants$improvement[v],
        random_restarts = variants$random_restarts[v]
      )
    )
  }
  methods
}

#' Statistics of the runs of one model
#'
#' @param model a sim_blvim of the grid
#' @param max_moves the max_moves option of the greedy search (NULL for the
#'   independent search)
#' @returns a list with the number of ascents, the number of random restarts,
#'   the number of ascents of the neighbour phase (from the first neighbour
#'   restart on) and whether a local search reached max_moves accepted moves
#' @noRd
greedy_benchmark_model_stats <- function(model, max_moves) {
  logs <- sim_logs(model)
  if (is.null(logs$move)) {
    return(list(
      ascents = nrow(logs), random = 0L, neighbour = 0L,
      max_moves_reached = FALSE
    ))
  }
  local <- logs$move %in% c("kill", "activate", "swap")
  ## a local search is a sequence of local moves between other ascents
  segment <- cumsum(!local)
  accepted <- tapply(logs$accepted & local, segment, sum)
  first_neighbour <- match("neighbour", logs$move)
  list(
    ascents = nrow(logs),
    random = sum(logs$move == "random"),
    neighbour = if (is.na(first_neighbour)) {
      0L
    } else {
      nrow(logs) - first_neighbour + 1L
    },
    max_moves_reached = max(accepted) >= max_moves
  )
}

#' Run the benchmark
#'
#' Runs each method on each problem with each seed (one job per triple, in
#' parallel with parallel::mclapply()): the timings of parallel jobs are only
#' indicative. Each job uses a single thread of the BLAS and of OpenMP (see
#' benchmark_single_thread()): a multi-threaded BLAS is several times slower
#' for these problem sizes, and its threads compete with the parallel jobs.
#'
#' @param problems a named list of problems
#' @param methods a named list of methods (see greedy_benchmark_methods())
#' @param seeds the seeds, each job being run with each of them
#' @param n_cores the number of parallel jobs
#' @param keep_z whether to keep the attractivenesses of the models (list
#'   column Z), to compare the configurations
#' @returns a data frame with one row per model of each job, with the gap to
#'   the reference (see greedy_benchmark_reference())
#' @noRd
run_greedy_benchmark <- function(problems, methods, seeds = 0,
                                 n_cores = parallel::detectCores(),
                                 keep_z = FALSE) {
  jobs <- expand.grid(
    problem = names(problems), method = names(methods), seed = seeds,
    stringsAsFactors = FALSE
  )
  results <- parallel::mclapply(seq_len(nrow(jobs)), function(k) {
    benchmark_single_thread()
    problem <- problems[[jobs$problem[k]]]
    method <- methods[[jobs$method[k]]]
    set.seed(jobs$seed[k])
    Z <- if (is.null(method$Z)) NULL else blvim_initialise(n = method$Z)
    arguments <- c(
      list(problem$costs, problem$X, problem$alphas, problem$betas, Z,
        kappa = if (is.null(problem$kappa)) 1 else problem$kappa,
        bipartite = problem$bipartite, iter_max = problem$iter_max
      ),
      method[setdiff(names(method), "Z")]
    )
    start <- Sys.time()
    models <- do.call(grid_blvim, arguments)
    time <- as.numeric(Sys.time() - start, units = "secs")
    max_moves <- method$greedy_control$max_moves
    stats <- lapply(models, greedy_benchmark_model_stats, max_moves)
    stat <- function(name, type) vapply(stats, function(s) s[[name]], type)
    result <- data.frame(
      problem = jobs$problem[k], method = jobs$method[k], seed = jobs$seed[k],
      alpha = rep(problem$alphas, length(problem$betas)),
      beta = rep(problem$betas, each = length(problem$alphas)),
      potential = grid_sim_potential(models),
      converged = grid_sim_converged(models),
      n_active = vapply(models, function(s) sum(sim_active(s)), integer(1)),
      ascents = stat("ascents", integer(1)),
      random = stat("random", integer(1)),
      neighbour = stat("neighbour", integer(1)),
      max_moves_reached = stat("max_moves_reached", logical(1)),
      time = time
    )
    if (keep_z) {
      result$Z <- lapply(models, attractiveness)
    }
    result
  }, mc.cores = min(nrow(jobs), n_cores))
  failed <- vapply(results, inherits, logical(1), "try-error")
  if (any(failed)) {
    stop(results[[which(failed)[1]]])
  }
  greedy_benchmark_reference(do.call(rbind, results))
}

#' One thread for the BLAS and OpenMP
#'
#' Sets the number of threads of OpenMP (which controls a BLAS built with
#' OpenMP) and of the BLAS (other builds) to one, with RhpcBLASctl.
#'
#' @returns NULL, invisibly
#' @noRd
benchmark_single_thread <- function() {
  if (!requireNamespace("RhpcBLASctl", quietly = TRUE)) {
    warning("RhpcBLASctl is not installed: the BLAS may use several threads")
    return(invisible(NULL))
  }
  RhpcBLASctl::omp_set_num_threads(1L)
  RhpcBLASctl::blas_set_num_threads(1L)
  invisible(NULL)
}

#' Gap to the reference
#'
#' The reference potential of a model is the best one of all the rows of
#' results for this model (all the methods and seeds, and possibly other
#' rows added by the caller).
#'
#' @param results results of run_greedy_benchmark(), possibly combined
#' @returns results with the columns gap (relative gap to the reference) and
#'   best_n_active (number of active destinations of the best row)
#' @noRd
greedy_benchmark_reference <- function(results) {
  model <- paste(results$problem, results$alpha, results$beta)
  reference <- tapply(results$potential, model, max)[model]
  results$gap <- (reference - results$potential) / pmax(1, abs(reference))
  results$best_n_active <- tapply(
    seq_len(nrow(results)), model,
    function(i) results$n_active[i][which.max(results$potential[i])]
  )[model]
  results
}

#' Summary of the benchmark
#'
#' @param results the results of run_greedy_benchmark()
#' @param methods the methods, to order the rows
#' @param gap_tolerance the relative gap from the reference above which a
#'   model is suboptimal
#' @returns a data frame with one row per problem and method: number of
#'   suboptimal models (and of those with the right number of active
#'   destinations), worst relative gap, mean number of ascents per model
#'   (all, random restarts, neighbour phase), number of models where a local
#'   search reached max_moves, of models not converged, and time of the job
#' @noRd
summarise_greedy_benchmark <- function(results, methods,
                                       gap_tolerance = 1e-6) {
  if (is.null(results$seed)) {
    results$seed <- 0
  }
  summary <- do.call(rbind, lapply(
    split(results, list(results$problem, results$method, results$seed),
      drop = TRUE
    ),
    function(d) {
      missed <- d$gap > gap_tolerance
      data.frame(
        problem = d$problem[1], method = d$method[1], seed = d$seed[1],
        suboptimal = sum(missed),
        same_n_active = sum(missed & d$n_active == d$best_n_active),
        worst_gap = signif(max(d$gap), 3),
        ascents = round(mean(d$ascents), 1),
        random = round(mean(d$random), 1),
        neighbour = round(mean(d$neighbour), 1),
        max_moves = sum(d$max_moves_reached),
        not_converged = sum(!d$converged),
        time = round(d$time[1], 1)
      )
    }
  ))
  summary[order(
    summary$problem, match(summary$method, names(methods)), summary$seed
  ), ]
}
