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

#' Skip a file of figure tests on CRAN
#'
#' The figure tests build many plots, often with `ggplot2::ggplot_build()` to
#' check their layers, colours and disks: on CRAN, where their vdiffr
#' snapshots are not compared anyway (see `expect_doppelganger()`), they took
#' more than a third of the test time of the package. Called at the top of a
#' test file, this function skips the whole file on CRAN, to keep the check
#' time of the package reasonable (about 12 minutes on a loaded win-builder,
#' above the 10 minutes of the CRAN incoming checks, in December 2026). The
#' tests run everywhere else (`NOT_CRAN=true`, as set by devtools and on the
#' GitHub CI).
#'
#' @returns nothing, called for its side effect (a skip condition on CRAN)
#' @noRd
skip_figure_tests_on_cran <- function() {
  testthat::skip_on_cran()
}
