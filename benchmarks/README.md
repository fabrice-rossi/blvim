# Benchmarks

Numerical experiments and timings of the development code.

Each script loads the development code with `devtools::load_all()`. Run it
from the package root:

```sh
Rscript benchmarks/<name>.R
```

The scripts are seeded. They print a summary and save their raw results in
`benchmarks/results/<name>.rds`, which is not tracked by git.

| Script | Content |
|--------|---------|
| `greedy-search.R` | Global maximum search of `grid_blvim()` on the grids of the French cities and European cities case studies of the website (`vignettes/articles/french-cities.Rmd`, `vignettes/articles/european-cities.Rmd`): 100 independent random starts compared with the greedy search (`search = "greedy"`) and its variants: first or best improvement, `max_trials` 20 or 60, with or without random restarts, without neighbour restarts |

Shared code (not run directly): `greedy-search-common.R` defines the methods,
the parallel runner and the summary of `greedy-search.R`. It can be sourced
(after `devtools::load_all()`) by benchmarks of the greedy search on other
data, such as local data that cannot be redistributed.
