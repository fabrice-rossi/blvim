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
#>   origin_idx destination_idx 0%         25%        50%        75%      100%
#> 1          1               1  0 0.797668780 0.86872629 0.94819111 0.9913666
#> 2          2               1  0 0.002479206 0.01887631 0.04970578 0.1306233
#> 3          3               1  0 0.048837766 0.26093971 0.31257805 0.3955426
#> 4          4               1  0 0.012444467 0.11631098 0.19166966 0.3243454
#> 5          5               1  0 0.002804253 0.02301763 0.05739373 0.1327193
#> 6          6               1  0 0.089750278 0.76487414 0.89836467 0.9751939
head(quantile(all_flows, flows = "destination"))
#>   destination_idx 0%      25%      50%       75%      100%
#> 1               1  0 1.322916 4.171810 4.8512063 4.9076373
#> 2               2  0 1.485233 4.323326 5.1276152 5.5624010
#> 3               3  0 0.000000 0.000000 0.0000000 0.9023743
#> 4               4  0 0.000000 0.000000 0.0000000 0.9637368
#> 5               5  0 0.000000 0.000000 0.0000000 0.8184987
#> 6               6  0 0.000000 0.000000 0.8579653 0.9752023
head(quantile(all_flows,
  flows = "attractiveness",
  probs = c(0.1, 0.3, 0.6, 0.9)
))
#>   destination_idx      10%      30%      60%       90%
#> 1               1 1.094796 1.483198 4.329391 4.8769789
#> 2               2 0.000000 1.570971 4.749798 5.1545380
#> 3               3 0.000000 0.000000 0.000000 0.6943749
#> 4               4 0.000000 0.000000 0.000000 0.9238275
#> 5               5 0.000000 0.000000 0.000000 0.3600402
#> 6               6 0.000000 0.000000 0.000000 0.9542354
```
