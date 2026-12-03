## Global maximum search of grid_blvim(): independent multistart ascents
## compared with the greedy search (search = "greedy") and some of its
## variants, on the three 30 x 30 grids of vignette("grid"): the French cities
## with log population and population as production (bipartite) and the
## European cities of eurodist (non bipartite).
##
## The reference potential of a model is the best one found by all the
## methods: "suboptimal" counts the models whose potential is below it (relative
## tolerance 1e-6). The jobs (problem x method) run in parallel, so the
## timings are only indicative.
##
## Run from the package root: Rscript benchmarks/greedy-search.R
devtools::load_all(quiet = TRUE)
results_dir <- file.path("benchmarks", "results")
dir.create(results_dir, showWarnings = FALSE)

frcosts <- french_cities_distances[1:20, 102:121] / 1000
fr_production <- french_cities$population[1:20]
problems <- list(
  fr_log = list(
    costs = frcosts, X = log(fr_production), bipartite = TRUE,
    betas = 1 / seq(5, 200, length.out = 30), iter_max = 40000
  ),
  fr_direct = list(
    costs = frcosts, X = fr_production, bipartite = TRUE,
    betas = 1 / seq(5, 200, length.out = 30), iter_max = 40000
  ),
  euro = list(
    costs = as.matrix(eurodist), X = rep(1, 21), bipartite = FALSE,
    betas = 1 / seq(50, 750, length.out = 30), iter_max = 4000
  )
)
alphas <- seq(1.05, 1.75, length.out = 30)

## Z = NULL: the greedy search builds its own starting points
methods <- list(
  independent_100 = list(
    Z = 100, search = "independent", shared_start = TRUE
  ),
  greedy = list(search = "greedy"),
  greedy_no_neighbours = list(
    search = "greedy",
    greedy_control = blvim_greedy_control(neighbours = FALSE)
  ),
  greedy_no_limit_no_neighbours = list(
    search = "greedy",
    greedy_control = blvim_greedy_control(max_trials = 1000, neighbours = FALSE)
  )
)

jobs <- expand.grid(
  problem = names(problems), method = names(methods),
  stringsAsFactors = FALSE
)
n_cores <- min(nrow(jobs), parallel::detectCores())

results <- parallel::mclapply(seq_len(nrow(jobs)), function(k) {
  problem <- problems[[jobs$problem[k]]]
  method <- methods[[jobs$method[k]]]
  set.seed(0)
  Z <- if (is.null(method$Z)) NULL else blvim_initialise(n = method$Z)
  arguments <- c(
    list(problem$costs, problem$X, alphas, problem$betas, Z,
      bipartite = problem$bipartite, iter_max = problem$iter_max
    ),
    method[setdiff(names(method), "Z")]
  )
  start <- Sys.time()
  models <- do.call(grid_blvim, arguments)
  time <- as.numeric(Sys.time() - start, units = "secs")
  data.frame(
    problem = jobs$problem[k], method = jobs$method[k],
    alpha = rep(alphas, length(problem$betas)),
    beta = rep(problem$betas, each = length(alphas)),
    potential = grid_sim_potential(models),
    converged = grid_sim_converged(models),
    n_active = vapply(models, function(s) sum(sim_active(s)), integer(1)),
    ascents = vapply(models, function(s) nrow(sim_logs(s)), integer(1)),
    time = time
  )
}, mc.cores = n_cores)
failed <- vapply(results, inherits, logical(1), "try-error")
if (any(failed)) {
  stop(results[[which(failed)[1]]])
}
results <- do.call(rbind, results)

model <- paste(results$problem, results$alpha, results$beta)
reference <- tapply(results$potential, model, max)[model]
results$gap <- (reference - results$potential) / pmax(1, abs(reference))
results$best_n_active <- tapply(
  seq_len(nrow(results)), model,
  function(i) results$n_active[i][which.max(results$potential[i])]
)[model]

summary <- do.call(rbind, lapply(
  split(results, list(results$problem, results$method), drop = TRUE),
  function(d) {
    missed <- d$gap > 1e-6
    data.frame(
      problem = d$problem[1], method = d$method[1],
      suboptimal = sum(missed),
      same_n_active = sum(missed & d$n_active == d$best_n_active),
      worst_gap = signif(max(d$gap), 3),
      ascents = round(mean(d$ascents), 1),
      not_converged = sum(!d$converged),
      time = round(d$time[1], 1)
    )
  }
))
summary <- summary[
  order(summary$problem, match(summary$method, names(methods))),
]
print(summary, row.names = FALSE, width = 120)

saveRDS(
  list(results = results, summary = summary),
  file.path(results_dir, "greedy-search.rds")
)
