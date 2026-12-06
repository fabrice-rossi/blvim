#' Convert location positions into a data frame
#'
#' @param positions a matrix of positions, with one row per location and two
#'   or three columns
#' @param prefix `NULL` or a prefix added to the names of the columns (with an
#'   underscore), e.g. `"origin"`
#' @returns a data frame with one row per location, whose columns are named
#'   after the columns of `positions`, or `x`, `y` (and `z`) when they have no
#'   name, possibly prefixed
#' @noRd
positions_as_df <- function(positions, prefix) {
  pos_df <- as.data.frame(positions)
  if (is.null(colnames(positions))) {
    names(pos_df) <- c("x", "y", "z")[seq_len(ncol(pos_df))]
  }
  if (!is.null(prefix)) {
    names(pos_df) <- paste(prefix, names(pos_df), sep = "_")
  }
  pos_df
}

#' Stack the data frames of the panels of a figure
#'
#' Stacks the data frames of the panels of `grid_autoplot()` or
#' `grid_var_autoplot()`, adding to each one the value of the panel in the
#' `val_name` column. The data frames can have no row (e.g. a panel without
#' flow above the cut-off), and the levels of their factor columns are
#' merged.
#'
#' @param my_df a list of data frames with the same columns, one per panel
#' @param val the values of the panels, one per data frame
#' @param val_name the name of the column of the values of the panels
#' @returns a data frame
#' @noRd
combine_df <- function(my_df, val, val_name) {
  parts <- Map(
    function(df, value) {
      df[[val_name]] <- rep(value, nrow(df))
      df
    },
    my_df, val
  )
  final_df <- do.call(rbind, unname(parts))
  rownames(final_df) <- NULL
  final_df
}

#' Wrap the panels of a figure
#'
#' Adds the facets of `grid_autoplot()` or `grid_var_autoplot()` to `plot`,
#' one panel per value of `val`. A blank layer carries all the values: a
#' panel without data (e.g. a model whose flows are all below the cut-off, or
#' whose main flows all stay at their origin) is drawn empty rather than
#' dropped, and a figure whose panels are all empty is still valid.
#'
#' @param plot the plot of the panels, whose layers have a `val_name` column
#' @param val the values of the panels
#' @param val_name the name of the column of the values of the panels
#' @param fw_params `NULL` or a list of additional parameters of
#'   [ggplot2::facet_wrap()]
#' @returns the plot wrapped by the `val_name` column
#' @noRd
add_facets <- function(plot, val, val_name, fw_params) {
  panels <- data.frame(unique(val))
  names(panels) <- val_name
  fw_parameters <- c(
    list(facets = ggplot2::vars(.data[[val_name]])), fw_params
  )
  plot + ggplot2::geom_blank(data = panels, inherit.aes = FALSE) +
    do.call(ggplot2::facet_wrap, fw_parameters)
}
