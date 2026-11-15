test_that("blvim detects errors", {
  config <- create_locations(4, 5, seed = 2)
  ## not a cost matrix
  expect_error(blvim(config$X, c(config$X, 2), 1.5, 1, config$Z))
  ## not enough rows
  expect_error(blvim(config$costs, c(config$X, 2), 1.5, 1, config$Z))
  ## not enough columns
  expect_error(blvim(config$costs, config$X, 1.5, 1, c(config$Z, 1)))
  ## negative return to scale
  expect_error(blvim(config$costs, config$X, -1.5, 1, config$Z))
  ## negative inverse cost
  expect_error(blvim(config$costs, config$X, 1.5, -1, config$Z))
  ## wrong kappa
  expect_error(blvim(config$costs, config$X, 1.5, 1, config$Z, -2))
  expect_error(blvim(config$costs, config$X, 1.5, 1, config$Z, "A"))
  ## wrong X
  expect_error(blvim(config$costs, c(1, 2, 3 - 4), 1.5, 1, config$Z))
  expect_error(blvim(config$costs, c(1, 2, Inf, 1), 1.5, 1, config$Z))
})

test_that("blvim fulfills its contracts", {
  config <- create_locations(40, 50, seed = 0)
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z, precision = .Machine$double.eps^0.5)
  ## correct dimensions
  expect_equal(dim(flows(model)), c(length(config$X), length(config$Z)))
  ## production constraints
  expect_equal(rowSums(flows(model)), config$X)
  expect_equal(production(model), config$X)
  ## attractiveness should equal to the destination flows
  ## as testthat comparison model is different from ours, we set at relatively
  ## high value of tolerance
  expect_equal(destination_flow(model), attractiveness(model),
    tolerance = 10 * (.Machine$double.eps^0.5)
  )
})

test_that("blvim fulfills its contracts with kappas", {
  config <- create_locations(40, 50, seed = 0)
  for (rep in 1:10) {
    kappas <- runif(length(config$Z), min = 0.5, max = 2)
    model <- blvim(config$costs, config$X, 1.5, 10, config$Z,
      kappa = kappas,
      precision = (.Machine$double.eps^0.5),
      epsilon = 0.1,
    )
    expect_equal(dim(flows(model)), c(length(config$X), length(config$Z)))
    ## production constraints
    expect_equal(rowSums(flows(model)), config$X)
    expect_equal(production(model), config$X)
    ## attractiveness times kappas should equal to the destination flows
    ## as testthat comparison model is different from ours, we set at relatively
    ## high value of tolerance
    expect_equal(destination_flow(model), attractiveness(model) * kappas,
      tolerance = 10 * (.Machine$double.eps^0.5)
    )
    expect_equal(kappas, sim_conversion(model))
  }
})

test_that("blvim computes the BLV model", {
  config <- create_locations(40, 50, seed = 1)
  ## we compare the C++ implementation with a R one
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z)
  r_model <- r_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_equal(flows(model), flows(r_model))
  expect_equal(production(model), production(r_model))
  expect_equal(attractiveness(model), attractiveness(r_model))
})

test_that("blvim computes the quadratic BLV model", {
  config <- create_locations(40, 50, seed = 2)
  ## we compare the C++ implementation with a R one
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z, algorithm = "quadratic")
  r_model <- r_blvim(config$costs, config$X, 1.5, 1, config$Z, quadratic = TRUE)
  expect_equal(flows(model), flows(r_model))
  expect_equal(production(model), production(r_model))
  expect_equal(attractiveness(model), attractiveness(r_model))
})

test_that("blvim obeys to iteration control", {
  config <- create_locations(40, 50, seed = 2)
  for (k in seq(500L, 5000L, by = 500L)) {
    model <- blvim(config$costs, config$X, 1.5, 1, config$Z, iter_max = k)
    expect_lte(sim_iterations(model), k + 1L)
    expect_true(sim_converged(model) == (sim_iterations(model) <= k))
  }
})

test_that("blvim reports consistently the logs and the runs", {
  config <- create_locations(40, 50, seed = 1)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  withr::local_seed(12)
  sample <- sample_weighted_simplex(kappas, C = sum(config$X), n = 75)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    algorithm = "gradient_unit", keep_runs = TRUE
  )
  all_runs <- sim_runs(model)
  expect_length(all_runs, nrow(sample$Z))
  ## check consistency with logs
  expect_equal(sim_logs(model)$run, 1:nrow(sample$Z))
  expect_equal(sim_potential(all_runs), sim_logs(model)$potential)
  expect_equal(sim_iterations(all_runs), sim_logs(model)$iteration)
  expect_equal(sim_converged(all_runs), sim_logs(model)$converged)
  all_diags <- lapply(all_runs, sim_diagnostic)
  expect_equal(sapply(all_diags, function(x) x$cd$status), sim_logs(model)$status)
  expect_equal(sapply(all_diags, function(x) x$cd$duality_gap), sim_logs(model)$gap)
  expect_equal(sapply(all_diags, function(x) x$cd$eval), sim_logs(model)$evaluation)
  ## if we do not keep the runs AND have multiple of thems, sim_runs returns NULL
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    algorithm = "gradient_unit", keep_runs = FALSE
  )
  expect_null(sim_runs(model))
})

test_that("blvim selects the best model", {
  config <- create_locations(40, 50, seed = 12)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  withr::local_seed(12)
  sample <- sample_weighted_simplex(kappas, C = sum(config$X), n = 75)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    algorithm = "gradient_unit", keep_runs = TRUE
  )
  all_runs <- sim_runs(model)
  expect_all_true(sim_potential(all_runs) <= sim_potential(model))
})

test_that("blvim selects the best model with the standard linear algorithm", {
  config <- create_locations(40, 50, seed = 12)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  withr::local_seed(12)
  sample <- sample_weighted_simplex(kappas, C = sum(config$X), n = 75)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    algorithm = "linear", keep_runs = TRUE
  )
  all_runs <- sim_runs(model)
  expect_all_true(sim_potential(all_runs) <= sim_potential(model))
})


test_that("blvim fills run information with a single starting point", {
  config <- create_locations(40, 50, seed = 12)
  kappas <- runif(length(config$Z), min = 0.5, max = 2)
  withr::local_seed(12)
  model <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    algorithm = "gradient_unit"
  )
  all_runs <- sim_runs(model)
  expect_length(all_runs, 1)
  expect_equal(flows(all_runs[[1]]), flows(model))
  expect_equal(attractiveness(all_runs[[1]]), attractiveness(model))
  expect_equal(sim_potential(model), sim_logs(model)$potential)
  expect_equal(sim_iterations(model), sim_logs(model)$iteration)
  expect_equal(sim_converged(model), sim_logs(model)$converged)
  all_diags <- sim_diagnostic(model)
  expect_equal(all_diags$cd$status, sim_logs(model)$status)
  expect_equal(all_diags$cd$duality_gap, sim_logs(model)$gap)
  expect_equal(all_diags$cd$eval, sim_logs(model)$evaluation)
})

test_that("sim_runs keeps the best run of each final configuration", {
  config <- create_locations(20, 25, seed = 21)
  withr::local_seed(21)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 15)
  starts <- rbind(sample$Z, sample$Z[1:3, ])
  model <- blvim(config$costs, config$X, 1.5, 20, starts,
    algorithm = "gradient", keep_runs = TRUE
  )
  logs <- sim_logs(model)
  distinct <- sim_runs(model, unique = TRUE)
  expect_s3_class(distinct, "sim_list")
  expect_length(distinct, max(logs$configuration))
  ## element k is the best run of configuration k
  best <- tapply(logs$potential, logs$configuration, max)
  expect_equal(grid_sim_potential(distinct), as.vector(best))
  expect_equal(flows(distinct[[1]]), flows(model))
  ## the tolerances are passed to sim_logs()
  merged <- sim_runs(model, unique = TRUE, configuration_tolerance = 10)
  expect_length(
    merged,
    max(sim_logs(model, configuration_tolerance = 10)$configuration)
  )
  ## unique = FALSE keeps all the runs
  expect_length(sim_runs(model), nrow(starts))
})

test_that("sim_runs with unique = TRUE handles the special cases", {
  config <- create_locations(20, 25, seed = 22)
  single <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    algorithm = "gradient"
  )
  runs <- sim_runs(single, unique = TRUE)
  expect_length(runs, 1)
  expect_equal(flows(runs[[1]]), flows(single))
  withr::local_seed(22)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 3)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    algorithm = "gradient"
  )
  expect_null(sim_runs(model))
  expect_error(sim_runs(model, unique = TRUE), "keep_runs")
  expect_error(sim_runs(model, unique = NA), "unique")
  expect_error(sim_runs(single, unique = "yes"), "unique")
  expect_error(
    sim_runs(single, unique = TRUE, configuration_tolerance = 0),
    "positive"
  )
})

test_that("reporting error cases", {
  expect_error(sim_runs(list()))
  expect_error(sim_logs(list()))
})

test_that("sim_runs uses the location data of the main model", {
  config <- create_locations(20, 25, seed = 21)
  withr::local_seed(21)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 5)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    algorithm = "gradient", keep_runs = TRUE
  )
  origin <- matrix(runif(40), ncol = 2)
  destination <- matrix(runif(50), ncol = 2)
  origin_positions(model) <- origin
  destination_positions(model) <- destination
  destination_names(model) <- paste0("d", 1:25)
  origin_names(model) <- paste0("o", 1:20)
  for (unique in c(FALSE, TRUE)) {
    runs <- sim_runs(model, unique = unique)
    expect_equal(origin_positions(runs), origin)
    expect_equal(destination_positions(runs), destination)
    expect_equal(origin_names(runs), paste0("o", 1:20))
    expect_equal(destination_names(runs), paste0("d", 1:25))
    expect_equal(destination_positions(runs[[1]]), destination)
    expect_equal(destination_names(runs[[1]]), paste0("d", 1:25))
  }
  runs_df <- sim_df_runs(model, unique = TRUE)
  expect_equal(destination_positions(sim_column(runs_df)), destination)
})

test_that("sim_runs uses the location data of a non bipartite main model", {
  config <- create_locations(15, 15, seed = 23)
  withr::local_seed(23)
  sample <- sample_weighted_simplex(rep(1, 15), C = sum(config$X), n = 5)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    algorithm = "gradient", bipartite = FALSE, keep_runs = TRUE
  )
  positions <- matrix(runif(30), ncol = 2)
  location_positions(model) <- list(
    origin = positions, destination = positions
  )
  location_names(model) <- list(
    origin = letters[1:15], destination = letters[1:15]
  )
  runs <- sim_runs(model, unique = TRUE)
  expect_equal(location_positions(runs), location_positions(model))
  expect_equal(location_names(runs), location_names(model))
})
