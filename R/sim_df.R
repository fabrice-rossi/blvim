#' Compute the core columns of a SIM data frame
#'
#' @param sim_list a collection of spatial interaction models, an object of
#'   class `sim_list`
#' @returns a named list of the core columns (see `sim_df_reserved_column()`),
#'   one value per model in each column
#' @noRd
sim_df_core_columns <- function(sim_list) {
  list(
    alpha = sim_list_sapply(sim_list, return_to_scale, empty = numeric()),
    beta = sim_list_sapply(sim_list, inverse_cost, empty = numeric()),
    diversity = grid_diversity(sim_list),
    mean_cost = grid_mean_cost(sim_list),
    potential = grid_sim_potential(sim_list),
    iterations = grid_sim_iterations(sim_list),
    converged = grid_sim_converged(sim_list)
  )
}

#' Create a SIM data frame
#'
#' @param sim_list a collection of spatial interaction models, an object of
#'   class `sim_list`
#' @param sim_column the name of the `sim_list` column
#' @param ... not used
#' @param class additional classes, placed before `"sim_df"`
#' @returns a `sim_df` object, see [sim_df()]
#' @noRd
new_sim_df <- function(sim_list, sim_column, ..., class = character()) {
  if (!inherits(sim_list, "sim_list")) {
    cli::cli_abort("{.arg sim_list} must be a {.cls sim_list}")
  }
  if (sim_column %in% sim_df_reserved_column()) {
    cli::cli_abort("{.arg sim_column} cannot be the reserved column
name {.str {sim_column}}")
  }
  pre_result <- data.frame(sim_df_core_columns(sim_list), sim = I(sim_list))
  names(pre_result)[sim_column_default_position()] <- sim_column
  attr(pre_result, "sim_column") <- sim_column
  class(pre_result) <- c(class, "sim_df", class(pre_result))
  pre_result
}

#' Names of the core columns of a SIM data frame
#'
#' @returns a character vector with the names of the core columns, the ones
#'   derived from the `sim_list` column
#' @noRd
sim_df_reserved_column <- function() {
  c(
    "alpha", "beta", "diversity", "mean_cost", "potential", "iterations",
    "converged"
  )
}

#' Default position of the `sim_list` column of a SIM data frame
#'
#' @returns the position of the `sim_list` column in a SIM data frame created
#'   by `sim_df()`, after the core columns
#' @noRd
sim_column_default_position <- function() {
  length(sim_df_reserved_column()) + 1
}

#' Turn a SIM data frame into a standard data frame
#'
#' @param x a data frame, possibly with the `sim_df` class
#' @returns `x` without the `sim_df` class and the `sim_column` attribute
#' @noRd
as_plain_df <- function(x) {
  class(x) <- setdiff(class(x), "sim_df")
  attr(x, "sim_column") <- NULL
  x
}

#' Give the SIM data frame class to a data frame
#'
#' The function does not check that `x` is a valid SIM data frame.
#'
#' @param x a data frame
#' @param sim_column the name of the `sim_list` column of `x`
#' @returns `x` with the `sim_df` class (added in first position if needed)
#'   and the `sim_column` attribute
#' @noRd
as_sim_df <- function(x, sim_column) {
  if (!inherits(x, "sim_df")) {
    class(x) <- c("sim_df", class(x))
  }
  attr(x, "sim_column") <- sim_column
  x
}

#' Recompute the core columns of a SIM data frame
#'
#' @param x a data frame with a `sim_list` column and the core columns
#' @param sim_column the name of the `sim_list` column of `x`
#' @returns a `sim_df` object, `x` with its core columns computed from its
#'   `sim_list` column
#' @noRd
recompute_sim_df <- function(x, sim_column) {
  sim_list <- x[[sim_column]]
  class(sim_list) <- setdiff(class(sim_list), "AsIs")
  x <- as_plain_df(x)
  core <- sim_df_core_columns(sim_list)
  for (name in names(core)) {
    x[[name]] <- core[[name]]
  }
  as_sim_df(x, sim_column)
}

#' Post-process the result of a replacement in a SIM data frame
#'
#' Applies the rules of the replacement functions of SIM data frames (see
#' [sim_df_extract]) to the result of the corresponding `data.frame` method:
#'
#' - if the `sim_list` column or a core column was removed, or if the
#'   `sim_list` column is no longer a `sim_list`, the result is a standard data
#'   frame;
#' - if the `sim_list` column was modified (and is still a `sim_list`), the
#'   core columns are recomputed;
#' - otherwise, a modification of a core column is rejected.
#'
#' @param x the SIM data frame before the replacement
#' @param pre the result of the replacement by the `data.frame` method
#' @param call the caller environment for error reporting
#' @returns a `sim_df` object or a standard data frame
#' @noRd
sim_df_after_assign <- function(x, pre, call = rlang::caller_env()) {
  sim_column <- attr(x, "sim_column")
  core <- sim_df_reserved_column()
  pre <- as_plain_df(pre)
  valid <- all(c(core, sim_column) %in% names(pre)) &&
    inherits(pre[[sim_column]], "sim_list")
  if (!valid) {
    return(as_plain_df(pre))
  }
  if (!identical(pre[[sim_column]], x[[sim_column]])) {
    ## new models: the core columns are derived from them
    if (!inherits(pre[[sim_column]], "AsIs")) {
      pre[[sim_column]] <- I(pre[[sim_column]])
    }
    return(recompute_sim_df(pre, sim_column))
  }
  unchanged <- vapply(core, function(name) identical(x[[name]], pre[[name]]),
    logical(1)
  )
  if (!all(unchanged)) {
    cli::cli_abort(
      c("Automatic columns cannot be modified",
        x = "Modification attempt on column{?s} {.val {core[!unchanged]}}"
      ),
      call = call
    )
  }
  as_sim_df(pre, sim_column)
}

#' Create a spatial interaction models data frame from a collection of
#' interaction models
#'
#' This function builds a data frame from a collection of spatial interaction
#' models. The data frame has a list column `sim` of type `sim_list` which
#' stores the collection of models and classical columns that contain
#' characteristics of the models. The name of the list column can be set to
#' something other than `sim` (but not to a name used by other default columns). See
#' details for the default columns.
#'
#' The data frame has one row per spatial interaction model and the following
#' columns:
#' - `sim` (default name): the last column that contains the models
#' - `alpha`: the return to scale parameter used to build the model
#' - `beta`: the inverse cost scale parameter used to build the model
#' - `diversity`: model default [diversity()] (Shannon's diversity)
#' - `mean_cost`: mean cost of the trips of the model, [mean_cost()]
#' - `potential`: model potential [sim_potential()]
#' - `iterations`: the number of iterations used to produce the model (1 for a
#' static model)
#' - `converged`: `TRUE` if the iterative calculation of the model converged
#' (for models produced by [blvim()] and related approaches), `FALSE` for no
#' convergence and `NA` for static models
#'
#' The resulting object behaves mostly like a `data.frame` and supports standard
#' extraction and replacement operators. The object tries to keep its `sim_df`
#' class during modifications. In particular, `names<-.sim_df()` tracks
#' name changes for the `sim_list` column. If a modification or an extraction
#' operation changes the type of the `sim_list` column or drops it, the
#' resulting object is a standard `data.frame`. See \code{\link{[.sim_df}}
#' and [names<-.sim_df()] for details.
#'
#' @param x a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @param sim_column the name of the `sim_list` column (default `"sim"`)
#' @returns a data frame representation of the spatial interaction model
#'   collection with classes `sim_df` and `data.frame`
#' @seealso [sim_column()], [sim_df_extract], [grid_blvim()],
#'   [autoplot.sim_df()], [grid_autoplot()], [grid_var_autoplot()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.2),
#'   seq(1, 3, by = 0.5) / 400,
#'   attractiveness,
#'   bipartite = FALSE,
#'   epsilon = 0.1, iter_max = 1000
#' )
#' all_flows_df <- sim_df(all_flows)
#' all_flows_df$converged
#' ## change the name of the sim column
#' names(all_flows_df)[names(all_flows_df) == "sim"] <- "models"
#' ## still a sim_df
#' class(all_flows_df)
#' ## get the models
#' sim_column(all_flows_df)
sim_df <- function(x, sim_column = "sim") {
  new_sim_df(x, sim_column)
}

#' Get the collection of spatial interaction models from a SIM data frame
#'
#' @param sim_df a data frame of spatial interaction models, an object of class
#'   `sim_df`
#'
#' @returns the collection of spatial interaction models in the `sim_df` object,
#'   as a `sim_list` object
#' @seealso [sim_df()], [sim_df_extract]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.2),
#'   seq(1, 3, by = 0.5) / 400,
#'   attractiveness,
#'   bipartite = FALSE,
#'   epsilon = 0.1, iter_max = 1000
#' )
#' all_flows_df <- sim_df(all_flows, sim_column = "my_col")
#' names(all_flows_df)
#' sim_column(all_flows_df)
sim_column <- function(sim_df) {
  if (!inherits(sim_df, "sim_df")) {
    cli::cli_abort("{.arg sim_df} must be a {.cls sim_df} object")
  }
  pre <- sim_df[[attr(sim_df, "sim_column")]]
  ## remove the "AsIs" class
  class(pre) <- setdiff(class(pre), "AsIs")
  pre
}

#' Extract or replace parts of a SIM data frame
#'
#' Extract or replace subsets of SIM data frames. The behaviour of the functions
#' is very close to the one of the corresponding `data.frame` functions, see
#' \code{\link[base]{[.data.frame}}. However, modifications of the SIM columns
#' or suppression of core columns will turn the object into a standard
#' `data.frame` to avoid issues in e.g. graphical representations, see below for
#' details.
#'
#' In a `sim_df`, the core columns are derived from the `sim_list` column.
#' Replacement functions maintain this property by updating the columns after
#' any modification of the `sim_list` column. Modifications of the core columns
#' are rejected (removing a core column is accepted but this turns the `sim_df`
#' into a standard `data.frame`).
#'
#' In addition, the `sim_list` column obeys the restrictions on `sim_list`
#' modifications (i.e., a `sim_list` contains a homogeneous collection of spatial
#' interaction models).
#'
#' Extraction functions keep the `sim_df` class only if the result is a data
#' frame with a `sim_list` column, the core columns and potentially additional
#' columns.
#'
#' @param x a data frame of spatial interaction models, an object of class
#'   `sim_df`
#' @param name a literal character string
#' @param drop If `TRUE` the result is coerced to the lowest possible
#'   dimension. The default is to drop if only one column is left, but not to
#'   drop if only one row is left.
#' @param i,j,... elements to extract or replace. For `[` and `[[`, these are
#'   numeric or character or, for `[` only, empty or logical. Numeric values are
#'   coerced to integer as if by [as.integer()]. For replacement by `[`, a logical
#'   matrix is allowed.
#' @param value a suitable replacement value: it will be repeated a whole number
#'   of times if necessary and it may be coerced: see the Coercion section in
#'   \code{\link[base]{[.data.frame}}. If `NULL`, deletes the column if a single
#'   column is selected.
#'
#' @name sim_df_extract
#' @seealso [sim_df()], [names<-.sim_df()], [sim_column()]
#' @returns For `[` a `sim_df`, a `data.frame` or a single column depending on the
#'  values of `i` and `j`.
#'
#'  For `[[` a column of the `sim_df` (or `NULL`) or an element of a column when
#'  two indices are used.
#'
#'  For `$` a column of the `sim_df` (or `NULL`).
#'
#'  For `[<-`, `[[<-`, and `$<-` a `sim_df` or a data frame (see
#'  details).
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.2),
#'   seq(1, 3, by = 0.5) / 400,
#'   attractiveness,
#'   bipartite = FALSE,
#'   epsilon = 0.1, iter_max = 1000
#' )
#' all_flows_df <- sim_df(all_flows)
#' ## the models as a sim_list
#' all_flows_df[, "sim"]
#' ## subset of the rows, still a sim_df
#' all_flows_df[1:5, ]
#' ## subset of the columns, not a sim_df (alpha is missing)
#' all_flows_df[6:10, 2:7]
#' all_flows_2 <- grid_blvim(distances, log(french_cities$population[1:10]),
#'   seq(1.05, 1.45, by = 0.2),
#'   seq(1, 3, by = 0.5) / 400,
#'   attractiveness,
#'   bipartite = FALSE,
#'   epsilon = 0.1, iter_max = 1000
#' )
#' ## replace the sim_list column by the new models
#' ## before
#' all_flows_df$diversity
#' all_flows_df$sim <- all_flows_2
#' ## after (all core columns have been updated)
#' all_flows_df$diversity
#'
NULL
#> NULL


#' @rdname sim_df_extract
#' @export
`$<-.sim_df` <- function(x, name, value) {
  sim_df_after_assign(x, NextMethod())
}

#' @rdname sim_df_extract
#' @export
`[[<-.sim_df` <- function(x, i, j, value) {
  sim_df_after_assign(x, NextMethod())
}

#' @rdname sim_df_extract
#' @export
`[.sim_df` <- function(x, i, j, ..., drop) {
  sim_column <- attr(x, "sim_column")
  pre <- NextMethod()
  if (!is.data.frame(pre)) {
    ## a single column or an element
    return(pre)
  }
  if (all(c(sim_df_reserved_column(), sim_column) %in% names(pre))) {
    as_sim_df(pre, sim_column)
  } else {
    as_plain_df(pre)
  }
}

#' @rdname sim_df_extract
#' @export
`[<-.sim_df` <- function(x, i, j, value) {
  if (inherits(value, "sim_list")) {
    ## a sim_list is a list: protect it to have it considered as a single
    ## column by the data.frame method
    value <- list(I(value))
  }
  sim_df_after_assign(x, NextMethod())
}


#' Set the column names of a SIM data frame
#'
#' Set the column names of a SIM data frame. Renaming the `sim_list` column is
#' supported and tracked, but renaming any core column turns the `sim_df`
#' into a standard `data.frame`.
#'
#' @param x a data frame of spatial interaction models, an object of class
#'   `sim_df`
#' @param value unique names for the columns of the data frame
#' @returns a `sim_df` data frame if possible, a standard `data.frame` when
#'   this is not possible.
#' @seealso [sim_df()], [sim_df_extract], [sim_column()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.2),
#'   seq(1, 3, by = 0.5) / 400,
#'   attractiveness,
#'   bipartite = FALSE,
#'   epsilon = 0.1, iter_max = 1000
#' )
#' all_flows_df <- sim_df(all_flows)
#' names(all_flows_df)
#' names(all_flows_df)[names(all_flows_df) == "sim"] <- "my_sim"
#' names(all_flows_df)
#' ## still a sim_df
#' class(all_flows_df)
#' names(all_flows_df)[1] <- "return to scale"
#' names(all_flows_df)
#' ## not a sim_df
#' class(all_flows_df)
`names<-.sim_df` <- function(x, value) {
  sim_column <- attr(x, "sim_column")
  position <- match(sim_column, names(x))
  pos_automatic <- match(sim_df_reserved_column(), names(x))
  pre <- NextMethod()
  new_names <- names(pre)
  valid <- isTRUE(all(new_names[pos_automatic] == sim_df_reserved_column())) &&
    !is.null(new_names[position]) && !is.na(new_names[position])
  if (valid) {
    as_sim_df(pre, new_names[position])
  } else {
    as_plain_df(pre)
  }
}
