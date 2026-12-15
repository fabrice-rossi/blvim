# Create a complete ggplot for the sensitivity of an equilibrium

This function graphically represents the derivatives (or the
elasticities) of the attractivenesses at equilibrium with respect to the
parameters \\\alpha\\ and \\\beta\\ (or the cost parameter chosen in
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)),
with one panel per parameter selected by `parameter` (both by default).
It is based on the data frame representation produced by
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md).

## Usage

``` r
# S3 method for class 'sim_sensitivity'
autoplot(
  object,
  parameter = NULL,
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 0.01,
  adjust_limits = FALSE,
  with_labels = FALSE,
  ...,
  disk_alpha = 1,
  disk_size = 6,
  sign_colours = NULL,
  background = NULL
)
```

## Arguments

- object:

  the derivatives of the attractivenesses at equilibrium, an object of
  class `sim_sensitivity` produced by
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)

- parameter:

  the parameters with respect to which the derivatives are displayed:
  `"alpha"`, the cost parameter of `object` (`"beta"`, `"cost_scale"` or
  `"beta/alpha"`, see
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md))
  or both (`NULL`, the default)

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

  not used, must be empty (an error is raised otherwise, e.g. for a
  misspelled argument name)

- disk_alpha:

  transparency of the disks of the position-based representation, a
  value between 0 (transparent) and 1 (opaque, the default)

- disk_size:

  size of the largest disk of the position-based representation, a
  positive number (6 by default), as with the `max_size` parameter of
  [`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html)

- sign_colours:

  colours of the disks of the position-based representation: a character
  vector of two colours named `"+"` (positive derivatives) and `"-"`
  (negative derivatives), e.g. `c("+" = "darkred", "-" = "steelblue")`.
  The default `NULL` gives the colours of the default fill scale of
  ggplot2.

- background:

  a background drawn below all the layers of the maps
  (`with_positions = TRUE`): a ggplot2 layer, such as
  `ggplot2::geom_sf(data = borders)` for the borders of regions (an sf
  object) or
  [`ggplot2::annotation_raster()`](https://ggplot2.tidyverse.org/reference/annotation_raster.html)
  for an image, or a list of layers, drawn in their order. The layers
  keep their own data and do not inherit the aesthetics of the map
  (`inherit.aes = FALSE`); they are repeated in all the panels. `NULL`
  (default) draws no background. A warning is issued when it is given
  for a figure that is not a map. With
  [`ggplot2::geom_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html),
  ggplot2 uses
  [`ggplot2::coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html)
  by default, and a coordinate system added to the plot, e.g.
  `coord_sf(crs = "epsg:4326")`, replaces it. Unless `adjust_limits` is
  `TRUE`, the limits of the map remain those of the locations, whatever
  the extent of the background; otherwise, they include the background
  (the limits of
  [`ggplot2::coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html),
  `xlim` and `ylim`, restrict them).

## Value

a ggplot object

## Details

If `with_positions` is `FALSE` (default value), the derivatives are
displayed with bar plots (one bar per destination, from left to right in
the order of the destinations, as the columns of the flow matrix in
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)),
one above the other with their own vertical scales, as the two
derivatives can have very different orders of magnitude. When
`with_names` is `TRUE`, the destination names are used to label the
horizontal axis, vertically when they would overlap otherwise.

If `with_positions` is `TRUE`, the two panels are maps, side by side.
The function draws a disk at the position of each destination (see
[`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)),
whose colour is the sign of the derivative: positive derivatives
correspond to destinations whose attractiveness increases with the
parameter. As the derivatives with respect to the two parameters have
different units, the area of the disks is proportional to the absolute
value of the derivative divided by the largest absolute value for the
same parameter (the size legend, from 0 to 1): the largest disk of each
panel is the destination most affected by its parameter, and the panels
compare the destinations, not the parameters. The elasticities
(`elasticity = TRUE` in
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md))
have no unit: the area of the disks is proportional to their absolute
value, on the same scale in both panels, which compares the parameters
too. Only destinations whose absolute value is above `cut_off` times the
largest one of the panel are included. When `with_names` is `TRUE`, the
names of those destinations are added as in
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md).
The largest value gives a disk of size `disk_size`, and `disk_alpha`
sets the transparency of the disks. `sign_colours` sets the colours of
the two signs.

## See also

[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md),
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md),
[`autoplot.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md),
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
and
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
for an overview of the graphical representations of the package

## Examples

``` r
positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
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

## elasticities, on a common scale
elasticities <- sim_sensitivity(model,
  cost_parameter = "beta/alpha",
  elasticity = TRUE
)
ggplot2::autoplot(elasticities, with_positions = TRUE, with_names = TRUE) +
  ggplot2::coord_sf(crs = "epsg:4326")
```
