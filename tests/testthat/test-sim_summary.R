## Tests of the summaries of spatial interaction models, of SIM data frames
## and of sensitivity analyses

test_that("summary.sim summarises a static model", {
  config <- create_locations(12, 12, seed = 3, symmetric = TRUE)
  model <- static_blvim(config$costs, config$X, 1.2, 2, config$Z,
    bipartite = FALSE,
    destination_data = list(names = paste0("d", 1:12))
  )
  result <- summary(model, top = 4)
  expect_s3_class(result, c("summary_sim", "list"))
  expect_named(result, c(
    "n_origins", "n_destinations", "bipartite", "total_flow", "diversity",
    "terminals", "main_destinations", "alpha", "beta", "mean_cost"
  ))
  expect_equal(result$n_origins, 12)
  expect_equal(result$n_destinations, 12)
  expect_false(result$bipartite)
  expect_equal(result$total_flow, sum(flows(model)))
  expect_equal(result$diversity, diversity(model))
  expect_equal(result$terminals, c(
    ND = length(terminals(model, "ND")), RW = length(terminals(model, "RW"))
  ))
  expect_equal(result$alpha, 1.2)
  expect_equal(result$beta, 2)
  expect_equal(result$mean_cost, mean_cost(model))
  incoming <- destination_flow(model)
  main <- order(incoming, decreasing = TRUE)[1:4]
  expect_equal(result$main_destinations$destination, paste0("d", main))
  expect_equal(result$main_destinations$flow, unname(incoming[main]))
  expect_equal(
    result$main_destinations$share, unname(incoming[main]) / sum(flows(model))
  )
  expect_equal(
    result$main_destinations$attractiveness,
    unname(attractiveness(model)[main])
  )
  expect_snapshot(result)
})

test_that("summary.sim handles bipartite models without destination names", {
  config <- create_locations(10, 6, seed = 4)
  model <- static_blvim(config$costs, config$X, 1.2, 2, config$Z)
  result <- summary(model, top = 10)
  expect_true(result$bipartite)
  expect_null(result$terminals)
  ## all the destinations, by decreasing incoming flow
  incoming <- destination_flow(model)
  expect_equal(
    result$main_destinations$destination, order(incoming, decreasing = TRUE)
  )
  expect_equal(sum(result$main_destinations$share), 1)
  expect_snapshot(result)
})

test_that("summary.sim checks its top argument", {
  config <- create_locations(10, 6, seed = 4)
  model <- static_blvim(config$costs, config$X, 1.2, 2, config$Z)
  expect_snapshot(error = TRUE, summary(model, top = 0))
  expect_snapshot(error = TRUE, summary(model, top = NULL))
})

test_that("summary.sim_blvim describes the equilibrium and its competitor", {
  config <- create_locations(15, 15, seed = 5, symmetric = TRUE)
  withr::local_seed(12)
  model <- blvim(config$costs, config$X, 1.5, 4, blvim_initialise(n = 10),
    bipartite = FALSE, precision = 1e-6
  )
  result <- summary(model)
  expect_equal(result$converged, sim_converged(model))
  expect_equal(result$iterations, sim_iterations(model))
  expect_equal(result$algorithm, model$algorithm)
  expect_equal(result$n_active, sum(sim_active(model)))
  expect_equal(result$potential, sim_potential(model))
  configurations <- sim_configurations(model)
  expect_equal(result$n_runs, 10)
  expect_equal(result$n_configurations, nrow(configurations))
  if (nrow(configurations) > 1) {
    expect_equal(
      result$competitor,
      data.frame(
        gap_to_best = configurations$gap_to_best[2],
        n_active = configurations$n_active[2],
        runs = configurations$runs[2],
        moved = configurations$moved[2]
      )
    )
  } else {
    expect_null(result$competitor)
  }
  expect_equal(result$mean_cost, mean_cost(model))
})

test_that("summary.sim_blvim has no run information for a single start", {
  config <- create_locations(10, 8, seed = 6)
  model <- blvim(config$costs, config$X, 1.5, 2, config$Z, precision = 1e-6)
  result <- summary(model)
  expect_null(result$n_runs)
  expect_null(result$n_configurations)
  expect_null(result$competitor)
  expect_equal(result$n_active, sum(sim_active(model)))
})

## a summary of a BLV model built by hand, to test its printed form without
## depending on the numerical details of the equilibria
synthetic_blvim_summary <- function() {
  structure(
    list(
      n_origins = 20L, n_destinations = 10L, bipartite = TRUE,
      total_flow = 20, diversity = 3.456789, terminals = NULL,
      main_destinations = data.frame(
        destination = c("A", "B", "C"), flow = c(8, 5, 4),
        share = c(0.4, 0.25, 0.2), attractiveness = c(8, 5, 4)
      ),
      alpha = 1.5, beta = 2, mean_cost = 0.7654321,
      converged = TRUE, iterations = 42L, algorithm = "gradient",
      n_active = 4L, potential = -12.3456789,
      n_runs = 20L, n_configurations = 3L,
      competitor = data.frame(
        gap_to_best = 0.00123456, n_active = 5L, runs = 4L, moved = 0.1234
      )
    ),
    class = c("summary_sim", "list")
  )
}

test_that("summary.sim_blvim prints the equilibrium", {
  x <- synthetic_blvim_summary()
  expect_snapshot(x)
  single <- x
  single$n_configurations <- 1L
  single$competitor <- NULL
  single$converged <- FALSE
  expect_snapshot(single)
  no_runs <- single
  no_runs$n_runs <- NULL
  no_runs$n_configurations <- NULL
  expect_snapshot(no_runs)
})

test_that("summary.sim_df summarises the columns and the collection", {
  config <- create_locations(10, 10, seed = 7, symmetric = TRUE)
  sims <- sim_list(lapply(c(1, 2, 4), function(beta) {
    static_blvim(config$costs, config$X, 1.2, beta, config$Z,
      bipartite = FALSE
    )
  }))
  df <- sim_df(sims, sim_column = "model")
  df$label <- c("short", "medium", "long")
  result <- summary(df)
  expect_s3_class(result, c("summary_sim_df", "list"))
  expect_equal(result$n_models, 3)
  expect_equal(result$sim_column, "model")
  expect_s3_class(result$columns, "table")
  expect_false(any(grepl("model", colnames(result$columns))))
  expect_true(any(grepl("label", colnames(result$columns))))
  expect_equal(result$sims, summary(sims))
  ## digits is passed to summary.data.frame()
  expect_equal(
    summary(df, digits = 2)$columns,
    summary(as.data.frame(df)[c(sim_df_reserved_column(), "label")], digits = 2)
  )
  ## the summaries of the columns are those of base R, which labels the
  ## missing values and summarises the character columns differently before
  ## R 4.6.0
  skip_if(getRversion() < "4.6.0", "base R summaries changed in R 4.6.0")
  expect_snapshot(result)
})

test_that("summary.sim_df handles an empty data frame", {
  config <- create_locations(10, 10, seed = 7, symmetric = TRUE)
  sims <- sim_list(list(static_blvim(config$costs, config$X, 1.2, 1, config$Z,
    bipartite = FALSE
  )))
  df <- sim_df(sims)[integer(0), ]
  result <- summary(df)
  expect_equal(result$n_models, 0)
  expect_null(result$sims)
  expect_no_error(format(result))
})

## a sensitivity matrix built by hand
synthetic_sensitivity <- function(values, elasticity = FALSE) {
  structure(values, class = "sim_sensitivity", elasticity = elasticity)
}

test_that("summary.sim_sensitivity finds the most sensitive destinations", {
  values <- matrix(c(0.5, -0.2, 0, 0.1, -0.4, -3, 1, 0, -0.5, 2.5),
    ncol = 2, dimnames = list(c("A", "B", "C", "D", "E"), c("alpha", "beta"))
  )
  result <- summary(synthetic_sensitivity(values), top = 3)
  expect_s3_class(result, c("summary_sim_sensitivity", "list"))
  expect_equal(result$parameters, c("alpha", "beta"))
  expect_false(result$elasticity)
  expect_equal(result$n_destinations, 5)
  expect_equal(result$n_nonzero, 4)
  nonzero <- c(1, 2, 4, 5)
  expect_equal(result$correlation, cor(values[nonzero, 1], values[nonzero, 2]))
  expect_equal(result$most_sensitive$alpha$destination, c("A", "E", "B"))
  expect_equal(result$most_sensitive$alpha$value, c(0.5, -0.4, -0.2))
  expect_equal(result$most_sensitive$beta$destination, c("A", "E", "B"))
  expect_equal(result$most_sensitive$beta$value, c(-3, 2.5, 1))
  expect_snapshot(result)
  ## the zero values are never listed
  result <- summary(synthetic_sensitivity(values), top = 5)
  expect_equal(result$most_sensitive$alpha$destination, c("A", "E", "B", "D"))
  expect_equal(result$most_sensitive$beta$destination, c("A", "E", "B", "D"))
  ## no names: indexes
  unnamed <- values
  dimnames(unnamed) <- list(NULL, c("alpha", "beta/alpha"))
  result <- summary(synthetic_sensitivity(unnamed, elasticity = TRUE), top = 2)
  expect_true(result$elasticity)
  expect_equal(result$most_sensitive$alpha$destination, c(1, 5))
  expect_named(result$most_sensitive, c("alpha", "beta/alpha"))
  expect_snapshot(result)
})

test_that("summary.sim_sensitivity handles degenerate cases", {
  values <- matrix(c(0.5, -0.5, 0, 0, 1, -1, 0, 0),
    ncol = 2, dimnames = list(NULL, c("alpha", "beta"))
  )
  result <- summary(synthetic_sensitivity(values))
  expect_equal(result$n_nonzero, 2)
  expect_true(is.na(result$correlation))
  singular <- matrix(NA_real_, 4, 2, dimnames = list(NULL, c("alpha", "beta")))
  result <- summary(synthetic_sensitivity(singular))
  expect_true(is.na(result$n_nonzero))
  expect_null(result$most_sensitive)
  expect_snapshot(result)
  expect_snapshot(error = TRUE, summary(synthetic_sensitivity(values), top = 0))
})

test_that("summary.sim_sensitivity agrees with sim_sensitivity", {
  config <- create_locations(15, 15, seed = 5, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 4, config$Z,
    bipartite = FALSE, precision = 1e-6
  )
  sensitivity <- sim_sensitivity(model)
  result <- summary(sensitivity, top = 2)
  values <- unclass_sensitivity(sensitivity)
  nonzero <- rowSums(values != 0) > 0
  expect_equal(result$n_nonzero, sum(nonzero))
  expect_equal(result$n_nonzero, sum(sim_active(model)))
  expect_equal(
    result$correlation,
    cor(values[nonzero, "alpha"], values[nonzero, "beta"])
  )
  expect_equal(
    result$most_sensitive$beta$value,
    unname(values[order(abs(values[, "beta"]), decreasing = TRUE)[1:2], "beta"])
  )
})

test_that("summary of sim_stability and sim_diagnostic objects returns them", {
  config <- create_locations(10, 10, seed = 8, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 4, config$Z,
    bipartite = FALSE, precision = 1e-6
  )
  stability <- sim_stability(model)
  expect_identical(summary(stability), stability)
  diagnostic <- sim_diagnostic(model)
  expect_identical(summary(diagnostic), diagnostic)
  static <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_identical(summary(sim_diagnostic(static)), sim_diagnostic(static))
})
