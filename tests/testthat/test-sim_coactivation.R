## co-activation measures computed directly from the activity matrix
r_coactivation <- function(models, measure = "correlation",
                           min_variation = 0.05) {
  active <- grid_sim_active(models) + 0
  share <- colMeans(active)
  kept <- pmin(share, 1 - share) > 0 &
    pmin(share, 1 - share) >= min_variation
  indicators <- active[, kept, drop = FALSE]
  values <- matrix(NA_real_, sum(kept), sum(kept))
  for (i in seq_len(sum(kept))) {
    for (j in seq_len(sum(kept))) {
      if (measure == "correlation") {
        values[i, j] <- stats::cor(indicators[, i], indicators[, j])
      } else {
        values[i, j] <- mean(indicators[indicators[, i] == 1, j])
      }
    }
  }
  list(values = values, kept = kept, share = share)
}

test_that("grid_sim_coactivation computes the co-activation measures", {
  models <- coactivation_test_models()
  for (measure in c("correlation", "conditional")) {
    expected <- r_coactivation(models, measure)
    coactivation <- grid_sim_coactivation(models, measure)
    expect_equal(unname(unclass(coactivation)[, ]), expected$values,
      ignore_attr = TRUE
    )
    expect_equal(rownames(coactivation), LETTERS[1:11][expected$kept])
    expect_equal(colnames(coactivation), LETTERS[1:11][expected$kept])
    expect_equal(unname(diag(coactivation)), rep(1, sum(expected$kept)))
    expect_equal(attr(coactivation, "activity"),
      stats::setNames(expected$share, LETTERS[1:11])
    )
  }
  ## the correlation is symmetric, the conditional activity is not
  correlation <- grid_sim_coactivation(models)
  expect_equal(correlation, t(correlation), ignore_attr = TRUE)
  conditional <- grid_sim_coactivation(models, "conditional")
  expect_false(isTRUE(all.equal(conditional, t(conditional),
    check.attributes = FALSE
  )))
  ## the centres of the symmetric pairs are only active together
  expect_equal(correlation["C", "I"], 1)
  expect_equal(correlation["D", "H"], 1)
  expect_equal(conditional["C", "I"], 1)
})

test_that("grid_sim_coactivation keeps the destinations whose activity varies", {
  models <- coactivation_test_models()
  share <- colMeans(grid_sim_active(models))
  variation <- pmin(share, 1 - share)
  for (min_variation in c(0, 0.05, 0.2, 0.3)) {
    coactivation <- grid_sim_coactivation(models,
      min_variation = min_variation
    )
    expect_equal(rownames(coactivation),
      LETTERS[1:11][variation > 0 & variation >= min_variation]
    )
  }
  ## the destinations without names are given by their indexes
  destination_names(models) <- NULL
  expect_equal(
    names(attr(grid_sim_coactivation(models), "activity")),
    as.character(1:11)
  )
  ## no kept destination
  empty <- grid_sim_coactivation(models, min_variation = 0.5)
  expect_equal(dim(empty), c(0L, 0L))
})

test_that("grid_sim_coactivation checks its parameters", {
  models <- coactivation_test_models()
  config <- create_locations(5, 5, seed = 3, symmetric = TRUE)
  static <- sim_list(lapply(c(1, 2), function(beta) {
    static_blvim(config$costs, config$X, 1.2, beta, config$Z)
  }))
  expect_snapshot(error = TRUE, {
    grid_sim_coactivation(flows(models[[1]]))
  })
  expect_snapshot(error = TRUE, {
    grid_sim_coactivation(models, measure = "phi")
  })
  expect_snapshot(error = TRUE, {
    grid_sim_coactivation(models, min_variation = 0.6)
  })
  expect_snapshot(error = TRUE, {
    grid_sim_coactivation(models, min_variation = "a")
  })
  expect_snapshot(error = TRUE, {
    grid_sim_coactivation(static)
  })
})

test_that("conditional_contrast normalises the gaps to [-1, 1]", {
  conditional <- matrix(c(1, 0, 0.5, 0.25, 1, 0.75), 2, 3)
  share <- c(0.5, 0.25, 0.5)
  contrast <- conditional_contrast(conditional, share)
  ## 1 when always active, -1 when never, 0 at the global share
  expect_equal(contrast[1, 1], 1)
  expect_equal(contrast[2, 1], -1)
  expect_equal(contrast[1, 2], 0.25 / 0.75)
  expect_equal(contrast[2, 2], 0)
  expect_equal(contrast[1, 3], 1)
  expect_equal(contrast[2, 3], 0.25 / 0.5)
})

test_that("autoplot.sim_list draws the co-activation heatmap", {
  skip_if_not_installed("ggplot2")
  models <- coactivation_test_models()
  expected <- r_coactivation(models)
  plot <- ggplot2::autoplot(models, flows = "coactivation", with_names = TRUE)
  kept <- which(expected$kept)
  ## one tile per pair of kept destinations
  expect_equal(nrow(plot$data), length(kept)^2)
  off_diagonal <- plot$data$row_idx != plot$data$column_idx
  values <- expected$values[cbind(
    match(plot$data$row_idx, kept), match(plot$data$column_idx, kept)
  )]
  expect_equal(plot$data$fill[off_diagonal], values[off_diagonal])
  expect_true(all(is.na(plot$data$fill[!off_diagonal])))
  ## the diagonal gives the share of activity
  expect_equal(
    plot$data$label[!off_diagonal],
    sprintf("%.0f%%", 100 * expected$share[plot$data$row_idx[!off_diagonal]])
  )
  ## order of the hierarchical clustering of the correlations
  clusters <- stats::hclust(
    stats::as.dist(round(1 - expected$values, 12)), "average"
  )
  expect_equal(levels(plot$data$column), as.character(kept[clusters$order]))
  expect_equal(levels(plot$data$row), rev(levels(plot$data$column)))
  ## the destinations that are not shown are named in the caption
  hidden <- setdiff(1:11, kept)
  expect_match(plot$labels$caption, "Not shown")
  for (name in LETTERS[hidden]) {
    expect_match(plot$labels$caption, paste0(name, " \\("))
  }
  expect_equal(plot$scales$get_scales("fill")$limits, c(-1, 1))
  ## the conditional activity is coloured by its normalised gap
  conditional <- ggplot2::autoplot(models,
    flows = "coactivation", coactivation_measure = "conditional"
  )
  expected_conditional <- r_coactivation(models, "conditional")
  values <- expected_conditional$values[cbind(
    match(conditional$data$row_idx, kept),
    match(conditional$data$column_idx, kept)
  )]
  contrast <- conditional_contrast(
    expected_conditional$values, expected$share[kept]
  )[cbind(
    match(conditional$data$row_idx, kept),
    match(conditional$data$column_idx, kept)
  )]
  off_diagonal <- conditional$data$row_idx != conditional$data$column_idx
  expect_equal(conditional$data$coactivation[off_diagonal],
    values[off_diagonal]
  )
  expect_equal(conditional$data$fill[off_diagonal], contrast[off_diagonal])
  expect_equal(
    conditional$data$label[off_diagonal],
    sprintf("%.0f", round(100 * values[off_diagonal]))
  )
  ## a larger threshold shows fewer destinations
  fewer <- ggplot2::autoplot(models,
    flows = "coactivation", coactivation_min_variation = 0.25
  )
  expect_lt(length(unique(fewer$data$row_idx)), length(kept))
  expect_doppelganger(
    "Co-activation heatmap",
    \() print(plot)
  )
  expect_doppelganger(
    "Conditional activity heatmap",
    \() print(conditional)
  )
})

test_that("the values of the co-activation heatmap can be left out", {
  skip_if_not_installed("ggplot2")
  models <- coactivation_test_models()
  layer_classes <- function(plot) {
    vapply(plot$layers, function(layer) class(layer$geom)[1], character(1))
  }
  ## few destinations: the values are written
  plot <- ggplot2::autoplot(models, flows = "coactivation", with_names = TRUE)
  expect_true("GeomText" %in% layer_classes(plot))
  ## left out on request, the names are kept
  image <- ggplot2::autoplot(models,
    flows = "coactivation", with_names = TRUE, coactivation_values = FALSE
  )
  expect_false("GeomText" %in% layer_classes(image))
  expect_false(inherits(image$theme$axis.text, "element_blank"))
  ## without names nor values: no axis labels
  bare <- ggplot2::autoplot(models,
    flows = "coactivation", coactivation_values = FALSE
  )
  expect_s3_class(bare$theme$axis.text, "element_blank")
  ## with indexes and values: the axes are labelled
  indexes <- ggplot2::autoplot(models, flows = "coactivation")
  expect_false(inherits(indexes$theme$axis.text, "element_blank"))
  ## automatic: no values beyond max_values represented destinations
  sim_data <- coactivation_sim_data(models, "correlation", 0.05)
  n_shown <- sum(r_coactivation(models)$kept)
  auto_out <- coactivation_heatmap(models, sim_data, TRUE, "correlation",
    0.05,
    max_values = n_shown - 1
  )
  expect_false("GeomText" %in% layer_classes(auto_out))
  auto_in <- coactivation_heatmap(models, sim_data, TRUE, "correlation",
    0.05,
    max_values = n_shown
  )
  expect_true("GeomText" %in% layer_classes(auto_in))
  ## forced
  forced <- coactivation_heatmap(models, sim_data, TRUE, "correlation",
    0.05,
    values = TRUE, max_values = 1
  )
  expect_true("GeomText" %in% layer_classes(forced))
  expect_doppelganger(
    "Co-activation heatmap without values",
    \() print(bare)
  )
})

test_that("autoplot.sim_list checks the parameters of the co-activation", {
  skip_if_not_installed("ggplot2")
  models <- coactivation_test_models()
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models, flows = "coactivation", with_positions = TRUE)
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models,
      flows = "coactivation", coactivation_min_variation = 0.5
    )
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models,
      flows = "coactivation", coactivation_measure = "phi"
    )
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(models,
      flows = "coactivation", coactivation_values = "no"
    )
  })
  expect_snapshot({
    plot <- ggplot2::autoplot(models, flows = "coactivation", cut_off = 0.1)
    plot <- ggplot2::autoplot(models, flows = "coactivation", qmin = 0.1)
    plot <- ggplot2::autoplot(models,
      flows = "coactivation", presence_threshold = 0.1
    )
    plot <- ggplot2::autoplot(models,
      flows = "activity", coactivation_measure = "conditional"
    )
    plot <- ggplot2::autoplot(models,
      flows = "full", coactivation_min_variation = 0.1
    )
    plot <- ggplot2::autoplot(models,
      flows = "activity", coactivation_values = FALSE
    )
  })
})

test_that("grid_var_autoplot draws the co-activation heatmaps of the groups", {
  skip_if_not_installed("ggplot2")
  models <- coactivation_test_models()
  models_df <- sim_df(models)
  models_df$range <- factor(ifelse(models_df$beta > 5, "short", "long"),
    levels = c("long", "short")
  )
  plot <- grid_var_autoplot(models_df, range,
    flows = "coactivation", with_names = TRUE
  )
  ## the same destinations in all the panels: those kept in some group
  kept <- lapply(c("long", "short"), function(group) {
    r_coactivation(models[models_df$range == group])$kept
  })
  shown <- which(kept[[1]] | kept[[2]])
  for (k in 1:2) {
    group <- c("long", "short")[k]
    panel <- plot$data[plot$data$range == group, ]
    expect_setequal(panel$row_idx, shown)
    expected <- r_coactivation(models[models_df$range == group])
    in_group <- which(expected$kept)
    measured <- panel$row_idx %in% in_group & panel$column_idx %in% in_group &
      panel$row_idx != panel$column_idx
    values <- expected$values[cbind(
      match(panel$row_idx[measured], in_group),
      match(panel$column_idx[measured], in_group)
    )]
    expect_equal(panel$fill[measured], values)
    ## the destinations not kept in the group are grey, without value
    expect_true(all(is.na(panel$fill[!measured])))
    expect_true(all(panel$label[!measured & panel$row_idx != panel$column_idx] == ""))
  }
  ## a single caption, without shares
  expect_false(grepl("\\([0-9]+%\\)", plot$labels$caption))
  expect_doppelganger(
    "Co-activation heatmaps by range",
    \() print(plot)
  )
})

test_that("the caption of the co-activation heatmap names the hidden destinations", {
  labels <- LETTERS[1:15]
  share <- c(rep(1, 12), 0.5, 0.5, 0)
  expect_null(coactivation_caption(labels, integer(), share, 0.05))
  caption <- coactivation_caption(labels, c(1:12, 15), share, 0.05)
  ## the caption is wrapped
  caption <- gsub("\n", " ", caption)
  expect_match(caption, "less than 5% of the models")
  expect_match(caption, "A (100%)", fixed = TRUE)
  ## at most 10 names
  expect_match(caption, "and 3 others")
  expect_no_match(caption, "K (", fixed = TRUE)
  ## the shares are not padded
  caption <- coactivation_caption(labels, c(15, 1), share, 0.05)
  expect_match(caption, "O (0%), A (100%)", fixed = TRUE)
  ## without threshold and without shares (groups of grid_var_autoplot())
  caption <- coactivation_caption(labels, 15, NULL, 0)
  expect_equal(caption, "Not shown, active in all the models or in none: O")
  ## a share below the threshold is not rounded up to it
  caption <- coactivation_caption(LETTERS[1:3], 1:3, c(0.016, 0.5, 1), 0.02)
  expect_match(caption, "A (1.6%), B (50%), C (100%)", fixed = TRUE)
})

test_that("the shares of activity of the caption keep one decimal", {
  share <- c(0, 0.04, 1, 0.016, 10 / 625, 0.0004, 0.9996, 0.9994, 0.00051)
  expect_equal(
    format_activity_share(share),
    c("0", "4", "100", "1.6", "1.6", "<0.1", ">99.9", "99.9", "0.1")
  )
})

test_that("the co-activation heatmap needs models computed by blvim()", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(5, 5, seed = 3, symmetric = TRUE)
  static <- sim_list(lapply(c(1, 2), function(beta) {
    static_blvim(config$costs, config$X, 1.2, beta, config$Z)
  }))
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(static, flows = "coactivation")
  })
})
