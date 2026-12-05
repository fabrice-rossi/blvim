## Parallel computations with the future framework (future and future.apply
## are suggested packages): the independent calculations of grid_blvim() and
## of the multiple starts of blvim() are spread over the workers of the plan
## set by the user with future::plan(), when it has several workers.

#' Is a parallel plan set?
#'
#' The check is cheap, as it is made by each multiple start `blvim()` (about
#' 10 microseconds with \pkg{future} loaded, nothing otherwise): a plan can
#' only be set once \pkg{future} is loaded, or by the option or the
#' environment variable that it reads when it is loaded (see
#' `future_plan_possible()`).
#'
#' @returns `TRUE` when \pkg{future.apply} is installed and the current plan
#'   of \pkg{future} has several workers, `FALSE` otherwise
#' @noRd
parallel_plan <- function() {
  future_plan_possible() &&
    requireNamespace("future.apply", quietly = TRUE) &&
    future::nbrOfWorkers() > 1
}

#' Can a plan of future be set?
#'
#' @param loaded whether the \pkg{future} namespace is loaded
#' @param option the `future.plan` option
#' @param variable the `R_FUTURE_PLAN` environment variable
#' @returns `TRUE` when \pkg{future} is loaded or when its plan is set by the
#'   option or the environment variable that it reads when it is loaded,
#'   `FALSE` otherwise (the plan is then sequential, and \pkg{future} is not
#'   loaded to check it)
#' @noRd
future_plan_possible <- function(loaded = isNamespaceLoaded("future"),
                                 option = getOption("future.plan"),
                                 variable = Sys.getenv("R_FUTURE_PLAN")) {
  loaded || !is.null(option) || nzchar(variable)
}

#' Apply a function to the elements of a list, in parallel if possible
#'
#' Applies `fun` to each element of `items` with [future.apply::future_lapply()]
#' when `parallel` is `TRUE`, with [lapply()] otherwise. The parallel
#' calculations must not draw random numbers (`future.seed = FALSE`, so that
#' \pkg{future} warns if they do): the results do not depend on the plan. The
#' elements are interleaved over about four chunks per worker, so that the
#' chunks have similar costs when the costs vary along `items` (as along the
#' grid of `grid_blvim()`). Each element is computed by `parallel_task()`,
#' with a single thread of the linear algebra library.
#'
#' @param items a list
#' @param fun a function of one element of `items`. Its environment is sent
#'   to the workers: it should contain only the data needed by the
#'   calculation (create it in a dedicated function)
#' @param parallel whether to use \pkg{future.apply}, by default when a
#'   parallel plan is set (see `parallel_plan()`)
#' @returns a list of the values of `fun`, in the order of `items`
#' @noRd
blvim_lapply <- function(items, fun, parallel = parallel_plan()) {
  if (!parallel || length(items) <= 1L) {
    return(lapply(items, fun))
  }
  workers <- max(1L, future::nbrOfWorkers())
  n_chunks <- min(length(items), 4L * workers)
  ## each chunk gets every n_chunks-th element
  interleaved <- order((seq_along(items) - 1L) %% n_chunks)
  values <- future.apply::future_lapply(
    items[interleaved], parallel_task,
    fun = fun,
    future.seed = FALSE,
    future.scheduling = n_chunks / workers
  )
  result <- vector(mode = "list", length = length(items))
  result[interleaved] <- values
  result
}

#' Compute an element in a parallel worker
#'
#' Calls `fun(item)` with a single thread of the linear algebra library,
#' whatever the size of the model, so that the threads of the workers do not
#' compete for the cores: the threads are set for the whole call, and the
#' `blvim.threads` option is set to 1 so that the calls to `blvim()` keep
#' them. The messages of class `blvim_thread_control` are muted: they are
#' given by the calling function in the main process.
#'
#' @param item an element of the list
#' @param fun the function to apply
#' @returns the value of `fun(item)`
#' @noRd
parallel_task <- function(item, fun) {
  old <- options(blvim.threads = 1L)
  on.exit(options(old), add = TRUE)
  frame <- environment()
  withCallingHandlers(
    {
      local_blas_threads(1L, frame = frame)
      fun(item)
    },
    blvim_thread_control = function(cnd) rlang::cnd_muffle(cnd)
  )
}
