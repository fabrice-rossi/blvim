## Set a plan of future for the rest of the calling test (or function).
local_plan <- function(strategy, ..., .local_envir = parent.frame()) {
  old <- future::plan(strategy, ...)
  withr::defer(future::plan(old), envir = .local_envir)
}
