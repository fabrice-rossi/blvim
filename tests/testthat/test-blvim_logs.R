synthetic_logs <- function() {
  blvim:::new_blvim_logs(data.frame(
    run = 1:6,
    potential = c(-2, -1, -1, -3, -1.5, -1),
    iterations = c(10L, 20L, 30L, 100L, 15L, 25L),
    converged = c(TRUE, TRUE, TRUE, FALSE, TRUE, TRUE),
    status = c(
      "converged", "converged", "converged", "max_iterations", "converged",
      "converged"
    ),
    gap = c(1e-7, 2e-7, 3e-7, 1e-2, 5e-7, 1e-7),
    evaluations = c(12L, 25L, 40L, 150L, 20L, 30L),
    n_active = c(3L, 4L, 4L, 2L, 3L, 4L),
    configuration = c(3L, 1L, 1L, 4L, 2L, 1L),
    selected = c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE)
  ))
}

test_that("run_configurations groups identical final configurations", {
  U <- rbind(
    c(0.5, 0.5, 0),
    c(0.2, 0.3, 0.5),
    c(0.5 + 1e-4, 0.5 - 1e-4, 0),
    c(0.5, 0.5 - 1e-6, 1e-6),
    c(0.21, 0.29, 0.5)
  )
  potential <- c(-1, -0.5, -1.1, -1.2, -0.6)
  conf <- run_configurations(U, potential, active_tolerance = 1e-5)
  expect_equal(conf$n_active, c(2L, 3L, 2L, 2L, 3L))
  ## numbered by decreasing best potential, same support required
  expect_equal(conf$configuration, c(3L, 1L, 3L, 3L, 2L))
})

## the first implementation of run_configurations(), which compares each
## run with all the configurations found before it
reference_run_configurations <- function(U, potential, active_tolerance,
                                         configuration_tolerance) {
  active <- U > active_tolerance
  configuration <- rep(NA_integer_, nrow(U))
  representatives <- integer()
  for (k in order(potential, decreasing = TRUE)) {
    for (r in seq_along(representatives)) {
      best <- representatives[r]
      same <- isTRUE(all(active[k, ] == active[best, ])) &&
        isTRUE(max(abs(U[k, ] - U[best, ])) <= configuration_tolerance)
      if (same) {
        configuration[k] <- r
        break
      }
    }
    if (is.na(configuration[k])) {
      representatives <- c(representatives, k)
      configuration[k] <- length(representatives)
    }
  }
  data.frame(
    n_active = as.integer(rowSums(active)),
    configuration = configuration
  )
}

test_that("run_configurations compares the runs of the same active set", {
  withr::local_seed(4)
  p <- 8
  ## a few configurations, some with the same active destinations
  bases <- t(replicate(6, {
    u <- stats::runif(p) * (stats::runif(p) < 0.6)
    u / sum(u)
  }))
  shifted <- which(bases[1, ] > 0)[1:2]
  bases[2, ] <- bases[1, ]
  bases[2, shifted] <- bases[2, shifted] + c(0.01, -0.01)
  ## runs near the configurations, closer or farther than the tolerance
  which_base <- sample(nrow(bases), 300, replace = TRUE)
  noise <- matrix(stats::rnorm(300 * p, sd = 2e-4), 300, p)
  noise[bases[which_base, ] == 0] <- 0
  U <- bases[which_base, ] + noise * sample(c(0, 1), 300, replace = TRUE)
  U[c(10, 20), 3] <- NA
  ## ties in the potentials
  potential <- round(-stats::runif(300), 1)
  for (tolerance in c(1e-5, 1e-3, 1)) {
    expect_identical(
      run_configurations(U, potential, active_tolerance = 1e-5,
        configuration_tolerance = tolerance
      ),
      reference_run_configurations(U, potential, active_tolerance = 1e-5,
        configuration_tolerance = tolerance
      )
    )
  }
  ## a single run
  expect_identical(
    run_configurations(U[1, , drop = FALSE], 1, active_tolerance = 1e-5),
    data.frame(n_active = sum(U[1, ] > 1e-5), configuration = 1L)
  )
})

test_that("blvim logs describe the final configurations of the runs", {
  config <- create_locations(20, 25, seed = 21)
  withr::local_seed(21)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 15)
  starts <- rbind(sample$Z, sample$Z[1:3, ])
  model <- blvim(config$costs, config$X, 1.5, 20, starts,
    keep_runs = TRUE
  )
  logs <- sim_logs(model)
  expect_s3_class(logs, "blvim_logs")
  expect_s3_class(logs, "data.frame")
  expect_named(logs, c(
    "run", "potential", "iterations", "converged", "status", "gap",
    "evaluations", "n_active", "configuration", "selected"
  ))
  expect_equal(sum(logs$selected), 1L)
  expect_equal(logs$potential[logs$selected], sim_potential(model))
  expect_equal(logs$configuration[logs$selected], 1L)
  ## repeated starts reach the same configuration
  expect_equal(logs$configuration[16:18], logs$configuration[1:3])
  ## configurations are numbered by decreasing best potential
  best <- tapply(logs$potential, logs$configuration, max)
  expect_true(all(diff(best) < 0))
  runs <- sim_runs(model)
  U <- grid_attractiveness(runs)
  U <- U / rowSums(U)
  expect_equal(logs$n_active, as.integer(rowSums(U > 1e-5)))
})

test_that("run_configurations uses the tolerances", {
  U <- rbind(
    c(0.5, 0.5, 0),
    c(0.5 + 1e-4, 0.5 - 1e-4, 0),
    c(0.5, 0.5 - 1e-4, 1e-4)
  )
  potential <- c(-1, -1.1, -1.2)
  expect_equal(
    run_configurations(U, potential, active_tolerance = 1e-5,
      configuration_tolerance = 1e-3
    )$configuration,
    c(1L, 1L, 2L)
  )
  expect_equal(
    run_configurations(U, potential, active_tolerance = 1e-5,
      configuration_tolerance = 1e-5
    )$configuration,
    c(1L, 2L, 3L)
  )
  ## the third run is active on the third destination unless the threshold
  ## exceeds its value
  loose <- run_configurations(U, potential,
    active_tolerance = 1e-3, configuration_tolerance = 1e-3
  )
  expect_equal(loose$n_active, c(2L, 2L, 2L))
  expect_equal(loose$configuration, c(1L, 1L, 1L))
})

test_that("sim_logs recomputes the configurations with new tolerances", {
  config <- create_locations(20, 25, seed = 21)
  withr::local_seed(21)
  sample <- sample_weighted_simplex(rep(1, 25), C = sum(config$X), n = 15)
  model <- blvim(config$costs, config$X, 1.5, 20, sample$Z,
    precision = 1e-8
  )
  expect_equal(model$configuration_tolerance, 1e-4)
  expect_equal(dim(model$final_U), c(15L, 25L))
  logs <- sim_logs(model)
  ## the default tolerance is the one used by blvim()
  expect_equal(logs$configuration, model$logs$configuration)
  expect_equal(
    sim_logs(model, configuration_tolerance = 1e-4)$configuration,
    logs$configuration
  )
  ## a huge tolerance only separates the active sets
  merged <- sim_logs(model, configuration_tolerance = 10)
  active_sets <- apply(model$final_U > 1e-5, 1, paste, collapse = "")
  expect_equal(max(merged$configuration), length(unique(active_sets)))
  expect_equal(merged$configuration[merged$selected], 1L)
  ## a tiny tolerance cannot merge fewer runs
  split <- sim_logs(model, configuration_tolerance = 1e-12)
  expect_gte(max(split$configuration), max(logs$configuration))
  ## active tolerance
  strict <- sim_logs(model, active_tolerance = 0.5)
  expect_equal(strict$n_active, as.integer(rowSums(model$final_U > 0.5)))
})

test_that("sim_logs validates the tolerances", {
  config <- create_locations(20, 25, seed = 22)
  model <- blvim(config$costs, config$X, 1.5, 20, config$Z)
  expect_error(sim_logs(model, configuration_tolerance = -1), "positive")
  expect_error(sim_logs(model, configuration_tolerance = c(1, 2)), "positive")
  expect_error(sim_logs(model, active_tolerance = "a"), "positive")
  ## the active tolerance applies to a single run
  U <- attractiveness(model) / sum(attractiveness(model))
  expect_equal(
    sim_logs(model, active_tolerance = 0.05)$n_active,
    sum(U > 0.05)
  )
})

test_that("sim_logs describes a single run", {
  config <- create_locations(20, 25, seed = 22)
  for (algorithm in c("linear", "automatic")) {
    model <- blvim(config$costs, config$X, 1.5, 20, config$Z,
      algorithm = algorithm
    )
    logs <- sim_logs(model)
    expect_s3_class(logs, "blvim_logs")
    expect_equal(nrow(logs), 1L)
    expect_equal(logs$configuration, 1L)
    expect_true(logs$selected)
    U <- attractiveness(model) / sum(attractiveness(model))
    expect_equal(logs$n_active, sum(U > 1e-5))
    expect_s3_class(summary(logs), "summary_blvim_logs")
  }
})

test_that("summary.blvim_logs counts the runs and the configurations", {
  result <- summary(synthetic_logs())
  expect_s3_class(result, "summary_blvim_logs")
  expect_equal(result$n_runs, 6L)
  expect_equal(result$n_converged, 5L)
  expect_equal(
    as.vector(result$status[c("converged", "max_iterations")]),
    c(5L, 1L)
  )
  expect_equal(result$iterations, c(min = 10, median = 22.5, max = 100))
  expect_equal(result$max_gap, 5e-7)
  expect_equal(result$configurations$configuration, 1:4)
  expect_equal(result$configurations$potential, c(-1, -1.5, -2, -3))
  expect_equal(result$configurations$runs, c(3L, 1L, 1L, 1L))
  expect_equal(result$configurations$share, c(0.5, 1 / 6, 1 / 6, 1 / 6))
  expect_equal(result$configurations$converged, c(3L, 1L, 1L, 0L))
  expect_true(result$selected_converged)
})

test_that("summary.blvim_logs prints a text summary", {
  logs <- synthetic_logs()
  expect_snapshot(summary(logs))
  single_best <- logs
  single_best$configuration <- c(4L, 1L, 2L, 5L, 3L, 2L)
  single_best$potential[c(3, 6)] <- -1.1
  single_best$converged[2] <- FALSE
  single_best$status[2] <- "max_iterations"
  expect_snapshot(summary(single_best))
})

test_that("summary.blvim_logs selects the best run without a selected column", {
  logs <- synthetic_logs()
  logs$selected <- NULL
  logs$converged[2] <- FALSE
  ## the first run of largest potential is the selected one
  expect_false(summary(logs)$selected_converged)
  logs$converged[2] <- TRUE
  logs$converged[3] <- FALSE
  expect_true(summary(logs)$selected_converged)
})

test_that("summary.blvim_logs shows only the five best configurations", {
  logs <- blvim:::new_blvim_logs(data.frame(
    run = 1:8,
    potential = -(1:8),
    iterations = rep(10L, 8),
    converged = rep(TRUE, 8),
    status = rep("converged", 8),
    gap = rep(1e-7, 8),
    evaluations = rep(12L, 8),
    n_active = rep(3L, 8),
    configuration = 1:8,
    selected = seq_len(8) == 1L
  ))
  expect_equal(nrow(summary(logs)$configurations), 8L)
  expect_snapshot(summary(logs))
})

test_that("summary.blvim_logs handles missing statuses and counts", {
  logs <- synthetic_logs()
  logs$status <- NA_character_
  logs$evaluations <- NA_integer_
  logs_summary <- summary(logs)
  expect_null(logs_summary$status)
  expect_null(logs_summary$evaluations)
  expect_equal(logs_summary$iterations, c(min = 10, median = 22.5, max = 100))
  expect_snapshot(logs_summary)
})

test_that("summary.blvim_logs rejects incomplete logs", {
  logs <- synthetic_logs()
  expect_error(summary(logs[, 1:4]), "configuration")
})

test_that("autoplot.blvim_logs shows the runs", {
  skip_if_not_installed("ggplot2")
  logs <- synthetic_logs()
  staircase <- ggplot2::autoplot(logs)
  expect_s3_class(staircase, "ggplot")
  expect_equal(
    staircase$data$potential,
    sort(logs$potential, decreasing = TRUE)
  )
  expect_equal(staircase$data$rank, 1:6)
  expect_no_warning(ggplot2::ggplot_build(staircase))
  scatter <- ggplot2::autoplot(logs, "scatter")
  expect_equal(scatter$data$cost, logs$evaluations)
  expect_no_warning(ggplot2::ggplot_build(scatter))
  logs$evaluations <- NA_integer_
  expect_equal(ggplot2::autoplot(logs, "scatter")$data$cost, logs$iterations)
  expect_error(ggplot2::autoplot(logs, "bars"))
})

test_that("autoplot.blvim_logs draws the expected figures", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("vdiffr")
  logs <- synthetic_logs()
  vdiffr::expect_doppelganger(
    "Logs staircase",
    \() print(ggplot2::autoplot(logs))
  )
  vdiffr::expect_doppelganger(
    "Logs scatter",
    \() print(ggplot2::autoplot(logs, "scatter"))
  )
  logs$status <- NA_character_
  logs$evaluations <- NA_integer_
  vdiffr::expect_doppelganger(
    "Logs scatter without gradient information",
    \() print(ggplot2::autoplot(logs, "scatter"))
  )
})
