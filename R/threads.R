## Number of threads of the linear algebra library (BLAS and LAPACK)
##
## A multi-threaded BLAS spreads each matrix product over several threads.
## For the sizes of most models, this is slower than a single thread (the
## matrix-vector products of the gradient ascent take about a microsecond
## with 100 destinations, less than the synchronisation of the threads), and
## threads only pay off from several hundred destinations. The option
## `blvim.threads` (see `?blvim-package`) sets the number of threads used
## during the calculations of the package; by default ("auto"), one thread
## for models with less than 500 destinations, the setting of the user
## otherwise.
##
## The threads of a BLAS built with OpenMP follow the number of threads of
## the OpenMP runtime, set by the package itself (src/threads.cpp). Other
## builds (OpenBLAS with pthreads, MKL, BLIS) are controlled through the
## RhpcBLASctl package when it is installed. The backend is chosen once, when
## the package is loaded.

#' Backend of the thread control of the session
#'
#' An environment whose `backend` component is set by `.onLoad()` with
#' `session_thread_control()`. This is a global variable of the package (with
#' `ggproto_cache`): a constant set at load time that describes the session
#' (OpenMP, BLAS library, RhpcBLASctl), which cannot change during the
#' session, so that the calculations do not test these facts at each call
#' (about 0.3 ms). An environment, rather than a binding of the namespace,
#' so that `.onLoad()` can be called again once the namespace is locked.
#' @noRd
thread_control <- new.env(parent = emptyenv())

#' Kind of linear algebra library
#'
#' Identifies the BLAS from the path of its library, as given by
#' `extSoftVersion()`.
#'
#' @param path the path of the BLAS library
#' @returns a list with `kind`, one of `"reference"` (the reference BLAS of R
#'   or of netlib, single threaded), `"openblas"`, `"mkl"`, `"blis"`,
#'   `"accelerate"` or `"unknown"`, and `openmp`, `TRUE` when the path shows
#'   an OpenMP build (as the `openblas-openmp` alternative of Debian and
#'   Ubuntu)
#' @noRd
blas_library_kind <- function(path) {
  path <- tolower(path)
  kind <- if (grepl("openblas", path, fixed = TRUE)) {
    "openblas"
  } else if (grepl("mkl", path, fixed = TRUE)) {
    "mkl"
  } else if (grepl("blis|flame", path)) {
    "blis"
  } else if (grepl("accelerate|veclib", path)) {
    "accelerate"
  } else if (grepl("rblas|libblas", path)) {
    "reference"
  } else {
    "unknown"
  }
  list(kind = kind, openmp = grepl("openmp", path, fixed = TRUE))
}

#' Backend of the thread control
#'
#' Builds the functions that read and set the number of threads of the
#' OpenMP runtime and of the BLAS, from the facts of the session. Called by
#' `.onLoad()`; the arguments make it testable.
#'
#' @param has_openmp whether the package is compiled with OpenMP
#' @param has_rhpcblasctl whether the RhpcBLASctl package is installed
#' @param blas_path the path of the BLAS library (see `blas_library_kind()`)
#' @param openmp_get,openmp_set the functions that read and set the number
#'   of OpenMP threads
#' @returns a list with
#'   - `get()`: the current numbers of threads, a named integer vector
#'     (`omp`, `blas`), `NA` for a number that cannot be read;
#'   - `set(threads)`: sets the numbers of threads, given as a single number
#'     or as a vector returned by `get()` (`NA` values are ignored);
#'   - `blas`: the kind of BLAS (see `blas_library_kind()`);
#'   - `threaded`: whether the BLAS can use several threads;
#'   - `can_control`: whether the threads of a threaded BLAS can be set;
#'   - `env_var`: the environment variable that sets the number of threads
#'     of the BLAS when R starts.
#' @noRd
thread_control_backend <- function(has_openmp, has_rhpcblasctl, blas_path,
                                   openmp_get = openmp_max_threads_cpp,
                                   openmp_set = openmp_set_threads_cpp) {
  blas <- blas_library_kind(blas_path)
  threaded <- blas$kind %in% c("openblas", "mkl", "blis")
  can_control <- threaded &&
    (has_rhpcblasctl || (has_openmp && blas$openmp))
  get <- function() {
    c(
      omp = if (has_openmp) openmp_get() else NA_integer_,
      blas = if (has_rhpcblasctl) {
        as.integer(RhpcBLASctl::blas_get_num_procs())
      } else {
        NA_integer_
      }
    )
  }
  set <- function(threads) {
    if (length(threads) == 1L) {
      threads <- c(omp = threads, blas = threads)
    }
    if (has_openmp && !is.na(threads[["omp"]])) {
      openmp_set(as.integer(threads[["omp"]]))
    }
    if (has_rhpcblasctl && !is.na(threads[["blas"]])) {
      RhpcBLASctl::blas_set_num_threads(as.integer(threads[["blas"]]))
    }
    invisible(NULL)
  }
  env_var <- switch(blas$kind,
    openblas = "OPENBLAS_NUM_THREADS",
    mkl = "MKL_NUM_THREADS",
    blis = "BLIS_NUM_THREADS",
    "OMP_NUM_THREADS"
  )
  list(
    get = get, set = set, blas = blas$kind, threaded = threaded,
    can_control = can_control, env_var = env_var
  )
}

#' Thread control backend of the session
#'
#' @returns the backend of `thread_control_backend()` for the current
#'   session
#' @noRd
session_thread_control <- function() {
  thread_control_backend(
    has_openmp = !is.na(openmp_max_threads_cpp()),
    has_rhpcblasctl = rlang::is_installed("RhpcBLASctl"),
    blas_path = extSoftVersion()[["BLAS"]]
  )
}

#' Number of threads for a calculation
#'
#' Interprets the `blvim.threads` option for a model with `p` destinations.
#'
#' @param p the number of destinations of the model
#' @param option the value of the `blvim.threads` option
#' @param threshold the number of destinations from which `"auto"` leaves
#'   the number of threads unchanged
#' @param call the environment of the calling function, for the errors
#' @returns `NULL` when the number of threads is left unchanged, or the
#'   number of threads to use
#' @noRd
blas_threads_target <- function(p, option = getOption("blvim.threads", "auto"),
                                threshold = 500L,
                                call = rlang::caller_env()) {
  if (identical(option, "auto")) {
    if (p < threshold) {
      return(1L)
    }
    return(NULL)
  }
  if (length(option) == 1L && is.na(option)) {
    return(NULL)
  }
  if (!rlang::is_scalar_integerish(option) || option < 1) {
    cli::cli_abort(
      c("The {.code blvim.threads} option must be {.val auto}, {.code NA}
        or a positive integer.",
        "x" = "It is {.val {option}}."
      ),
      call = call
    )
  }
  as.integer(option)
}

#' Set the number of threads during a calculation
#'
#' Sets the number of threads of the OpenMP runtime and of the BLAS for a
#' model with `p` destinations, according to the `blvim.threads` option (see
#' `blas_threads_target()`), until the calling function returns: the
#' previous values are restored on exit, including on errors. Signals a
#' message of class `blvim_thread_control` (at most once every 8 hours) when
#' the number of threads of a multi-threaded BLAS should be changed but
#' cannot be.
#'
#' @param p the number of destinations of the model
#' @param control the backend of the thread control (see
#'   `thread_control_backend()`)
#' @param frame the environment of the calling function
#' @returns `NULL`, invisibly; called for its side effects
#' @noRd
local_blas_threads <- function(p, control = thread_control$backend,
                               frame = parent.frame()) {
  target <- blas_threads_target(p, call = frame)
  if (is.null(target) || is.null(control)) {
    return(invisible(NULL))
  }
  if (control$threaded && !control$can_control) {
    signal_thread_control(control, target)
  }
  saved <- control$get()
  if (any(!is.na(saved) & saved != target)) {
    control$set(target)
    restore <- function() control$set(saved)
    do.call(base::on.exit, list(as.call(list(restore)), add = TRUE),
      envir = frame
    )
  }
  invisible(NULL)
}

#' Message about an uncontrolled BLAS
#'
#' Signals, at most once every 8 hours, that the number of threads of the
#' BLAS cannot be set, unless the environment variable of the BLAS already
#' gives the requested number.
#'
#' @param control the backend of the thread control
#' @param target the requested number of threads
#' @returns `NULL`, invisibly; called for its side effect
#' @noRd
signal_thread_control <- function(control, target) {
  current <- Sys.getenv(control$env_var, Sys.getenv("OMP_NUM_THREADS"))
  if (identical(current, as.character(target))) {
    return(invisible(NULL))
  }
  cli::cli_inform(
    c("blvim cannot set the number of threads of the BLAS ({control$blas})
      to {target}.",
      "i" = "Models with less than 500 destinations are computed faster with
      one thread. Install the {.pkg RhpcBLASctl} package, or set the
      environment variable {.envvar {control$env_var}} before starting R.",
      "i" = "See the {.code blvim.threads} option in
      {.topic blvim::blvim-package}."
    ),
    class = "blvim_thread_control",
    .frequency = "regularly",
    .frequency_id = "blvim_thread_control"
  )
  invisible(NULL)
}
