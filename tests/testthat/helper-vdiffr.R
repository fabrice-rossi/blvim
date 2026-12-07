#' Compare a figure to its vdiffr snapshot, without drawing it on CRAN
#'
#' `vdiffr::expect_doppelganger()` draws the SVG of the figure before
#' testthat finds out that it runs on CRAN and ignores the snapshot, which
#' wastes about half of the test time of the package on CRAN. This wrapper
#' returns without drawing the figure in that case (the condition of
#' `testthat::skip_on_cran()`), without skipping the rest of the test, so
#' the other expectations of the test still run. Elsewhere (`NOT_CRAN=true`,
#' as set by devtools and by `r-lib/actions/setup-r` on GitHub CI), it calls
#' `vdiffr::expect_doppelganger()`.
#'
#' @param title,fig,... passed to `vdiffr::expect_doppelganger()`
#' @returns the value of `vdiffr::expect_doppelganger()`, or `NULL`
#'   (invisibly) on CRAN
#' @noRd
expect_doppelganger <- function(title, fig, ...) {
  if (!interactive() && !isTRUE(as.logical(Sys.getenv("NOT_CRAN", "false")))) {
    return(invisible(NULL))
  }
  vdiffr::expect_doppelganger(title, fig, ...)
}
