## Global maximum search of grid_blvim(): independent multistart ascents
## compared with the greedy search (search = "greedy") and its variants
## (first or best improvement, max_trials, random restarts, without neighbour
## restarts), on three 30 x 30 grids: the French cities with log population
## and population as production (bipartite), of the case study "Bipartite
## flows between French cities" of the website
## (vignettes/articles/french-cities.Rmd), and the European cities of
## eurodist (non bipartite), of the case study "Road distances between
## European cities" of the website (vignettes/articles/european-cities.Rmd).
##
## The reference potential of a model is the best one found by all the
## methods: "suboptimal" counts the models whose potential is below it
## (relative tolerance 1e-6). The jobs (problem x method) run in parallel, so
## the timings are only indicative. The methods, the runner and the summary
## are in greedy-search-common.R.
##
## Run from the package root: Rscript benchmarks/greedy-search.R
devtools::load_all(quiet = TRUE)
source(file.path("benchmarks", "greedy-search-common.R"))
results_dir <- file.path("benchmarks", "results")
dir.create(results_dir, showWarnings = FALSE)

frcosts <- french_cities_distances[1:20, 102:121] / 1000
fr_production <- french_cities$population[1:20]
alphas <- seq(1.05, 1.75, length.out = 30)
problems <- list(
  fr_log = list(
    costs = frcosts, X = log(fr_production), bipartite = TRUE,
    alphas = alphas, betas = 1 / seq(5, 200, length.out = 30),
    iter_max = 40000
  ),
  fr_direct = list(
    costs = frcosts, X = fr_production, bipartite = TRUE,
    alphas = alphas, betas = 1 / seq(5, 200, length.out = 30),
    iter_max = 40000
  ),
  euro = list(
    costs = as.matrix(eurodist), X = rep(1, 21), bipartite = FALSE,
    alphas = alphas, betas = 1 / seq(50, 750, length.out = 30),
    iter_max = 4000
  )
)

methods <- greedy_benchmark_methods()
results <- run_greedy_benchmark(problems, methods)
summary <- summarise_greedy_benchmark(results, methods)
print(summary, row.names = FALSE, width = 150)

saveRDS(
  list(results = results, summary = summary),
  file.path(results_dir, "greedy-search.rds")
)
