# grid_blvim() reports the single starts of parallel calculations

    Code
      models <- grid_blvim(config$costs, config$X, c(0.5, 0.8, 1.2), 0.02,
      blvim_initialise(n = 3), bipartite = FALSE)
    Message
      For `alpha < 1`, the equilibrium does not depend on the starting point.
      i Only the first starting point is used for 2 models with `alpha < 1` (`alpha` values 0.5 and 0.8).

