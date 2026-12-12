test_that("blvim_greedy_control validates its parameters", {
  control <- blvim_greedy_control()
  expect_s3_class(control, "blvim_greedy_control")
  expect_null(control$max_trials)
  expect_identical(blvim_greedy_control(max_trials = 7)$max_trials, 7L)
  expect_null(control$tolerance)
  expect_error(blvim_greedy_control(max_trials = 0), "max_trials")
  expect_error(blvim_greedy_control(max_trials = 1.5), "max_trials")
  expect_error(blvim_greedy_control(max_trials = c(5, 6)), "max_trials")
  expect_error(blvim_greedy_control(activation_weight = 1), "activation_weight")
  expect_error(
    blvim_greedy_control(activation_weight = "a"), "activation_weight"
  )
  expect_error(
    blvim_greedy_control(activation_weight = c(0.1, 0.2)), "activation_weight"
  )
  expect_identical(control$activation_weight, "min")
  expect_identical(
    blvim_greedy_control(activation_weight = 0.05)$activation_weight, 0.05
  )
  expect_error(blvim_greedy_control(swaps = NA), "swaps")
  expect_error(blvim_greedy_control(max_moves = -1), "max_moves")
  expect_error(blvim_greedy_control(neighbours = 1), "neighbours")
  expect_error(blvim_greedy_control(tolerance = -1), "tolerance")
  expect_error(blvim_greedy_control(tolerance = c(1, 2)), "tolerance")
})

test_that("greedy_activation_scores give the flow per unit of Z^alpha", {
  config <- create_locations(10, 15, seed = 3)
  Z <- config$Z
  kappa <- seq(1, 2, length.out = 15)
  W <- exp(-2 * config$costs)
  S <- W %*% (Z^1.3)
  expected <- colSums(config$X / as.vector(S) * W) / kappa
  expect_equal(
    exp(greedy_activation_scores(config$costs, config$X, 1.3, 2, Z, kappa)),
    expected
  )
})

test_that("greedy_large_beta_z sends productions to the cheapest destination", {
  costs <- rbind(c(1, 2, 3), c(3, 1, 2), c(1, 0, 4), c(0, 5, 5))
  expect_equal(
    greedy_large_beta_z(costs, c(1, 2, 3, 4), c(1, 2, 1)),
    c(5, 2.5, 0)
  )
})

test_that("greedy_large_beta_z splits the production of tied destinations", {
  costs <- rbind(c(1, 1, 3), c(2, 2, 2), c(0, 0, 4), c(5, 0, 5))
  X <- c(2, 3, 4, 1)
  kappa <- c(1, 2, 1)
  expected <- c(1 + 1 + 2, (1 + 1 + 2 + 1) / 2, 1)
  expect_equal(greedy_large_beta_z(costs, X, kappa), expected)
  ## independent of the order of the destinations
  perm <- c(3, 1, 2)
  expect_equal(
    greedy_large_beta_z(costs[, perm], X, kappa[perm]), expected[perm]
  )
  ## ties up to a relative tolerance only
  costs <- rbind(c(1, 1 + 1e-12, 2), c(1, 1 + 1e-6, 2))
  expect_equal(greedy_large_beta_z(costs, c(2, 4), 1), c(5, 1, 0))
})

test_that("greedy_candidates keeps the first candidates and samples the rest", {
  expect_equal(greedy_candidates(c(5, 3, 1), 4), c(5, 3, 1))
  withr::local_seed(1)
  chosen <- greedy_candidates(101:120, 5)
  expect_length(chosen, 5)
  expect_equal(chosen[1:3], 101:103)
  expect_true(all(chosen[4:5] %in% 104:120))
  expect_false(anyDuplicated(chosen) > 0)
  ## a single random candidate
  chosen <- greedy_candidates(c(7, 9, 20), 2)
  expect_equal(chosen[1], 7)
  expect_true(chosen[2] %in% c(9, 20))
})

test_that("grid_blvim greedy search follows beta and records the moves", {
  distances <- french_cities_distances[1:15, 1:15] / 1000
  production <- rep(1, 15)
  attractiveness <- log(french_cities$area[1:15])
  alphas <- c(0.9, 1.5)
  betas <- c(2, 8, 1, 4) / 400
  withr::local_seed(1)
  ## a single message for the values of alpha without local search
  skipped <- 0L
  greedy <- withCallingHandlers(
    grid_blvim(distances, production, alphas, betas,
      attractiveness,
      bipartite = FALSE, search = "greedy"
    ),
    blvim_local_search_skipped = function(cnd) {
      skipped <<- skipped + 1L
      expect_identical(cnd$alpha, 0.9)
      rlang::cnd_muffle(cnd)
    }
  )
  expect_identical(skipped, 1L)
  expect_s3_class(greedy, "sim_list")
  params <- expand.grid(alpha = alphas, beta = betas)
  expect_equal(sapply(greedy, return_to_scale), params$alpha)
  expect_equal(sapply(greedy, inverse_cost), params$beta)
  expect_true(all(grid_sim_converged(greedy)))
  ## not worse than 20 random starts per model (only the first one is used
  ## for alpha < 1)
  withr::local_seed(1)
  expect_message(
    independent <- grid_blvim(distances, production, alphas, betas,
      blvim_initialise(n = 20),
      bipartite = FALSE
    ),
    class = "blvim_single_start"
  )
  expect_true(all(
    grid_sim_potential(greedy) >= grid_sim_potential(independent) - 1e-6
  ))
  ## logs: the largest beta starts from the large beta configuration and Z,
  ## the other ones from the previous maximum
  logs <- sim_logs(greedy[[4]]) ## alpha = 1.5, largest beta
  expect_equal(logs$move[1:2], c("large beta", "start"))
  expect_true(all(
    c("move", "destinations", "accepted", "selected") %in% names(logs)
  ))
  expect_equal(sum(logs$selected), 1L)
  expect_equal(
    logs$potential[logs$selected], sim_potential(greedy[[4]]),
    tolerance = 1e-8
  )
  for (k in c(2, 6, 8)) {
    logs <- sim_logs(greedy[[k]])
    expect_equal(logs$move[1], "warm start")
    expect_true(all(
      logs$move[-1] %in% c("kill", "activate", "swap", "neighbour")
    ))
    ## the selected run is the last accepted move (or the warm start)
    accepted <- which(logs$accepted)
    expect_equal(
      which(logs$selected),
      if (length(accepted) == 0) 1L else max(accepted)
    )
  }
  ## alpha < 1: no local search
  expect_equal(nrow(sim_logs(greedy[[1]])), 1L)
  expect_equal(sim_logs(greedy[[1]])$move, "warm start")
  ## without neighbour restarts
  withr::local_seed(1)
  expect_message(
    no_neighbours <- grid_blvim(distances, production, alphas, betas,
      attractiveness,
      bipartite = FALSE, search = "greedy",
      greedy_control = blvim_greedy_control(neighbours = FALSE)
    ),
    class = "blvim_local_search_skipped"
  )
  all_moves <- unlist(lapply(no_neighbours, function(s) sim_logs(s)$move))
  expect_false(any(all_moves == "neighbour"))
  expect_true(all(
    grid_sim_potential(greedy) >= grid_sim_potential(no_neighbours) - 1e-8
  ))
})

test_that("grid_blvim greedy search options", {
  config <- create_locations(12, 10, seed = 5)
  withr::local_seed(2)
  greedy <- grid_blvim(config$costs, config$X, 1.3, c(2, 5),
    blvim_initialise(n = 3),
    search = "greedy", keep_runs = TRUE,
    greedy_control = blvim_greedy_control(max_trials = 2, swaps = FALSE)
  )
  logs <- sim_logs(greedy[[2]])
  expect_equal(logs$move[1:4], c("large beta", rep("start", 3)))
  expect_false(any(logs$move == "swap"))
  expect_true(all(table(logs$move[logs$move != "start"]) <= 4))
  expect_length(sim_runs(greedy[[2]]), nrow(logs))
  ## no moves at all
  greedy <- grid_blvim(config$costs, config$X, 1.3, c(2, 5), config$Z,
    search = "greedy",
    greedy_control = blvim_greedy_control(max_moves = 0, swaps = FALSE)
  )
  expect_false(any(sim_logs(greedy[[1]])$accepted))
  ## errors
  expect_error(
    grid_blvim(config$costs, config$X, 1.3, 2, config$Z,
      search = "greedy", greedy_control = list()
    ),
    "blvim_greedy_control"
  )
  expect_error(
    grid_blvim(config$costs, config$X, 1.3, 2, config$Z, search = "bla")
  )
})

test_that("grid_blvim greedy search without starting points or moves", {
  config <- create_locations(12, 10, seed = 5)
  ## default starting points
  for (bipartite in c(TRUE, FALSE)) {
    costs <- if (bipartite) config$costs else config$costs[1:10, ]
    X <- if (bipartite) config$X else config$X[1:10]
    greedy <- grid_blvim(costs, X, 1.3, c(2, 5),
      bipartite = bipartite, search = "greedy", keep_runs = TRUE
    )
    logs <- sim_logs(greedy[[2]])
    expect_equal(logs$move[1:2], c("large beta", "start"))
    expect_equal(
      initial_attractiveness(sim_runs(greedy[[2]])[[2]]),
      if (bipartite) rep(sum(X) / 10, 10) else X,
      ignore_attr = TRUE
    )
  }
  ## a huge tolerance rejects all the moves
  greedy <- grid_blvim(config$costs, config$X, 1.3, c(2, 5), config$Z,
    search = "greedy",
    greedy_control = blvim_greedy_control(tolerance = 1e6)
  )
  expect_false(any(sim_logs(greedy[[1]])$accepted))
  expect_false(any(sim_logs(greedy[[2]])$accepted))
})

test_that("greedy_try_moves does nothing without candidates", {
  model_runs <- greedy_add_run(
    greedy_runs(), list(U = rep(0.25, 4)), "start", NA_character_
  )
  model_runs$best <- 1L
  setup <- list(greedy = blvim_greedy_control(), active_tolerance = 1e-5)
  none <- list(model_runs = model_runs, improved = NA_integer_)
  expect_identical(greedy_try_moves(setup, 1, model_runs, "activate"), none)
  expect_identical(greedy_try_moves(setup, 1, model_runs, "swap"), none)
  model_runs$runs[[1]]$U <- c(1, 0, 0, 0)
  none$model_runs <- model_runs
  expect_identical(greedy_try_moves(setup, 1, model_runs, "kill"), none)
})

test_that("greedy_add_run adds runs without changing the best one", {
  model_runs <- greedy_runs()
  expect_identical(model_runs, list(runs = list(), best = NA_integer_))
  model_runs <- greedy_add_run(model_runs, list(potential = 1), "start", NA)
  model_runs <- greedy_add_run(model_runs, list(potential = 2), "kill", "3",
    accepted = TRUE
  )
  expect_length(model_runs$runs, 2)
  expect_identical(model_runs$best, NA_integer_)
  expect_identical(model_runs$runs[[2]],
    list(potential = 2, move = "kill", destinations = "3", accepted = TRUE)
  )
  expect_false(model_runs$runs[[1]]$accepted)
  model_runs$best <- 2L
  expect_identical(greedy_best_run(model_runs), model_runs$runs[[2]])
})

test_that("greedy_destination_distances compares the costs of destinations", {
  costs <- rbind(c(0, 1, Inf), c(2, 4, 3))
  distances <- greedy_destination_distances(costs)
  expect_equal(diag(distances), c(0, 0, 0))
  expect_equal(distances[1, 2], 1.5)
  expect_equal(distances[1, 3], 1)
  expect_equal(distances, t(distances))
  costs <- rbind(c(0, Inf), c(Inf, 1))
  expect_equal(greedy_destination_distances(costs)[1, 2], Inf)
})

## a progress reporter (see grid_progress()) that records the passes of its
## phases in passes
local_pass_recorder <- function() {
  passes <- list()
  list(
    report = list(
      phase = function(total, label, compute) compute(function() NULL),
      passes = function(label, compute) {
        compute(function(pass, total) {
          passes[[pass]] <<- list(
            label = label, pass = pass, total = total, steps = 0
          )
          function() passes[[pass]]$steps <<- passes[[pass]]$steps + 1
        })
      }
    ),
    passes = function() passes
  )
}

test_that("the phases of the greedy search have their own progress bars", {
  ## the cli progress bars write their events
  withr::local_options(cli.progress_handlers_only = "logger")
  costs <- french_cities_distances[1:15, 1:15] / 1000
  withr::local_seed(3)
  events <- capture_output_lines(
    with_progress <- grid_blvim(costs, rep(1, 15), c(1.1, 1.4),
      c(0.01, 0.02, 0.05), blvim_initialise(n = 2),
      bipartite = FALSE, search = "greedy", progress = TRUE
    )
  )
  ## the bar of the models is completed, then the bar of the neighbour
  ## restarts is created for the first pass (all the models) and closed at
  ## the end of the last one
  expect_length(events, 4)
  expect_match(events[[1]], " 0/6 created$")
  expect_match(events[[2]], " 6/6 terminated \\(done\\)$")
  expect_match(events[[3]], " 0/6 created$")
  expect_match(events[[4]], " terminated \\(done\\)$")
  ## same results without progress bars
  withr::local_seed(3)
  without <- grid_blvim(costs, rep(1, 15), c(1.1, 1.4),
    c(0.01, 0.02, 0.05), blvim_initialise(n = 2),
    bipartite = FALSE, search = "greedy"
  )
  expect_identical(
    grid_attractiveness(with_progress), grid_attractiveness(without)
  )
  ## a single phase without neighbour restarts
  events <- capture_output_lines(
    grid_blvim(costs, rep(1, 15), c(1.1, 1.4), c(0.01, 0.02, 0.05),
      bipartite = FALSE, search = "greedy", progress = TRUE,
      greedy_control = blvim_greedy_control(neighbours = FALSE)
    )
  )
  expect_length(events, 2)
})

test_that("greedy neighbour restarts improve a model from its neighbours", {
  ## two models of the same parameters (as neighbours on the grid): the
  ## second one is restarted from the better maximum of the first one
  config <- create_locations(12, 10, seed = 5)
  setup <- greedy_alpha(config$costs, config$X, 1.3, c(2, 2), config$Z,
    1, TRUE, NULL, NULL, 0.01, 5000, 1e-6, "automatic",
    blvim_gradient_control(), blvim_greedy_control(swaps = FALSE),
    active_tolerance = 1e-5
  )$setup
  ## a vertex (strict local maximum) of low potential
  vertices <- lapply(1:10, function(j) {
    greedy_ascent(setup, 2, replace(rep(0, 10), j, sum(config$X)))
  })
  worst <- which.min(vapply(vertices, function(r) r$potential, 1))
  low <- greedy_add_run(greedy_runs(), vertices[[worst]], "start", NA)
  low$best <- 1L
  high <- greedy_add_run(
    greedy_runs(), greedy_ascent(setup, 2, config$Z), "start", NA
  )
  high$best <- 1L
  expect_gt(high$runs[[1]]$potential, low$runs[[1]]$potential)
  restarted <- greedy_neighbour_restarts(list(setup), c(2, 2), list(low, high))
  ## each pass is a phase of the progress reporter, with one step per
  ## restarted model, and the progress does not change the results
  reporter <- local_pass_recorder()
  expect_identical(
    greedy_neighbour_restarts(
      list(setup), c(2, 2), list(low, high), reporter$report
    ),
    restarted
  )
  ## pass 1 improves the first model from the second one, then the second
  ## one from the improved first one; pass 2 restarts both again, without
  ## change
  label <- "Phase 2/2: neighbour restarts"
  expect_identical(reporter$passes(), list(
    list(label = label, pass = 1L, total = 2L, steps = 2),
    list(label = label, pass = 2L, total = 2L, steps = 2)
  ))
  ## the models without local maxima are not restarted
  concave <- setup
  concave$with_moves <- FALSE
  reporter <- local_pass_recorder()
  one_pass <- greedy_neighbour_restarts(
    list(concave, setup), 2, list(high, low), reporter$report
  )
  expect_identical(reporter$passes(), list(
    list(label = label, pass = 1L, total = 1L, steps = 1)
  ))
  ## without models to restart, no pass
  reporter <- local_pass_recorder()
  expect_identical(
    greedy_neighbour_restarts(
      list(concave), 2, list(high), reporter$report
    ),
    list(high)
  )
  expect_length(reporter$passes(), 0)
  expect_length(one_pass[[1]]$runs, 1)
  expect_true(one_pass[[2]]$runs[[2]]$accepted)
  ## the inputs are not modified
  expect_length(low$runs, 1)
  low <- restarted[[1]]
  high <- restarted[[2]]
  expect_equal(low$runs[[2]]$move, "neighbour")
  expect_true(low$runs[[2]]$accepted)
  ## the second model is then improved from the first one
  expect_true(high$runs[[2]]$accepted)
  expect_gte(low$runs[[low$best]]$potential, high$runs[[1]]$potential)
  ## both models end at the same maximum
  expect_equal(
    low$runs[[low$best]]$potential, high$runs[[high$best]]$potential,
    tolerance = 1e-6
  )
})

test_that("blvim_greedy_control validates the improvement", {
  expect_identical(blvim_greedy_control()$improvement, "first")
  expect_identical(
    blvim_greedy_control(improvement = "best")$improvement, "best"
  )
  expect_error(blvim_greedy_control(improvement = "worst"), "improvement")
})

test_that("the best improvement accepts the best move of a round", {
  config <- create_locations(12, 10, seed = 5)
  setup <- greedy_alpha(config$costs, config$X, 1.3, 2, config$Z,
    1, TRUE, NULL, NULL, 0.01, 5000, 1e-6, "automatic",
    blvim_gradient_control(),
    blvim_greedy_control(improvement = "best", max_moves = 1),
    active_tolerance = 1e-5
  )$setup
  ## from a vertex, only reactivations are possible
  vertex <- greedy_ascent(setup, 2, replace(rep(0, 10), 1, sum(config$X)))
  model_runs <- greedy_add_run(greedy_runs(), vertex, "start", NA)
  model_runs$best <- 1L
  searched <- greedy_local_search(setup, 2, model_runs)
  trials <- searched$runs[-1]
  ## all the reactivations are tried (fewer candidates than max_trials)
  expect_length(trials, 9)
  expect_true(all(vapply(trials, function(r) r$move, "") == "activate"))
  potentials <- vapply(trials, function(r) r$potential, 1)
  accepted <- vapply(trials, function(r) r$accepted, TRUE)
  expect_equal(sum(accepted), 1)
  expect_equal(which(accepted), which.max(potentials))
  expect_equal(searched$best, which.max(potentials) + 1L)
  ## the first improvement stops at the first improving reactivation
  setup$greedy <- blvim_greedy_control(max_moves = 1)
  searched_first <- greedy_local_search(setup, 2, model_runs)
  first_trials <- searched_first$runs[-1]
  expect_true(first_trials[[length(first_trials)]]$accepted)
  expect_lte(length(first_trials), 9)
})

test_that("the best improvement gives consistent logs on a grid", {
  config <- create_locations(15, 20, seed = 8)
  withr::local_seed(3)
  models <- grid_blvim(config$costs, config$X, c(1.2, 1.5), c(1, 4),
    config$Z,
    search = "greedy",
    greedy_control = blvim_greedy_control(improvement = "best")
  )
  for (model in models) {
    logs <- sim_logs(model)
    best <- logs$potential[logs$selected]
    ## no trial is better than the selected run, up to the acceptance
    ## threshold (ten times the precision, relative)
    threshold <- 1e-5 * max(1, sum(config$X), abs(best))
    expect_gte(best, max(logs$potential) - threshold)
    accepted_moves <- logs$move[logs$accepted]
    moves <- c("kill", "activate", "swap", "neighbour")
    expect_true(all(accepted_moves %in% moves))
  }
})

test_that("blvim_greedy_control validates the random restarts", {
  control <- blvim_greedy_control()
  expect_identical(control$random_restarts, 0L)
  expect_identical(control$random_spread, 2L)
  control <- blvim_greedy_control(random_restarts = 3, random_spread = 0)
  expect_identical(control$random_restarts, 3L)
  expect_identical(control$random_spread, 0L)
  expect_error(blvim_greedy_control(random_restarts = -1), "random_restarts")
  expect_error(blvim_greedy_control(random_restarts = 1.5), "random_restarts")
  expect_error(blvim_greedy_control(random_spread = -1), "random_spread")
  expect_error(blvim_greedy_control(random_spread = NA), "random_spread")
})

test_that("random restarts start from faces around the current maximum", {
  config <- create_locations(12, 10, seed = 5)
  setup <- greedy_alpha(config$costs, config$X, 1.3, 2, config$Z,
    1, TRUE, NULL, NULL, 0.01, 5000, 1e-6, "automatic",
    blvim_gradient_control(),
    blvim_greedy_control(max_moves = 0, random_restarts = 6, random_spread = 1),
    active_tolerance = 1e-5
  )$setup
  vertex <- greedy_ascent(setup, 2, replace(rep(0, 10), 1, sum(config$X)))
  model_runs <- greedy_add_run(greedy_runs(), vertex, "start", NA)
  model_runs$best <- 1L
  ## no restart: no change and no random number drawn
  setup_none <- setup
  setup_none$greedy$random_restarts <- 0L
  withr::local_seed(4)
  seed <- .Random.seed
  expect_identical(
    greedy_random_restarts(setup_none, 2, model_runs), model_runs
  )
  expect_identical(.Random.seed, seed)
  restarted <- greedy_random_restarts(setup, 2, model_runs)
  runs <- restarted$runs
  ## max_moves = 0: no local search after the accepted restarts
  expect_length(runs, 7)
  expect_true(all(vapply(runs[-1], function(r) r$move, "") == "random"))
  best <- 1L
  for (k in 2:7) {
    current <- runs[[best]]
    n_active <- sum(current$U > 1e-5)
    size <- as.integer(runs[[k]]$destinations)
    expect_gte(size, max(1, n_active - 1))
    expect_lte(size, min(10, n_active + 1))
    start <- runs[[k]]$initial_Z
    expect_equal(sum(start > 0), size)
    expect_equal(sum(start), sum(config$X))
    threshold <- greedy_threshold(setup, current$potential)
    accepted <- runs[[k]]$potential > current$potential + threshold
    expect_identical(runs[[k]]$accepted, accepted)
    if (accepted) {
      best <- k
    }
  }
  expect_identical(restarted$best, best)
  ## a single vertex is a poor maximum: some restart improves it
  expect_gt(best, 1L)
})

test_that("random restarts are recorded in the logs of the greedy search", {
  config <- create_locations(15, 20, seed = 8)
  withr::local_seed(5)
  expect_message(
    models <- grid_blvim(config$costs, config$X, c(0.9, 1.5), c(1, 4),
      config$Z,
      search = "greedy",
      greedy_control = blvim_greedy_control(
        random_restarts = 3, neighbours = FALSE
      )
    ),
    class = "blvim_local_search_skipped"
  )
  for (k in seq_along(models)) {
    logs <- sim_logs(models[[k]])
    n_random <- sum(logs$move == "random")
    expect_equal(n_random, if (return_to_scale(models[[k]]) > 1) 3 else 0)
    best <- logs$potential[logs$selected]
    threshold <- 1e-5 * max(1, sum(config$X), abs(best))
    expect_gte(best, max(logs$potential) - threshold)
  }
})

test_that("blvim_greedy_control validates the restarts around the maximum", {
  control <- blvim_greedy_control()
  expect_identical(control$perturbation_restarts, 0L)
  expect_identical(control$perturbation_size, 2L)
  control <- blvim_greedy_control(
    perturbation_restarts = 4, perturbation_size = 1
  )
  expect_identical(control$perturbation_restarts, 4L)
  expect_identical(control$perturbation_size, 1L)
  expect_error(
    blvim_greedy_control(perturbation_restarts = -1), "perturbation_restarts"
  )
  expect_error(
    blvim_greedy_control(perturbation_restarts = 1.5), "perturbation_restarts"
  )
  expect_error(
    blvim_greedy_control(perturbation_size = 0), "perturbation_size"
  )
  expect_error(
    blvim_greedy_control(perturbation_size = NA), "perturbation_size"
  )
})

test_that("greedy_perturbation draws at least two changes", {
  withr::local_seed(2)
  active <- c(2, 5, 7)
  inactive <- c(1, 3, 4, 6, 8)
  changes <- replicate(200, greedy_perturbation(active, inactive, 2),
    simplify = FALSE
  )
  removed <- lapply(changes, `[[`, "removed")
  added <- lapply(changes, `[[`, "added")
  expect_true(all(unlist(removed) %in% active))
  expect_true(all(unlist(added) %in% inactive))
  expect_false(any(vapply(removed, anyDuplicated, 1L) > 0))
  expect_false(any(vapply(added, anyDuplicated, 1L) > 0))
  sizes <- paste(lengths(removed), lengths(added))
  ## all the pairs (r, a) with r, a <= 2 and r + a >= 2, and only them
  expect_setequal(sizes, c("0 2", "1 1", "1 2", "2 0", "2 1", "2 2"))
  ## at least one active destination remains
  change <- greedy_perturbation(4, c(1, 2, 3), 3)
  expect_length(change$removed, 0)
  expect_gte(length(change$added), 2)
  ## no perturbation possible: no random number drawn
  seed <- .Random.seed
  expect_null(greedy_perturbation(1, 2, 2))
  expect_identical(.Random.seed, seed)
})

test_that("restarts around the maximum perturb its active destinations", {
  config <- create_locations(12, 10, seed = 5)
  setup <- greedy_alpha(config$costs, config$X, 1.3, 2, config$Z,
    1, TRUE, NULL, NULL, 0.01, 5000, 1e-6, "automatic",
    blvim_gradient_control(),
    blvim_greedy_control(max_moves = 0, perturbation_restarts = 8),
    active_tolerance = 1e-5
  )$setup
  start <- greedy_ascent(setup, 2, config$Z)
  model_runs <- greedy_add_run(greedy_runs(), start, "start", NA)
  model_runs$best <- 1L
  ## no restart: no change and no random number drawn
  setup_none <- setup
  setup_none$greedy$perturbation_restarts <- 0L
  withr::local_seed(4)
  seed <- .Random.seed
  expect_identical(
    greedy_perturbation_restarts(setup_none, 2, model_runs), model_runs
  )
  expect_identical(.Random.seed, seed)
  restarted <- greedy_perturbation_restarts(setup, 2, model_runs)
  runs <- restarted$runs
  ## max_moves = 0: no local search after the accepted restarts
  expect_length(runs, 9)
  expect_true(all(vapply(runs[-1], function(r) r$move, "") == "perturbation"))
  best <- 1L
  for (k in 2:9) {
    current <- runs[[best]]
    active <- which(current$U > 1e-5)
    tokens <- strsplit(runs[[k]]$destinations, " ")[[1]]
    removed <- as.integer(sub("-", "", grep("^-", tokens, value = TRUE)))
    added <- as.integer(sub("+", "", grep("^[+]", tokens, value = TRUE),
      fixed = TRUE
    ))
    expect_true(all(removed %in% active))
    expect_false(any(added %in% active))
    expect_lte(length(removed), min(2, length(active) - 1))
    expect_lte(length(added), 2)
    expect_gte(length(removed) + length(added), 2)
    start <- runs[[k]]$initial_Z
    expect_equal(sum(start), sum(config$X))
    expect_true(all(start[removed] == 0))
    expect_true(all(start[added] > 0))
    ## the other destinations keep their relative values
    kept <- setdiff(active, removed)
    expect_equal(
      start[kept] / sum(start[kept]), current$U[kept] / sum(current$U[kept])
    )
    threshold <- greedy_threshold(setup, current$potential)
    accepted <- runs[[k]]$potential > current$potential + threshold
    expect_identical(runs[[k]]$accepted, accepted)
    if (accepted) {
      best <- k
    }
  }
  expect_identical(restarted$best, best)
})

test_that("restarts around the maximum are recorded in the logs", {
  config <- create_locations(15, 20, seed = 8)
  withr::local_seed(5)
  expect_message(
    models <- grid_blvim(config$costs, config$X, c(0.9, 1.5), c(1, 4),
      config$Z,
      search = "greedy",
      greedy_control = blvim_greedy_control(
        perturbation_restarts = 3, neighbours = FALSE
      )
    ),
    class = "blvim_local_search_skipped"
  )
  for (k in seq_along(models)) {
    logs <- sim_logs(models[[k]])
    n_perturbed <- sum(logs$move == "perturbation")
    expect_equal(n_perturbed, if (return_to_scale(models[[k]]) > 1) 3 else 0)
    best <- logs$potential[logs$selected]
    threshold <- 1e-5 * max(1, sum(config$X), abs(best))
    expect_gte(best, max(logs$potential) - threshold)
  }
  withr::local_seed(3)
  local <- blvim(config$costs, config$X, 1.3, 2, config$Z,
    search = "local",
    greedy_control = blvim_greedy_control(
      random_restarts = 2, perturbation_restarts = 3
    )
  )
  logs <- sim_logs(local)
  expect_equal(sum(logs$move == "random"), 2L)
  expect_equal(sum(logs$move == "perturbation"), 3L)
  ## the restarts around the maximum follow the random restarts
  expect_lt(
    max(which(logs$move == "random")), min(which(logs$move == "perturbation"))
  )
  expect_match(
    logs$destinations[logs$move == "perturbation"], "^[-+][0-9]+( [-+][0-9]+)+$"
  )
  ## with two destinations, no perturbation is possible
  two <- blvim(config$costs[, 1:2], config$X, 1.3, 2,
    search = "local",
    greedy_control = blvim_greedy_control(perturbation_restarts = 3)
  )
  expect_false(any(sim_logs(two)$move == "perturbation"))
})

test_that("the runs of the greedy search do not keep their flows", {
  config <- create_locations(12, 10, seed = 5)
  ## the greedy search draws some of its candidates at random
  search <- function(keep_runs) {
    withr::local_seed(3)
    greedy_alpha(config$costs, config$X, 1.3, c(1, 2), config$Z,
      1, TRUE, NULL, NULL, 0.01, 5000, 1e-6, "automatic",
      blvim_gradient_control(), blvim_greedy_control(),
      active_tolerance = 1e-5, keep_runs = keep_runs
    )$model_runs
  }
  compact <- search(FALSE)
  complete <- search(TRUE)
  for (model_runs in c(compact, complete)) {
    expect_gt(length(model_runs$runs), 1)
    ## the flows are computed for the models only (see greedy_sim())
    has_flows <- vapply(model_runs$runs, function(r) !is.null(r$pre$Y), TRUE)
    expect_false(any(has_flows))
  }
  ## the same runs, and the same models from grid_blvim()
  expect_identical(
    lapply(compact, function(m) vapply(m$runs, `[[`, 1, "potential")),
    lapply(complete, function(m) vapply(m$runs, `[[`, 1, "potential"))
  )
  grid <- function(keep_runs) {
    withr::local_seed(4)
    grid_blvim(config$costs, config$X, c(1.2, 1.4), c(1, 2), config$Z,
      search = "greedy", keep_runs = keep_runs
    )
  }
  with_runs <- grid(TRUE)
  without_runs <- grid(FALSE)
  expect_identical(flows(with_runs[[3]]), flows(without_runs[[3]]))
  expect_identical(sim_logs(with_runs[[2]]), sim_logs(without_runs[[2]]))
  ## the flows of a model and of its runs are those of their attractivenesses
  model <- with_runs[[3]]
  expect_equal(
    flows(model),
    we_oc(config$costs, config$X, 1.2, 2, attractiveness(model)),
    ignore_attr = TRUE
  )
  runs <- sim_runs(model)
  expect_equal(
    flows(runs[[2]]),
    we_oc(config$costs, config$X, 1.2, 2, attractiveness(runs[[2]])),
    ignore_attr = TRUE
  )
})

test_that("greedy_activation_weight gives the weight of a reactivation", {
  expect_identical(greedy_activation_weight(0.05, c(0.2, 0.8)), 0.05)
  expect_identical(greedy_activation_weight("min", c(0.3, 0.1, 0.6)), 0.1)
  ## a single active destination has U = 1: the weight is capped at 1/2
  expect_identical(greedy_activation_weight("min", 1), 0.5)
})

test_that("blvim_greedy_control validates the first step of the reactivations", {
  expect_identical(blvim_greedy_control()$activation_first_step, 0.01)
  expect_null(
    blvim_greedy_control(activation_first_step = NULL)$activation_first_step
  )
  expect_identical(
    blvim_greedy_control(activation_first_step = 1L)$activation_first_step, 1
  )
  for (wrong in list("a", c(1, 2), 0, -1, NA_real_, Inf)) {
    expect_error(
      blvim_greedy_control(activation_first_step = wrong),
      "activation_first_step"
    )
  }
})

test_that("only the ascents of the reactivations use their first step", {
  config <- create_locations(12, 10, seed = 5)
  setup <- greedy_alpha(config$costs, config$X, 1.3, 10, config$Z,
    1, TRUE, NULL, NULL, 0.01, 5000, 1e-6, "automatic",
    blvim_gradient_control(history = TRUE),
    blvim_greedy_control(max_moves = 0, activation_first_step = 1e-3),
    active_tolerance = 1e-5
  )$setup
  ## the first step of an ascent is limited by first_step only
  start <- greedy_ascent(setup, 10, config$Z)
  limited <- greedy_ascent(setup, 10, config$Z, first_step = 1e-3)
  free_steps <- start$pre$diagnostic$history$step_norm
  limited_steps <- limited$pre$diagnostic$history$step_norm
  expect_gt(free_steps[1], 1e-3)
  expect_lte(limited_steps[1], 1e-3 * (1 + 1e-12))
  ## the reactivations pass the option to their ascents, the other moves use
  ## the control of the search
  model_runs <- greedy_add_run(greedy_runs(), start, "start", NA)
  model_runs$best <- 1L
  expect_gt(sum(active_destinations(start$U, 1e-5)), 1)
  first_steps <- list()
  ascent <- greedy_ascent
  local_mocked_bindings(greedy_ascent = function(setup, beta, Z,
                                                 first_step = NULL) {
    first_steps <<- c(first_steps, list(first_step))
    ascent(setup, beta, Z, first_step)
  })
  for (kind in c("kill", "activate", "swap")) {
    first_steps <- list()
    moves <- greedy_try_moves(setup, 10, model_runs, kind, first = FALSE)
    n_trials <- length(moves$model_runs$runs) - 1
    expect_gt(n_trials, 0)
    expect_length(first_steps, n_trials)
    expected <- if (kind == "activate") 1e-3 else NULL
    expect_true(all(vapply(first_steps, identical, TRUE, expected)))
  }
})

test_that("greedy_max_trials resolves the default number of trials", {
  ## the number of destinations, between 20 and 100
  expect_identical(greedy_max_trials(NULL, 5), 20L)
  expect_identical(greedy_max_trials(NULL, 20), 20L)
  expect_identical(greedy_max_trials(NULL, 21), 21L)
  expect_identical(greedy_max_trials(NULL, 100), 100L)
  expect_identical(greedy_max_trials(NULL, 109), 100L)
  expect_identical(greedy_max_trials(7L, 109), 7L)
  expect_identical(greedy_max_trials(200L, 10), 200L)
})

test_that("the default trials include all the kills and reactivations", {
  config <- create_locations(20, 30, seed = 8)
  setup <- greedy_alpha(config$costs, config$X, 1.3, 1, config$Z,
    1, TRUE, NULL, NULL, 0.01, 5000, 1e-6, "automatic",
    blvim_gradient_control(), blvim_greedy_control(),
    active_tolerance = 1e-5
  )$setup
  ## from a vertex, the 29 reactivations are tried (more than 20)
  vertex <- greedy_ascent(setup, 1, replace(rep(0, 30), 1, sum(config$X)))
  model_runs <- greedy_add_run(greedy_runs(), vertex, "start", NA)
  model_runs$best <- 1L
  withr::local_seed(1)
  seed <- .Random.seed
  moves <- greedy_try_moves(setup, 1, model_runs, "activate", first = FALSE)
  activated <- vapply(moves$model_runs$runs[-1], `[[`, "", "destinations")
  expect_setequal(as.integer(activated), 2:30)
  ## all the candidates are tried in their order: no random number is drawn
  expect_identical(.Random.seed, seed)
  ## with 20 trials, a part of them only
  setup$greedy <- blvim_greedy_control(max_trials = 20)
  moves <- greedy_try_moves(setup, 1, model_runs, "activate", first = FALSE)
  expect_length(moves$model_runs$runs, 21)
})

test_that("blvim local search improves the best run of the starting points", {
  config <- create_locations(15, 20, seed = 8)
  run <- function(search, seed = 2, ...) {
    withr::local_seed(seed)
    blvim(config$costs, config$X, 1.3, 2, blvim_initialise(n = 4),
      search = search, ...
    )
  }
  independent <- run("independent")
  local <- run("local")
  expect_s3_class(local, "sim_blvim")
  expect_gte(sim_potential(local), sim_potential(independent) - 1e-10)
  logs <- sim_logs(local)
  expect_s3_class(logs, "blvim_logs")
  ## the runs of the starting points, then the local search
  independent_logs <- sim_logs(independent)
  expect_equal(logs$move[1:4], rep("start", 4))
  expect_true(all(is.na(logs$destinations[1:4])))
  expect_equal(logs$potential[1:4], independent_logs$potential)
  expect_true(nrow(logs) > 4)
  expect_true(all(logs$move[-(1:4)] %in% c("kill", "activate", "swap")))
  expect_equal(logs$run, seq_len(nrow(logs)))
  ## the selected run is the last accepted move (or the best start)
  accepted <- which(logs$accepted)
  expect_equal(
    which(logs$selected),
    if (length(accepted) == 0) which.max(logs$potential[1:4]) else max(accepted)
  )
  expect_equal(
    logs$potential[logs$selected], sim_potential(local),
    tolerance = 1e-8
  )
  ## the flows are those of the returned attractivenesses
  expect_equal(
    flows(local),
    flows(blvim(config$costs, config$X, 1.3, 2, attractiveness(local))),
    tolerance = 1e-6
  )
  ## no trial is better than the selected run, up to the acceptance threshold
  best <- logs$potential[logs$selected]
  threshold <- 1e-5 * max(1, sum(config$X), abs(best))
  expect_gte(best, max(logs$potential) - threshold)
  ## reproducible with a seed
  expect_identical(run("local"), local)
  ## the local search keeps its runs as models on request
  kept <- run("local", keep_runs = TRUE)
  expect_identical(sim_logs(kept), logs)
  runs <- sim_runs(kept)
  expect_length(runs, nrow(logs))
  expect_identical(flows(runs[[which(logs$selected)]]), flows(local))
  expect_identical(flows(kept), flows(local))
})

test_that("blvim local search options and single starting point", {
  config <- create_locations(15, 20, seed = 8)
  withr::local_seed(3)
  local <- blvim(config$costs, config$X, 1.3, 2, config$Z,
    search = "local",
    greedy_control = blvim_greedy_control(
      random_restarts = 3, swaps = FALSE
    )
  )
  logs <- sim_logs(local)
  expect_equal(logs$move[1], "start")
  expect_equal(sum(logs$move == "start"), 1L)
  expect_equal(sum(logs$move == "random"), 3L)
  expect_false(any(logs$move == "swap"))
  expect_equal(initial_attractiveness(sim_runs(
    blvim(config$costs, config$X, 1.3, 2, config$Z,
      search = "local", keep_runs = TRUE,
      greedy_control = blvim_greedy_control(max_moves = 0, swaps = FALSE)
    )
  )[[1]]), config$Z, ignore_attr = TRUE)
  ## no move at all
  none <- blvim(config$costs, config$X, 1.3, 2, config$Z,
    search = "local",
    greedy_control = blvim_greedy_control(max_moves = 0, swaps = FALSE)
  )
  expect_false(any(sim_logs(none)$accepted))
  expect_equal(
    attractiveness(none),
    attractiveness(blvim(config$costs, config$X, 1.3, 2, config$Z))
  )
})

test_that("blvim local search is not used without local maxima", {
  config <- create_locations(15, 20, seed = 8)
  for (alpha in c(0.9, 1)) {
    withr::local_seed(4)
    ## the single start message of the Newton method for alpha < 1
    suppressMessages(
      expect_message(
        local <- blvim(config$costs, config$X, alpha, 2,
          blvim_initialise(n = 3),
          search = "local"
        ),
        class = "blvim_local_search_skipped"
      ),
      classes = "blvim_single_start"
    )
    withr::local_seed(4)
    independent <- suppressMessages(
      blvim(config$costs, config$X, alpha, 2, blvim_initialise(n = 3)),
      classes = "blvim_single_start"
    )
    expect_identical(local, independent)
  }
  ## no message for alpha > 1 or without local search
  expect_no_message(
    blvim(config$costs, config$X, 1.3, 2, config$Z, search = "local")
  )
  expect_no_message(blvim(config$costs, config$X, 0.9, 2, config$Z))
})

test_that("grid_blvim reports once the alphas without local search", {
  config <- create_locations(12, 10, seed = 5)
  expect_snapshot(
    models <- grid_blvim(config$costs, config$X, c(0.5, 1, 1.3), c(1, 2),
      config$Z,
      search = "greedy"
    )
  )
  messages <- 0L
  withCallingHandlers(
    grid_blvim(config$costs, config$X, c(0.5, 1, 1.3, 0.5), c(1, 2),
      config$Z,
      search = "greedy"
    ),
    blvim_local_search_skipped = function(cnd) {
      messages <<- messages + 1L
      expect_identical(cnd$alpha, c(0.5, 1))
      rlang::cnd_muffle(cnd)
    }
  )
  expect_identical(messages, 1L)
  ## no message with the independent search or for alpha > 1 only
  expect_no_message(
    grid_blvim(config$costs, config$X, c(0.5, 1.3), c(1, 2), config$Z)
  )
  expect_no_message(
    grid_blvim(config$costs, config$X, 1.3, c(1, 2), config$Z,
      search = "greedy"
    )
  )
})

test_that("blvim and grid_blvim check the options of the search", {
  config <- create_locations(12, 10, seed = 5)
  expect_error(
    blvim(config$costs, config$X, 1.3, 2, config$Z,
      search = "local", greedy_control = list()
    ),
    "blvim_greedy_control"
  )
  expect_error(
    blvim(config$costs, config$X, 1.3, 2, config$Z, search = "greedy")
  )
  ## the options are not used by the independent search
  expect_warning(
    model <- blvim(config$costs, config$X, 1.3, 2, config$Z,
      greedy_control = blvim_greedy_control(max_trials = 5)
    ),
    "only used"
  )
  expect_identical(
    model, blvim(config$costs, config$X, 1.3, 2, config$Z)
  )
  expect_warning(
    grid_blvim(config$costs, config$X, 1.3, 2, config$Z,
      greedy_control = blvim_greedy_control(max_trials = 5)
    ),
    "only used"
  )
  expect_no_warning(
    grid_blvim(config$costs, config$X, 1.3, 2, config$Z,
      search = "greedy",
      greedy_control = blvim_greedy_control(max_trials = 5)
    )
  )
})

test_that("the distances of the swaps are computed once, when needed", {
  config <- create_locations(8, 6, seed = 7)
  calls <- 0L
  distances <- greedy_destination_distances
  local_mocked_bindings(greedy_destination_distances = function(costs) {
    calls <<- calls + 1L
    distances(costs)
  })
  grid <- function(alphas, ...) {
    withr::local_seed(1)
    suppressMessages(grid_blvim(config$costs, config$X, alphas, c(1, 2),
      config$Z,
      search = "greedy", progress = FALSE, ...
    ))
  }
  grid(c(1.2, 1.4))
  expect_identical(calls, 1L)
  ## without swaps or without local maxima
  calls <- 0L
  grid(c(1.2, 1.4), greedy_control = blvim_greedy_control(swaps = FALSE))
  grid(c(0.8, 1))
  expect_identical(calls, 0L)
  ## the local search of blvim()
  withr::local_seed(2)
  blvim(config$costs, config$X, 1.3, 2, config$Z, search = "local")
  expect_identical(calls, 1L)
  blvim(config$costs, config$X, 1.3, 2, config$Z,
    search = "local", greedy_control = blvim_greedy_control(swaps = FALSE)
  )
  expect_identical(calls, 1L)
})
