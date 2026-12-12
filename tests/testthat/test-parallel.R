## Parallel calculations with future (see R/parallel.R): the results must not
## depend on the plan.

test_that("parallel_plan() follows the plan of future", {
  skip_if_not_installed("future.apply")
  local_plan(future::sequential)
  expect_false(parallel_plan())
  skip_on_os("windows")
  local_plan(future::multicore, workers = 2)
  expect_identical(parallel_plan(), parallelly::supportsMulticore())
})

test_that("future is only checked when a plan can be set", {
  expect_false(future_plan_possible(FALSE, NULL, ""))
  expect_true(future_plan_possible(TRUE, NULL, ""))
  expect_true(future_plan_possible(FALSE, "multisession", ""))
  expect_true(future_plan_possible(FALSE, NULL, "multisession"))
  local_mocked_bindings(future_plan_possible = function() FALSE)
  expect_false(parallel_plan())
})

test_that("blvim_lapply() keeps the order of the elements", {
  skip_if_not_installed("future.apply")
  local_plan(future::sequential)
  items <- as.list(1:23)
  ## the parallel path, run sequentially
  expect_identical(
    blvim_lapply(items, function(x) x^2, parallel = TRUE),
    lapply(items, function(x) x^2)
  )
  expect_identical(blvim_lapply(list(3), sqrt, parallel = TRUE), list(sqrt(3)))
  expect_identical(
    blvim_lapply(items, sqrt, parallel = FALSE), lapply(items, sqrt)
  )
})

test_that("blvim_lapply() sends each element to its own worker", {
  skip_on_cran()
  skip_on_os("windows")
  skip_if_not_installed("future.apply")
  skip_if_not(parallelly::supportsMulticore())
  ## each chunk is computed by a new forked process: the process ids count
  ## the chunks. More workers than elements (as the values of alpha of a
  ## greedy search): one chunk per element
  local_plan(future::multicore, workers = 4)
  pids <- blvim_lapply(as.list(1:2), function(x) Sys.getpid())
  expect_length(unique(unlist(pids)), 2)
  ## more elements than workers: four chunks per worker
  local_plan(future::multicore, workers = 2)
  pids <- blvim_lapply(as.list(1:20), function(x) Sys.getpid())
  expect_length(unique(unlist(pids)), 8)
})

test_that("parallel tasks use a single thread", {
  withr::local_options(blvim.threads = "auto")
  fake <- fake_thread_control()
  session_backend <- thread_control$backend
  thread_control$backend <- fake$control
  withr::defer(thread_control$backend <- session_backend)
  threads <- parallel_task(1, function(x) {
    c(getOption("blvim.threads"), fake$state$omp)
  })
  expect_identical(threads, c(1L, 1L))
  ## restored after the task
  expect_identical(getOption("blvim.threads"), "auto")
  expect_identical(fake$state$omp, 8L)
})

test_that("rng_streams() gives reproducible independent streams", {
  withr::local_seed(7)
  streams <- rng_streams(3)
  after <- .Random.seed
  withr::local_seed(7)
  expect_identical(rng_streams(3), streams)
  ## a single draw of the generator of the session, whose kind is unchanged
  withr::local_seed(7)
  sample.int(.Machine$integer.max, 1L)
  expect_identical(after, .Random.seed)
  expect_identical(RNGkind()[1], "Mersenne-Twister")
  expect_length(streams, 3)
  expect_identical(streams[[2]], parallel::nextRNGStream(streams[[1]]))
  expect_identical(streams[[3]], parallel::nextRNGStream(streams[[2]]))
})

test_that("with_rng_stream() uses the stream and restores the generator", {
  withr::local_seed(7)
  stream <- rng_streams(1)[[1]]
  draws <- with_rng_stream(stream, function() stats::runif(3))
  ## the same draws, whatever the state of the generator
  withr::local_seed(123)
  before <- .Random.seed
  expect_identical(with_rng_stream(stream, function() stats::runif(3)), draws)
  expect_identical(.Random.seed, before)
  expect_identical(RNGkind()[1], "Mersenne-Twister")
  ## a session without a generator state keeps none
  withr::local_preserve_seed()
  rm(".Random.seed", envir = globalenv())
  expect_identical(with_rng_stream(stream, function() stats::runif(3)), draws)
  expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))
  ## restored after an error
  withr::local_seed(123)
  expect_error(with_rng_stream(stream, function() stop("failed")), "failed")
  expect_identical(.Random.seed, before)
})

parallel_config <- function() {
  costs <- french_cities_distances[1:15, 1:15] / 1000
  list(costs = costs, X = rep(1, 15))
}

compare_grids <- function(m1, m2) {
  expect_identical(grid_attractiveness(m1), grid_attractiveness(m2))
  expect_identical(grid_sim_potential(m1), grid_sim_potential(m2))
  expect_identical(
    lapply(m1, function(s) sim_logs(s)$potential),
    lapply(m2, function(s) sim_logs(s)$potential)
  )
}

run_grids <- function(config) {
  withr::local_seed(42)
  generated <- grid_blvim(config$costs, config$X, c(1.1, 1.4), c(0.01, 0.05),
    blvim_initialise(n = 4), bipartite = FALSE
  )
  withr::local_seed(42)
  shared <- grid_blvim(config$costs, config$X, c(1.1, 1.4), c(0.01, 0.05),
    blvim_initialise(n = 4), bipartite = FALSE, shared_start = TRUE,
    keep_runs = TRUE
  )
  withr::local_seed(42)
  single <- blvim(config$costs, config$X, 1.3, 0.02, blvim_initialise(n = 6),
    bipartite = FALSE
  )
  withr::local_seed(42)
  kept <- blvim(config$costs, config$X, 1.3, 0.02, blvim_initialise(n = 6),
    bipartite = FALSE, keep_runs = TRUE
  )
  withr::local_seed(42)
  local <- blvim(config$costs, config$X, 1.3, 0.02, blvim_initialise(n = 6),
    bipartite = FALSE, search = "local",
    greedy_control = blvim_greedy_control(
      random_restarts = 2, perturbation_restarts = 2
    )
  )
  withr::local_seed(42)
  expect_message(
    expect_message(
      greedy <- grid_blvim(config$costs, config$X, c(0.9, 1.2, 1.4),
        c(0.01, 0.05), blvim_initialise(n = 3),
        bipartite = FALSE, search = "greedy",
        greedy_control = blvim_greedy_control(
          random_restarts = 2, perturbation_restarts = 2
        )
      ),
      class = "blvim_single_start"
    ),
    class = "blvim_local_search_skipped"
  )
  ## the generator of the session after the calculations
  after <- stats::runif(1)
  list(
    generated = generated, shared = shared, single = single, kept = kept,
    local = local, greedy = greedy, after = after
  )
}

compare_runs <- function(parallel, sequential) {
  compare_grids(parallel$generated, sequential$generated)
  compare_grids(parallel$shared, sequential$shared)
  expect_identical(
    lapply(parallel$shared, function(s) grid_attractiveness(sim_runs(s))),
    lapply(sequential$shared, function(s) grid_attractiveness(sim_runs(s)))
  )
  for (name in c("single", "kept", "local")) {
    expect_identical(
      attractiveness(parallel[[name]]), attractiveness(sequential[[name]])
    )
    expect_identical(flows(parallel[[name]]), flows(sequential[[name]]))
    expect_identical(sim_logs(parallel[[name]]), sim_logs(sequential[[name]]))
  }
  expect_identical(
    grid_attractiveness(sim_runs(parallel$kept)),
    grid_attractiveness(sim_runs(sequential$kept))
  )
  compare_grids(parallel$greedy, sequential$greedy)
  expect_identical(
    lapply(parallel$greedy, sim_logs), lapply(sequential$greedy, sim_logs)
  )
  expect_identical(parallel$after, sequential$after)
}

test_that("parallel calculations do not depend on the plan (in process)", {
  skip_if_not_installed("future.apply")
  config <- parallel_config()
  sequential <- run_grids(config)
  ## the parallel code, run in the main process: parallel_plan() is forced
  local_mocked_bindings(parallel_plan = function() TRUE)
  local_plan(future::sequential)
  compare_runs(run_grids(config), sequential)
})

test_that("parallel calculations do not depend on the plan (multicore)", {
  skip_on_cran()
  skip_on_os("windows")
  skip_if_not_installed("future.apply")
  skip_if_not(parallelly::supportsMulticore())
  config <- parallel_config()
  sequential <- run_grids(config)
  local_plan(future::multicore, workers = 2)
  expect_true(parallel_plan())
  compare_runs(run_grids(config), sequential)
})

test_that("parallel calculations do not depend on the plan (multisession)", {
  ## the workers load the installed package: only during R CMD check
  skip_on_cran()
  skip_if_not(testthat::is_checking())
  skip_if_not_installed("future.apply")
  config <- parallel_config()
  sequential <- run_grids(config)
  local_plan(future::multisession, workers = 2)
  compare_runs(run_grids(config), sequential)
})

test_that("the greedy search does not depend on the generator of the session", {
  ## a backend may draw from the generator of the session during the
  ## parallel calculation (future.batchtools draws the seed of its registries)
  ## a configuration whose neighbour restarts draw random numbers
  costs <- french_cities_distances[1:20, 1:20] / 1000
  run_greedy <- function() {
    withr::local_seed(42)
    grid_blvim(costs, rep(1, 20), c(1.1, 1.2, 1.4),
      c(0.005, 0.01, 0.02, 0.05),
      bipartite = FALSE, search = "greedy",
      greedy_control = blvim_greedy_control(max_trials = 2)
    )
  }
  reference <- run_greedy()
  local_mocked_bindings(blvim_lapply = function(items, fun, parallel) {
    stats::runif(1)
    lapply(items, fun)
  })
  drawing <- run_greedy()
  compare_grids(drawing, reference)
  expect_identical(lapply(drawing, sim_logs), lapply(reference, sim_logs))
})

test_that("the local search does not depend on the generator of the session", {
  ## as for the greedy search, with the parallel runs of the starting points
  costs <- french_cities_distances[1:30, 1:30] / 1000
  run_local <- function() {
    withr::local_seed(42)
    blvim(costs, rep(1, 30), 1.1, 0.05, blvim_initialise(n = 4),
      bipartite = FALSE, search = "local",
      greedy_control = blvim_greedy_control(max_trials = 2)
    )
  }
  reference <- run_local()
  local_mocked_bindings(blvim_lapply = function(items, fun, parallel) {
    stats::runif(1)
    lapply(items, fun)
  })
  drawing <- run_local()
  expect_identical(attractiveness(drawing), attractiveness(reference))
  expect_identical(sim_logs(drawing), sim_logs(reference))
})

test_that("grid_blvim() reports the single starts of parallel calculations", {
  skip_if_not_installed("future.apply")
  config <- parallel_config()
  local_mocked_bindings(parallel_plan = function() TRUE)
  local_plan(future::sequential)
  withr::local_seed(1)
  expect_snapshot(
    models <- grid_blvim(config$costs, config$X, c(0.5, 0.8, 1.2), 0.02,
      blvim_initialise(n = 3), bipartite = FALSE
    )
  )
  expect_length(models, 3)
})

## a handler of progressr that records the number of steps
## records the progress bars of progressr (one per progressor): message,
## total and last step
local_progress_recorder <- function(.local_envir = parent.frame()) {
  bars <- list()
  recorder <- function(...) {
    progressr::make_progression_handler("record",
      reporter = list(
        initiate = function(config, state, progression, ...) {
          bars[[length(bars) + 1L]] <<- list(
            message = progression$message, total = config$max_steps,
            step = state$step
          )
        },
        update = function(config, state, progression, ...) {
          bars[[length(bars)]]$step <<- state$step
        }
      ),
      enable = TRUE, ...
    )
  }
  withr::local_options(
    progressr.enable = TRUE, progressr.handlers = list(recorder),
    .local_envir = .local_envir
  )
  function() bars
}

test_that("parallel calculations report their progress with progressr", {
  skip_if_not_installed("future.apply")
  skip_if_not_installed("progressr")
  config <- parallel_config()
  local_mocked_bindings(parallel_plan = function() TRUE)
  local_plan(future::sequential)
  ## the cli progress bars write their events
  withr::local_options(cli.progress_handlers_only = "logger")
  for (search in c("independent", "greedy")) {
    bars <- local_progress_recorder()
    withr::local_seed(3)
    events <- capture_output_lines(
      with_progress <- grid_blvim(config$costs, config$X, c(1.1, 1.4),
        c(0.01, 0.02, 0.05), blvim_initialise(n = 2),
        bipartite = FALSE, search = search, progress = TRUE
      )
    )
    ## the calculation of the models, reported by the workers, is completed
    bars <- bars()
    expect_length(bars, 1)
    expect_identical(
      bars[[1]]$message,
      if (search == "greedy") "Phase 1/2: computing models" else
        "Computing models"
    )
    expect_equal(bars[[1]]$total, 6)
    expect_equal(bars[[1]]$step, 6)
    if (search == "independent") {
      expect_length(events, 0)
    } else {
      ## the neighbour restarts, computed by the main process, are shown
      ## with a cli progress bar, created for the first pass (all the
      ## models) and closed at the end of the last one
      expect_length(events, 2)
      expect_match(events[[1]], " 0/6 created$")
      expect_match(events[[2]], " terminated \\(done\\)$")
    }
    withr::local_seed(3)
    without <- grid_blvim(config$costs, config$X, c(1.1, 1.4),
      c(0.01, 0.02, 0.05), blvim_initialise(n = 2),
      bipartite = FALSE, search = search
    )
    compare_grids(with_progress, without)
  }
  ## the default handler: a cli progress bar, created at the start and
  ## closed at the end
  withr::local_options(progressr.handlers = NULL, progressr.enable = TRUE)
  events <- capture_output_lines(
    models <- grid_blvim(config$costs, config$X, 1.1, c(0.01, 0.02),
      bipartite = FALSE, progress = TRUE
    )
  )
  expect_length(models, 2)
  expect_length(events, 2)
  expect_match(events[[1]], " 0/2 created$")
  expect_match(events[[2]], " 2/2 terminated \\(done\\)$")
  ## no bar when progressr is disabled
  withr::local_options(progressr.enable = FALSE)
  expect_length(
    capture_output_lines(
      grid_blvim(config$costs, config$X, 1.1, c(0.01, 0.02),
        bipartite = FALSE, progress = TRUE
      )
    ),
    0
  )
})

test_that("parallel calculations need progressr for their progress", {
  skip_if_not_installed("future.apply")
  config <- parallel_config()
  local_mocked_bindings(
    parallel_plan = function() TRUE, has_progressr = function() FALSE
  )
  local_plan(future::sequential)
  expect_snapshot(
    models <- grid_blvim(config$costs, config$X, 1.1, c(0.01, 0.02),
      bipartite = FALSE, progress = TRUE
    )
  )
  expect_length(models, 2)
})
