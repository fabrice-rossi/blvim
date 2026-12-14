#' Summary of a SIM data frame
#'
#' This function summarises a SIM data frame (see [sim_df()]) in two parts:
#' the columns of the data frame other than its `sim_list` column (the
#' parameters `alpha` and `beta`, the variables computed from the models and
#' any column added to the data frame), as `summary.data.frame()` does, and
#' the collection of spatial interaction models of its `sim_list` column (see
#' [sim_column()]), as [summary.sim_list()] does.
#'
#' @param object a SIM data frame, an object of class `sim_df`
#' @param ... additional parameters passed to `summary.data.frame()` for the
#'   columns, such as `digits` or `maxsum`
#'
#' @returns an object of class `summary_sim_df` and `list` with the following
#'   elements:
#'
#'   - `n_models`: the number of models (rows) of the data frame;
#'   - `sim_column`: the name of its `sim_list` column;
#'   - `columns`: the summary of the other columns, a `table` computed by
#'     `summary.data.frame()`;
#'   - `sims`: the summary of the collection of models, computed by
#'     [summary.sim_list()], or `NULL` when the data frame has no row.
#' @seealso [sim_df()], [summary.sim_list()], [summary.sim()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' all_flows <- grid_blvim(distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3) / 500, attractiveness,
#'   bipartite = FALSE
#' )
#' summary(sim_df(all_flows))
summary.sim_df <- function(object, ...) {
  sim_column_name <- attr(object, "sim_column")
  columns <- as_plain_df(object)
  columns <- columns[setdiff(names(columns), sim_column_name)]
  sims <- sim_column(object)
  structure(
    list(
      n_models = nrow(object),
      sim_column = sim_column_name,
      columns = summary(columns, ...),
      sims = if (length(sims) > 0) summary(sims)
    ),
    class = c("summary_sim_df", "list")
  )
}

#' @export
format.summary_sim_df <- function(x, ...) {
  c(
    cli::cli_format_method({
      cli::cli_h1(
        "Summary of a SIM data frame of {.val {x$n_models}} model{?s}"
      )
      cli::cli_h2("Columns other than {.field {x$sim_column}}")
    }),
    utils::capture.output(print(x$columns)),
    if (!is.null(x$sims)) format(x$sims, ...)
  )
}

#' @export
#' @param x an object of class `summary_sim_df` produced by [summary.sim_df()]
#' @rdname summary.sim_df
print.summary_sim_df <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}
