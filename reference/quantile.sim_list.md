# Compute quantiles of the flows in a collection of spatial interaction models

The function computes the specified quantiles for individual or
aggregated flows in a collection of spatial interaction models.

## Usage

``` r
# S3 method for class 'sim_list'
quantile(
  x,
  flows = c("full", "destination", "attractiveness"),
  probs = seq(0, 1, 0.25),
  normalisation = c("none", "origin", "full"),
  ...
)
```

## Arguments

- x:

  a collection of spatial interaction models, a `sim_list`

- flows:

  `"full"` (default), `"destination"` or `"attractiveness"`, see
  details.

- probs:

  numeric vector of probabilities with values in \\\[0,1\]\\.

- normalisation:

  when `flows="full"`, the flows are either used as is, without
  normalisation (`normalisation="none"`, default case), or normalised
  prior to the calculation of the quantiles, either to sum to one for
  each origin location (`normalisation="origin"`) or to sum to one
  globally (`normalisation="full"`). This is useful for
  [`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md).

- ...:

  additional parameters, not used currently

## Value

a data frame, see details

## Details

The exact behaviour depends on the value of `flows`. In all cases, the
function returns a data frame. The data frame has one column per
quantile, named after the quantile using a percentage-based name, as in
the default
[`stats::quantile()`](https://rdrr.io/r/stats/quantile.html). For a
graphical representation of those quantiles, see
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md).

- if `flows="full"`: this is the default case in which the function
  computes for each pair of origin \\o\\ and destination \\d\\ locations
  the quantiles of the distribution of the flow from \\o\\ to \\d\\ in
  the collection of models (the flows may be normalised before quantile
  calculations, depending on the value of `normalisation`). In addition
  to the quantiles, the data frame has two columns:

  - `origin_idx`: identifies the origin location by its index from 1 to
    the number of origin locations;

  - `destination_idx`: identifies the destination location by its index
    from 1 to the number of destination locations.

- if `flows="destination"`, the function computes quantiles for each
  destination location \\d\\ of the distribution of its incoming flow
  ([`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md))
  in the collection of models. In addition to the quantiles, the data
  frame has one column `destination_idx` that identifies the destination
  location by its index from 1 to the number of destination locations.

- if `flows="attractiveness"`, the function computes quantiles for each
  destination location \\d\\ of the distribution of its attractiveness
  ([`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md))
  in the collection of models. In addition to the quantiles, the data
  frame has one column `destination_idx` that identifies the destination
  location by its index from 1 to the number of destination locations.

## See also

[`fortify.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_list.md),
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md),
[`median.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/median.sim_list.md)

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])
all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.1),
  seq(1, 3, by = 0.5) / 400,
  attractiveness,
  bipartite = FALSE,
  epsilon = 0.1, iter_max = 1000
)
head(quantile(all_flows))
#>   origin_idx destination_idx           0%         25%        50%        75%
#> 1          1               1 0.7243831638 0.797668830 0.86872615 0.94540109
#> 2          2               1 0.0005099338 0.004081837 0.01887632 0.06536964
#> 3          3               1 0.0259905298 0.069696903 0.24311517 0.31257913
#> 4          4               1 0.0047696984 0.013329884 0.10571510 0.19006454
#> 5          5               1 0.0006904004 0.003163474 0.02301763 0.06536962
#> 6          6               1 0.0527184693 0.108028151 0.65988240 0.80559257
#>        100%
#> 1 0.9780682
#> 2 0.1306239
#> 3 0.3955423
#> 4 0.3243451
#> 5 0.1327191
#> 6 0.9497944
head(quantile(all_flows, flows = "destination"))
#>   destination_idx       0%      25%      50%       75%      100%
#> 1               1 1.064013 1.362858 3.537704 4.8416328 4.9076352
#> 2               2 0.000000 1.485233 4.323324 5.1045817 5.5623731
#> 3               3 0.000000 0.000000 0.000000 0.0000000 0.9023744
#> 4               4 0.000000 0.000000 0.000000 0.0000000 0.9637392
#> 5               5 0.000000 0.000000 0.000000 0.0000000 0.8184975
#> 6               6 0.000000 0.000000 0.000000 0.8579655 0.9752022
head(quantile(all_flows,
  flows = "attractiveness",
  probs = c(0.1, 0.3, 0.6, 0.9)
))
#>   destination_idx      10%      30%      60%       90%
#> 1               1 1.149832 2.089831 3.932122 4.8730715
#> 2               2 0.000000 1.570972 4.434150 5.1455099
#> 3               3 0.000000 0.000000 0.000000 0.6943764
#> 4               4 0.000000 0.000000 0.000000 0.9238286
#> 5               5 0.000000 0.000000 0.000000 0.3600399
#> 6               6 0.000000 0.000000 0.000000 0.9542357
```
