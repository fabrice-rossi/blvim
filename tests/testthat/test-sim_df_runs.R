multiple_start_model <- function(keep_runs = TRUE) {
  config <- create_locations(20, 25, seed = 21)
  withr::local_seed(21)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 15)
  starts <- rbind(sample$Z, sample$Z[1:3, ])
  blvim(config$costs, config$X, 1.5, 20, starts,
    algorithm = "gradient", keep_runs = keep_runs
  )
}

standard_columns <- c(
  "alpha", "beta", "diversity", "potential", "iterations", "converged"
)

test_that("sim_df_runs describes all the runs", {
  model <- multiple_start_model()
  runs_df <- sim_df_runs(model)
  logs <- sim_logs(model)
  expect_s3_class(runs_df, "sim_df")
  expect_named(runs_df, c(
    standard_columns, "run", "configuration", "n_active", "selected",
    "status", "gap", "evaluations", "sim"
  ))
  expect_equal(nrow(runs_df), nrow(logs))
  for (name in c("run", "configuration", "n_active", "selected", "status",
                 "gap", "evaluations", "potential", "iterations",
                 "converged")) {
    expect_equal(runs_df[[name]], logs[[name]], ignore_attr = TRUE)
  }
  expect_equal(sim_column(runs_df), sim_runs(model))
})

test_that("sim_df_runs describes the final configurations", {
  model <- multiple_start_model()
  runs_df <- sim_df_runs(model, unique = TRUE)
  logs <- sim_logs(model)
  expect_s3_class(runs_df, "sim_df")
  expect_named(runs_df, c(
    standard_columns, "run", "configuration", "n_runs", "n_active",
    "selected", "status", "gap", "evaluations", "sim"
  ))
  expect_equal(runs_df$configuration, seq_len(max(logs$configuration)))
  expect_equal(runs_df$n_runs, as.vector(table(logs$configuration)))
  expect_equal(sum(runs_df$n_runs), nrow(logs))
  expect_equal(runs_df$potential, logs$potential[runs_df$run])
  expect_equal(runs_df$selected, runs_df$configuration == 1L)
  expect_equal(sim_column(runs_df), sim_runs(model, unique = TRUE))
  ## tolerances
  merged <- sim_df_runs(model, unique = TRUE, configuration_tolerance = 10)
  expect_equal(
    nrow(merged),
    max(sim_logs(model, configuration_tolerance = 10)$configuration)
  )
})

test_that("sim_df_runs supports a custom sim column and a single run", {
  model <- multiple_start_model()
  runs_df <- sim_df_runs(model, sim_column = "model")
  expect_equal(names(runs_df)[ncol(runs_df)], "model")
  expect_equal(attr(runs_df, "sim_column"), "model")
  config <- create_locations(20, 25, seed = 22)
  single <- blvim(config$costs, config$X, 1.5, 20, config$Z,
    algorithm = "gradient"
  )
  single_df <- sim_df_runs(single, unique = TRUE)
  expect_equal(nrow(single_df), 1L)
  expect_equal(single_df$n_runs, 1L)
  expect_true(single_df$selected)
})

test_that("sim_df_runs reports errors", {
  model <- multiple_start_model(keep_runs = FALSE)
  expect_error(sim_df_runs(model), "keep_runs")
  expect_error(sim_df_runs(model, unique = TRUE), "keep_runs")
  model <- multiple_start_model()
  expect_error(sim_df_runs(model, sim_column = "run"), "sim_column")
  expect_error(sim_df_runs(model, sim_column = "potential"), "reserved")
  expect_error(sim_df_runs(list()), "sim_blvim")
})
