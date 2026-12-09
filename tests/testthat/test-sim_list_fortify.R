test_that("fortify.sim_list returns the expected data frame (destination case)", {
  nb_destinations <- 10
  config <- create_locations(25, nb_destinations, seed = 120)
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
  for (flows in c("destination", "attractiveness")) {
    destination_names(models) <- LETTERS[1:nb_destinations]
    flow_name <- flows
    models_df <- fortify.sim_list(models, flows = flows)
    ## data frame
    expect_s3_class(models_df, "data.frame")
    ## with the document columns
    expect_named(models_df, c("destination_idx", flow_name, "configuration"))
    expect_type(models_df$destination_idx, "integer")
    expect_equal(
      models_df$destination_idx,
      rep(seq_len(nb_destinations), each = length(models))
    )
    expect_identical(
      rownames(models_df),
      as.character(seq_len(nrow(models_df)))
    )
    expect_null(attr(models_df, "reshapeLong"))
    ## with the expected configuration indexes
    expect_equal(unique(models_df$configuration), seq_along(models))
    ## with the expected size
    expect_equal(nrow(models_df), length(models) * nb_destinations)
    ## verify content
    for (k in seq_along(models)) {
      ## remove names
      if (flows == "destination") {
        in_flows <- as.numeric(destination_flow(models[[k]]))
      } else {
        in_flows <- as.numeric(attractiveness(models[[k]]))
      }
      in_df <- models_df[models_df$configuration == k, ]
      expect_equal(in_df[[flow_name]], in_flows[in_df$destination_idx])
    }

    ## verify names
    models_df_names <- fortify.sim_list(models, flows = flows, with_names = TRUE)
    expect_s3_class(models_df_names, "data.frame")
    expect_named(
      models_df_names,
      c("destination_idx", flow_name, "configuration", "name")
    )
    expect_equal(unique(models_df_names$configuration), seq_along(models))
    expect_equal(nrow(models_df_names), length(models) * nb_destinations)
    expect_equal(
      models_df_names$name,
      destination_names(models)[models_df$destination_idx]
    )
    ## indexes for missing names, as for a model
    destination_names(models) <- NULL
    models_df_names <- fortify.sim_list(models,
      flows = flows,
      with_names = TRUE
    )
    expect_equal(models_df_names$name, models_df$destination_idx)
    ## make sure duplicated names do not break the fortify function
    destination_names(models) <- c("a", letters[seq_len(nb_destinations - 1)])
    expect_no_error(fortify.sim_list(models, flows = flows, with_names = TRUE))
  }
})

test_that("fortify.sim_list returns the expected data frame (full case)", {
  nb_origins <- 15
  nb_destinations <- 10
  config <- create_locations(nb_origins, nb_destinations, seed = 1200)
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
  models_df <- fortify.sim_list(models, flows = "full", normalisation = "none")
  ## data frame
  expect_s3_class(models_df, "data.frame")
  ## with the document columns
  expect_named(models_df, c("origin_idx", "destination_idx", "flow", "configuration"))
  ## with the expected configuration indexes
  expect_equal(unique(models_df$configuration), seq_along(models))
  ## with the expected size
  expect_equal(nrow(models_df), length(models) * nb_destinations * nb_origins)
  for (k in seq_along(models)) {
    the_flows <- flows(models[[k]])
    in_df <- models_df[models_df$configuration == k, ]
    expect_equal(in_df[["flow"]], the_flows[as.matrix(in_df[1:2])])
  }
  ## test normalisation schemes
  models_df <- fortify.sim_list(models, flows = "full", normalisation = "full")
  for (k in seq_along(models)) {
    the_flows <- flows(models[[k]])
    the_flows <- the_flows / sum(the_flows)
    in_df <- models_df[models_df$configuration == k, ]
    expect_equal(in_df[["flow"]], the_flows[as.matrix(in_df[1:2])])
  }
  models_df <- fortify.sim_list(models, flows = "full", normalisation = "origin")
  for (k in seq_along(models)) {
    the_flows <- flows(models[[k]])
    the_flows <- sweep(the_flows, 1, production(models[[k]]), "/")
    in_df <- models_df[models_df$configuration == k, ]
    expect_equal(in_df[["flow"]], the_flows[as.matrix(in_df[1:2])])
  }
})

test_that("fortify.sim_list warns about unused parameters", {
  nb_origins <- 15
  nb_destinations <- 10
  config <- create_locations(nb_origins, nb_destinations, seed = 1200)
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
  expect_warning(fortify.sim_list(models,
    flows = "destination",
    normalisation = "none"
  ))
  expect_warning(fortify.sim_list(models,
    flows = "attractiveness",
    normalisation = "none"
  ))
})

test_that("fortify.sim_list includes the location variables", {
  config <- create_locations(8, 6, seed = 7)
  ov <- data.frame(group = rep(c("a", "b"), 4))
  dv <- data.frame(kind = c("x", "y", "z", "x", "y", "z"), size = 6:1)
  models <- grid_blvim(config$costs, config$X,
    alphas = c(1.1, 1.3), betas = c(1, 2),
    config$Z,
    destination_data = list(variables = dv)
  )
  ## individual flows
  full <- ggplot2::fortify(models, normalisation = "origin")
  full_vars <- ggplot2::fortify(models,
    normalisation = "origin",
    with_variables = TRUE
  )
  expect_equal(full_vars[names(full)], full)
  expect_named(
    full_vars,
    c(names(full), "destination_kind", "destination_size")
  )
  expect_equal(full_vars$destination_size, dv$size[full_vars$destination_idx])
  origin_variables(models) <- ov
  full_vars <- ggplot2::fortify(models, with_variables = TRUE)
  expect_named(full_vars, c(
    names(full), "origin_group", "destination_kind",
    "destination_size"
  ))
  expect_equal(full_vars$origin_group, ov$group[full_vars$origin_idx])
  ## destination values
  for (flows in c("destination", "attractiveness")) {
    dest <- ggplot2::fortify(models, flows = flows, with_names = TRUE)
    dest_vars <- ggplot2::fortify(models,
      flows = flows, with_names = TRUE,
      with_variables = TRUE
    )
    expect_equal(dest_vars[names(dest)], dest, ignore_attr = "reshapeLong")
    expect_equal(dest_vars$destination_kind, dv$kind[dest_vars$destination_idx])
  }
  ## errors
  location_variables(models) <- NULL
  expect_error(
    ggplot2::fortify(models, with_variables = TRUE),
    "Missing location variables"
  )
  expect_error(
    ggplot2::fortify(models, flows = "destination", with_variables = TRUE),
    "Missing destination location variables"
  )
  expect_error(ggplot2::fortify(models, with_variables = "yes"), "TRUE")
})

test_that("fortify.sim_list keeps the present flows", {
  models <- main_test_models()
  for (threshold in c(0.05, 0.3)) {
    present <- ggplot2::fortify(models,
      flows = "presence", presence_threshold = threshold
    )
    expect_named(
      present, c("origin_idx", "destination_idx", "flow", "configuration")
    )
    for (k in seq_along(models)) {
      Y <- flows(models[[k]])
      kept <- Y >= threshold * rowSums(Y)
      in_df <- present[present$configuration == k, ]
      expected <- ifelse(kept, Y, 0)[as.matrix(in_df[1:2])]
      expect_equal(in_df$flow, expected)
    }
  }
  expect_warning(
    ggplot2::fortify(models, flows = "main", presence_threshold = 0.1),
    "presence_threshold"
  )
  expect_error(
    ggplot2::fortify(models, flows = "presence", presence_threshold = 2),
    "presence_threshold"
  )
})
