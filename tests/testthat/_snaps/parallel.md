# grid_blvim() reports the single starts of parallel calculations

    Code
      models <- grid_blvim(config$costs, config$X, c(0.5, 0.8, 1.2), 0.02,
      blvim_initialise(n = 3), bipartite = FALSE)
    Message
      For `alpha <= 1`, the maximum of the potential does not depend on the starting point.
      i Only the first starting point is used for 2 models with `alpha <= 1` (`alpha` values 0.5 and 0.8).

# parallel calculations need progressr for their progress

    Code
      models <- grid_blvim(config$costs, config$X, 1.1, c(0.01, 0.02), bipartite = FALSE,
      progress = TRUE)
    Message
      No progress bar during a parallel calculation without the progressr package.
      i Install it to follow the progress of the calculation.

