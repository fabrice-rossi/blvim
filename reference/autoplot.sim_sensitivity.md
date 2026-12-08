# Create a complete ggplot for the sensitivity of an equilibrium

This function graphically represents the derivatives of the
attractivenesses at equilibrium with respect to the parameters
\\\alpha\\ and \\\beta\\, as computed by
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md),
with one panel per parameter selected by `parameter` (both by default).
It is based on the data frame representation produced by
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md).

## Usage

``` r
# S3 method for class 'sim_sensitivity'
autoplot(
  object,
  parameter = c("alpha", "beta"),
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 0.01,
  adjust_limits = FALSE,
  with_labels = FALSE,
  ...
)
```

## Arguments

- object:

  the derivatives of the attractivenesses at equilibrium, an object of
  class `sim_sensitivity` produced by
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)

- parameter:

  the parameters with respect to which the derivatives are displayed:
  `"alpha"`, `"beta"` or both (default)

- with_names:

  specifies whether the graphical representation includes destination
  names (`FALSE` by default)

- with_positions:

  specifies whether the graphical representation is based on destination
  positions (`FALSE` by default)

- cut_off:

  relative cut-off limit for inclusion of a destination in the
  position-based representation (default: 0.01), see details

- adjust_limits:

  if `FALSE` (default value), the limits of the position-based graph are
  not adjusted after removing graphical primitives. This eases
  comparison between graphical representations with different cut-off
  values. If `TRUE`, limits are adjusted to the data using the standard
  ggplot2 behaviour.

- with_labels:

  if `FALSE` (default value) names are displayed using plain text. If
  `TRUE`, names are shown using labels.

- ...:

  additional parameters (not used currently)

## Value

a ggplot object

## Details

If `with_positions` is `FALSE` (default value), the derivatives are
displayed with horizontal bar plots (one bar per destination, from top
to bottom in the order of the destinations), side by side with their own
horizontal scales, as the two derivatives can have very different orders
of magnitude. When `with_names` is `TRUE`, the destination names are
used to label the vertical axis.

If `with_positions` is `TRUE`, the two panels are maps, side by side.
The function draws a disk at the position of each destination (see
[`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)),
whose colour is the sign of the derivative: positive derivatives
correspond to destinations whose attractiveness increases with the
parameter. The area of the disks is proportional to the absolute value
of the derivative relative to the largest absolute value for the same
parameter, in order to compare the two panels. Only destinations whose
relative derivative is above `cut_off` are included. When `with_names`
is `TRUE`, the names of those destinations are added as in
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md).

## See also

[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md),
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md),
[`autoplot.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md),
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)

## Examples

``` r
positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
attractiveness <- rep(1, 15)
locations <- list(names = french_cities$name[1:15], positions = positions)
model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
  origin_data = locations, destination_data = locations,
  bipartite = FALSE
)
sensitivity <- sim_sensitivity(model)
ggplot2::autoplot(sensitivity, with_names = TRUE)

ggplot2::autoplot(sensitivity, with_positions = TRUE, with_names = TRUE) +
  ggplot2::coord_sf(crs = "epsg:4326")

## a single parameter
ggplot2::autoplot(sensitivity, "beta",
  with_positions = TRUE, with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")
```
