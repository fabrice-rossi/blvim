## a model of several runs reaching distinct final configurations
configurations_model <- function(production_scale = 1, ...) {
  distances <- french_cities_distances[1:15, 1:15] / 1000
  starts <- rbind(
    rep(1, 15), diag(15)[c(1, 8, 2, 12), ] + 0.01,
    seq(0.1, 1.5, by = 0.1)
  )
  blvim(distances, rep(production_scale, 15), 1.5, 1 / 50, starts,
    bipartite = FALSE, keep_runs = TRUE, ...
  )
}

test_that("sim_configurations compares the configurations with the best one", {
  model <- configurations_model(
    destination_data = list(names = french_cities$name[1:15])
  )
  logs <- sim_logs(model)
  result <- sim_configurations(model)
  expect_s3_class(result, "data.frame")
  expect_named(result, c(
    "configuration", "potential", "gap_to_best", "n_active", "runs",
    "moved", "lost", "gained"
  ))
  expect_equal(nrow(result), length(unique(logs$configuration)))
  expect_gt(nrow(result), 2)
  expect_equal(sum(result$runs), nrow(logs))
  expect_false(is.unsorted(-result$potential))
  expect_equal(result$potential[1], sim_potential(model))
  expect_equal(
    result$gap_to_best,
    (sim_potential(model) - result$potential) / 15
  )
  expect_equal(result$gap_to_best[1], 0)
  expect_equal(result$moved[1], 0)
  expect_length(result$lost[[1]], 0)
  expect_length(result$gained[[1]], 0)
  ## the models of the configurations
  runs <- sim_runs(model, unique = TRUE)
  U <- t(vapply(runs, function(run) {
    attractiveness(run) / sum(attractiveness(run))
  }, numeric(15)))
  U <- U[match(result$configuration, sort(unique(logs$configuration))), ]
  expect_equal(result$moved, rowSums(abs(sweep(U, 2, U[1, ]))) / 2)
  names <- french_cities$name[1:15]
  for (k in seq_len(nrow(result))) {
    active <- U[k, ] > 1e-5
    expect_equal(result$n_active[k], sum(active))
    expect_equal(result$lost[[k]], names[U[1, ] > 1e-5 & !active])
    expect_equal(result$gained[[k]], names[active & !(U[1, ] > 1e-5)])
  }
})

test_that("sim_configurations selects the best configurations", {
  model <- configurations_model()
  all <- sim_configurations(model)
  expect_equal(sim_configurations(model, top = 2), all[1:2, ])
  gap <- all$gap_to_best[2]
  selected <- sim_configurations(model, max_gap = gap)
  expect_equal(selected, all[all$gap_to_best <= gap, ], ignore_attr = TRUE)
  expect_equal(sim_configurations(model, max_gap = 0), all[1, ])
  expect_equal(sim_configurations(model, max_gap = gap, top = 1), all[1, ])
  ## destination indexes without names
  destination_names(model) <- NULL
  result <- sim_configurations(model)
  expect_type(result$lost[[2]], "integer")
})

test_that("the gaps of sim_configurations do not depend on the productions", {
  result <- sim_configurations(configurations_model())
  scaled <- sim_configurations(configurations_model(production_scale = 10))
  expect_equal(scaled$gap_to_best, result$gap_to_best, tolerance = 1e-6)
  expect_equal(scaled$moved, result$moved, tolerance = 1e-6)
})

test_that("sim_configurations handles a single run", {
  distances <- french_cities_distances[1:10, 1:10] / 1000
  model <- blvim(distances, rep(1, 10), 1.5, 1 / 50, rep(1, 10),
    bipartite = FALSE
  )
  result <- sim_configurations(model)
  expect_equal(nrow(result), 1L)
  expect_equal(result$gap_to_best, 0)
  expect_equal(result$moved, 0)
  expect_equal(result$n_active, sum(sim_active(model)))
})

test_that("sim_configurations detects errors", {
  model <- configurations_model()
  expect_error(sim_configurations(flows(model)), "sim_blvim")
  expect_error(sim_configurations(model, max_gap = -1), "max_gap")
  expect_error(sim_configurations(model, max_gap = c(1, 2)), "max_gap")
  expect_error(sim_configurations(model, top = 0), "top")
})

test_that("summary.blvim_logs gives the gaps per unit of production", {
  model <- configurations_model()
  logs <- sim_logs(model)
  expect_equal(attr(logs, "production"), 15)
  configurations <- summary(logs)$configurations
  expect_equal(names(configurations)[1:3], c(
    "configuration", "potential", "gap_to_best"
  ))
  expect_equal(
    configurations$gap_to_best,
    sim_configurations(model)$gap_to_best
  )
})
