# Summary of the runs of a multiple start blvim

Summarises the runs of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
described by
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md):
convergence of the runs, cost of the runs, and distinct final
configurations reached by the runs.

## Usage

``` r
# S3 method for class 'blvim_logs'
summary(object, ...)

# S3 method for class 'summary_blvim_logs'
print(x, ...)
```

## Arguments

- object:

  a data frame of class `blvim_logs` produced by
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)

- ...:

  additional parameters (not used currently)

- x:

  an object of class `summary_blvim_logs` produced by
  `summary.blvim_logs()`

## Value

an object of class `summary_blvim_logs` and `list` with the following
elements:

- `n_runs`: number of runs;

- `n_converged`: number of runs that converged;

- `status`: number of runs for each status reported by the algorithm;

- `iterations`, `evaluations`: minimum, median and maximum number of
  iterations and of evaluations of the runs (`evaluations` is `NULL` for
  algorithms that do not report it);

- `max_gap`: largest final duality gap of the converged runs (`NA` when
  not reported);

- `configurations`: a data frame with one row per final configuration,
  by decreasing potential, with columns `configuration`, `potential`
  (best potential of its runs), `gap_to_best` (gap of this potential to
  the best one per unit of production, see
  [`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md),
  when the logs give the total production, as those of
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  do), `n_active`, `runs` (number of runs reaching it), `share`
  (proportion of the runs) and `converged` (number of converged runs
  reaching it);

- `selected_converged`: whether the selected run converged.

## Details

The final configurations are identified as explained in
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md).
The number of runs that reach the configuration of the selected run (the
best one) measures the reliability of the multiple starts. When this
configuration is reached by a single run, a better one might have been
missed and more starting points are advisable.

## See also

[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
[`autoplot.blvim_logs()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.blvim_logs.md),
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)
to compare the configurations with the best one

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000
production <- rep(1, 15)
set.seed(1)
starts <- blvim_initialise(n = 20)
model <- blvim(distances, production, 1.5, 1 / 50, starts,
  bipartite = FALSE
)
summary(sim_logs(model))
#> 
#> ── Summary of 20 runs of blvim ──
#> 
#> • 20 of 20 runs converged.
#> • Status: converged (20).
#> • Iterations: median 21, range [16, 68].
#> • Evaluations: median 28, range [22, 87].
#> • Largest duality gap of the converged runs: 1.304e-05.
#> 
#> ── Final configurations 
#> 16 distinct configurations. The best one (potential -13.42567, 13 active
#> destinations) was reached by 3 of 20 runs.
#> The second best potential is -13.42744 (difference 0.001761).
#>  configuration potential gap_to_best n_active runs share converged
#>              1  -13.4257 0.000000000       13    3  0.15         3
#>              2  -13.4274 0.000117425       13    1  0.05         1
#>              3  -13.4328 0.000476909       13    2  0.10         2
#>              4  -13.4334 0.000514774       13    1  0.05         1
#>              5  -13.6183 0.012842869       12    1  0.05         1
#> ... and 11 more.
```
