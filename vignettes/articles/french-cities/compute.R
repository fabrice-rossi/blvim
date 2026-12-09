## Precomputes the models of the article "Case study: bipartite flows between
## French cities" (vignettes/articles/french-cities.Rmd).
##
## The two greedy searches of the article take several minutes: they are
## computed by this script, which saves only the parameters and the
## attractivenesses of the maxima (in maxima.rds, next to this script). The
## article rebuilds the models in a few seconds, each from its stored maximum
## (see the chunk "rebuild" of the article), and checks that they are the
## stored maxima.
##
## The script also counts the models that 100 random starting points, shared
## by all the parameter pairs, miss (a strictly lower potential than the
## greedy search), quoted by the article.
##
## Run it from the package root, after any change of the algorithms that
## could change the maxima (the article then fails to build):
##
##   Rscript vignettes/articles/french-cities/compute.R [workers]
##
## With workers > 1 (default 1), the grids are computed with a multicore plan
## (forked workers, not on Windows), which gives the same results.

pkgload::load_all(".", quiet = TRUE)

args <- commandArgs(trailingOnly = TRUE)
workers <- if (length(args) > 0) as.integer(args[[1]]) else 1L
if (workers > 1L) {
  future::plan(future::multicore, workers = workers)
}

out_file <- "vignettes/articles/french-cities/maxima.rds"

## the models of the article (keep in sync with french-cities.Rmd)
frcosts <- french_cities_distances[1:20, 102:121] / 1000
fr_prod <- french_cities$population[1:20]
alphas <- seq(1.05, 1.75, length.out = 30)
betas <- 1 / seq(5, 200, length.out = 30)
iter_max <- 40000
productions <- list(log_population = log(fr_prod), population = fr_prod)

## relative tolerance of the comparison of the potentials
tolerance <- 1e-9

compute_grid <- function(X) {
  set.seed(0)
  greedy_time <- system.time(
    greedy <- grid_blvim(frcosts, X, alphas, betas,
      iter_max = iter_max, search = "greedy"
    )
  )[["elapsed"]]
  set.seed(0)
  random_time <- system.time(
    random <- grid_blvim(frcosts, X, alphas, betas,
      iter_max = iter_max,
      Z = blvim_initialise(n = 100), shared_start = TRUE
    )
  )[["elapsed"]]
  potential <- grid_sim_potential(greedy)
  random_potential <- grid_sim_potential(random)
  scale <- pmax(1, abs(potential))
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
    time = c(greedy = greedy_time, random = random_time)
  )
}

grids <- lapply(productions, compute_grid)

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
    tolerance = tolerance,
    alphas = alphas,
    betas = betas,
    iter_max = iter_max
  ),
  grids = grids
)
saveRDS(maxima, out_file, compress = "xz")

for (name in names(grids)) {
  grid <- grids[[name]]
  cat(sprintf(
    "%s: greedy %.0f s, random starts %.0f s; missed by the random starts: %d (better: %d)\n",
    name, grid$time[["greedy"]], grid$time[["random"]], grid$random_lower,
    grid$random_higher
  ))
}
cat("saved", out_file, "(", file.size(out_file), "bytes )\n")
