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
#' With fewer elements than workers, each element is a chunk, sent to its own
#' worker. [future.apply::future_lapply()] caps the number of workers at the
#' number of elements before multiplying it by `future.scheduling` (the
#' number of chunks per worker): the scheduling is therefore relative to the
#' capped number of workers. Relative to all the workers, it would group the
#' elements in fewer chunks than workers (e.g. the 4 values of `alpha` of a
#' greedy search in a single chunk with 16 workers, computed in sequence).
#'
#' `fun` and the elements are the only data of the calculation, given as
#' arguments: the automatic search of the globals of \pkg{future} is
#' disabled (`future.globals = FALSE`). Otherwise it scans the body of `fun`
#' and resolves its free variables in the frame of
#' [future.apply::future_lapply()], not in the environment of `fun`: a
#' variable `X` of `fun` (the productions of the models) was taken for the
#' whole list of the elements, sent to each future.
#'
#' `parallel_task()` and `fun` are sent without their source references
#' ([utils::removeSource()]). When the package is installed with its source
#' kept (`R_KEEP_PKG_SOURCE=yes`, as in the checks of GitHub Actions, or by
#' \pkg{covr}), they lead to a copy of the source of the whole package
#' (about 1 MB), loaded lazily: once it has been read (by a backtrace, for
#' instance), it would be sent with each future. The environment of `fun`
#' can refer to it too: see `force_arguments()`.
#'
#' @param items a list
#' @param fun a function of one element of `items`. Its environment is sent
#'   to the workers: it should contain only the data needed by the
#'   calculation (create it in a dedicated function that calls
#'   `force_arguments()`)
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
    items[interleaved], utils::removeSource(parallel_task),
    fun = utils::removeSource(fun),
    future.seed = FALSE,
    future.globals = FALSE,
    ## chunks per worker, future.apply capping the workers at the elements
    future.scheduling = n_chunks / min(workers, length(items))
  )
  result <- vector(mode = "list", length = length(items))
  result[interleaved] <- values
  result
}

#' Force the arguments of a function that creates a parallel task
#'
#' Replaces all the arguments of the calling function, a factory of the
#' function sent to the workers by `blvim_lapply()`, by their values,
#' without the source references of the functions they hold (see
#' `strip_sources()`). An argument is a promise. Unevaluated, it is
#' serialised with its environment, the frame of the caller of the factory,
#' which usually holds all the elements of the calculation: they would be
#' sent with each future. Forced, it keeps its code: the byte code of the
#' caller, which refers to the source of the whole package when the package
#' is installed with its source kept (see `blvim_lapply()`), as do the
#' functions of the package (e.g. `no_progress()`) and the functions they
#' create.
#'
#' @param env the frame of the factory, by default the calling frame
#' @returns `NULL`, invisibly
#' @noRd
force_arguments <- function(env = parent.frame()) {
  for (name in ls(env, all.names = TRUE)) {
    assign(name, strip_sources(get(name, envir = env)), envir = env)
  }
  invisible(NULL)
}

#' Remove the source references of the functions of a value
#'
#' Removes the source references of `value` when it is a function, of the
#' functions of its elements, recursively, when it is a list (e.g. the
#' generator of a `blvim_initialise` object), with [utils::removeSource()].
#' Functions without source references are kept as they are, with their
#' byte code.
#'
#' @param value any value
#' @returns `value`, with the same attributes, whose functions have no source
#'   references
#' @noRd
strip_sources <- function(value) {
  if (is.function(value)) {
    if (is.null(utils::getSrcref(value))) value else utils::removeSource(value)
  } else if (is.list(value)) {
    attrs <- attributes(value)
    value <- lapply(unclass(value), strip_sources)
    attributes(value) <- attrs
    value
  } else {
    value
  }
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

#' Independent random streams
#'
#' Returns `n` states of the L'Ecuyer-CMRG generator, the starts of
#' independent streams (see [parallel::nextRNGStream()]), derived from a
#' single number drawn with the current generator: a calculation split into
#' `n` parts, each using its own stream (see `with_rng_stream()`), gives the
#' same results whether the parts are computed in sequence or in parallel,
#' and the results depend on the seed set by the user, as the other random
#' calculations of the package. The current generator is advanced by one
#' draw, and its kind is left unchanged.
#'
#' @param n the number of streams
#' @returns a list of `n` integer vectors, values of `.Random.seed` for the
#'   L'Ecuyer-CMRG generator (with the normal and sample kinds of the current
#'   generator)
#' @noRd
rng_streams <- function(n) {
  seed <- sample.int(.Machine$integer.max, 1L)
  kinds <- RNGkind()
  env <- globalenv()
  saved <- get(".Random.seed", envir = env)
  on.exit({
    ## no warning again for the "Rounding" sample kind
    suppressWarnings(RNGkind(kinds[1], kinds[2], kinds[3]))
    assign(".Random.seed", saved, envir = env) # nolint: object_name_linter.
  })
  RNGkind("L'Ecuyer-CMRG")
  set.seed(seed)
  state <- get(".Random.seed", envir = env)
  streams <- vector(mode = "list", length = n)
  for (k in seq_len(n)) {
    streams[[k]] <- state
    state <- parallel::nextRNGStream(state)
  }
  streams
}

#' Evaluate a function with a random stream
#'
#' Calls `fun()` with the random generator in the state `stream`, then
#' restores the generator exactly as it was (its kind, and its state or its
#' absence): the random numbers drawn by `fun()` do not depend on the
#' process that evaluates it, and the generator of this process is not
#' changed (in particular, \pkg{future} does not see random numbers drawn in
#' its workers).
#'
#' @param stream a value of `.Random.seed`, as returned by `rng_streams()`
#' @param fun a function without argument
#' @returns the value of `fun()`
#' @noRd
with_rng_stream <- function(stream, fun) {
  env <- globalenv()
  had_seed <- exists(".Random.seed", envir = env, inherits = FALSE)
  saved <- if (had_seed) get(".Random.seed", envir = env)
  kinds <- RNGkind()
  on.exit({
    ## no warning again for the "Rounding" sample kind
    suppressWarnings(RNGkind(kinds[1], kinds[2], kinds[3]))
    if (had_seed) {
      assign(".Random.seed", saved, envir = env) # nolint: object_name_linter.
    } else {
      rm(".Random.seed", envir = env)
    }
  })
  assign(".Random.seed", stream, envir = env) # nolint: object_name_linter.
  fun()
}
