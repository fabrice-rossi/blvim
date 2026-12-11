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
#> 1          1               1 0.7243831631 0.817284005 0.91427350 0.97183142
#> 2          2               1 0.0005270361 0.004081834 0.01910186 0.09448834
#> 3          3               1 0.0259905391 0.110687311 0.30364661 0.34714228
#> 4          4               1 0.0046385975 0.026056416 0.08791510 0.25460845
#> 5          5               1 0.0007134489 0.003163474 0.02329149 0.10351803
#> 6          6               1 0.0527184787 0.223342458 0.76483565 0.89836324
#>   100%
#> 1    1
#> 2    1
#> 3    1
#> 4    1
#> 5    1
#> 6    1
head(quantile(all_flows, flows = "destination"))
#>   destination_idx       0%      25%      50%       75%       100%
#> 1               1 1.064013 1.964557 4.104370 4.8625979 10.0000000
#> 2               2 0.000000 1.556657 3.972801 5.0923702  5.5627564
#> 3               3 0.000000 0.000000 0.000000 0.0000000  0.9023743
#> 4               4 0.000000 0.000000 0.000000 0.9126152  1.9903233
#> 5               5 0.000000 0.000000 0.000000 0.0000000  0.8184982
#> 6               6 0.000000 0.000000 0.000000 0.7397207  0.9752022
head(quantile(all_flows,
  flows = "attractiveness",
  probs = c(0.1, 0.3, 0.6, 0.9)
))
#>   destination_idx      10%      30%      60%      90%
#> 1               1 1.149833 2.447289 4.503379 4.923938
#> 2               2 0.000000 3.228005 4.368018 5.139331
#> 3               3 0.000000 0.000000 0.000000 0.689130
#> 4               4 0.000000 0.000000 0.000000 1.338021
#> 5               5 0.000000 0.000000 0.000000 0.000000
#> 6               6 0.000000 0.000000 0.000000 0.954236
```
