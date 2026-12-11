# Extract spatial interaction models produced by individual runs

Extracts the spatial interaction model objects produced by the
individual algorithm runs performed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).

## Usage

``` r
sim_runs(
  sim,
  unique = FALSE,
  configuration_tolerance = NULL,
  active_tolerance = NULL
)
```

## Arguments

- sim:

  A spatial interaction model object produced by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  i.e. an object of class `sim` and `sim_blvim`

- unique:

  A logical scalar. If `TRUE`, only one model is returned for each
  distinct final configuration, the one with the largest potential (see
  details).

- configuration_tolerance:

  `NULL` or a positive number: largest difference between the rescaled
  attractivenesses of two runs that reach the same final configuration
  (see details). The default `NULL` uses the value chosen by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  the square root of its `precision`.

- active_tolerance:

  `NULL` or a positive number: threshold on the rescaled
  attractivenesses above which a destination is active (see details).
  The default `NULL` uses \\10^{-5}\\.

## Value

A `sim_list` containing the available spatial interaction models
produced by the algorithm runs.

For a single run, a one-element `sim_list` containing `sim` is returned.
For multiple runs retained with `keep_runs = TRUE`, the models are
returned in the same order as the starting points supplied to
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
when `unique` is `FALSE`, and in the order of the final configurations
when `unique` is `TRUE`.

When multiple runs were performed with `keep_runs = FALSE`, only the
model associated with the largest final potential was retained: the
function returns `NULL` when `unique` is `FALSE` and throws an error
when `unique` is `TRUE`.

## Details

See
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
for details on how the `Z` and `keep_runs` arguments determine the
number of runs and whether the resulting spatial interaction models are
retained.

With `unique = TRUE`, the runs are grouped by final configuration as in
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
using `configuration_tolerance` and `active_tolerance`. The `k`-th
element of the result is the best run of configuration `k`: the first
element is the model returned by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
and the potentials are decreasing. The tolerances are not used when
`unique` is `FALSE`.

The location data of the returned models (names, positions and variables
of the origin and destination locations) are those of `sim`, including
modifications made after the call to
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
for instance with
[`destination_positions<-()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)
or
[`location_names<-()`](https://fabrice-rossi.github.io/blvim/reference/location_names.md).

Use
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
to extract the summary information recorded for multiple runs.

## See also

[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
for computing equilibrium spatial interaction models,
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
for summaries of the individual runs, and
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)
for collections of spatial interaction models.

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])
attractiveness <- attractiveness / sum(attractiveness) * sum(production)

# A single run produces a one-element sim_list
single <- blvim(
  distances,
  production,
  1.5,
  1 / 250,
  attractiveness
)
length(sim_runs(single))
#> [1] 1

# Multiple runs, with all spatial interaction models retained
starts <- rbind(
  attractiveness,
  rev(attractiveness)
)

multiple <- blvim(
  distances,
  production,
  1.5,
  1 / 250,
  starts,
  keep_runs = TRUE
)

runs <- sim_runs(multiple)
length(runs)
#> [1] 2

# One model per distinct final configuration
set.seed(1)
many <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 10),
  bipartite = FALSE, keep_runs = TRUE
)
distinct <- sim_runs(many, unique = TRUE)
length(distinct)
#> [1] 5
grid_sim_potential(distinct)
#> [1]  -9.882603 -11.436721 -11.446650 -12.269134 -13.780108
```
