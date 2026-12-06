#' Initialise the package when it is loaded
#'
#' Registers the methods of the generics of the suggested packages dplyr and
#' ggplot2, and chooses the backend of the control of the threads of the
#' linear algebra library (see `session_thread_control()`).
#'
#' @param libname,pkgname the library and the name of the package (not used)
#' @returns `NULL`, invisibly
#' @noRd
.onLoad <- function(libname, pkgname) {
  s3_register("dplyr::dplyr_row_slice", "sim_df")
  s3_register("dplyr::dplyr_reconstruct", "sim_df")
  s3_register("dplyr::dplyr_col_modify", "sim_df")
  s3_register("dplyr::group_by", "sim_df")
  s3_register("dplyr::ungroup", "sim_df")
  s3_register("ggplot2::fortify", "sim")
  s3_register("ggplot2::fortify", "sim_list")
  s3_register("ggplot2::autoplot", "sim")
  s3_register("ggplot2::autoplot", "sim_list")
  s3_register("ggplot2::autoplot", "sim_df")
  s3_register("ggplot2::autoplot", "blvim_logs")
  s3_register("ggplot2::autoplot", "blvim_history")
  s3_register("ggplot2::autoplot", "sim_stability")
  s3_register("ggplot2::autoplot", "sim_sensitivity")
  s3_register("ggplot2::fortify", "sim_stability")
  s3_register("ggplot2::fortify", "sim_sensitivity")
  ## backend of the thread control, chosen once (see R/threads.R)
  thread_control$backend <- session_thread_control()
  invisible()
}
