## Parallel calculations with future (see R/parallel.R): the results must not
## depend on the plan.

local_plan <- function(strategy, ..., .local_envir = parent.frame()) {
  old <- future::plan(strategy, ...)
  withr::defer(future::plan(old), envir = .local_envir)
}

test_that("parallel_plan() follows the plan of future", {
  skip_if_not_installed("future.apply")
  local_plan(future::sequential)
  expect_false(parallel_plan())
  skip_on_os("windows")
  local_plan(future::multicore, workers = 2)
  expect_identical(parallel_plan(), future::supportsMulticore())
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
  list(generated = generated, shared = shared, single = single, kept = kept)
}

compare_runs <- function(parallel, sequential) {
  compare_grids(parallel$generated, sequential$generated)
  compare_grids(parallel$shared, sequential$shared)
  expect_identical(
    lapply(parallel$shared, function(s) grid_attractiveness(sim_runs(s))),
    lapply(sequential$shared, function(s) grid_attractiveness(sim_runs(s)))
  )
  for (name in c("single", "kept")) {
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
  skip_if_not(future::supportsMulticore())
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
