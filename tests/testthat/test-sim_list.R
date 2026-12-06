test_that("sim_list construction works as expected", {
  config <- create_locations(20, 30, seed = 120)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  model_list <- as.list(models)
  models_2 <- sim_list(model_list)
  expect_equal(models, models_2)
  ## error detection
  expect_error(models[[20]])
  expect_error(sim_list(12))
  expect_error(sim_list(list(model_list[[1]], "foo")))
  model_list_bug <- model_list
  model_list_bug[[2]]$costs <- model_list_bug[[2]]$costs + 1
  expect_error(sim_list(model_list_bug))
  model_list_bug <- model_list
  origin_names(model_list_bug[[2]]) <- letters[1:20]
  expect_error(sim_list(model_list_bug))
  model_list_bug <- model_list
  destination_positions(model_list_bug[[2]]) <- config$pd
  expect_error(sim_list(model_list_bug))
})

test_that("sim_list is a list", {
  config <- create_locations(20, 30, seed = 4)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  expect_length(models, length(alphas) * length(betas))
  expect_s3_class(models, "sim_list")
  for (k in seq_along(models)) {
    expect_s3_class(models[k], "sim_list")
    expect_s3_class(models[[k]], "sim_blvim")
    expect_mapequal(unclass(models[k][[1]]), unclass(models[[k]]))
  }
  params <- expand.grid(alpha = alphas, beta = betas)
  expect_equal(params$alpha, sapply(models, return_to_scale))
  expect_equal(params$beta, sapply(models, inverse_cost))
  expect_equal(config$costs, costs(models))
})

test_that("sim_list prints as expected", {
  config <- create_locations(20, 30, seed = 5)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  expect_snapshot(models)
})

test_that("sim_list attractivenesses extraction works", {
  config <- create_locations(20, 30, seed = 4)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  grid_Z <- grid_attractiveness(models)
  expect_true(inherits(grid_Z, "matrix"))
  expect_equal(dim(grid_Z), c(length(alphas) * length(betas), length(config$Z)))
  for (k in seq_along(models)) {
    expect_equal(grid_Z[k, ], attractiveness(models[[k]]))
  }
})

test_that("sim_list destination flows extraction works", {
  config <- create_locations(20, 30, seed = 4)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  grid_Z <- grid_destination_flow(models)
  expect_true(inherits(grid_Z, "matrix"))
  expect_equal(dim(grid_Z), c(length(alphas) * length(betas), length(config$Z)))
  for (k in seq_along(models)) {
    expect_equal(grid_Z[k, ], destination_flow(models[[k]]))
  }
})

test_that("sim_list is_terminal extraction works", {
  config <- create_locations(20, 20, seed = 42, symmetric = TRUE)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    bipartite = FALSE,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  grid_term <- grid_is_terminal(models)
  expect_true(inherits(grid_term, "matrix"))
  expect_equal(dim(grid_term), c(length(alphas) * length(betas), length(config$Z)))
  for (k in seq_along(models)) {
    expect_equal(grid_term[k, ], is_terminal(models[[k]]))
  }
})

test_that("sim_list grid_* redundant functions work as expected", {
  config <- create_locations(20, 30, seed = 4)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 400,
    precision = .Machine$double.eps^0.5
  )
  expect_equal(grid_sim_converged(models), sim_converged(models))
  expect_equal(grid_sim_iterations(models), sim_iterations(models))
  expect_equal(grid_sim_potential(models), sim_potential(models))
  expect_equal(grid_diversity(models), diversity(models))
})

test_that("sim_list extraction functions detect errors", {
  expect_error(grid_destination_flow(list()))
  expect_error(grid_attractiveness(2))
  expect_error(grid_is_terminal(data.frame(x = 1:10)))
})

test_that("sim_list common information restoration works", {
  config <- create_locations(20, 30, seed = 20)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  ## introduction names
  on <- paste(sample(letters, 20, replace = TRUE), 1:20, sep = "_")
  dn <- paste(sample(LETTERS, 30, replace = TRUE), 1:30, sep = "_")
  rownames(config$costs) <- on
  colnames(config$costs) <- dn
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  expect_equal(costs(models), config$costs)
  for (k in seq_along(models)) {
    expect_equal(origin_names(models[[k]]), on)
    expect_equal(destination_names(models[[k]]), dn)
    expect_equal(costs(models[[k]]), config$costs)
  }
})

test_that("sim_list modifications", {
  config <- create_locations(20, 30, seed = 120)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  save_one <- models[[1]]
  models[[1]] <- models[[2]]
  expect_identical(models[[1]], models[[2]])
  models[1:3] <- models[5:7]
  for (k in 1:3) {
    expect_identical(models[[k]], models[[k + 4]])
  }
  ## error cases
  expect_error(models[[c(1, 2)]] <- list(save_one, save_one))
  expect_error(models[[1]] <- models)
  expect_error(models[[20]] <- save_one)
  expect_error(models[1] <- models[[1]])
  expect_error(models[c(1, 20)] <- sim_list(list(save_one, save_one)))
  wrong_model <- save_one
  destination_names(wrong_model) <- sample(letters, 30, replace = TRUE)
  expect_error(models[[1]] <- wrong_model)
  wrong_model <- save_one
  origin_names(wrong_model) <- sample(letters, 20, replace = TRUE)
  expect_error(models[[1]] <- wrong_model)
  config2 <- create_locations(10, 20, seed = 0)
  models2 <- grid_blvim(config2$costs,
    config2$X,
    alphas,
    betas,
    config2$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  expect_error(models[[1]] <- models2[[1]])
  expect_error(models[1:3] <- models2[1:3])
})

test_that("sim_list out of range access tentative are detected", {
  config <- create_locations(20, 30, seed = 480)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  expect_error(models[c(1, 5, 20)], regexp = "out of range value")
  expect_error(models[[14:18]], regexp = "more than one index")
})

test_that("sim_list c concatenates sim_lists correctly", {
  config <- create_locations(20, 30, seed = 0)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  res <- c(models, models)
  expect_length(res, 2L * length(models))
  for (k in seq_len(length(models))) {
    expect_identical(res[[k]], models[[k]])
    expect_identical(res[[k + length(models)]], models[[k]])
  }
  expect_identical(res[seq_along(models)], models)
  expect_identical(res[length(models) + seq_along(models)], models)
  a_model <- blvim(config$costs,
    config$X,
    1.1,
    5,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  res2 <- c(models, a_model)
  expect_length(res2, 1L + length(models))
  for (k in seq_len(length(models))) {
    expect_identical(res2[[k]], models[[k]])
  }
  expect_mapequal(unclass(res2[[length(models) + 1]]), unclass(a_model))
})

test_that("sim_list c detects errors", {
  config <- create_locations(20, 30, seed = 0)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  expect_error(c(models, 1L))
  config2 <- create_locations(10, 20, seed = 0)
  models2 <- grid_blvim(config2$costs,
    config2$X,
    alphas,
    betas,
    config2$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  expect_error(c(models, models2))
  expect_error(c(models, models2[[1]]))
  models3 <- models
  origin_names(models3) <- sample(letters, 20)
  expect_error(c(models, models3))
  models3 <- models
  destination_names(models3) <- sample(letters, 30, replace = TRUE)
  expect_error(c(models, models3))
})

test_that("sim_list conversion to data frame", {
  config <- create_locations(20, 30, seed = 120)
  alphas <- seq(1.25, 2, by = 0.25)
  betas <- 1 / seq(0.1, 0.5, length.out = 4)
  models <- grid_blvim(config$costs,
    config$X,
    alphas,
    betas,
    config$Z,
    iter_max = 5000,
    precision = .Machine$double.eps^0.5
  )
  models_df <- as.data.frame(models, sim_column = "aname")
  expect_s3_class(models_df, "data.frame")
  expect_equal(dim(models_df), c(length(models), 1L))
  expect_named(models_df, "aname")
  ## we need the I
  expect_identical(models_df$aname, I(models))
  ## error case
  expect_error(as.data.frame(models, sim_column = 1:2))
})

test_that("sim_list rejects models with different bipartite statuses", {
  config <- create_locations(10, 10, seed = 21, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.25, 1.5), c(2, 4),
    config$Z,
    bipartite = FALSE
  )
  models_b <- grid_blvim(config$costs, config$X, c(1.25, 1.5), c(2, 4),
    config$Z,
    bipartite = TRUE
  )
  ## the bipartite status is part of the common content
  expect_false(attr(models, "common")$bipartite)
  expect_true(attr(models_b, "common")$bipartite)
  expect_null(unclass(models)[[1]]$bipartite)
  expect_false(sim_is_bipartite(models[[2]]))
  expect_true(sim_is_bipartite(models_b[[2]]))
  expect_error(sim_list(list(models[[1]], models_b[[1]])), "bipartite status")
  expect_error(c(models, models_b), "bipartite status")
  expect_error(c(models, models_b[[1]]), "bipartite status")
  expect_error(models[1:2] <- models_b[1:2], "bipartite status")
  expect_error(models[[1]] <- models_b[[1]], "bipartite status")
  ## the setters use the common bipartite status
  origin_names(models) <- letters[1:10]
  for (k in seq_along(models)) {
    expect_identical(destination_names(models[[k]]), letters[1:10])
  }
  origin_names(models_b) <- letters[1:10]
  expect_null(destination_names(models_b))
  ## sim_list() needs at least one model
  expect_error(sim_list(list()), "at least one")
})

test_that("sim_list stores replaced models without their common content", {
  config <- create_locations(10, 15, seed = 12)
  models <- grid_blvim(config$costs, config$X, c(1.25, 1.5), c(2, 4),
    config$Z
  )
  models[[1]] <- models[[4]]
  expect_identical(unclass(models)[[1]], unclass(models)[[4]])
  expect_identical(models[[1]], models[[4]])
})

test_that("sim_list objects without a common bipartite status are supported", {
  config <- create_locations(10, 10, seed = 2, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.25, 1.5), c(2, 4),
    config$Z,
    bipartite = FALSE
  )
  ## sim_list objects created by blvim 0.1.1 keep the bipartite status in
  ## their elements
  old_models <- structure(
    lapply(unclass(models), function(x) {
      x$bipartite <- FALSE
      x
    }),
    common = attr(models, "common")[c("costs", "origin", "destination")],
    class = class(models)
  )
  expect_false(sim_is_bipartite(old_models[[1]]))
  for (k in seq_along(models)) {
    expect_mapequal(unclass(old_models[[k]]), unclass(models[[k]]))
  }
  origin_names(old_models) <- letters[1:10]
  expect_identical(destination_names(old_models[[2]]), letters[1:10])
  expect_equal(
    summary(old_models)$nb_configurations,
    summary(models)$nb_configurations
  )
})

test_that("empty sim_list objects are supported", {
  config <- create_locations(10, 10, seed = 3, symmetric = TRUE)
  models <- grid_blvim(config$costs, config$X, c(1.25, 1.5), c(2, 4),
    config$Z,
    bipartite = FALSE
  )
  empty <- models[integer()]
  expect_length(empty, 0)
  expect_snapshot(print(empty))
  ## setters
  origin_names(empty) <- letters[1:10]
  expect_identical(destination_names(empty), letters[1:10])
  destination_positions(empty) <- config$pd
  expect_identical(origin_positions(empty), config$pd)
  origin_variables(empty) <- data.frame(v = 1:10)
  expect_identical(destination_variables(empty), data.frame(v = 1:10))
  expect_error(origin_names(empty) <- letters[1:3])
  ## the models can be added back
  location_names(models) <- location_names(empty)
  location_positions(models) <- location_positions(empty)
  location_variables(models) <- location_variables(empty)
  expect_identical(c(empty, models), models)
  ## grid accessors
  for (values in list(
    grid_attractiveness(empty),
    grid_destination_flow(empty),
    grid_is_terminal(empty)
  )) {
    expect_identical(dim(values), c(0L, 10L))
    expect_identical(colnames(values), letters[1:10])
  }
  expect_identical(grid_diversity(empty), numeric())
  expect_identical(grid_sim_converged(empty), logical())
  expect_identical(grid_sim_iterations(empty), integer())
  expect_identical(grid_sim_potential(empty), numeric())
  expect_length(sim_distance(empty), 0)
  expect_s3_class(sim_distance(empty), "dist")
  empty_df <- sim_df(empty)
  expect_true(is_sim_df(empty_df))
  expect_identical(nrow(empty_df), 0L)
  ## statistics need at least one model
  expect_error(median(empty), "at least one")
  expect_error(quantile(empty), "at least one")
  expect_error(summary(empty), "at least one")
})

test_that("sim_distance supports a single model", {
  config <- create_locations(10, 15, seed = 3)
  models <- grid_blvim(config$costs, config$X, c(1.25, 1.5), c(2, 4),
    config$Z
  )
  one_dist <- sim_distance(models[2])
  expect_s3_class(one_dist, "dist")
  expect_identical(attr(one_dist, "Size"), 1L)
  expect_identical(as.matrix(one_dist), matrix(0, 1, 1, dimnames = list(1, 1)))
})
