# Turn the stability analysis of an equilibrium into a data frame

This function extracts from the stability analysis of an equilibrium
computed by
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
data frames that can be used to produce graphical representations.
[`autoplot.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md)
leverages this function to produce its graphical representations.

## Usage

``` r
# S3 method for class 'sim_stability'
fortify(
  model,
  data,
  type = c("spectrum", "eigenvector"),
  which = 1,
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 0.01,
  ...
)
```

## Arguments

- model:

  the stability analysis of an equilibrium, an object of class
  `sim_stability` produced by
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)

- data:

  not used

- type:

  `"spectrum"` (default) or `"eigenvector"`, see details

- which:

  the rank of the eigenvector extracted when `type = "eigenvector"`
  (default: 1, the slowest direction)

- with_names:

  specifies whether the extracted data frame includes destination names
  when `type = "eigenvector"` (`FALSE` by default)

- with_positions:

  specifies whether the extracted data frame is based on destination
  positions when `type = "eigenvector"` (`FALSE` by default)

- cut_off:

  cut-off limit for inclusion of a destination in the position-based
  data frame (default: 0.01). As the eigenvectors have a unit Euclidean
  norm, the default value removes the negligible components.

- ...:

  additional parameters, not used currently

## Value

a data frame, see details

## Details

With `type = "spectrum"` (default value), the data frame has one row per
rate of the linear dynamics around the equilibrium, in decreasing order,
and three columns:

- `rank`: the rank of the rate, from 1 for the largest one (the
  stability margin)

- `rate`: the value of the rate

- `kind`: a factor identifying eigenvalues (`"eigenvalue"`, for the
  active destinations) and transverse rates (`"transverse rate"`, for
  the inactive destinations)

With `type = "eigenvector"`, the data frame contains the components of
the eigenvector of rank `which` (the slowest direction of return to the
equilibrium for `which = 1`), with one row per destination, in the same
format as for
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)
with `flows = "attractiveness"`: the components are in the `component`
column. When `with_positions` is `TRUE`, the destinations whose
component is smaller than `cut_off` in absolute value are excluded.

## See also

[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`autoplot.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md),
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md)

## Examples

``` r
positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
locations <- list(names = french_cities$name[1:15], positions = positions)
model <- blvim(distances, rep(1, 15), 1.5, 1 / 50, rep(1, 15),
  origin_data = locations, destination_data = locations,
  bipartite = FALSE
)
stability <- sim_stability(model)
ggplot2::fortify(stability)
#>    rank       rate            kind
#> 1     1 -0.4346899      eigenvalue
#> 2     2 -0.6300408      eigenvalue
#> 3     3 -0.6395749      eigenvalue
#> 4     4 -0.7984522      eigenvalue
#> 5     5 -0.8480084      eigenvalue
#> 6     6 -0.9202801      eigenvalue
#> 7     7 -0.9399668      eigenvalue
#> 8     8 -0.9767000      eigenvalue
#> 9     9 -0.9864179      eigenvalue
#> 10   10 -0.9890369      eigenvalue
#> 11   11 -0.9966107      eigenvalue
#> 12   12 -0.9991713      eigenvalue
#> 13   13 -1.0000000 transverse rate
#> 14   14 -1.0000000 transverse rate
ggplot2::fortify(stability, type = "eigenvector", with_names = TRUE)
#>               destination     component          name
#> Paris                   1 -4.911542e-04         Paris
#> Marseille               2 -1.725885e-06     Marseille
#> Lyon                    3  0.000000e+00          Lyon
#> Toulouse                4 -8.034759e-05      Toulouse
#> Nice                    5  2.935973e-07          Nice
#> Nantes                  6 -7.024686e-01        Nantes
#> Montpellier             7  3.985570e-06   Montpellier
#> Strasbourg              8 -4.332975e-07    Strasbourg
#> Bordeaux                9  2.818678e-03      Bordeaux
#> Lille                  10  1.127957e-04         Lille
#> Rennes                 11  7.116138e-01        Rennes
#> Toulon                 12  0.000000e+00        Toulon
#> Reims                  13  1.240605e-04         Reims
#> Saint-Étienne          14  5.090274e-06 Saint-Étienne
#> Le Havre               15 -1.163650e-02      Le Havre
ggplot2::fortify(stability, type = "eigenvector", with_positions = TRUE)
#>    th_longitude th_latitude  component
#> 6       -1.5543     47.2184 -0.7024686
#> 11      -1.6801     48.1116  0.7116138
#> 15       0.1078     49.4943 -0.0116365
```
