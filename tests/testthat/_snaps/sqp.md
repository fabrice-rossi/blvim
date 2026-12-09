# blvim uses only the first starting point for alpha = 1

    Code
      model <- blvim(config$costs, config$X, 1, 2, starts, kappa = config$kappa)
    Message
      For `alpha <= 1`, the maximum of the potential does not depend on the starting point.
      i Only the first of the 3 starting points is used (for `alpha = 1`).

