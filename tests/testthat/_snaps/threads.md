# the blvim.threads option gives the number of threads

    Code
      blas_threads_target(10, "x")
    Condition
      Error:
      ! The `blvim.threads` option must be "auto", `NA` or a positive integer.
      x It is "x".

# a message tells when the BLAS threads cannot be set

    Code
      res <- calculation(10)
    Message
      blvim cannot set the number of threads of the BLAS (openblas) to 1.
      i Models with less than 500 destinations are computed faster with one thread. Install the RhpcBLASctl package, or set the environment variable `OPENBLAS_NUM_THREADS` before starting R.
      i See the `blvim.threads` option in `?blvim::blvim-package`.
      This message is displayed once every 8 hours.

