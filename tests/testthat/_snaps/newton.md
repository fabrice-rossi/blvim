# blvim uses only the first starting point for the Newton method

    Code
      model <- blvim(config$costs, config$X, 0.7, 2, starts, kappa = config$kappa)
    Message
      For `alpha <= 1`, the maximum of the potential does not depend on the starting point.
      i Only the first of the 3 starting points is used (for `alpha = 0.7`).

# grid_blvim gives a single message about the starting points

    Code
      models <- grid_blvim(config$costs, config$X, c(0.5, 1.5), c(1, 3),
      blvim_initialise(n = 3))
    Message
      For `alpha <= 1`, the maximum of the potential does not depend on the starting point.
      i Only the first starting point is used for 2 models with `alpha <= 1` (`alpha` value 0.5).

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

# the BLV algorithms warn when alpha is close to 1

    Code
      model <- blvim(config$costs, config$X, 0.99, 5, config$Z, algorithm = "linear",
      iter_max = 10)
    Condition
      Warning in `blvim()`:
      The "linear" algorithm converges very slowly for `alpha` close to 1.
      i For `alpha = 0.99`, it can need about 140,000 iterations to reach `precision`, more than `iter_max` (10).
      i The default "automatic" algorithm is much faster.
    Code
      models <- grid_blvim(config$costs, config$X, c(0.5, 1, 1.5), 5, config$Z,
      algorithm = "linear", iter_max = 10)
    Condition
      Warning in `grid_blvim()`:
      The "linear" algorithm converges very slowly for `alpha` close to 1.
      i For `alpha = 1`, its convergence can be arbitrarily slow.
      i The default "automatic" algorithm is much faster.

