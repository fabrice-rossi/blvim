sample_simplex <- function(kappas, C, active = seq_along(kappas)) {
  e <- rexp(length(active))
  res <- rep(0, length(kappas))
  res[active] <- e
  (C * res) / (sum(kappas[active] * e))
}

make_blvim_test_result <- function(Z, iter = 2L, diagnostic = NULL,
                                   converged = TRUE, potential = Z[1]) {
  list(
    Y = matrix(c(Z[1], Z[2]), nrow = 1L),
    Z = matrix(Z, ncol = 1L),
    iter = iter,
    converged = converged,
    potential = potential,
    diagnostic = diagnostic
  )
}

#' Replace the size scale of a plot without the message of ggplot2
#'
#' The disk maps use `ggplot2::scale_size_area()`: adding another size scale
#' replaces it, with a message from ggplot2, which is muted here.
#'
#' @param plot a ggplot object with disks
#' @param scale the new size scale
#' @returns the plot with the new scale
#' @noRd
replace_size_scale <- function(plot, scale) {
  suppressMessages(plot + scale)
}
