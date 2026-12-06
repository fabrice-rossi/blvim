# grid_blvim reports once the alphas without local search

    Code
      models <- grid_blvim(config$costs, config$X, c(0.5, 1, 1.3), c(1, 2), config$Z,
      search = "greedy")
    Message
      The local search is skipped for `alpha <= 1`.
      i The potential is concave and its local maxima are global (for `alpha < 1`, its maximum is unique).
      i `alpha` values: 0.5 and 1.

