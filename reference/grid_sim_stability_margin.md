# Compute the stability margins of a collection of spatial interaction models

The function reports the stability margin of each spatial interaction
model of its `sim_list` parameter (see
[`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md)):
a negative value means that the equilibrium is stable.

## Usage

``` r
grid_sim_stability_margin(sim, ...)
```

## Arguments

- sim:

  a collection of spatial interaction models, an object of class
  `sim_list`

- ...:

  additional parameters passed to
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)

## Value

a numeric vector of stability margins, one per spatial interaction model
(`NA` for models without a stability analysis)

## Details

Note that
[`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md)
is generic and can be applied directly to `sim_list` objects. The
current function is provided to be explicit in R code about what is a
single model and what is a collection of models (using function names
that start with `"grid_"`).

## See also

[`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md),
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- rep(1, 10)
all_flows <- grid_blvim(
  distances, production, c(1.1, 1.25, 1.5),
  c(1, 2, 3, 4) / 500, attractiveness,
  bipartite = FALSE
)
grid_sim_stability_margin(all_flows)
#>  [1] -0.1423904 -1.0000000 -1.0000000 -0.4847188 -0.4143689 -0.2896109
#>  [7] -0.1193477 -0.1170754 -0.5591019 -0.1022273 -0.2546323 -0.1355631
```
