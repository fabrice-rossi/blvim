skip_figure_tests_on_cran()

## stability of a model with several active and inactive destinations
stability_plot_model <- function(with_names = TRUE) {
  config <- create_locations(20, 25, seed = 1, kappa = TRUE)
  destination_data <- list(positions = config$pd)
  if (with_names) {
    withr::local_seed(2)
    destination_data$names <- sample(
      paste0(letters, LETTERS), 25,
      replace = FALSE
    )
  }
  blvim(config$costs, config$X, 1.5, 10, config$Z,
    kappa = config$kappa, destination_data = destination_data
  )
}

test_that("autoplot.sim_stability represents the spectrum", {
  skip_if_not_installed("ggplot2")
  stability <- sim_stability(stability_plot_model())
  expect_doppelganger(
    "Stability spectrum",
    \() print(ggplot2::autoplot(stability))
  )
  expect_warning(ggplot2::autoplot(stability, with_names = TRUE))
  expect_error(ggplot2::autoplot(stability, with_positions = TRUE))
})

test_that("autoplot.sim_stability represents the eigenvectors", {
  skip_if_not_installed("ggplot2")
  stability <- sim_stability(stability_plot_model())
  expect_doppelganger(
    "Slowest direction",
    \() print(ggplot2::autoplot(stability, "eigenvector"))
  )
  expect_doppelganger(
    "Second eigenvector with names",
    \() print(ggplot2::autoplot(stability, "eigenvector",
      which = 2,
      with_names = TRUE
    ))
  )
  expect_doppelganger(
    "NL Slowest direction with positions",
    \() print(ggplot2::autoplot(stability, "eigenvector",
      with_positions = TRUE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  skip_on_os("mac")
  ## subtle differences appear between linux figures and mac os figures, and
  ## the ggrepel labels move slightly with R-devel on github CI.
  skip_on_ci()
  ## ggrepel places the labels with the random number generator
  withr::local_seed(42)
  expect_doppelganger(
    "Slowest direction with positions and names",
    \() print(ggplot2::autoplot(stability, "eigenvector",
      with_positions = TRUE,
      with_names = TRUE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
})

test_that("autoplot.sim_stability uses indexes without names", {
  skip_if_not_installed("ggplot2")
  stability <- sim_stability(stability_plot_model(with_names = FALSE))
  pre <- ggplot2::autoplot(stability, "eigenvector", with_names = TRUE)
  built <- ggplot2::ggplot_build(pre)
  expect_equal(
    as.character(built$layout$panel_params[[1]]$x$get_labels()),
    as.character(1:25)
  )
})

test_that("autoplot.sim_stability detects errors", {
  skip_if_not_installed("ggplot2")
  model <- stability_plot_model()
  stability <- sim_stability(model)
  n_vectors <- length(stability$eigenvalues)
  expect_error(ggplot2::autoplot(stability, "eigenvector", which = 0))
  expect_error(
    ggplot2::autoplot(stability, "eigenvector", which = n_vectors + 1)
  )
  expect_error(ggplot2::autoplot(stability, "eigenvector", which = 1.5))
  expect_error(ggplot2::autoplot(stability, "eigenvector", with_names = 2))
  expect_error(ggplot2::autoplot(stability, "eigenvector", cut_off = -1))
  expect_warning(ggplot2::autoplot(stability, "eigenvector", cut_off = 1))
  expect_warning(
    ggplot2::autoplot(stability, "eigenvector", with_labels = TRUE)
  )
  destination_positions(model) <- NULL
  expect_error(
    ggplot2::autoplot(sim_stability(model), "eigenvector",
      with_positions = TRUE
    )
  )
  ## a single active destination: no eigenvector
  single <- sim_stability(blvim(matrix(c(0, 1, 1, 0), 2), c(0.5, 0.5),
    1.5, 10, c(1, 0),
    bipartite = FALSE
  ))
  expect_error(ggplot2::autoplot(single, "eigenvector"))
  expect_s3_class(ggplot2::autoplot(single), "ggplot")
})

test_that("fortify.sim_stability extracts the spectrum and the eigenvectors", {
  skip_if_not_installed("ggplot2")
  stability <- sim_stability(stability_plot_model())
  spectrum <- ggplot2::fortify(stability)
  rates <- c(stability$eigenvalues, stability$transverse)
  expect_named(spectrum, c("rank", "rate", "kind"))
  expect_equal(spectrum$rank, seq_along(rates))
  expect_equal(spectrum$rate, sort(rates, decreasing = TRUE),
    ignore_attr = TRUE
  )
  expect_equal(spectrum$rate[1], stability$margin)
  expect_equal(
    sum(spectrum$kind == "transverse rate"),
    length(stability$transverse)
  )
  vector <- ggplot2::fortify(stability,
    type = "eigenvector", which = 2,
    with_names = TRUE
  )
  expect_named(vector, c("destination_idx", "component", "name"))
  expect_equal(vector$destination_idx, seq_along(stability$active))
  expect_equal(vector$component, unname(stability$eigenvectors[, 2]))
  expect_equal(rownames(vector), as.character(seq_len(nrow(vector))))
  expect_equal(vector$name, names(stability$active))
  vector_pos <- ggplot2::fortify(stability,
    type = "eigenvector", with_positions = TRUE,
    with_names = TRUE
  )
  ## the cut-off is relative to the largest component
  slowest <- stability$slowest_direction
  kept <- abs(slowest) >= 0.01 * max(abs(slowest))
  expect_equal(nrow(vector_pos), sum(kept))
  expect_named(vector_pos[-(1:2)], c("destination_idx", "component", "name"))
  expect_equal(vector_pos$destination_idx, unname(which(kept)))
  expect_equal(rownames(vector_pos), as.character(seq_len(sum(kept))))
  ## a cut-off of 1 keeps only the largest component
  largest <- ggplot2::fortify(stability,
    type = "eigenvector", with_positions = TRUE, cut_off = 1
  )
  expect_equal(largest$component, unname(slowest[which.max(abs(slowest))]))
  expect_equal(
    vector_pos$component,
    unname(stability$slowest_direction[kept])
  )
  expect_equal(vector_pos$name, names(stability$active)[kept])
  expect_equal(
    as.matrix(vector_pos[, 1:2]),
    stability$positions[kept, ],
    ignore_attr = TRUE
  )
  expect_error(ggplot2::fortify(stability, with_positions = TRUE))
  expect_error(ggplot2::fortify(stability, type = "eigenvector", which = 0))
  expect_warning(
    ggplot2::fortify(stability, type = "eigenvector", cut_off = 0.1)
  )
})

test_that("sim_sensitivity results keep the positions and print as matrices", {
  model <- stability_plot_model()
  sensitivity <- sim_sensitivity(model)
  expect_s3_class(sensitivity, "sim_sensitivity")
  expect_equal(attr(sensitivity, "positions"), destination_positions(model))
  expect_false(inherits(sensitivity[, "beta"], "sim_sensitivity"))
  plain <- sensitivity
  attr(plain, "positions") <- NULL
  attr(plain, "elasticity") <- NULL
  expect_equal(
    capture.output(print(sensitivity)),
    capture.output(print(unclass(plain)))
  )
  expect_no_match(capture.output(print(round(sensitivity, 3))), "attr|class")
})

test_that("fortify.sim_sensitivity extracts the derivatives", {
  skip_if_not_installed("ggplot2")
  sensitivity <- sim_sensitivity(stability_plot_model())
  derivatives <- ggplot2::fortify(sensitivity, with_names = TRUE)
  p <- nrow(sensitivity)
  expect_named(
    derivatives,
    c("destination_idx", "derivative", "name", "parameter")
  )
  expect_equal(nrow(derivatives), 2 * p)
  expect_equal(derivatives$destination_idx, rep(seq_len(p), 2))
  expect_equal(
    derivatives$derivative,
    c(sensitivity[, "alpha"], sensitivity[, "beta"]),
    ignore_attr = TRUE
  )
  expect_equal(
    as.character(derivatives$parameter),
    rep(c("alpha", "beta"), each = p)
  )
  expect_equal(derivatives$name, rep(rownames(sensitivity), 2))
  derivatives_pos <- ggplot2::fortify(sensitivity, with_positions = TRUE)
  for (parameter in c("alpha", "beta")) {
    values <- sensitivity[, parameter]
    kept <- abs(values) >= 0.01 * max(abs(values))
    in_param <- derivatives_pos$parameter == parameter
    expect_equal(
      derivatives_pos$derivative[in_param], values[kept],
      ignore_attr = TRUE
    )
    expect_equal(derivatives_pos$destination_idx[in_param], which(kept),
      ignore_attr = TRUE
    )
  }
  expect_warning(ggplot2::fortify(sensitivity, cut_off = 0.1))
})

test_that("autoplot.sim_sensitivity represents the derivatives", {
  skip_if_not_installed("ggplot2")
  sensitivity <- sim_sensitivity(stability_plot_model())
  expect_doppelganger(
    "Sensitivity",
    \() print(ggplot2::autoplot(sensitivity))
  )
  expect_doppelganger(
    "Sensitivity with names",
    \() print(ggplot2::autoplot(sensitivity, with_names = TRUE))
  )
  expect_doppelganger(
    "NL Sensitivity with positions",
    \() print(ggplot2::autoplot(sensitivity, with_positions = TRUE) +
      ggplot2::theme(legend.position = "none"))
  )
  skip_on_os("mac")
  ## subtle differences appear between linux figures and mac os figures, and
  ## the ggrepel labels move slightly with R-devel on github CI.
  skip_on_ci()
  ## ggrepel places the labels with the random number generator
  withr::local_seed(42)
  expect_doppelganger(
    "Sensitivity with positions and names",
    \() print(ggplot2::autoplot(sensitivity,
      with_positions = TRUE,
      with_names = TRUE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
})

test_that("autoplot.sim_sensitivity matches the names to the bars", {
  skip_if_not_installed("ggplot2")
  sensitivity <- sim_sensitivity(stability_plot_model())
  built <- ggplot2::ggplot_build(
    ggplot2::autoplot(sensitivity, with_names = TRUE)
  )
  ## each label matches its destination (break), whatever the display order
  x_scale <- built$layout$panel_params[[1]]$x
  p <- nrow(sensitivity)
  expect_equal(x_scale$get_breaks(), as.character(seq_len(p)),
    ignore_attr = TRUE
  )
  expect_equal(x_scale$get_labels(), rownames(sensitivity))
  ## the first destination is on the left, as in the flow matrix
  expect_equal(x_scale$map(as.character(seq_len(p))), 1:p, ignore_attr = TRUE)
  bars <- built$data[[1]]
  alpha_bars <- bars[bars$PANEL == 1, ]
  largest <- which.max(abs(sensitivity[, "alpha"]))
  ## the bar of the largest derivative is at the position of its name (the
  ## signed height of a bar is ymin + ymax: y is 0 for a negative bar)
  heights <- alpha_bars$ymin + alpha_bars$ymax
  expect_equal(
    alpha_bars$x[which.max(abs(heights))],
    largest,
    ignore_attr = TRUE
  )
})

test_that("autoplot.sim_sensitivity detects errors", {
  skip_if_not_installed("ggplot2")
  model <- stability_plot_model()
  sensitivity <- sim_sensitivity(model)
  expect_error(ggplot2::autoplot(sensitivity, with_names = 2))
  expect_error(ggplot2::autoplot(sensitivity, cut_off = -1))
  expect_warning(ggplot2::autoplot(sensitivity, cut_off = 0.1))
  expect_warning(ggplot2::autoplot(sensitivity, adjust_limits = TRUE))
  singular <- sensitivity
  singular[1, 1] <- NA
  expect_error(ggplot2::autoplot(singular))
  expect_error(ggplot2::fortify(singular))
  destination_positions(model) <- NULL
  expect_error(
    ggplot2::autoplot(sim_sensitivity(model), with_positions = TRUE)
  )
  expect_error(
    ggplot2::fortify(sim_sensitivity(model), with_positions = TRUE)
  )
})

test_that("the sensitivity methods select the parameters", {
  skip_if_not_installed("ggplot2")
  sensitivity <- sim_sensitivity(stability_plot_model())
  beta_only <- ggplot2::fortify(sensitivity, parameter = "beta")
  expect_equal(levels(beta_only$parameter), "beta")
  expect_equal(beta_only$derivative, sensitivity[, "beta"], ignore_attr = TRUE)
  ## the parameters are in the order of the columns
  expect_equal(
    ggplot2::fortify(sensitivity, parameter = c("beta", "alpha")),
    ggplot2::fortify(sensitivity)
  )
  beta_pos <- ggplot2::fortify(sensitivity,
    parameter = "beta",
    with_positions = TRUE
  )
  both_pos <- ggplot2::fortify(sensitivity, with_positions = TRUE)
  both_pos <- both_pos[both_pos$parameter == "beta", ]
  beta_pos$parameter <- as.character(beta_pos$parameter)
  both_pos$parameter <- as.character(both_pos$parameter)
  expect_equal(beta_pos, both_pos, ignore_attr = TRUE)
  expect_error(ggplot2::fortify(sensitivity, parameter = "gamma"))
  expect_error(ggplot2::autoplot(sensitivity, "gamma"))
  expect_doppelganger(
    "Sensitivity to alpha with names",
    \() print(ggplot2::autoplot(sensitivity, "alpha", with_names = TRUE))
  )
  expect_doppelganger(
    "NL Sensitivity to beta with positions",
    \() print(ggplot2::autoplot(sensitivity, "beta", with_positions = TRUE) +
      ggplot2::theme(legend.position = "none"))
  )
})

test_that("the sensitivity methods use the parameters of the object", {
  skip_if_not_installed("ggplot2")
  model <- stability_plot_model()
  scale <- sim_sensitivity(model, cost_parameter = "cost_scale")
  values <- ggplot2::fortify(scale)
  expect_equal(levels(values$parameter), c("alpha", "cost_scale"))
  expect_equal(
    values$derivative[values$parameter == "cost_scale"],
    scale[, "cost_scale"],
    ignore_attr = TRUE
  )
  expect_equal(
    levels(ggplot2::fortify(scale, parameter = "cost_scale")$parameter),
    "cost_scale"
  )
  expect_error(ggplot2::fortify(scale, parameter = "beta"), "parameter")
  expect_error(ggplot2::autoplot(scale, "beta"), "parameter")
  ## elasticities
  elasticities <- sim_sensitivity(model,
    cost_parameter = "beta/alpha",
    elasticity = TRUE
  )
  values <- ggplot2::fortify(elasticities, with_names = TRUE)
  expect_named(values, c("destination_idx", "elasticity", "name", "parameter"))
  expect_equal(levels(values$parameter), c("alpha", "beta/alpha"))
  expect_equal(
    values$elasticity,
    c(elasticities[, "alpha"], elasticities[, "beta/alpha"]),
    ignore_attr = TRUE
  )
  ## the labels of the panels
  labels <- function(parameters) {
    labeller <- sensitivity_labeller(parameters)
    vapply(
      labeller(data.frame(parameter = parameters))[[1]],
      function(label) paste(deparse(label[[1]]), collapse = ""), ""
    )
  }
  expect_equal(labels(c("alpha", "beta")), c("alpha", "beta"))
  expect_equal(labels(c("alpha", "cost_scale")), c("alpha", "1/beta"))
  expect_equal(
    labels(c("alpha", "beta/alpha")),
    c("alpha ~ (fixed ~ beta/alpha)", "beta/alpha")
  )
})

test_that("the sensitivity maps size the disks by derivative or elasticity", {
  skip_if_not_installed("ggplot2")
  model <- stability_plot_model()
  disk_sizes <- function(plot) {
    built <- ggplot2::ggplot_build(plot)
    built$data[[1]]
  }
  ## the derivatives relative to the largest one of each panel
  derivatives <- sim_sensitivity(model)
  plot <- ggplot2::autoplot(derivatives, with_positions = TRUE)
  expect_match(plot$labels$size, "largest")
  expect_equal(
    as.vector(tapply(plot$data$magnitude, plot$data$parameter, max)),
    c(1, 1)
  )
  ## the elasticities on a common scale
  elasticities <- sim_sensitivity(model, elasticity = TRUE)
  plot <- ggplot2::autoplot(elasticities, with_positions = TRUE)
  expect_equal(plot$labels$size, "|elasticity|")
  expect_equal(plot$data$magnitude, abs(plot$data$elasticity))
  expect_doppelganger(
    "Elasticities with positions",
    \() print(ggplot2::autoplot(elasticities, with_positions = TRUE))
  )
  by_ratio <- sim_sensitivity(model,
    cost_parameter = "beta/alpha", elasticity = TRUE
  )
  expect_doppelganger(
    "Elasticities in beta over alpha",
    \() print(ggplot2::autoplot(by_ratio))
  )
})

test_that("the equilibrium maps set the size and transparency of the disks", {
  skip_if_not_installed("ggplot2")
  model <- stability_plot_model()
  stability <- sim_stability(model)
  plot <- ggplot2::autoplot(stability, "eigenvector",
    with_positions = TRUE, disk_size = 3, disk_alpha = 0.5
  )
  disks <- ggplot2::layer_data(plot, 1)
  expect_equal(max(disks$size), 3)
  expect_true(all(disks$alpha == 0.5))
  expect_warning(ggplot2::autoplot(stability, disk_size = 3), "only used")
  expect_warning(
    ggplot2::autoplot(stability, "eigenvector", disk_alpha = 0.5),
    "only used"
  )
  sensitivity <- sim_sensitivity(model)
  plot <- ggplot2::autoplot(sensitivity,
    with_positions = TRUE, disk_size = 3, disk_alpha = 0.5
  )
  disks <- ggplot2::layer_data(plot, 1)
  expect_equal(max(disks$size), 3)
  expect_true(all(disks$alpha == 0.5))
  expect_error(
    ggplot2::autoplot(sensitivity, with_positions = TRUE, disk_size = "a"),
    "disk_size"
  )
  expect_warning(ggplot2::autoplot(sensitivity, disk_size = 3), "only used")
})

test_that("the fortify methods of the equilibria include the variables", {
  model <- stability_plot_model()
  dv <- data.frame(group = rep(c("a", "b", "c", "d", "e"), 5), size = 1:25)
  ## no variables by default
  stability <- sim_stability(model)
  expect_null(stability$variables)
  expect_error(
    ggplot2::fortify(stability, type = "eigenvector", with_variables = TRUE),
    "Missing destination location variables"
  )
  destination_variables(model) <- dv
  stability <- sim_stability(model)
  expect_equal(stability$variables, dv)
  vector <- ggplot2::fortify(stability, type = "eigenvector", with_names = TRUE)
  vector_vars <- ggplot2::fortify(stability,
    type = "eigenvector", with_names = TRUE, with_variables = TRUE
  )
  expect_named(
    vector_vars,
    c(names(vector), "destination_group", "destination_size")
  )
  expect_equal(vector_vars[names(vector)], vector)
  expect_equal(vector_vars$destination_size, dv$size)
  vector_pos <- ggplot2::fortify(stability,
    type = "eigenvector", with_positions = TRUE, with_variables = TRUE
  )
  kept <- abs(stability$eigenvectors[, 1]) >= 0.01
  expect_equal(vector_pos$destination_size, dv$size[kept])
  expect_warning(
    ggplot2::fortify(stability, with_variables = TRUE),
    "only used"
  )
  expect_error(
    ggplot2::fortify(stability, type = "eigenvector", with_variables = 1),
    "TRUE"
  )
  ## sensitivity
  sensitivity <- sim_sensitivity(model)
  expect_equal(attr(sensitivity, "variables"), dv)
  expect_no_match(capture.output(print(sensitivity)), "attr|group")
  derivatives <- ggplot2::fortify(sensitivity, with_variables = TRUE)
  expect_named(derivatives, c(
    "destination_idx", "derivative", "destination_group",
    "destination_size", "parameter"
  ))
  expect_equal(derivatives$destination_size, rep(dv$size, 2))
  derivatives_pos <- ggplot2::fortify(sensitivity,
    parameter = "beta", with_positions = TRUE, with_variables = TRUE
  )
  beta <- sensitivity[, "beta"]
  kept <- abs(beta) >= 0.01 * max(abs(beta))
  expect_equal(derivatives_pos$destination_size, dv$size[kept])
  expect_error(
    ggplot2::fortify(sensitivity, with_variables = NA),
    "TRUE"
  )
})
