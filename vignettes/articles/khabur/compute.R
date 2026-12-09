## Precomputes the models of the article "Settlements of the Khabur Triangle"
## (vignettes/articles/khabur.Rmd).
##
## The greedy searches of the article take several minutes for each period:
## they are computed by this script, which saves only the parameters and the
## attractivenesses of the maxima (in maxima.rds, next to this script), with
## the timings quoted by the article. The article rebuilds the models in a
## few seconds, each from its stored maximum, and checks that they are the
## stored maxima.
##
## The script also counts the models that 100 random starting points miss (a
## strictly lower potential than the greedy search), quoted by the article.
##
## Run it from the package root, after any change of the algorithms that
## could change the maxima (the article then fails to build):
##
##   Rscript vignettes/articles/khabur/compute.R [workers] [sequential]
##
## With workers > 1 (default 8), the grids are computed with a multicore plan
## (forked workers, not on Windows). With a second argument "sequential", the
## greedy searches are also computed without parallel plan, to time them and
## to check that they give the same maxima.

pkgload::load_all(".", quiet = TRUE)

args <- commandArgs(trailingOnly = TRUE)
workers <- if (length(args) > 0) as.integer(args[[1]]) else 8L
compare <- length(args) > 1 && args[[2]] == "sequential"

out_file <- "vignettes/articles/khabur/maxima.rds"

## the models of the article (keep in sync with khabur.Rmd): costs in walking
## hours, the same production for all the sites
periods <- list(
  mba = khabur_mba_costs / 3600,
  ia = khabur_ia_costs / 3600
)
alphas <- seq(1.1, 1.8, by = 0.1)
ranges <- exp(seq(log(0.25), log(8), length.out = 10))
betas <- 1 / ranges

## relative tolerance of the comparison of the potentials
tolerance <- 1e-9

greedy_grid <- function(costs, X) {
  set.seed(0)
  grid_blvim(costs, X, alphas, betas, bipartite = FALSE, search = "greedy")
}

with_plan <- function(n_workers, code) {
  if (n_workers > 1L) {
    future::plan(future::multicore, workers = n_workers)
  } else {
    future::plan(future::sequential)
  }
  on.exit(future::plan(future::sequential))
  code
}

compute_period <- function(costs) {
  X <- rep(1, nrow(costs))
  greedy_time <- system.time(
    greedy <- with_plan(workers, greedy_grid(costs, X))
  )[["elapsed"]]
  potential <- grid_sim_potential(greedy)
  scale <- pmax(1, abs(potential))
  sequential <- NULL
  if (compare) {
    sequential_time <- system.time(
      sequential_models <- with_plan(1L, greedy_grid(costs, X))
    )[["elapsed"]]
    sequential <- list(
      time = sequential_time,
      identical = isTRUE(all.equal(
        grid_attractiveness(sequential_models), grid_attractiveness(greedy)
      ))
    )
  }
  set.seed(0)
  random_time <- system.time(
    random <- with_plan(workers, grid_blvim(costs, X, alphas, betas,
      bipartite = FALSE, Z = blvim_initialise(n = 100)
    ))
  )[["elapsed"]]
  random_potential <- grid_sim_potential(random)
  list(
    parameters = data.frame(
      alpha = vapply(greedy, return_to_scale, numeric(1)),
      beta = vapply(greedy, inverse_cost, numeric(1))
    ),
    Z = grid_attractiveness(greedy),
    potential = potential,
    n_active = rowSums(grid_sim_active(greedy)),
    random_lower = sum(random_potential < potential - tolerance * scale),
    random_higher = sum(random_potential > potential + tolerance * scale),
    time = c(greedy = greedy_time, random = random_time),
    sequential = sequential
  )
}

grids <- lapply(periods, compute_period)

commit <- tryCatch(
  system2("git", c("rev-parse", "--short", "HEAD"), stdout = TRUE),
  error = function(e) NA_character_, warning = function(w) NA_character_
)
maxima <- list(
  meta = list(
    blvim = as.character(utils::packageVersion("blvim")),
    commit = commit,
    date = as.character(Sys.Date()),
    seed = 0L,
    workers = workers,
    cores = parallel::detectCores(),
    tolerance = tolerance,
    alphas = alphas,
    betas = betas
  ),
  grids = grids
)
saveRDS(maxima, out_file, compress = "xz")

for (name in names(grids)) {
  grid <- grids[[name]]
  cat(sprintf(
    paste(
      "%s: greedy %.0f s (%d workers), random starts %.0f s;",
      "missed by the random starts: %d (better: %d)\n"
    ),
    name, grid$time[["greedy"]], workers, grid$time[["random"]],
    grid$random_lower, grid$random_higher
  ))
  if (!is.null(grid$sequential)) {
    cat(sprintf(
      "  sequential greedy %.0f s, same maxima: %s\n",
      grid$sequential$time, grid$sequential$identical
    ))
  }
}
cat("saved", out_file, "(", file.size(out_file), "bytes )\n")
