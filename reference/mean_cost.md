# Compute the mean cost of the trips of a spatial interaction model

The mean cost of the trips of a spatial interaction model is the average
of the costs weighted by the flows,

## Usage

``` r
mean_cost(sim, ...)

# S3 method for class 'sim'
mean_cost(sim, ...)

# S3 method for class 'sim_list'
mean_cost(sim, ...)
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`) or a
  collection of spatial interaction models (an object of class
  `sim_list`)

- ...:

  additional parameters (not used)

## Value

the mean cost of the trips of the model. In the case of a `sim_list`,
the function returns a numeric vector with one value per spatial
interaction model.

## Details

\$\$ \bar{c}=\frac{\sum\_{i=1}^{n}\sum\_{j=1}^{p}Y\_{ij}c\_{ij}}
{\sum\_{i=1}^{n}\sum\_{j=1}^{p}Y\_{ij}}, \$\$

where \\Y\_{ij}\\ is the flow from origin \\i\\ to destination \\j\\
(see
[`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md))
and \\c\_{ij}\\ the corresponding cost (see
[`costs()`](https://fabrice-rossi.github.io/blvim/reference/costs.md)):
with travel times as costs, the mean duration of a trip. It summarises
the spatial extent of the exchanges, as
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)
summarises the concentration of the activity, and is a natural statistic
to compare to observed data (see
[`calibrate_beta()`](https://fabrice-rossi.github.io/blvim/reference/calibrate_beta.md)).
The flows between locations that cannot reach each other (infinite
costs) are zero and do not contribute to the mean. The function applies
also to a collection of spatial interaction models (a `sim_list`), and
the mean costs of the models of a `sim_df` are given in its `mean_cost`
column (see
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)).

## See also

[`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md),
[`costs()`](https://fabrice-rossi.github.io/blvim/reference/costs.md),
[`grid_mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/grid_mean_cost.md),
[`calibrate_beta()`](https://fabrice-rossi.github.io/blvim/reference/calibrate_beta.md),
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- log(french_cities$population[1:15])
attractiveness <- log(french_cities$area[1:15])
model <- static_blvim(distances, production, 1.5, 1 / 100, attractiveness,
  bipartite = FALSE
)
mean_cost(model)
#> [1] 57.71884
## longer trips with a larger cost scale
mean_cost(static_blvim(distances, production, 1.5, 1 / 200, attractiveness,
  bipartite = FALSE
))
#> [1] 186.2323
```
