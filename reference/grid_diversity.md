# Compute diversities for a collection of spatial interaction models

The function computes for each spatial interaction model of its
`sim_list` parameter the
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)
of the corresponding destination activities (destination flows or
attractivenesses) and returns the values as a vector. The type of
diversity and the associated parameters are identical for all models.

## Usage

``` r
grid_diversity(
  sim,
  definition = c("shannon", "renyi", "ND", "RW"),
  order = 1L,
  activity = c("destination", "attractiveness"),
  ...
)
```

## Arguments

- sim:

  a collection of spatial interaction models, an object of class
  `sim_list`

- definition:

  diversity definition `"shannon"` (default), `"renyi"` (see details) or
  a definition supported by
  [`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)

- order:

  order of the Rényi entropy, used only when `definition="renyi"`

- activity:

  specifies whether the diversity is computed based on the destination
  flows (for `activity="destination"`, the default case) or on the
  attractivenesses (for `activity="attractiveness"`).

- ...:

  additional parameters

## Value

a vector of diversities, one per spatial interaction model

## Details

See
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)
for the definition of the diversities. Note that
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)
is generic and can be applied directly to `sim_list` objects. The
current function is provided to be explicit in R code about what is a
single model and what is a collection of models (using function names
that start with `"grid_"`).

## See also

[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md),
[`grid_is_terminal()`](https://fabrice-rossi.github.io/blvim/reference/grid_is_terminal.md)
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
  epsilon = 0.1,
  bipartite = FALSE
)
diversities <- grid_diversity(all_flows)
diversities ## should be a length 12 vector
#>  [1] 1.000000 1.000000 1.000000 1.976166 1.968975 1.945846 5.028013 1.985608
#>  [9] 1.981745 6.907065 5.460124 2.518098
grid_diversity(all_flows, "renyi", 3)
#>  [1] 1.000000 1.000000 1.000000 1.931989 1.912746 1.854405 3.636520 1.958125
#>  [9] 1.947308 4.905166 4.077709 2.278129
```
