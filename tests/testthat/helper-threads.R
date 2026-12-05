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
