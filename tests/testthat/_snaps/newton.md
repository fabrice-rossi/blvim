# gradient_z is not available for alpha < 1

    Code
      blvim(config$costs, config$X, 0.8, 5, config$Z, algorithm = "gradient_z")
    Condition
      Error in `blvim()`:
      ! The "gradient_z" algorithm requires `alpha >= 1`.
      x `alpha` is 0.8.
      i Use the default "automatic" algorithm for `alpha < 1`.
    Code
      grid_blvim(config$costs, config$X, c(0.8, 1.2), 5, config$Z, algorithm = "gradient_z")
    Condition
      Error in `grid_blvim()`:
      ! The "gradient_z" algorithm requires `alpha >= 1`.
      x `alpha` is 0.8.
      i Use the default "automatic" algorithm for `alpha < 1`.

