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
| `greedy-search.R` | Global maximum search of `grid_blvim()` on the grids of `vignette("grid")`: 100 independent random starts compared with the greedy search (`search = "greedy"`), without neighbour restarts and without limit on the number of moves |
