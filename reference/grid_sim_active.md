# Identify the active destinations of a collection of spatial interaction models

The function identifies the active destinations of each spatial
interaction model of its `sim_list` parameter (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md))
and returns them in a logical matrix in which each row corresponds to a
model and each column to a destination location.

## Usage

``` r
grid_sim_active(sim, active_tolerance = NULL, ...)
```

## Arguments

- sim:

  a collection of spatial interaction models, an object of class
  `sim_list`

- active_tolerance:

  `NULL` (default) or a positive number: threshold on the rescaled
  attractivenesses above which a destination is considered active.
  `NULL` uses the tolerance of the model (see the Tolerance of the
  active destinations section)

- ...:

  additional parameters for the
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
  function

## Value

a logical matrix of activity statuses at the destination locations, with
one row per model

## Details

Note that
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
is generic and can be applied directly to `sim_list` objects. The
current function is provided to be explicit in R code about what is a
single model and what is a collection of models (using function names
that start with `"grid_"`).

## See also

[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md),
[`grid_attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/grid_attractiveness.md),
[`grid_diversity()`](https://fabrice-rossi.github.io/blvim/reference/grid_diversity.md)
and
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- log(french_cities$population[1:15])
attractiveness <- rep(1, 15)
all_flows <- grid_blvim(
  distances, production, c(1.1, 1.25, 1.5),
  c(1, 2, 3, 4) / 500, attractiveness,
  bipartite = FALSE
)
g_active <- grid_sim_active(all_flows)
## should be 12 rows (3 times 4 parameter pairs) and 15 columns (15
## destination locations)
dim(g_active)
#> [1] 12 15
## number of active destinations of each model
rowSums(g_active)
#>  [1] 1 1 1 2 1 1 2 2 1 9 2 2
```
