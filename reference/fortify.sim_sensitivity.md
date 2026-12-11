# Turn the sensitivity of an equilibrium into a data frame

This function extracts from the derivatives of the attractivenesses at
equilibrium computed by
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
a data frame that can be used to produce graphical representations.
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md)
leverages this function to produce its graphical representations.

## Usage

``` r
# S3 method for class 'sim_sensitivity'
fortify(
  model,
  data,
  parameter = c("alpha", "beta"),
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 0.01,
  with_variables = FALSE,
  ...
)
```

## Arguments

- model:

  the derivatives of the attractivenesses at equilibrium, an object of
  class `sim_sensitivity` produced by
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)

- data:

  not used

- parameter:

  the parameters with respect to which the derivatives are extracted:
  `"alpha"`, `"beta"` or both (default)

- with_names:

  specifies whether the extracted data frame includes destination names
  (`FALSE` by default)

- with_positions:

  specifies whether the extracted data frame is based on destination
  positions (`FALSE` by default)

- cut_off:

  relative cut-off limit for inclusion of a destination in the
  position-based data frame (default: 0.01), see details

- with_variables:

  specifies whether the extracted data frame includes the variables of
  the destinations (`FALSE` by default)

- ...:

  not used, must be empty (an error is raised otherwise, e.g. for a
  misspelled argument name)

## Value

a data frame, see details

## Details

The data frame is in a long format, with one row per destination and per
parameter selected by `parameter` (both by default). The derivatives are
in the `derivative` column, while the `parameter` column is a factor
identifying the parameter (`"alpha"` or `"beta"`). The other columns are
the ones of
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)
with `flows = "attractiveness"`: `destination_idx` (the index of the
destination) and optionally `name`, preceded by the coordinates of the
destinations when `with_positions` is `TRUE`. When `with_variables` is
`TRUE`, the variables of the destinations (see
[`destination_variables()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md))
are added as the last columns, prefixed by `destination_`, as in
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md).

As the derivatives with respect to the two parameters can have very
different orders of magnitude, `cut_off` is relative: when
`with_positions` is `TRUE`, a destination is excluded for a parameter
when the absolute value of its derivative is smaller than `cut_off`
times the largest absolute value of the derivatives with respect to this
parameter.

## See also

[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md),
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md),
[`fortify.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_stability.md)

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
sensitivity <- sim_sensitivity(model)
ggplot2::fortify(sensitivity, with_names = TRUE)
#>    destination_idx    derivative          name parameter
#> 1                1  1.349305e-03         Paris     alpha
#> 2                2  2.777844e-01     Marseille     alpha
#> 3                3  0.000000e+00          Lyon     alpha
#> 4                4  3.530414e-03      Toulouse     alpha
#> 5                5 -1.196484e-01          Nice     alpha
#> 6                6  1.903734e-03        Nantes     alpha
#> 7                7 -1.671359e-01   Montpellier     alpha
#> 8                8 -8.300914e-05    Strasbourg     alpha
#> 9                9 -1.248406e-04      Bordeaux     alpha
#> 10              10 -1.255935e-04         Lille     alpha
#> 11              11 -1.930443e-03        Rennes     alpha
#> 12              12  0.000000e+00        Toulon     alpha
#> 13              13 -1.124958e-03         Reims     alpha
#> 14              14  5.906819e-03 Saint-Étienne     alpha
#> 15              15 -3.015227e-04      Le Havre     alpha
#> 16               1 -1.515485e+00         Paris      beta
#> 17               2 -2.925271e+01     Marseille      beta
#> 18               3  0.000000e+00          Lyon      beta
#> 19               4 -3.333222e-01      Toulouse      beta
#> 20               5  7.583688e+00          Nice      beta
#> 21               6 -1.784493e-01        Nantes      beta
#> 22               7  2.125073e+01   Montpellier      beta
#> 23               8  2.645888e-02    Strasbourg      beta
#> 24               9  7.793389e-02      Bordeaux      beta
#> 25              10  5.431666e-01         Lille      beta
#> 26              11  2.484328e-02        Rennes      beta
#> 27              12  0.000000e+00        Toulon      beta
#> 28              13  3.666952e-01         Reims      beta
#> 29              14  7.457892e-01 Saint-Étienne      beta
#> 30              15  6.606614e-01      Le Havre      beta
ggplot2::fortify(sensitivity, with_positions = TRUE)
#>    longitude latitude destination_idx    derivative parameter
#> 1     5.3699  43.2966               2   0.277784372     alpha
#> 2     1.4442  43.6046               4   0.003530414     alpha
#> 3     7.2715  43.6960               5  -0.119648406     alpha
#> 4     3.8968  43.5985               7  -0.167135871     alpha
#> 5     4.3873  45.4402              14   0.005906819     alpha
#> 6     2.3525  48.8564               1  -1.515484880      beta
#> 7     5.3699  43.2966               2 -29.252711138      beta
#> 8     1.4442  43.6046               4  -0.333322176      beta
#> 9     7.2715  43.6960               5   7.583687881      beta
#> 10    3.8968  43.5985               7  21.250731197      beta
#> 11    3.0713  50.6305              10   0.543166566      beta
#> 12    4.0315  49.2582              13   0.366695231      beta
#> 13    4.3873  45.4402              14   0.745789168      beta
#> 14    0.1078  49.4943              15   0.660661396      beta
ggplot2::fortify(sensitivity, parameter = "beta", with_positions = TRUE)
#>   longitude latitude destination_idx  derivative parameter
#> 1    2.3525  48.8564               1  -1.5154849      beta
#> 2    5.3699  43.2966               2 -29.2527111      beta
#> 3    1.4442  43.6046               4  -0.3333222      beta
#> 4    7.2715  43.6960               5   7.5836879      beta
#> 5    3.8968  43.5985               7  21.2507312      beta
#> 6    3.0713  50.6305              10   0.5431666      beta
#> 7    4.0315  49.2582              13   0.3666952      beta
#> 8    4.3873  45.4402              14   0.7457892      beta
#> 9    0.1078  49.4943              15   0.6606614      beta
```
