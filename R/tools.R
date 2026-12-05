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
