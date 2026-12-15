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
  with_variables = FALSE,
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

  relative cut-off limit for inclusion of a destination in the
  position-based data frame (default: 0.01), see details. The default
  value removes the negligible components.

- with_variables:

  specifies whether the extracted data frame includes the variables of
  the destinations when `type = "eigenvector"` (`FALSE` by default)

- ...:

  not used, must be empty (an error is raised otherwise, e.g. for a
  misspelled argument name)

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
column, after `destination_idx` (the index of the destination) and
before `name` (if `with_names` is `TRUE`), the coordinates of the
destinations coming first when `with_positions` is `TRUE`. When
`with_positions` is `TRUE`, the destinations whose component is smaller
than `cut_off` times the largest component in absolute value are
excluded: as the scale of an eigenvector is arbitrary, `cut_off` is
relative, as for
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md).
When `with_variables` is `TRUE`, the variables of the destinations (see
[`destination_variables()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md))
are added as the last columns, prefixed by `destination_`, as in
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md).

## See also

[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`autoplot.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md),
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md),
and
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
for an overview of the graphical representations of the package and of
the data behind them

## Examples

``` r
positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
locations <- list(names = french_cities$name[1:15], positions = positions)
model <- blvim(distances, rep(1, 15), 1.5, 1 / 50, rep(1, 15),
  origin_data = locations, destination_data = locations,
  bipartite = FALSE
)
stability <- sim_stability(model)
ggplot2::fortify(stability)
#>    rank       rate            kind
#> 1     1 -0.4346903      eigenvalue
#> 2     2 -0.6300409      eigenvalue
#> 3     3 -0.6395746      eigenvalue
#> 4     4 -0.7984520      eigenvalue
#> 5     5 -0.8480085      eigenvalue
#> 6     6 -0.9202801      eigenvalue
#> 7     7 -0.9399667      eigenvalue
#> 8     8 -0.9767000      eigenvalue
#> 9     9 -0.9864179      eigenvalue
#> 10   10 -0.9890369      eigenvalue
#> 11   11 -0.9966107      eigenvalue
#> 12   12 -0.9991713      eigenvalue
#> 13   13 -1.0000000 transverse rate
#> 14   14 -1.0000000 transverse rate
ggplot2::fortify(stability, type = "eigenvector", with_names = TRUE)
#>    destination_idx     component          name
#> 1                1 -4.911536e-04         Paris
#> 2                2 -1.725908e-06     Marseille
#> 3                3  0.000000e+00          Lyon
#> 4                4 -8.034789e-05      Toulouse
#> 5                5  2.936012e-07          Nice
#> 6                6 -7.024686e-01        Nantes
#> 7                7  3.985607e-06   Montpellier
#> 8                8 -4.332974e-07    Strasbourg
#> 9                9  2.818679e-03      Bordeaux
#> 10              10  1.127957e-04         Lille
#> 11              11  7.116138e-01        Rennes
#> 12              12  0.000000e+00        Toulon
#> 13              13  1.240603e-04         Reims
#> 14              14  5.090269e-06 Saint-Étienne
#> 15              15 -1.163651e-02      Le Havre
ggplot2::fortify(stability, type = "eigenvector", with_positions = TRUE)
#>   longitude latitude destination_idx   component
#> 1   -1.5543  47.2184               6 -0.70246858
#> 2   -1.6801  48.1116              11  0.71161384
#> 3    0.1078  49.4943              15 -0.01163651
```
