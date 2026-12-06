## rows of a data frame with plain row names, as the filtered data frames
## returned by fortify()
kept_rows <- function(df, kept) {
  df <- df[kept, , drop = FALSE]
  rownames(df) <- NULL
  df
}

test_that("fortify.sim remove values before the cut off", {
  config <- create_locations(20, 15, seed = 412)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  colnames(config$pp) <- c("from_X", "from_Y")
  origin_positions(model) <- config$pp
  colnames(config$pd) <- c("bli", "foo")
  destination_positions(model) <- config$pd
  ## flows
  ### everything
  m_flows <- ggplot2::fortify(model, with_positions = TRUE, cut_off = 0)
  expect_s3_class(m_flows, "data.frame")
  ### dimension 20*15 rows (all the flows) and 7 columns
  expect_equal(dim(m_flows), c(nrow(config$pp) * nrow(config$pd), 7))
  ### column names
  expect_named(m_flows, c(
    "from_X", "from_Y", "xend", "yend",
    "origin_idx", "destination_idx", "flow"
  ))
  ### values (we rely on flows_df which is tested in test-sim)
  idx <- c("origin_idx", "destination_idx", "flow")
  expect_equal(m_flows[idx], flows_df(model)[idx], ignore_attr = TRUE)
  expect_equal(m_flows$from_X, config$pp[m_flows$origin_idx, 1])
  expect_equal(m_flows$from_Y, config$pp[m_flows$origin_idx, 2])
  expect_equal(m_flows$xend, config$pd[m_flows$destination_idx, 1])
  expect_equal(m_flows$yend, config$pd[m_flows$destination_idx, 2])
  ### filtering
  for (co in 10^(-5:0)) {
    sub_m_flows <- ggplot2::fortify(model, with_positions = TRUE, cut_off = co)
    expect_true(all(sub_m_flows$flow >= co))
    expect_equal(kept_rows(m_flows, m_flows$flow >= co), sub_m_flows)
  }
  ## destination/attractiveness flows
  for (what in c("destination", "attractiveness")) {
    d_flows <- ggplot2::fortify(model,
      flows = what, with_positions = TRUE,
      cut_off = 0
    )
    expect_s3_class(m_flows, "data.frame")
    ### dimension 15 rows (as many as destinations) and 4 columns
    expect_equal(dim(d_flows), c(nrow(config$pd), 4))
    ### column names (from position)
    expect_named(
      d_flows,
      c(colnames(destination_positions(model)), "destination_idx", what)
    )
    ### values
    if (what == "destination") {
      expect_equal(d_flows[[what]], destination_flow(model))
    } else {
      expect_equal(d_flows[[what]], attractiveness(model))
    }
    ### filtering
    for (co in 10^(-3:1)) {
      sub_d_flows <- ggplot2::fortify(model,
        flows = what,
        with_positions = TRUE, cut_off = co
      )
      expect_true(all(sub_d_flows[[what]] >= co))
      kept <- d_flows[[what]] >= co
      expect_equal(kept_rows(d_flows, kept), sub_d_flows)
      expect_equal(sub_d_flows$destination_idx, which(kept))
      expect_equal(
        rownames(sub_d_flows),
        as.character(seq_len(sum(kept)))
      )
    }
  }
})


test_that("fortify.sim identifies the individual flows", {
  config <- create_locations(6, 5, seed = 5)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  idx <- c("origin_idx", "destination_idx", "flow")
  ## without positions
  m_flows <- ggplot2::fortify(model)
  expect_named(m_flows, idx)
  expect_type(m_flows$origin_idx, "integer")
  expect_type(m_flows$destination_idx, "integer")
  expect_equal(m_flows, flows_df(model)[idx], ignore_attr = TRUE)
  ## names: indexes without names
  m_names <- ggplot2::fortify(model, with_names = TRUE)
  expect_named(m_names, c(idx, "origin_name", "destination_name"))
  expect_equal(m_names$origin_name, m_names$origin_idx)
  expect_equal(m_names$destination_name, m_names$destination_idx)
  origin_names(model) <- LETTERS[1:6]
  destination_names(model) <- letters[1:5]
  m_names <- ggplot2::fortify(model, with_names = TRUE)
  expect_equal(m_names[idx], m_flows)
  expect_equal(m_names$origin_name, LETTERS[m_names$origin_idx])
  expect_equal(m_names$destination_name, letters[m_names$destination_idx])
  ## with positions (default coordinate names)
  origin_positions(model) <- unname(config$pp)
  destination_positions(model) <- unname(config$pd)
  m_pos <- ggplot2::fortify(model,
    with_positions = TRUE, with_names = TRUE,
    cut_off = 0.1
  )
  expect_named(m_pos, c(
    "x", "y", "xend", "yend", idx,
    "origin_name", "destination_name"
  ))
  expect_true(all(m_pos$flow >= 0.1))
  expect_equal(m_pos[-(1:4)], kept_rows(m_names, m_names$flow >= 0.1))
  expect_identical(rownames(m_pos), as.character(seq_len(nrow(m_pos))))
  expect_equal(m_pos$x, config$pp[m_pos$origin_idx, 1])
  expect_equal(m_pos$yend, config$pd[m_pos$destination_idx, 2])
})

test_that("fortify.sim identifies the destinations", {
  config <- create_locations(6, 5, seed = 5)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  for (what in c("destination", "attractiveness")) {
    values <- if (what == "destination") {
      destination_flow(model)
    } else {
      attractiveness(model)
    }
    ## without positions
    d_flows <- ggplot2::fortify(model, flows = what)
    expect_named(d_flows, c("destination_idx", what))
    expect_identical(d_flows$destination_idx, 1:5)
    expect_equal(d_flows[[what]], values, ignore_attr = TRUE)
    expect_identical(rownames(d_flows), as.character(1:5))
    ## names: indexes without names
    d_names <- ggplot2::fortify(model, flows = what, with_names = TRUE)
    expect_named(d_names, c("destination_idx", what, "name"))
    expect_equal(d_names$name, 1:5)
    named <- model
    destination_names(named) <- letters[1:5]
    d_names <- ggplot2::fortify(named, flows = what, with_names = TRUE)
    expect_equal(d_names[c("destination_idx", what)], d_flows)
    expect_equal(d_names$name, letters[1:5])
    expect_identical(rownames(d_names), as.character(1:5))
    ## with positions (default coordinate names)
    destination_positions(named) <- unname(config$pd)
    d_pos <- ggplot2::fortify(named,
      flows = what, with_positions = TRUE,
      with_names = TRUE, cut_off = 0.5
    )
    kept <- which(values >= 0.5)
    expect_named(d_pos, c("x", "y", "destination_idx", what, "name"))
    expect_identical(d_pos$destination_idx, kept)
    expect_equal(d_pos[-(1:2)], kept_rows(d_names, kept))
    expect_equal(d_pos$x, config$pd[kept, 1])
    expect_identical(rownames(d_pos), as.character(seq_along(kept)))
  }
  ## a variable cannot replace the index column
  destination_variables(model) <- data.frame(idx = 1:5)
  expect_error(
    ggplot2::fortify(model, flows = "destination", with_variables = TRUE),
    "destination_idx"
  )
})

test_that("destination_values_df() identifies the origins", {
  values <- c(a = 2, b = 1, c = 3)
  o_df <- destination_values_df(values, "value", TRUE, FALSE,
    location = "origin",
    variables = data.frame(size = 4:6)
  )
  expect_named(o_df, c("origin_idx", "value", "name", "origin_size"))
  expect_identical(o_df$origin_idx, 1:3)
  expect_equal(o_df$name, c("a", "b", "c"))
  expect_identical(rownames(o_df), as.character(1:3))
})

test_that("fortify.sim warns about unused parameters", {
  config <- create_locations(20, 15, seed = 412)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  origin_positions(model) <- config$pp
  colnames(config$pd) <- c("bli", "foo")
  destination_positions(model) <- config$pd
  ## no position
  expect_warning(ggplot2::fortify(model, cut_off = 1))
  ## with names
  expect_warning(ggplot2::fortify(model, with_names = TRUE, cut_off = 1))
})

test_that("fortify.sim extracts the nodal flows", {
  config <- create_locations(20, 20, seed = 124, symmetric = TRUE)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z, bipartite = FALSE)
  origin_positions(model) <- config$pp
  links <- nd_graph(model)
  ## without positions: the flow matrix restricted to the nodal flows
  m_nodal <- ggplot2::fortify(model, flows = "nodal")
  m_full <- ggplot2::fortify(model)
  expect_named(m_nodal, names(m_full))
  od <- c("origin_idx", "destination_idx")
  expect_equal(m_nodal[od], m_full[od])
  nodal_mat <- matrix(0, 20, 20)
  nodal_mat[cbind(links$from, links$to)] <- links$flow
  expect_equal(m_nodal$flow, as.vector(nodal_mat))
  ## with positions: one segment per nodal flow
  m_nodal_pos <- ggplot2::fortify(model, flows = "nodal", with_positions = TRUE)
  m_full_pos <- ggplot2::fortify(model, with_positions = TRUE)
  expect_named(m_nodal_pos, names(m_full_pos))
  expect_equal(nrow(m_nodal_pos), nrow(links))
  expect_setequal(m_nodal_pos$flow, links$flow)
})

test_that("fortify.sim rejects nodal flows for bipartite models", {
  config <- create_locations(20, 15, seed = 412)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  expect_error(ggplot2::fortify(model, flows = "nodal"), "non bipartite")
})

test_that("fortify.sim keeps the classes of the location variables", {
  config <- create_locations(6, 5, seed = 5)
  dv <- data.frame(
    kind = factor(c("x", "y", "x", "y", "z"), levels = c("z", "y", "x")),
    date = as.Date("2026-01-01") + 0:4,
    flag = c(TRUE, FALSE, NA, TRUE, FALSE)
  )
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z,
    destination_data = list(variables = dv)
  )
  m_vars <- ggplot2::fortify(model, with_variables = TRUE)
  idx <- m_vars$destination_idx
  expect_identical(m_vars$destination_kind, dv$kind[idx])
  expect_identical(m_vars$destination_date, dv$date[idx])
  expect_identical(m_vars$destination_flag, dv$flag[idx])
  expect_identical(rownames(m_vars), as.character(seq_len(nrow(m_vars))))
})

test_that("fortify.sim includes the location variables", {
  config <- create_locations(6, 5, seed = 5)
  ov <- data.frame(group = c("a", "b", "a", "b", "a", "b"), size = 1:6)
  dv <- data.frame(kind = factor(c("x", "y", "x", "y", "z")))
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z,
    origin_data = list(positions = config$pp),
    destination_data = list(positions = config$pd, variables = dv)
  )
  idx <- c("origin_idx", "destination_idx", "flow")
  ## individual flows: destination variables only
  m_flows <- ggplot2::fortify(model)
  m_vars <- ggplot2::fortify(model, with_variables = TRUE)
  expect_named(m_vars, c(idx, "destination_kind"))
  expect_equal(m_vars[idx], m_flows)
  expect_equal(m_vars$destination_kind, dv$kind[m_vars$destination_idx])
  ## and origin variables
  origin_variables(model) <- ov
  m_vars <- ggplot2::fortify(model, with_variables = TRUE, with_names = TRUE)
  expect_named(m_vars, c(
    idx, "origin_name", "destination_name",
    "origin_group", "origin_size", "destination_kind"
  ))
  expect_equal(m_vars$origin_group, ov$group[m_vars$origin_idx])
  expect_equal(m_vars$origin_size, ov$size[m_vars$origin_idx])
  ## with positions, the variables follow the removal of the small flows
  m_pos <- ggplot2::fortify(model,
    with_positions = TRUE, with_variables = TRUE,
    cut_off = 0.1
  )
  expect_named(m_pos, c(
    "x", "y", "xend", "yend", idx,
    "origin_group", "origin_size", "destination_kind"
  ))
  expect_true(all(m_pos$flow >= 0.1))
  expect_equal(m_pos$origin_size, ov$size[m_pos$origin_idx])
  expect_equal(m_pos$destination_kind, dv$kind[m_pos$destination_idx])
  ## destination values
  for (flows in c("destination", "attractiveness")) {
    d_plain <- ggplot2::fortify(model, flows = flows, with_names = TRUE)
    d_vars <- ggplot2::fortify(model,
      flows = flows, with_names = TRUE,
      with_variables = TRUE
    )
    expect_equal(d_vars[names(d_plain)], d_plain)
    expect_named(d_vars, c(names(d_plain), "destination_kind"))
    expect_equal(d_vars$destination_kind, dv$kind)
    d_plain <- ggplot2::fortify(model,
      flows = flows, with_positions = TRUE,
      cut_off = 1
    )
    d_vars <- ggplot2::fortify(model,
      flows = flows, with_positions = TRUE,
      cut_off = 1, with_variables = TRUE
    )
    expect_equal(d_vars[names(d_plain)], d_plain)
    expect_equal(d_vars$destination_kind, dv$kind[d_vars$destination_idx])
  }
})

test_that("fortify.sim includes the variables of the nodal flows", {
  config <- create_locations(10, 10, seed = 3, symmetric = TRUE)
  lv <- data.frame(group = rep(c("a", "b"), 5))
  model <- blvim(config$costs, config$X, 1.5, 3, config$Z,
    bipartite = FALSE,
    origin_data = list(variables = lv)
  )
  nodal <- ggplot2::fortify(model, flows = "nodal", with_variables = TRUE)
  expect_named(nodal, c(
    "origin_idx", "destination_idx", "flow",
    "origin_group", "destination_group"
  ))
  expect_equal(nodal$origin_group, lv$group[nodal$origin_idx])
  expect_equal(nodal$destination_group, lv$group[nodal$destination_idx])
})

test_that("fortify.sim detects errors with the location variables", {
  config <- create_locations(6, 5, seed = 5)
  model <- blvim(config$costs, config$X, 1.2, 5, config$Z)
  expect_error(
    ggplot2::fortify(model, with_variables = TRUE),
    "Missing location variables"
  )
  expect_error(
    ggplot2::fortify(model, flows = "destination", with_variables = TRUE),
    "Missing destination location variables"
  )
  origin_variables(model) <- data.frame(size = 1:6)
  expect_error(
    ggplot2::fortify(model, flows = "attractiveness", with_variables = TRUE),
    "Missing destination location variables"
  )
  expect_error(ggplot2::fortify(model, with_variables = NA), "TRUE")
  expect_error(ggplot2::fortify(model, with_variables = c(TRUE, TRUE)), "TRUE")
  ## a variable cannot replace a column of the data frame
  origin_variables(model) <- data.frame(name = letters[1:6], idx = 1:6)
  expect_snapshot(
    ggplot2::fortify(model, with_names = TRUE, with_variables = TRUE),
    error = TRUE
  )
  destination_variables(model) <- data.frame(idx = 1:5)
  origin_variables(model) <- NULL
  expect_error(
    ggplot2::fortify(model, with_variables = TRUE),
    "destination_idx"
  )
})
