## reference implementation of the main flows: a logical matrix
r_main_flows <- function(Y, tolerance) {
  Y > 0 & Y >= (1 - tolerance) * apply(Y, 1, max)
}

test_that("main_flows keeps the near ties of the largest flows", {
  model <- main_test_model(0.95)
  Y <- flows(model)
  main <- main_flows(model)
  expect_named(main, c("from", "to", "flow"))
  ## A splits almost evenly between B and C, the others stay at home
  expect_equal(main$from, c(1, 1, 2, 3, 4))
  expect_equal(main$to, c(2, 3, 2, 3, 4))
  expect_equal(main$flow, Y[cbind(main$from, main$to)])
  ## only the largest flow with a zero tolerance
  strict <- main_flows(model, tolerance = 0)
  expect_equal(strict$from, 1:4)
  expect_equal(strict$to, c(2, 2, 3, 4))
  expect_equal(strict$to, unname(apply(Y, 1, which.max)))
  ## the near tie disappears when it is beyond the tolerance
  far <- main_flows(main_test_model(0.85))
  expect_equal(far$to, c(2, 2, 3, 4))
  ## exact ties are all kept, even with a zero tolerance
  tied <- main_flows(main_test_model(1), tolerance = 0)
  expect_equal(tied$from, c(1, 1, 2, 3, 4))
  expect_equal(tied$to, c(2, 3, 2, 3, 4))
})

test_that("main_flows matches the definition on random models", {
  for (s in 0:2) {
    config <- create_locations(20, 15, seed = 2020 + s)
    model <- blvim(config$costs, config$X, 1.3, 2, config$Z,
      precision = 1e-6
    )
    Y <- flows(model)
    for (tolerance in c(0, 0.1, 0.5)) {
      main <- main_flows(model, tolerance)
      expected <- which(r_main_flows(Y, tolerance), arr.ind = TRUE)
      expected <- expected[order(expected[, 1], expected[, 2]), ]
      expect_equal(main$from, unname(expected[, 1]))
      expect_equal(main$to, unname(expected[, 2]))
      expect_equal(main$flow, Y[expected])
      ## every origin has a main flow
      expect_setequal(unique(main$from), seq_len(nrow(Y)))
    }
  }
})

test_that("the nodal flows are main flows", {
  config <- create_locations(25, 25, seed = 25, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z,
    bipartite = FALSE, precision = 1e-6
  )
  nodal <- nd_graph(model)
  main <- main_flows(model, tolerance = 0)
  expect_true(all(paste(nodal$from, nodal$to) %in% paste(main$from, main$to)))
})

test_that("main_flows validates the tolerance", {
  model <- main_test_model()
  expect_snapshot(error = TRUE, main_flows(model, tolerance = 1))
  expect_snapshot(error = TRUE, main_flows(model, tolerance = -0.1))
  expect_snapshot(error = TRUE, main_flows(model, tolerance = c(0.1, 0.2)))
  expect_snapshot(error = TRUE, main_flows(model, tolerance = "a"))
  expect_snapshot(error = TRUE, main_flows(model, tolerance = NA_real_))
})

test_that("fortify.sim extracts the main flows", {
  model <- main_test_model()
  Y <- flows(model)
  main <- ggplot2::fortify(model, flows = "main")
  expected <- ifelse(r_main_flows(Y, 0.1), Y, 0)
  expect_equal(main$flow, as.vector(expected))
  expect_equal(
    ggplot2::fortify(model, flows = "main", main_tolerance = 0)$flow,
    as.vector(ifelse(r_main_flows(Y, 0), Y, 0))
  )
  ## positions: the zero flows are removed, the self flows are kept
  pos <- ggplot2::fortify(model,
    flows = "main", with_positions = TRUE, with_names = TRUE
  )
  expect_equal(pos$origin_name, c("A", "B", "A", "C", "D"))
  expect_equal(pos$destination_name, c("B", "B", "C", "C", "D"))
  ## same columns as the full flows
  full <- ggplot2::fortify(model, with_positions = TRUE, with_names = TRUE)
  expect_named(pos, names(full))
  ## the main flows are defined for bipartite models
  config <- create_locations(8, 5, seed = 12)
  bipartite <- blvim(config$costs, config$X, 1.2, 2, config$Z,
    precision = 1e-6
  )
  expect_equal(
    ggplot2::fortify(bipartite, flows = "main")$flow,
    as.vector(ifelse(r_main_flows(flows(bipartite), 0.1), flows(bipartite), 0))
  )
  ## warnings and errors
  expect_snapshot(
    df <- ggplot2::fortify(model, flows = "nodal", main_tolerance = 0.2)
  )
  expect_snapshot(
    error = TRUE,
    ggplot2::fortify(model, flows = "main", main_tolerance = 2)
  )
})

test_that("fortify.sim_list extracts the nodal and main flows of each model", {
  models <- main_test_models()
  for (flows in c("nodal", "main")) {
    data <- ggplot2::fortify(models, flows = flows)
    expect_named(
      data, c("origin_idx", "destination_idx", "flow", "configuration")
    )
    for (k in seq_along(models)) {
      model <- models[[k]]
      Y <- flows(model)
      if (flows == "nodal") {
        links <- nd_graph(model)
        expected <- matrix(0, nrow(Y), ncol(Y))
        expected[cbind(links$from, links$to)] <- links$flow
      } else {
        expected <- ifelse(r_main_flows(Y, 0.1), Y, 0)
      }
      expect_equal(data$flow[data$configuration == k], as.vector(expected))
    }
  }
  strict <- ggplot2::fortify(models, flows = "main", main_tolerance = 0)
  flows_2 <- flows(models[[2]])
  expect_equal(
    strict$flow[strict$configuration == 2],
    as.vector(ifelse(r_main_flows(flows_2, 0), flows_2, 0))
  )
  ## variables
  destination_variables(models) <- data.frame(group = rep(1:2, each = 5))
  with_variables <- ggplot2::fortify(models,
    flows = "main", with_variables = TRUE
  )
  expect_equal(
    with_variables$destination_group,
    rep(1:2, each = 5)[with_variables$destination_idx]
  )
  ## warnings and errors
  expect_snapshot({
    df <- ggplot2::fortify(models, flows = "main", normalisation = "origin")
    df <- ggplot2::fortify(models, main_tolerance = 0.3)
  })
  config <- create_locations(8, 5, seed = 12)
  bipartite <- grid_blvim(config$costs, config$X, c(1.2, 1.4), c(2, 4),
    config$Z,
    precision = 1e-6
  )
  expect_snapshot(error = TRUE, ggplot2::fortify(bipartite, flows = "nodal"))
  expect_no_error(ggplot2::fortify(bipartite, flows = "main"))
})
