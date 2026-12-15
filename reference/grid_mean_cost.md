# Compute the mean costs of the trips of a collection of spatial interaction models

The function computes for each spatial interaction model of its
`sim_list` parameter the
[`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md)
of its trips and returns the values as a vector.

## Usage

``` r
grid_mean_cost(sim, ...)
```

## Arguments

- sim:

  a collection of spatial interaction models, an object of class
  `sim_list`

- ...:

  additional parameters (not used)

## Value

a vector of mean costs, one per spatial interaction model

## Details

Note that
[`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md)
is generic and can be applied directly to `sim_list` objects. The
current function is provided to be explicit in R code about what is a
single model and what is a collection of models (using function names
that start with `"grid_"`).

## See also

[`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md),
[`grid_diversity()`](https://fabrice-rossi.github.io/blvim/reference/grid_diversity.md)
and
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- log(french_cities$population[1:15])
attractiveness <- log(french_cities$area[1:15])
all_flows <- grid_blvim(
  distances, production, c(1.1, 1.25, 1.5),
  c(1, 2, 3, 4) / 500, attractiveness,
  bipartite = FALSE
)
grid_mean_cost(all_flows) ## should be a length 12 vector
#>  [1] 453.1227 486.9983 486.9983 299.2239 300.1904 303.9294 179.6818 274.6509
#>  [9] 275.3340 117.0652 131.8233 239.6262
```
