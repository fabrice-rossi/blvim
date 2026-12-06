test_that("autoplot.sim detects wrong parameters", {
  config <- create_locations(25, 25, seed = 25, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  destination_positions(model) <- config$pd
  origin_positions(model) <- config$pp
  ## basic type errors
  expect_error(ggplot2::autoplot(model, flows = "bla"))
  expect_error(ggplot2::autoplot(model, flows = "full", 1))
  expect_error(ggplot2::autoplot(model, flows = "full", FALSE, "bla"))
  expect_error(ggplot2::autoplot(model, flows = "full", FALSE, FALSE, "bla"))
  expect_error(ggplot2::autoplot(model,
    flows = "full", FALSE, FALSE, FALSE,
    "bla"
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", FALSE, FALSE, FALSE,
    FALSE, "bla"
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", FALSE, FALSE, FALSE,
    FALSE, FALSE, -2
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", FALSE, FALSE, FALSE,
    FALSE, FALSE, "ab"
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", FALSE, FALSE, FALSE, FALSE, FALSE, 0.01,
    2.5
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", FALSE, FALSE, FALSE, FALSE, FALSE, 0.01,
    TRUE, 4
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", FALSE, FALSE, FALSE, FALSE, FALSE, 0.01,
    TRUE, FALSE, 4
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", FALSE, FALSE, FALSE, FALSE, FALSE, 0.01,
    TRUE, FALSE, foo = 4, 5
  ))
  ## errors related to show
  expect_error(ggplot2::autoplot(model,
    flows = "full", with_positions = TRUE,
    show_destination = TRUE, show_attractiveness = TRUE
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", with_positions = TRUE,
    show_destination = TRUE, show_production = TRUE
  ))
  expect_error(ggplot2::autoplot(model,
    flows = "full", with_positions = TRUE,
    show_attractiveness = TRUE, show_production = TRUE
  ))
})

test_that("the flags and the cut-off of the plots are single values", {
  config <- create_locations(10, 10, seed = 25, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  destination_positions(model) <- config$pd
  origin_positions(model) <- config$pp
  flags <- c(
    "with_names", "with_positions", "show_destination",
    "show_attractiveness", "show_production", "adjust_limits", "with_labels"
  )
  for (flag in flags) {
    for (value in list(NA, c(TRUE, FALSE), 1)) {
      args <- stats::setNames(list(value), flag)
      expect_error(
        rlang::inject(ggplot2::autoplot(model, !!!args)),
        paste0(flag, "` must be TRUE or FALSE")
      )
    }
  }
  models <- sim_list(list(model, model))
  expect_error(
    ggplot2::autoplot(models, with_names = c(TRUE, FALSE)),
    "with_names` must be"
  )
  expect_error(
    grid_autoplot(sim_df(models), with_positions = NA),
    "with_positions` must be"
  )
  for (cut_off in list(c(0.1, 0.2), NA_real_, -1, "a")) {
    expect_error(
      ggplot2::autoplot(model, with_positions = TRUE, cut_off = cut_off),
      "single non negative number"
    )
  }
})

test_that("autoplot.sim accepts only the parameters of the arrows in ...", {
  config <- create_locations(10, 10, seed = 25, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  destination_positions(model) <- config$pd
  origin_positions(model) <- config$pp
  expect_error(
    ggplot2::autoplot(model, "destination", cutoff = 3),
    "cutoff.*is not a parameter"
  )
  ## not evaluated
  expect_error(
    ggplot2::autoplot(model, with_positions = TRUE, colour_by = region),
    "colour_by.*is not a parameter"
  )
  expect_warning(
    ggplot2::autoplot(model, "destination", arrow = NULL),
    "only used when the individual flows are drawn as arrows"
  )
  expect_warning(
    ggplot2::autoplot(model, separation = 1, gap = 1),
    "separation.*gap.*only used"
  )
  expect_no_warning(
    ggplot2::autoplot(model,
      with_positions = TRUE, show_destination = TRUE, arrow = NULL,
      separation = 1, gap = 1, exclusion_radius = 2, show.legend = FALSE
    )
  )
  models_df <- sim_df(sim_list(list(model, model)))
  expect_error(grid_autoplot(models_df, foo = 1), "foo.*is not a parameter")
  expect_warning(
    grid_autoplot(models_df, separation = 1),
    "only used when the individual flows are drawn as arrows"
  )
})

test_that("autoplot.sim warns about unused parameters", {
  config <- create_locations(25, 25, seed = 25, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  destination_positions(model) <- config$pd
  destination_names(model) <- letters[1:25]
  ## no position
  expect_warning(ggplot2::autoplot(model, cut_off = 1))
  expect_warning(ggplot2::autoplot(model, adjust_limits = FALSE))
  expect_warning(ggplot2::autoplot(model, with_labels = FALSE))
  ## with names
  expect_warning(ggplot2::autoplot(model, with_names = TRUE, cut_off = 1))
  expect_warning(ggplot2::autoplot(model,
    with_names = TRUE,
    adjust_limits = FALSE
  ))
  expect_warning(ggplot2::autoplot(model,
    with_names = TRUE,
    with_labels = FALSE
  ))
  ## with positions
  expect_warning(ggplot2::autoplot(model,
    with_positions = TRUE,
    with_labels = TRUE
  ))
  ## show_* without position
  expect_warning(ggplot2::autoplot(model, show_attractiveness = TRUE))
  expect_warning(ggplot2::autoplot(model, show_destination = TRUE))
  expect_warning(ggplot2::autoplot(model, show_production = TRUE))
})

test_that("autoplot.sim works as expected (without names)", {
  config <- create_locations(25, 25, seed = 25, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  vdiffr::expect_doppelganger(
    "Destination barplot",
    \() print(ggplot2::autoplot(model, "destination"))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness barplot",
    \() print(ggplot2::autoplot(model, "attractiveness"))
  )
  vdiffr::expect_doppelganger(
    "Full matrix plot",
    \() print(ggplot2::autoplot(model))
  )
})

test_that("autoplot.sim works as expected (with names)", {
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  ## null names
  vdiffr::expect_doppelganger(
    "Destination barplot wnn",
    \() print(ggplot2::autoplot(model, "destination", with_names = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness barplot wnn",
    \() print(ggplot2::autoplot(model, "attractiveness", with_names = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Full matrix plot wnn",
    \() print(ggplot2::autoplot(model, with_names = TRUE))
  )
  ## specific names
  withr::local_seed(42)
  destination_names(model) <- sample(letters, 15, replace = TRUE)
  origin_names(model) <- sample(LETTERS, 20, replace = TRUE)
  vdiffr::expect_doppelganger(
    "Destination barplot wn",
    \() print(ggplot2::autoplot(model, "destination", with_names = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness barplot wn",
    \() print(ggplot2::autoplot(model, "attractiveness", with_names = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Full matrix plot wn",
    \() print(ggplot2::autoplot(model, with_names = TRUE))
  )
})

test_that("autoplot.sim works as expected (with positions)", {
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  colnames(config$pp) <- c("X", "Y")
  colnames(config$pd) <- c("X", "Y")
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  vdiffr::expect_doppelganger(
    "Destination dotplot",
    \() print(ggplot2::autoplot(model, "destination", with_positions = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness dotplot",
    \() print(ggplot2::autoplot(model, "attractiveness", with_positions = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness dotplot filtered",
    \() print(ggplot2::autoplot(model, "attractiveness", with_positions = TRUE, cut_off = 0.1))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness dotplot filtered zoomed",
    \() print(ggplot2::autoplot(model, "attractiveness",
      with_positions = TRUE, cut_off = 0.1,
      adjust_limits = TRUE
    ))
  )
  vdiffr::expect_doppelganger(
    "Full flow graph",
    \() print(ggplot2::autoplot(model, with_positions = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Full flow graph custom cut off",
    \() print(ggplot2::autoplot(model, with_positions = TRUE, cut_off = 0.01))
  )
  vdiffr::expect_doppelganger(
    "Full flow graph custom cut off zoomed",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE, cut_off = 0.5,
      adjust_limits = TRUE
    ))
  )
  vdiffr::expect_doppelganger(
    "Full flow graph custom lines",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE, lineend = "butt",
      linejoin = "bevel"
    ))
  )
  vdiffr::expect_doppelganger(
    "Full flow graph no arrow",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE, cut_off = 0.01, arrow = NULL,
      flow_linewidth = c(0, 2)
    ))
  )
  ## error cases
  origin_positions(model) <- NULL
  expect_error(ggplot2::autoplot(model, with_positions = TRUE))
  destination_positions(model) <- NULL
  expect_error(ggplot2::autoplot(model, with_positions = TRUE))
  expect_error(ggplot2::autoplot(model, "attractiveness", with_positions = TRUE))
  expect_error(ggplot2::autoplot(model, "destination", with_positions = TRUE))
})

test_that("autoplot.sim works as expected (with positions, non bipartite)", {
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(model) <- config$pp
  vdiffr::expect_doppelganger(
    "Full flow graph non bipartite",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE, cut_off = 0.05,
      flow_linewidth = c(0, 2)
    ))
  )
})

test_that("autoplot.sim represents nodal flows", {
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(model) <- config$pp
  vdiffr::expect_doppelganger(
    "Nodal flow matrix",
    \() print(ggplot2::autoplot(model, "nodal"))
  )
  vdiffr::expect_doppelganger(
    "Nodal flow graph",
    \() print(ggplot2::autoplot(model, "nodal",
      with_positions = TRUE,
      flow_linewidth = c(0.5, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "NL Nodal flow graph with attractivenesses",
    \() print(ggplot2::autoplot(model, "nodal",
      with_positions = TRUE,
      show_attractiveness = TRUE,
      flow_linewidth = c(0.5, 2)
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  withr::local_seed(12)
  destination_names(model) <- sample(letters, 20, replace = FALSE)
  skip_on_os("mac")
  ## subtle differences appear between linux figures and mac os figures, and
  ## the ggrepel labels move slightly with R-devel on github CI.
  skip_on_ci()
  vdiffr::expect_doppelganger(
    "Nodal flow graph with attractivenesses and names",
    \() print(ggplot2::autoplot(model, "nodal",
      with_positions = TRUE,
      show_attractiveness = TRUE, with_names = TRUE,
      flow_linewidth = c(0.5, 2)
    ) +
      ggplot2::theme(legend.position = "none"))
  )
})

test_that("autoplot.sim rejects nodal flows for bipartite models", {
  config <- create_locations(20, 15, seed = 12)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  expect_error(ggplot2::autoplot(model, "nodal"), "non bipartite")
})

test_that("autoplot.sim represents the main flows", {
  model <- main_test_model(0.95)
  Y <- flows(model)
  ## abstract representation: the flow matrix restricted to the main flows
  matrix_plot <- ggplot2::autoplot(model, "main")
  expected <- Y * (Y >= 0.9 * apply(Y, 1, max))
  expect_equal(matrix_plot$data$flow, as.vector(expected))
  expect_equal(
    ggplot2::autoplot(model, "main", main_tolerance = 0)$data$flow,
    as.vector(Y * (Y >= apply(Y, 1, max)))
  )
  ## map: the near tie gives two arrows from A, the self flows are not drawn
  positions <- origin_positions(model)
  arrows <- function(model, ...) {
    data <- ggplot2::autoplot(model, "main", with_positions = TRUE, ...)$data
    ## each segment is given by its start and its end
    start <- data[seq(1, nrow(data), by = 2), ]
    end <- data[seq(2, nrow(data), by = 2), ]
    locate <- function(x, y) {
      c("A", "B", "C", "D")[
        match(paste(x, y), paste(positions[, 1], positions[, 2]))
      ]
    }
    paste0(locate(start$x, start$y), locate(end$x, end$y))
  }
  expect_equal(arrows(model), c("AB", "AC"))
  expect_equal(arrows(model, main_tolerance = 0), "AB")
  expect_equal(arrows(model, main_tolerance = 0.01), "AB")
  ## exact ties are kept with a zero tolerance
  expect_equal(arrows(main_test_model(1), main_tolerance = 0), c("AB", "AC"))
  ## the lines of the main flows start at 0.25, as the nodal flows
  widths <- ggplot2::layer_data(
    ggplot2::autoplot(model, "main", with_positions = TRUE), 1
  )$linewidth
  expect_equal(range(widths), c(0.25, 1.5))
  ## the indexes of the flows are available to flow_colour_by
  coloured <- ggplot2::autoplot(model, "main",
    with_positions = TRUE, flow_colour_by = factor(destination_idx)
  )
  expect_setequal(as.character(coloured$data$.flow_colour), c("2", "3"))
  ## the main flows are named as the other flow maps (without ggrepel)
  local_mocked_bindings(has_ggrepel = function() FALSE)
  every <- ggplot2::autoplot(model, "main",
    with_positions = TRUE, with_names = TRUE, show_destination = TRUE,
    name_locations = "all"
  )
  expect_setequal(names_layer(every)$data$name, c("A", "B", "C", "D"))
  vdiffr::expect_doppelganger(
    "Main flow matrix",
    \() print(ggplot2::autoplot(model, "main", with_names = TRUE))
  )
  vdiffr::expect_doppelganger(
    "Main flow graph with names",
    \() print(every)
  )
})

test_that("autoplot.sim represents the main flows of larger models", {
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z,
    bipartite = FALSE, precision = 1e-6
  )
  origin_positions(model) <- config$pp
  vdiffr::expect_doppelganger(
    "Main flow graph with attractivenesses",
    \() print(ggplot2::autoplot(model, "main",
      with_positions = TRUE, show_attractiveness = TRUE,
      main_tolerance = 0.5
    ))
  )
  ## bipartite models
  config <- create_locations(20, 15, seed = 12)
  bipartite <- blvim(config$costs, config$X, 1.2, 5, config$Z,
    precision = 1e-6,
    origin_data = list(positions = config$pp),
    destination_data = list(positions = config$pd)
  )
  plot <- ggplot2::autoplot(bipartite, "main",
    with_positions = TRUE, show_production = TRUE, show_destination = TRUE
  )
  ## at least one main flow per origin, all drawn
  starts <- plot$data[seq(1, nrow(plot$data), by = 2), ]
  expect_equal(nrow(starts), nrow(main_flows(bipartite)))
  expect_setequal(
    paste(starts$x, starts$y),
    paste(config$pp[, 1], config$pp[, 2])
  )
  vdiffr::expect_doppelganger(
    "Main flow graph bipartite",
    \() print(plot)
  )
  vdiffr::expect_doppelganger(
    "Main flow matrix bipartite",
    \() print(ggplot2::autoplot(bipartite, "main"))
  )
})

test_that("autoplot.sim checks the tolerance of the main flows", {
  model <- main_test_model()
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(model, "main", main_tolerance = 1)
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(model, "main", main_tolerance = "large")
  })
  expect_snapshot({
    plot <- ggplot2::autoplot(model, "nodal", main_tolerance = 0.2)
  })
  expect_snapshot({
    plot <- ggplot2::autoplot(model,
      with_positions = TRUE, main_tolerance = 0
    )
  })
  ## not given: no warning
  expect_no_warning(ggplot2::autoplot(model, with_positions = TRUE))
})

test_that("autoplot.sim tolerates duplicate names", {
  config <- create_locations(20, 15, seed = 12)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  withr::local_seed(42)
  destination_names(model) <- sample(letters[1:10], 15, replace = TRUE)
  origin_names(model) <- sample(LETTERS[1:10], 20, replace = TRUE)
  expect_no_error(ggplot2::autoplot(model, with_names = TRUE))
  expect_no_error(ggplot2::autoplot(model, flow = "destination", with_names = TRUE))
})

test_that("autoplot.sim works pass parameters to geom_segment as expected", {
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(model) <- config$pp
  vdiffr::expect_doppelganger(
    "Full flow graph non bipartite arrow",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE, cut_off = 0.05,
      arrow = ggplot2::arrow(length = ggplot2::unit(0.01, "npc")),
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "NL Flows and attractivenesses closed arrows",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE, cut_off = 0.05,
      show_attractiveness = TRUE,
      arrow = ggplot2::arrow(
        length = ggplot2::unit(2, "mm"),
        type = "closed"
      ),
      arrow.fill = "white", gap = 2, separation = NULL
    ) |>
      ## the segments follow any size scale
      replace_size_scale(ggplot2::scale_size_continuous(range = c(2, 10))) +
      ggplot2::theme(legend.position = "none"))
  )
  ## ... params must be named
  expect_error(ggplot2::autoplot(model,
    flows = "full",
    with_names = FALSE,
    with_positions = TRUE,
    cut_off = 0.05,
    adjust_limits = FALSE,
    ggplot2::arrow(length = ggplot2::unit(0.01, "npc"))
  ))
})

test_that("autoplot.sim works as expected (with positions and names) ggrepel", {
  config <- create_locations(20, 15, seed = 123456)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  withr::local_seed(42)
  destination_names(model) <- sample(letters, 15, replace = FALSE)
  origin_names(model) <- sample(LETTERS, 20, replace = FALSE)
  vdiffr::expect_doppelganger(
    "Destination dotplot label",
    \() print(ggplot2::autoplot(model, "destination",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0, with_labels = TRUE
    ))
  )
  skip_on_os("mac")
  ## subtle differences appear between linux figures and mac os figures, and
  ## the ggrepel labels move slightly with R-devel on github CI.
  skip_on_ci()
  vdiffr::expect_doppelganger(
    "Full flow label",
    \() print(ggplot2::autoplot(model, "full",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0,
      with_labels = TRUE,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Full flow no label",
    \() print(ggplot2::autoplot(model, "full",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Destination dotplot text",
    \() print(ggplot2::autoplot(model, "destination",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0
    ))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness dotplot text",
    \() print(ggplot2::autoplot(model, "attractiveness",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0
    ))
  )
  vdiffr::expect_doppelganger(
    "Destination dotplot text filtered zoomed",
    \() print(ggplot2::autoplot(model, "destination",
      with_positions = TRUE, cut_off = 0.1,
      adjust_limits = TRUE, with_names = TRUE
    ))
  )
  dnames <- destination_names(model)
  destination_names(model) <- NULL
  vdiffr::expect_doppelganger(
    "Destination dotplot null text",
    \() print(ggplot2::autoplot(model, "destination",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0
    ))
  )
})

test_that("autoplot.sim works as expected (with positions and names) base ggplot", {
  config <- create_locations(20, 15, seed = 123456)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  withr::local_seed(120)
  destination_names(model) <- sample(letters, 15, replace = FALSE)
  origin_names(model) <- sample(LETTERS, 20, replace = FALSE)
  local_mocked_bindings(has_ggrepel = function() FALSE)
  vdiffr::expect_doppelganger(
    "Full flow label base",
    \() print(ggplot2::autoplot(model, "full",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0,
      with_labels = TRUE,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Full flow no label base",
    \() print(ggplot2::autoplot(model, "full",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0,
      flow_linewidth = c(0, 2)
    ))
  )
  vdiffr::expect_doppelganger(
    "Destination dotplot text base",
    \() print(ggplot2::autoplot(model, "destination",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0
    ))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness dotplot text base",
    \() print(ggplot2::autoplot(model, "attractiveness",
      with_positions = TRUE,
      with_names = TRUE, cut_off = 0
    ))
  )
  vdiffr::expect_doppelganger(
    "Attractiveness dotplot label base",
    \() print(ggplot2::autoplot(model, "attractiveness",
      with_positions = TRUE,
      with_names = TRUE, with_labels = TRUE, cut_off = 0
    ))
  )
  vdiffr::expect_doppelganger(
    "Destination dotplot text filtered zoomed base",
    \() print(ggplot2::autoplot(model, "destination",
      with_positions = TRUE, cut_off = 0.1,
      adjust_limits = TRUE, with_names = TRUE
    ))
  )
})

test_that("autoplot.sim works as expected (with positions and mixed graphs)", {
  ## bipartite case
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  withr::local_seed(120)
  destination_names(model) <- sample(letters, 15, replace = FALSE)
  origin_names(model) <- sample(LETTERS, 20, replace = FALSE)
  ## first without legend
  vdiffr::expect_doppelganger(
    "NL Flows and destination flows",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_destination = TRUE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Flows and attractivenesses ",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_attractiveness = TRUE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Flows and production",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_production = TRUE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Flows, production and destination",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_production = TRUE,
      show_destination = TRUE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Flows, productions and attractiveness",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_production = TRUE,
      show_attractiveness = TRUE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Flows, productions and attractiveness, cut off",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_production = TRUE,
      show_attractiveness = TRUE,
      cut_off = 0.1
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  vdiffr::expect_doppelganger(
    "NL Flows, destination, cut off, limits",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_destination = TRUE,
      cut_off = 1,
      adjust_limits = FALSE
    ) +
      ggplot2::theme(legend.position = "none"))
  )
  ## then with legend
  ## legend order is different on github CI
  skip_on_ci()
  vdiffr::expect_doppelganger(
    "Flows and destination flows",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_destination = TRUE
    ))
  )
  vdiffr::expect_doppelganger(
    "Flows and attractivenesses ",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_attractiveness = TRUE
    ))
  )
  vdiffr::expect_doppelganger(
    "Flows and production",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_production = TRUE
    ))
  )
  vdiffr::expect_doppelganger(
    "Flows, production and destination",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_production = TRUE,
      show_destination = TRUE
    ))
  )
  vdiffr::expect_doppelganger(
    "Flows, productions and attractiveness",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_production = TRUE,
      show_attractiveness = TRUE
    ))
  )
  vdiffr::expect_doppelganger(
    "Flows, productions and attractiveness, cut off",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_production = TRUE,
      show_attractiveness = TRUE,
      cut_off = 0.1
    ))
  )
  vdiffr::expect_doppelganger(
    "Flows, destination, cut off, limits",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_destination = TRUE,
      cut_off = 1,
      adjust_limits = FALSE
    ))
  )
  skip_on_os("mac")
  ## subtle differences appear between linux figures and mac os figures.
  vdiffr::expect_doppelganger(
    "Flows, destination, cut off, limits, labels",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      show_destination = TRUE,
      show_production = TRUE,
      with_names = TRUE,
      with_labels = TRUE,
      cut_off = 1,
      adjust_limits = FALSE
    ))
  )
})

test_that("long axis names are displayed vertically", {
  skip_if_not_installed("ggplot2")
  expect_null(rotate_x_names(1:20))
  expect_s3_class(rotate_x_names(paste0("location ", 1:10)), "theme")
})

test_that("the bar plots display long destination names vertically", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(10, 10, seed = 3, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  angle <- function(plot) plot$theme$axis.text.x$angle
  bar_plots <- function(model) {
    list(
      ggplot2::autoplot(model, "destination", with_names = TRUE),
      ggplot2::autoplot(model, "attractiveness", with_names = TRUE),
      location_autoplot(model, attractiveness(model), with_names = TRUE),
      ggplot2::autoplot(sim_stability(model), "eigenvector",
        with_names = TRUE
      ),
      ggplot2::autoplot(sim_sensitivity(model), with_names = TRUE)
    )
  }
  ## short names (indexes) stay horizontal
  for (plot in bar_plots(model)) {
    expect_null(angle(plot))
  }
  destination_names(model) <- paste("location", 1:10)
  for (plot in bar_plots(model)) {
    expect_equal(angle(plot), 90)
  }
  models <- grid_blvim(config$costs, config$X, c(1.2, 1.4), 5, config$Z,
    bipartite = FALSE
  )
  destination_names(models) <- paste("location", 1:10)
  expect_equal(angle(ggplot2::autoplot(models, "destination",
    with_names = TRUE
  )), 90)
})

test_that("autoplot.sim transforms the scale of the flows", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  ## line widths proportional to the square root of the flows
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE,
    flow_transform = "sqrt"
  )
  root <- sqrt(plot$data$flow)
  expect_equal(
    sort(ggplot2::layer_data(plot, 1)$linewidth),
    sort(1.5 * (root - min(root)) / (max(root) - min(root)))
  )
  ## transformation objects are accepted (nodal flows start at 0.25)
  skip_if_not_installed("scales", "1.3.0")
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  nl_model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(nl_model) <- config$pp
  plot <- ggplot2::autoplot(nl_model, "nodal",
    with_positions = TRUE,
    flow_transform = scales::transform_log10()
  )
  logs <- log10(plot$data$flow)
  expect_equal(
    sort(ggplot2::layer_data(plot, 1)$linewidth),
    sort(0.25 + 1.25 * (logs - min(logs)) / (max(logs) - min(logs)))
  )
  ## colours of the matrix representation
  identity_fill <- ggplot2::layer_data(ggplot2::autoplot(model), 1)$fill
  sqrt_fill <- ggplot2::layer_data(
    ggplot2::autoplot(model, flow_transform = "sqrt"), 1
  )$fill
  expect_false(identical(identity_fill, sqrt_fill))
  expect_null(flow_fill_scale("identity"))
  expect_null(flow_fill_scale(scales::transform_identity()))
  ## errors and unused parameter
  expect_error(ggplot2::autoplot(model, flow_transform = 2), "flow_transform")
  expect_error(
    ggplot2::autoplot(model, flow_transform = c("sqrt", "log10")),
    "flow_transform"
  )
  expect_warning(
    ggplot2::autoplot(model, "destination", flow_transform = "sqrt"),
    "only used"
  )
  expect_no_warning(ggplot2::autoplot(model, "destination"))
  vdiffr::expect_doppelganger(
    "Full flow graph sqrt",
    \() print(ggplot2::autoplot(model,
      with_positions = TRUE,
      flow_transform = "sqrt"
    ))
  )
  vdiffr::expect_doppelganger(
    "Flow matrix sqrt",
    \() print(ggplot2::autoplot(model, flow_transform = "sqrt"))
  )
})

test_that("autoplot.sim sets the range of the widths of the flows", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  ## default ranges, then a custom range, with or without transformation
  default_widths <- ggplot2::layer_data(
    ggplot2::autoplot(model, with_positions = TRUE), 1
  )$linewidth
  expect_equal(range(default_widths), c(0, 1.5))
  expect_no_message(
    plot <- ggplot2::autoplot(model,
      with_positions = TRUE,
      flow_linewidth = c(0.5, 3)
    )
  )
  widths <- ggplot2::layer_data(plot, 1)$linewidth
  expect_equal(widths, 0.5 + 2.5 * default_widths / 1.5)
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE,
    flow_transform = "sqrt", flow_linewidth = c(0, 3)
  )
  root <- sqrt(plot$data$flow)
  expect_equal(
    sort(ggplot2::layer_data(plot, 1)$linewidth),
    sort(3 * (root - min(root)) / (max(root) - min(root)))
  )
  ## nodal flows
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  nl_model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(nl_model) <- config$pp
  nodal_widths <- function(...) {
    range(ggplot2::layer_data(
      ggplot2::autoplot(nl_model, "nodal", with_positions = TRUE, ...), 1
    )$linewidth)
  }
  expect_equal(nodal_widths(), c(0.25, 1.5))
  expect_equal(nodal_widths(flow_linewidth = c(1, 2)), c(1, 2))
  ## errors and unused parameter
  for (bad in list("thin", 1, c(1, 2, 3), c(-1, 1), c(2, 1), c(0, Inf))) {
    expect_error(
      ggplot2::autoplot(model, with_positions = TRUE, flow_linewidth = bad),
      "flow_linewidth"
    )
  }
  expect_warning(
    ggplot2::autoplot(model, flow_linewidth = c(0, 2)),
    "only used"
  )
  expect_warning(
    ggplot2::autoplot(model, "destination",
      with_positions = TRUE,
      flow_linewidth = c(0, 2)
    ),
    "only used"
  )
  expect_no_warning(ggplot2::autoplot(model, flow_linewidth = NULL))
})

test_that("autoplot.sim sets the transparency of the segments and disks", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  layer_alpha <- function(plot, i) unique(ggplot2::layer_data(plot, i)$alpha)
  ## opaque by default, with or without disks
  plot <- ggplot2::autoplot(model, with_positions = TRUE)
  expect_equal(layer_alpha(plot, 1), 1)
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_destination = TRUE
  )
  expect_equal(layer_alpha(plot, 1), 1)
  expect_equal(layer_alpha(plot, 2), 1)
  plot <- ggplot2::autoplot(model, "destination", with_positions = TRUE)
  expect_equal(layer_alpha(plot, 1), 1)
  ## custom values
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_production = TRUE, show_destination = TRUE,
    flow_alpha = 0.4, disk_alpha = 0.6
  )
  expect_equal(layer_alpha(plot, 1), 0.4)
  expect_equal(layer_alpha(plot, 2), 0.6)
  plot <- ggplot2::autoplot(model, "attractiveness",
    with_positions = TRUE, disk_alpha = 0.3
  )
  expect_equal(layer_alpha(plot, 1), 0.3)
  ## the deprecated alpha in ...
  rlang::local_options(lifecycle_verbosity = "warning")
  expect_warning(
    plot <- ggplot2::autoplot(model, with_positions = TRUE, alpha = 0.5),
    class = "lifecycle_warning_deprecated"
  )
  expect_equal(layer_alpha(plot, 1), 0.5)
  expect_error(
    ggplot2::autoplot(model,
      with_positions = TRUE, alpha = 0.5, flow_alpha = 0.5
    ),
    "cannot be both given"
  )
  ## errors and unused parameters
  for (bad in list("light", c(0.5, 0.5), NA_real_, -0.1, 1.5, NULL)) {
    expect_error(
      ggplot2::autoplot(model, with_positions = TRUE, flow_alpha = bad),
      "flow_alpha"
    )
    expect_error(
      ggplot2::autoplot(model, with_positions = TRUE, disk_alpha = bad),
      "disk_alpha"
    )
  }
  expect_snapshot(
    ggplot2::autoplot(model, with_positions = TRUE, flow_alpha = 2),
    error = TRUE
  )
  expect_warning(ggplot2::autoplot(model, flow_alpha = 0.5), "only used")
  expect_warning(
    ggplot2::autoplot(model, "destination",
      with_positions = TRUE, flow_alpha = 0.5
    ),
    "only used"
  )
  expect_warning(
    ggplot2::autoplot(model, with_positions = TRUE, disk_alpha = 0.5),
    "only used"
  )
  expect_warning(
    ggplot2::autoplot(model, "destination", disk_alpha = 0.5),
    "only used"
  )
  expect_no_warning(
    ggplot2::autoplot(model, "destination",
      with_positions = TRUE, disk_alpha = 0.5
    )
  )
})

test_that("the colour of the disks is their fill", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  ## black disks drawn with shape 21
  plot <- ggplot2::autoplot(model, "destination", with_positions = TRUE)
  disks <- ggplot2::layer_data(plot, 1)
  expect_true(all(disks$shape == 21))
  expect_true(all(disks$fill == "black"))
  expect_true(all(disks$colour == "black"))
  ## the segments keep their own colour
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_destination = TRUE, flow_colour = "darkblue"
  )
  expect_true(all(ggplot2::layer_data(plot, 1)$colour == "darkblue"))
  disks <- ggplot2::layer_data(plot, 2)
  expect_true(all(disks$fill == "black"))
  ## kinds of locations: fill mapped, border of the same colour
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_production = TRUE, show_destination = TRUE,
    flow_colour = "darkblue"
  )
  disks <- ggplot2::layer_data(plot, 2)
  expect_true(all(disks$shape == 21))
  expect_length(unique(disks$fill), 2)
  expect_equal(disks$colour, disks$fill)
  expect_true(all(ggplot2::layer_data(plot, 1)$colour == "darkblue"))
  ## a fill scale sets the colours of the disks, not those of the segments
  plot <- plot + ggplot2::scale_fill_manual(
    values = c(destination = "red", production = "blue")
  )
  disks <- ggplot2::layer_data(plot, 2)
  expect_setequal(unique(disks$fill), c("red", "blue"))
  expect_equal(disks$colour, disks$fill)
  expect_true(all(ggplot2::layer_data(plot, 1)$colour == "darkblue"))
  ## black keys in the size legend
  size_keys <- ggplot2::get_guide_data(plot, "size")
  expect_true(all(size_keys$fill == "black"))
  expect_true(all(size_keys$colour == "black"))
})

test_that("the areas of the disks are proportional to the values", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  ## a zero value has no disk and the areas are proportional to the values
  check_area <- function(plot, layer, values) {
    sizes <- ggplot2::layer_data(plot, layer)$size
    expect_equal(sizes^2 / max(sizes)^2, values / max(values))
  }
  plot <- ggplot2::autoplot(model, "attractiveness",
    with_positions = TRUE, cut_off = 0
  )
  check_area(plot, 1, attractiveness(model))
  expect_true(any(ggplot2::layer_data(plot, 1)$size == 0))
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_production = TRUE
  )
  check_area(plot, 2, production(model))
  ## the scale can be replaced
  expect_message(
    plot <- plot + ggplot2::scale_size_area(max_size = 10),
    "already present"
  )
  expect_equal(max(ggplot2::layer_data(plot, 2)$size), 10)
})

test_that("autoplot.sim sets the size of the largest disk", {
  skip_if_not_installed("ggplot2")
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.5, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  plot <- ggplot2::autoplot(model, "destination",
    with_positions = TRUE, disk_size = 10
  )
  expect_equal(max(ggplot2::layer_data(plot, 1)$size), 10)
  ## the segments stop at the border of the larger disks
  plot <- ggplot2::autoplot(model,
    with_positions = TRUE, show_attractiveness = TRUE, disk_size = 10
  )
  disks <- ggplot2::layer_data(plot, 2)
  segments <- ggplot2::layer_data(plot, 1)
  expect_equal(max(disks$size), 10)
  expect_equal(max(segments$size, na.rm = TRUE), 10)
  for (bad in list(0, -1, Inf, NA_real_, "big", c(2, 3))) {
    expect_error(
      ggplot2::autoplot(model, "destination",
        with_positions = TRUE, disk_size = bad
      ),
      "disk_size"
    )
  }
  expect_snapshot(
    error = TRUE,
    ggplot2::autoplot(model, "destination", with_positions = TRUE,
      disk_size = -1
    )
  )
  expect_warning(
    ggplot2::autoplot(model, "destination", disk_size = 3),
    "only used"
  )
  expect_warning(
    ggplot2::autoplot(model, with_positions = TRUE, disk_size = 3),
    "only used"
  )
})

test_that("the disks of the maps follow the theme", {
  skip_if_not_installed("ggplot2", "4.0.0")
  config <- create_locations(20, 15, seed = 124)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  destination_positions(model) <- config$pd
  ## no fill mapped: the disks and the keys have the ink of the theme
  plot <- ggplot2::autoplot(model, "destination", with_positions = TRUE) +
    dark_theme()
  disks <- point_layer_data(plot)
  expect_true(all_white(disks$fill))
  expect_true(all_white(disks$colour))
  keys <- legend_point_colours(plot)
  expect_true(all_white(keys$fill))
  expect_true(all_white(keys$col))
  ## mapped fill: coloured disks bordered by their fill, keys of the size
  ## legend of the ink of the theme
  plot <- ggplot2::autoplot(model, "full",
    with_positions = TRUE, show_production = TRUE, show_attractiveness = TRUE
  ) + dark_theme() + ggplot2::guides(fill = "none", colour = "none")
  disks <- point_layer_data(plot)
  expect_false(any(disks$fill == "white"))
  expect_identical(disks$colour, disks$fill)
  keys <- legend_point_colours(plot)
  expect_true(all_white(keys$fill))
  expect_true(all_white(keys$col))
})

## a non bipartite model with names and positions for the tests of the names of
## the flow maps
name_test_model <- function() {
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z,
    bipartite = FALSE, precision = 1e-6
  )
  origin_positions(model) <- config$pp
  destination_names(model) <- letters[1:20]
  model
}

test_that("the names of the flow maps avoid the largest arrows", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("ggrepel")
  model <- name_test_model()
  map <- function(...) {
    ggplot2::autoplot(model, with_positions = TRUE, with_names = TRUE, ...)
  }
  default <- map()
  labels <- names_layer(default)$data$name
  ## the named locations are unchanged, followed by the points of the arrows
  none <- map(name_avoid_flows = NA)
  named <- names_layer(none)$data$name
  expect_false(any(named == ""))
  expect_equal(labels[labels != ""], as.character(named))
  expect_true(any(labels == ""))
  expect_equal(names_layer(default)$geom_params$max.overlaps, Inf)
  expect_false(identical(names_layer(none)$geom_params$max.overlaps, Inf))
  expect_identical(
    names_layer(map(name_avoid_flows = NULL))$data, names_layer(none)$data
  )
  ## without repulsion, the layer is unchanged
  default_cut_off <- 100 * .Machine$double.eps^0.5
  expect_named(names_layer(none)$data, names(
    fortify_sim_agg(model, FALSE, FALSE, FALSE, default_cut_off)$data
  ))
  ## at least one point per avoided arrow, on the segments
  flows_df <- ggplot2::fortify(model, with_positions = TRUE)
  flows_df <- flows_df[flows_df$origin_idx != flows_df$destination_idx, ]
  avoided <- flows_df[flows_df$flow >= 0.25 * max(flows_df$flow), ]
  points <- names_layer(default)$data[labels == "", ]
  expect_gte(nrow(points), nrow(avoided))
  on_segment <- vapply(seq_len(nrow(points)), function(k) {
    ## distance to the closest avoided segment
    px <- points[k, 1]
    py <- points[k, 2]
    dx <- avoided$xend - avoided$x
    dy <- avoided$yend - avoided$y
    t <- ((px - avoided$x) * dx + (py - avoided$y) * dy) / (dx^2 + dy^2)
    cross <- (px - avoided$x) * dy - (py - avoided$y) * dx
    min(abs(cross) / sqrt(dx^2 + dy^2) + ifelse(t > 0 & t < 1, 0, Inf))
  }, numeric(1))
  expect_true(all(on_segment < 1e-8))
  ## fewer points with a larger threshold, more with all the arrows
  n_points <- function(plot) sum(names_layer(plot)$data$name == "")
  expect_lt(n_points(map(name_avoid_flows = 0.8)), n_points(default))
  expect_gt(n_points(map(name_avoid_flows = 0)), n_points(default))
  ## the option gives the default value
  withr::with_options(list(blvim.name_avoid_flows = NA), {
    expect_identical(names_layer(map())$data, names_layer(none)$data)
  })
  withr::with_options(list(blvim.name_avoid_flows = 0.8), {
    expect_equal(n_points(map()), n_points(map(name_avoid_flows = 0.8)))
  })
  ## the size of the zones is given by an option
  built <- ggplot2::layer_data(default, 2)
  expect_true(all(built$point.size[built$label == ""] == 1))
  expect_true(all(built$point.size[built$label != ""] == 1))
  withr::with_options(list(blvim.name_avoid_size = 2.5), {
    built <- ggplot2::layer_data(map(), 2)
  })
  expect_true(all(built$point.size[built$label == ""] == 2.5))
  expect_no_warning(ggplot2::ggplot_build(default))
})

test_that("the names of the flow maps avoid the disks and the arrows", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("ggrepel")
  model <- name_test_model()
  map <- function(...) {
    ggplot2::autoplot(model, "nodal",
      with_positions = TRUE, with_names = TRUE, show_attractiveness = TRUE,
      ...
    )
  }
  default <- map()
  none <- map(name_avoid_flows = NA)
  expect_no_warning(built <- ggplot2::layer_data(default, 3))
  expect_no_warning(reference <- ggplot2::layer_data(none, 3))
  disks <- ggplot2::layer_data(default, 2)
  ## the names keep the size of their disks, the points of the arrows the size
  ## of the zones
  expect_equal(built$point.size[built$label != ""], reference$point.size)
  expect_equal(reference$point.size, disks$size)
  expect_true(all(built$point.size[built$label == ""] == 1))
  ## the size scale of the disks is unchanged
  expect_equal(
    ggplot2::get_guide_data(default, "size"),
    ggplot2::get_guide_data(none, "size")
  )
  expect_equal(names_layer(default)$geom_params$max.overlaps, Inf)
  ## every end of a nodal flow is named, each once
  every <- map(name_locations = "all")
  built <- ggplot2::layer_data(every, 3)
  every_names <- built$label[built$label != ""]
  nodal <- ggplot2::fortify(model, "nodal",
    with_positions = TRUE, with_names = TRUE
  )
  drawn <- nodal$origin_idx != nodal$destination_idx &
    nodal$flow >= 100 * .Machine$double.eps^0.5
  nodal <- nodal[drawn, ]
  expect_setequal(
    every_names,
    union(reference$label, c(nodal$origin_name, nodal$destination_name))
  )
  expect_false(anyDuplicated(every_names) > 0)
  ## the added names have no disk: the zone of the maps without disks
  added <- !built$label %in% c("", reference$label)
  expect_true(any(added))
  expect_true(all(built$point.size[added] == 1))
  expect_no_warning(ggplot2::ggplot_build(map(
    name_locations = "all", name_avoid_flows = NA
  )))
})

test_that("the names of the flow maps are unchanged without ggrepel", {
  skip_if_not_installed("ggplot2")
  model <- name_test_model()
  local_mocked_bindings(has_ggrepel = function() FALSE)
  default <- ggplot2::autoplot(model, with_positions = TRUE, with_names = TRUE)
  none <- ggplot2::autoplot(model,
    with_positions = TRUE, with_names = TRUE, name_avoid_flows = NA
  )
  expect_s3_class(names_layer(default)$geom, "GeomText")
  expect_false(any(names_layer(default)$data$name == ""))
  expect_identical(names_layer(default)$data, names_layer(none)$data)
  expect_identical(
    names_layer(default)$geom_params, names_layer(none)$geom_params
  )
  ## the ends of the arrows are named without ggrepel too
  every <- ggplot2::autoplot(model,
    with_positions = TRUE, with_names = TRUE, name_locations = "all"
  )
  flows_df <- ggplot2::fortify(model, with_positions = TRUE, with_names = TRUE)
  flows_df <- flows_df[flows_df$origin_idx != flows_df$destination_idx, ]
  expect_setequal(
    names_layer(every)$data$name,
    union(
      names_layer(default)$data$name,
      c(flows_df$origin_name, flows_df$destination_name)
    )
  )
})

test_that("autoplot.sim checks the parameters of the names", {
  skip_if_not_installed("ggplot2")
  model <- name_test_model()
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(model,
      with_positions = TRUE, with_names = TRUE, name_avoid_flows = -0.1
    )
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(model,
      with_positions = TRUE, with_names = TRUE, name_avoid_flows = c(0.1, 0.2)
    )
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(model,
      with_positions = TRUE, with_names = TRUE, name_avoid_flows = "large"
    )
  })
  expect_snapshot(error = TRUE, {
    ggplot2::autoplot(model,
      with_positions = TRUE, with_names = TRUE, name_locations = "some"
    )
  })
  expect_snapshot(error = TRUE, {
    withr::with_options(
      list(blvim.name_avoid_size = -1),
      ggplot2::autoplot(model, with_positions = TRUE, with_names = TRUE)
    )
  })
  ## the option of the size is only checked when it is used
  withr::with_options(list(blvim.name_avoid_size = -1), {
    expect_no_error(ggplot2::autoplot(model,
      with_positions = TRUE, with_names = TRUE, name_avoid_flows = NA
    ))
  })
  ## unused parameters
  expect_snapshot({
    plot <- ggplot2::autoplot(model, name_avoid_flows = 0.5)
    plot <- ggplot2::autoplot(model,
      with_positions = TRUE, name_locations = "all"
    )
    plot <- ggplot2::autoplot(model, "destination",
      with_positions = TRUE, with_names = TRUE, name_avoid_flows = NA
    )
  })
  ## not given: no warning, even with the option
  withr::with_options(list(blvim.name_avoid_flows = 0.5), {
    expect_no_warning(ggplot2::autoplot(model))
    expect_no_warning(ggplot2::autoplot(model, "destination",
      with_positions = TRUE, with_names = TRUE
    ))
  })
})
