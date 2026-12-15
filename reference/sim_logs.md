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

A data frame of class `blvim_logs` with one row per run (ascent) of the
algorithm and the following columns:

- `run`: index of the run, from 1 to the number of runs;

- `potential`: final value of the potential;

- `iterations`: number of iterations;

- `converged`: whether the run converged;

- `status`: stopping status reported by the algorithm;

- `gap`: final duality gap (see the Convergence section of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md));

- `evaluations`: number of evaluations of the potential (gradient and
  sequential quadratic programming algorithms) or of the flows (Newton
  method, `"linear"` and `"quadratic"`);

- `n_active`: number of active destinations of the final configuration;

- `configuration`: identifier of the final configuration (see details);

- `selected`: whether the run is the one returned by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).

With `search = "local"` in
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
and for the models computed by the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
three additional columns describe the moves of the search:

- `move`: the kind of move that gave the starting point of the run
  (`"start"` for a starting point given by `Z`, `"large beta"`,
  `"warm start"`, `"kill"`, `"activate"`, `"swap"`, `"random"`,
  `"perturbation"` or `"neighbour"`, see the Local search section of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and the Greedy search section of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md));

- `destinations`: the destinations concerned by the move, as a character
  string (for instance `"2 -> 12"` for a swap of the active destination
  2 and the inactive destination 12, `"-3 -7 +12"` for a perturbation
  that removes the active destinations 3 and 7 and adds the inactive
  destination 12), the number of active destinations of the starting
  point for `"random"`, `NA` for the other moves;

- `accepted`: whether the move was accepted, i.e. whether the run
  improved the potential of the search and became its current maximum.

The data frame has a `production` attribute, the total production of the
model \\\sum_iX_i\\, with which
[`summary.blvim_logs()`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_logs.md)
gives the gaps of the potentials per unit of production (see
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)).

## Details

Without local or greedy search, the rows are in the same order as the
starting points supplied to
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
With `search = "local"`, they give the runs of the starting points, in
their order, followed by those of the local search, in the order in
which they were computed; for a model of the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
they give all its ascents, in the order in which they were computed. Run
summaries are retained independently of the value of `keep_runs`.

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
[`autoplot.blvim_logs()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.blvim_logs.md),
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)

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
#> 1   1 -13.42567         40      TRUE converged 1.376905e-06          52
#> 2   2 -13.61889         17      TRUE converged 8.254821e-06          23
#> 3   3 -15.13754         31      TRUE converged 3.850705e-06          41
#> 4   4 -13.42744         18      TRUE converged 5.945082e-06          24
#> 5   5 -13.63243         16      TRUE converged 1.284085e-05          22
#> 6   6 -13.43340         26      TRUE converged 5.025100e-06          35
#>   n_active configuration selected
#> 1       13             1     TRUE
#> 2       12             6    FALSE
#> 3       12            14    FALSE
#> 4       13             2    FALSE
#> 5       12             9    FALSE
#> 6       13             4    FALSE

# The run returned by blvim()
logs[logs$selected, ]
#>   run potential iterations converged    status          gap evaluations
#> 1   1 -13.42567         40      TRUE converged 1.376905e-06          52
#>   n_active configuration selected
#> 1       13             1     TRUE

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
#>   run potential iterations converged    status          gap evaluations
#> 1   1 -13.42567         40      TRUE converged 1.376905e-06          52
#>   n_active configuration selected
#> 1       13             1     TRUE
```
