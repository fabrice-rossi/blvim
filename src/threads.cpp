// Number of OpenMP threads, used by the thread control of R/threads.R.
//
// The package does not use OpenMP itself: it is compiled with OpenMP to
// control the threads of a BLAS built with OpenMP (such as the OpenMP build
// of OpenBLAS), whose threads follow the number of threads of the OpenMP
// runtime of the calling thread. This works only when the package and the
// BLAS share the same OpenMP runtime (e.g. both use libgomp): a BLAS linked to
// another runtime (such as libomp or libiomp5) does not see the number of
// threads set here.
#include <Rcpp.h>
#ifdef _OPENMP
#include <omp.h>
#endif

// Maximal number of OpenMP threads of the calling thread, NA when the package
// is compiled without OpenMP.
// [[Rcpp::export(rng = false)]]
int openmp_max_threads_cpp() {
#ifdef _OPENMP
  return omp_get_max_threads();
#else
  return NA_INTEGER;
#endif
}

// Sets the number of OpenMP threads of the calling thread (does nothing
// when the package is compiled without OpenMP).
// [[Rcpp::export(rng = false)]]
void openmp_set_threads_cpp(int threads) {
#ifdef _OPENMP
  omp_set_num_threads(threads);
#else
  (void)threads;
#endif
}
