## A backend whose OpenMP threads are stored in an environment
fake_thread_control <- function(threads = 8L,
                                blas_path = "libopenblas-openmp.so",
                                has_rhpcblasctl = FALSE) {
  state <- new.env(parent = emptyenv())
  state$omp <- threads
  state$calls <- integer()
  control <- thread_control_backend(
    has_openmp = TRUE, has_rhpcblasctl = has_rhpcblasctl,
    blas_path = blas_path,
    openmp_get = function() state$omp,
    openmp_set = function(n) {
      state$calls <- c(state$calls, n)
      state$omp <- n
    }
  )
  list(control = control, state = state)
}

test_that("the kind of BLAS is identified from its library", {
  kind <- function(path) blas_library_kind(path)$kind
  expect_equal(
    kind("/usr/lib/x86_64-linux-gnu/openblas-openmp/libblas.so.3"),
    "openblas"
  )
  expect_true(
    blas_library_kind("/usr/lib/openblas-openmp/libblas.so.3")$openmp
  )
  expect_false(blas_library_kind("/env/lib/libopenblasp-r0.3.34.so")$openmp)
  expect_equal(kind("/opt/intel/mkl/lib/libmkl_rt.so"), "mkl")
  expect_equal(kind("/usr/lib/libblis.so.4"), "blis")
  expect_equal(
    kind("/System/Library/Frameworks/Accelerate.framework/vecLib"),
    "accelerate"
  )
  expect_equal(kind("/usr/lib/R/lib/libRblas.so"), "reference")
  expect_equal(kind("/usr/lib/x86_64-linux-gnu/blas/libblas.so.3"), "reference")
  expect_equal(kind("/usr/lib/libsomething.so"), "unknown")
})

test_that("the backend knows which BLAS threads it can control", {
  backend <- function(path, rhpc = FALSE, openmp = TRUE) {
    thread_control_backend(
      has_openmp = openmp, has_rhpcblasctl = rhpc, blas_path = path,
      openmp_get = function() 1L, openmp_set = function(n) NULL
    )
  }
  openmp_build <- backend("/usr/lib/openblas-openmp/libblas.so.3")
  expect_true(openmp_build$threaded)
  expect_true(openmp_build$can_control)
  pthreads <- backend("/env/lib/libopenblasp-r0.3.34.so")
  expect_true(pthreads$threaded)
  expect_false(pthreads$can_control)
  expect_equal(pthreads$env_var, "OPENBLAS_NUM_THREADS")
  expect_true(
    backend("/env/lib/libopenblasp-r0.3.34.so", rhpc = TRUE)$can_control
  )
  expect_false(
    backend("/usr/lib/openblas-openmp/libblas.so.3", openmp = FALSE)$can_control
  )
  mkl <- backend("/opt/intel/mkl/lib/libmkl_rt.so")
  expect_false(mkl$can_control)
  expect_equal(mkl$env_var, "MKL_NUM_THREADS")
  reference <- backend("/usr/lib/R/lib/libRblas.so")
  expect_false(reference$threaded)
  expect_equal(reference$env_var, "OMP_NUM_THREADS")
  without_openmp <- backend("/usr/lib/R/lib/libRblas.so", openmp = FALSE)
  expect_equal(without_openmp$get(), c(omp = NA_integer_, blas = NA_integer_))
})

test_that("the blvim.threads option gives the number of threads", {
  expect_equal(blas_threads_target(10, "auto"), 1L)
  expect_equal(blas_threads_target(499, "auto"), 1L)
  expect_null(blas_threads_target(500, "auto"))
  expect_null(blas_threads_target(10, NA))
  expect_null(blas_threads_target(10, NA_integer_))
  expect_equal(blas_threads_target(10, 4), 4L)
  expect_equal(blas_threads_target(1000, 2L), 2L)
  withr::local_options(blvim.threads = NULL)
  expect_equal(blas_threads_target(10), 1L)
  expect_snapshot(blas_threads_target(10, "x"), error = TRUE)
  expect_error(blas_threads_target(10, 0), class = "rlang_error")
  expect_error(blas_threads_target(10, 1.5), class = "rlang_error")
  expect_error(blas_threads_target(10, c(1, 2)), class = "rlang_error")
})

test_that("the threads are set during a calculation and restored after", {
  fake <- fake_thread_control(threads = 8L)
  calculation <- function(p, fail = FALSE) {
    local_blas_threads(p, control = fake$control)
    if (fail) {
      stop("failure")
    }
    fake$state$omp
  }
  withr::local_options(blvim.threads = "auto")
  expect_equal(calculation(10), 1L)
  expect_equal(fake$state$omp, 8L)
  expect_equal(fake$state$calls, c(1L, 8L))
  ## large models: unchanged
  expect_equal(calculation(1000), 8L)
  expect_equal(fake$state$calls, c(1L, 8L))
  ## restored after an error
  expect_error(calculation(10, fail = TRUE), "failure")
  expect_equal(fake$state$omp, 8L)
  ## explicit number of threads, also for large models
  withr::local_options(blvim.threads = 3L)
  expect_equal(calculation(1000), 3L)
  expect_equal(fake$state$omp, 8L)
  ## nothing to change
  withr::local_options(blvim.threads = 8L)
  fake$state$calls <- integer()
  expect_equal(calculation(10), 8L)
  expect_equal(fake$state$calls, integer())
  ## never touched
  withr::local_options(blvim.threads = NA)
  expect_equal(calculation(10), 8L)
  expect_equal(fake$state$calls, integer())
  ## without backend
  withr::local_options(blvim.threads = "auto")
  expect_no_error(local_blas_threads(10, control = NULL))
})

test_that("a message tells when the BLAS threads cannot be set", {
  withr::local_options(
    blvim.threads = "auto", rlib_message_verbosity = "verbose"
  )
  fake <- fake_thread_control(blas_path = "/env/lib/libopenblasp-r0.3.34.so")
  calculation <- function(p) {
    local_blas_threads(p, control = fake$control)
    fake$state$omp
  }
  withr::local_envvar(OPENBLAS_NUM_THREADS = NA, OMP_NUM_THREADS = NA)
  expect_snapshot(res <- calculation(10))
  expect_message(calculation(10), class = "blvim_thread_control")
  ## the OpenMP threads are set nevertheless
  expect_equal(res, 1L)
  ## no message for a large model or when the environment variable is set
  expect_no_message(calculation(1000))
  withr::local_envvar(OPENBLAS_NUM_THREADS = "1")
  expect_no_message(calculation(10))
  withr::local_envvar(OPENBLAS_NUM_THREADS = NA, OMP_NUM_THREADS = "1")
  expect_no_message(calculation(10))
  ## no message for a single threaded BLAS
  withr::local_envvar(OMP_NUM_THREADS = NA)
  reference <- fake_thread_control(blas_path = "/usr/lib/R/lib/libRblas.so")
  expect_no_message(local_blas_threads(10, control = reference$control))
})

test_that("RhpcBLASctl sets the BLAS threads", {
  skip_if_not_installed("RhpcBLASctl")
  fake <- fake_thread_control(
    threads = 8L, blas_path = "/env/lib/libopenblasp-r0.3.34.so",
    has_rhpcblasctl = TRUE
  )
  blas <- new.env(parent = emptyenv())
  blas$threads <- 6L
  local_mocked_bindings(
    blas_get_num_procs = function() blas$threads,
    blas_set_num_threads = function(threads) blas$threads <- threads,
    .package = "RhpcBLASctl"
  )
  expect_equal(fake$control$get(), c(omp = 8L, blas = 6L))
  calculation <- function() {
    local_blas_threads(10, control = fake$control)
    fake$control$get()
  }
  withr::local_options(
    blvim.threads = "auto", rlib_message_verbosity = "verbose"
  )
  withr::local_envvar(OPENBLAS_NUM_THREADS = NA, OMP_NUM_THREADS = NA)
  expect_no_message(res <- calculation())
  expect_equal(res, c(omp = 1L, blas = 1L))
  expect_equal(fake$control$get(), c(omp = 8L, blas = 6L))
})

test_that("the thread control of the session restores the threads", {
  control <- session_thread_control()
  expect_true(is.list(control))
  expect_false(is.null(thread_control$backend))
  before <- control$get()
  withr::local_options(blvim.threads = "auto")
  model <- blvim(
    french_cities_distances[1:10, 1:10] / 1000, rep(1, 10), 1.5, 1 / 50
  )
  expect_equal(control$get(), before)
  stability <- sim_stability(model)
  expect_equal(control$get(), before)
})
