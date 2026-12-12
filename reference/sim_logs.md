# Extract summaries of individual algorithm runs

Extracts the summary information recorded for the individual algorithm
runs performed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).

## Usage

``` r
sim_logs(sim, configuration_tolerance = NULL, active_tolerance = NULL)
```

## Arguments

- sim:

  A spatial interaction model object produced by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  i.e. an object of class `sim` and `sim_blvim`

- configuration_tolerance:

  `NULL` or a positive number: largest difference between the rescaled
  attractivenesses of two runs that reach the same final configuration
  (see details). The default `NULL` uses the value chosen by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  the square root of its `precision`.

- active_tolerance:

  `NULL` or a positive number: threshold on the rescaled
  attractivenesses above which a destination is active (see details).
  The default `NULL` uses the tolerance of the model (see the Tolerance
  of the active destinations section of
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).

## Value

A data frame of class `blvim_logs` with one row per starting point and
the following columns:

- `run`: index of the run, from 1 to the number of starting points;

- `potential`: final value of the potential;

- `iterations`: number of iterations;

- `converged`: whether the run converged;

- `status`: stopping status reported by the algorithm;

- `gap`: final duality gap (see the Convergence section of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md));

- `evaluations`: number of evaluations of the potential (gradient
  algorithms) or of the flows (Newton method, `"linear"` and
  `"quadratic"`);

- `n_active`: number of active destinations of the final configuration;

- `configuration`: identifier of the final configuration (see details);

- `selected`: whether the run is the one returned by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).

## Details

The rows are in the same order as the starting points supplied to
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
Run summaries are retained independently of the value of `keep_runs`.

The final configuration of a run is described by its rescaled
attractivenesses \\U_j = \kappa_j Z_j / \sum_k \kappa_k Z_k\\. A
destination is active when \\U_j\\ is larger than `active_tolerance`
(the tolerance of the model by default, see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).
Two runs reach the same configuration when they have the same active
destinations and their rescaled attractivenesses differ by at most
`configuration_tolerance` (maximum of the absolute differences). By
default, this tolerance is the square root of the `precision` used by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
(\\10^{-3}\\ for the default precision), which leaves a safety margin
with respect to the accuracy of the final configurations, in particular
when the potential is flat around a maximum.

The configurations are numbered by decreasing best potential, so that
configuration 1 is the one of the selected run. They are identified
greedily: the runs are processed by decreasing potential and each run is
compared to the best run of each configuration found so far. With a
large `configuration_tolerance`, the result can therefore depend on the
order of the potentials. The number of runs that reach the best
configuration measures the reliability of the multiple starts: when it
is reached by a single run, more starting points might find a better
one.

The configurations are recomputed by `sim_logs()` from the final
rescaled attractivenesses of the runs, which
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
always retains: changing the tolerances does not require
`keep_runs = TRUE`.

The [`summary()`](https://rdrr.io/r/base/summary.html) and
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
methods of the result (see
[`summary.blvim_logs()`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_logs.md)
and
[`autoplot.blvim_logs()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.blvim_logs.md))
describe and display these summaries.

See
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
for details on how the nature of `Z` determines the number of runs. Use
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
to extract the complete spatial interaction models produced by the runs
when they are available.

## See also

[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md),
[`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md),
[`summary.blvim_logs()`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_logs.md),
[`autoplot.blvim_logs()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.blvim_logs.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000
production <- rep(1, 15)

# Multiple runs from random starting points
set.seed(1)
starts <- blvim_initialise(n = 20)
model <- blvim(distances, production, 1.5, 1 / 50, starts,
  bipartite = FALSE
)
logs <- sim_logs(model)
head(logs)
#>   run potential iterations converged    status          gap evaluations
#> 1   1 -13.42567         37      TRUE converged 1.425190e-05          52
#> 2   2 -13.61889         16      TRUE converged 1.558905e-05          26
#> 3   3 -15.13754         30      TRUE converged 1.210767e-05          43
#> 4   4 -13.42744         16      TRUE converged 3.265720e-06          25
#> 5   5 -13.63243         20      TRUE converged 9.451578e-06          31
#> 6   6 -13.43340         22      TRUE converged 1.257056e-05          34
#>   n_active configuration selected
#> 1       13             1    FALSE
#> 2       12             6    FALSE
#> 3       12            15    FALSE
#> 4       13             2    FALSE
#> 5       12             9    FALSE
#> 6       13             4    FALSE

# The run returned by blvim()
logs[logs$selected, ]
#>   run potential iterations converged    status          gap evaluations
#> 9   9 -13.42567         17      TRUE converged 4.966742e-06          27
#>   n_active configuration selected
#> 9       13             1     TRUE

# Number of runs reaching each final configuration
table(logs$configuration)
#> 
#>  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 
#>  3  1  2  1  1  1  2  1  1  1  1  1  1  1  1  1 

# A single run gives a one-row data frame
single <- blvim(distances, production, 1.5, 1 / 50, rep(1, 15),
  bipartite = FALSE
)
sim_logs(single)
#>   run potential iterations converged    status         gap evaluations n_active
#> 1   1 -13.42567         37      TRUE converged 1.42519e-05          52       13
#>   configuration selected
#> 1             1     TRUE
```
