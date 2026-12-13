test_that("grid_blvim computes the models it is expected to compute", {
  config <- create_locations(25, 20, seed = 8)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.05, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 10000,
    precision = .Machine$double.eps^0.5
  )
  params <- expand.grid(alpha = alphas, beta = betas)
  for (k in seq_len(nrow(params))) {
    a_model <- blvim(config$costs,
      config$X,
      params$alpha[k],
      params$beta[k],
      config$Z,
      iter_max = 10000,
      precision = .Machine$double.eps^0.5
    )
    expect_equal(flows(models[[k]]), flows(a_model))
    expect_equal(attractiveness(models[[k]]), attractiveness(a_model))
  }
})

test_that("grid_blvim obeys to iteration control", {
  config <- create_locations(25, 20, seed = 8)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.05, 0.5, length.out = 4)
  ## the runs at the two largest betas need about 20 to 40 iterations: iter_max
  ## stops some of them, whatever the platform
  for (k in c(5, 10, 15)) {
    models <- grid_blvim(config$costs,
      config$X,
      alphas,
      betas,
      config$Z,
      iter_max = k,
      precision = .Machine$double.eps^0.5
    )
    all_iterations <- sapply(models, sim_iterations)
    expect_true(all(all_iterations <= k + 1))
    expect_true(any(all_iterations == k + 1))
    ## the gradient ascent can also stop before iter_max without converging
    ## (stalled steps or failed line search) and can converge on its last
    ## iteration: the statuses tell why each run stopped
    all_status <- sapply(models, \(model) sim_logs(model)$status)
    expect_equal(sapply(models, sim_converged), all_status == "converged")
    expect_true(all(all_status[all_iterations == k + 1] %in%
      c("converged", "maximum iteration reached")))
    expect_true(all(all_status[all_iterations <= k] %in%
      c("converged", "stalled", "line search failed")))
  }
})

test_that("grid_blvim shares generated starting points when asked to", {
  config <- create_locations(10, 8, seed = 3)
  alphas <- c(1.25, 1.5)
  betas <- c(2, 4)
  n_calls <- 0L
  contexts <- list()
  generator <- function(context) {
    n_calls <<- n_calls + 1L
    contexts[[n_calls]] <<- context
    U <- matrix(stats::runif(3 * context$n_destinations), nrow = 3)
    U <- U / rowSums(U)
    sweep(U * context$X_tot, 2, context$kappa, "/")
  }
  withr::local_seed(42)
  shared <- grid_blvim(config$costs, config$X, alphas, betas, generator,
    shared_start = TRUE
  )
  expect_identical(n_calls, 1L)
  expect_identical(contexts[[1]]$alpha, alphas)
  expect_identical(contexts[[1]]$beta, betas)
  starts <- lapply(seq_along(shared), function(k) {
    initial_attractiveness(shared[[k]])
  })
  ## the selected start of each model is one of the shared ones
  withr::local_seed(42)
  all_starts <- generator(blvim_context(
    config$costs, config$X, alphas, betas, 1, TRUE
  ))
  for (k in seq_along(shared)) {
    expect_true(any(apply(all_starts, 1, function(z) {
      isTRUE(all.equal(z, starts[[k]]))
    })))
  }
  params <- expand.grid(alpha = alphas, beta = betas)
  for (k in seq_len(nrow(params))) {
    a_model <- blvim(
      config$costs, config$X, params$alpha[k], params$beta[k],
      all_starts
    )
    expect_equal(attractiveness(shared[[k]]), attractiveness(a_model))
  }
  n_calls <- 0L
  not_shared <- grid_blvim(config$costs, config$X, alphas, betas, generator)
  expect_identical(n_calls, length(not_shared))
})

test_that("grid_blvim shares starting points from blvim_initialise()", {
  config <- create_locations(10, 8, seed = 3)
  withr::local_seed(1)
  shared <- grid_blvim(config$costs, config$X, c(1.25, 1.5), c(2, 4),
    blvim_initialise(n = 4),
    shared_start = TRUE
  )
  withr::local_seed(1)
  all_starts <- blvim_simplex_initialise(
    blvim_context(config$costs, config$X, 1, 1, 1, TRUE),
    n = 4
  )$Z
  for (k in seq_along(shared)) {
    expect_true(any(apply(all_starts, 1, function(z) {
      isTRUE(all.equal(z, initial_attractiveness(shared[[k]])))
    })))
  }
})

test_that("grid_blvim validates shared_start", {
  config <- create_locations(10, 8, seed = 3)
  expect_error(
    grid_blvim(config$costs, config$X, 1.5, 2, shared_start = NA),
    "shared_start"
  )
})

test_that("grid_blvim validates its inputs before the calculation", {
  config <- create_locations(10, 8, seed = 3)
  costs <- config$costs
  X <- config$X
  for (search in c("independent", "greedy")) {
    expect_error(
      grid_blvim(costs, X, numeric(), 2, search = search),
      "alphas"
    )
    expect_error(
      grid_blvim(costs, X, 1.5, numeric(), search = search),
      "betas"
    )
    ## all the values are checked (only the largest beta was checked by the
    ## greedy search)
    expect_error(
      grid_blvim(costs, X, 1.5, c(-1, 2), search = search),
      "betas. contains -1"
    )
    expect_error(
      grid_blvim(costs, X, 1.5, c(NA, 2), search = search),
      "betas"
    )
    expect_error(
      grid_blvim(costs, X, c(1.5, -1), 2, search = search),
      "alphas"
    )
    expect_error(
      grid_blvim(costs, X, 1.5, 2, kappa = c(1, 2), search = search),
      "kappa"
    )
    Z <- config$Z
    Z[1] <- NA
    expect_error(
      grid_blvim(costs, X, 1.5, 2, Z, search = search),
      "non-negative"
    )
  }
  expect_error(grid_blvim(costs, X, 1.5, 2, progress = NA), "progress")
  expect_error(grid_blvim(costs, X, 1.5, 2, iter_max = 1.5), "iter_max")
})

test_that("grid_blvim keeps the runs when asked to", {
  config <- create_locations(10, 8, seed = 3)
  withr::local_seed(5)
  starts <- matrix(stats::runif(3 * 8), nrow = 3)
  starts <- starts / rowSums(starts) * sum(config$X)
  alphas <- c(1.25, 1.5)
  betas <- c(2, 4)
  with_runs <- grid_blvim(config$costs, config$X, alphas, betas, starts,
    keep_runs = TRUE
  )
  without_runs <- grid_blvim(config$costs, config$X, alphas, betas, starts)
  params <- expand.grid(alpha = alphas, beta = betas)
  for (k in seq_along(with_runs)) {
    runs <- sim_runs(with_runs[[k]])
    expect_s3_class(runs, "sim_list")
    expect_length(runs, nrow(starts))
    a_model <- blvim(config$costs, config$X, params$alpha[k], params$beta[k],
      starts,
      keep_runs = TRUE
    )
    expect_equal(
      grid_attractiveness(runs),
      grid_attractiveness(sim_runs(a_model))
    )
    expect_null(sim_runs(without_runs[[k]]))
  }
  expect_error(
    grid_blvim(config$costs, config$X, 1.5, 2, keep_runs = NA),
    "keep_runs"
  )
})

test_that("the workers do not send back the content common to the models", {
  config <- list(
    costs = french_cities_distances[1:15, 1:15] / 1000, X = rep(1, 15)
  )
  withr::local_seed(1)
  origin_data <- list(positions = matrix(stats::runif(30), ncol = 2))
  Z <- matrix(stats::runif(3 * 15, min = 0.5, max = 1.5), nrow = 3)
  ## independent search: the models without costs and location data
  task <- grid_independent_task(
    config$costs, config$X, 1, FALSE, origin_data, origin_data, 0.01, 5000,
    1e-6,
    "automatic", blvim_gradient_control(),
    keep_runs = TRUE, active_tolerance = 1e-5
  )
  computed <- task(list(alpha = 1.3, beta = 0.02, Z = Z))$value
  expect_null(computed$costs)
  expect_null(computed$origin)
  expect_null(computed$destination)
  expect_null(attr(computed$runs, "common"))
  restored <- grid_restore_model(
    computed, grid_common(config$costs, FALSE, origin_data, origin_data)
  )
  model <- blvim(config$costs, config$X, 1.3, 0.02, Z,
    bipartite = FALSE, origin_data = origin_data,
    destination_data = origin_data, keep_runs = TRUE
  )
  sorted <- function(sim) unclass(sim)[sort(names(sim))]
  expect_identical(sorted(restored), sorted(model))
  ## greedy search: the runs of the models without the settings
  task <- greedy_alpha_task(
    config$costs, config$X, c(0.01, 0.05), Z, 1, FALSE, NULL, NULL, 0.01,
    5000, 1e-6, "automatic", blvim_gradient_control(),
    blvim_greedy_control(random_restarts = 0),
    active_tolerance = 1e-5, keep_runs = FALSE,
    destination_distances = NULL
  )
  searched <- task(list(alpha = 1.3, stream = rng_streams(1L)[[1L]]))
  expect_length(searched$value, 2L)
  expect_named(searched$value[[1L]], c("runs", "best"))
})
