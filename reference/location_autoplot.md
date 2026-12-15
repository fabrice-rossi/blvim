# Create a complete ggplot of values attached to the locations

This function graphically represents any value attached to the
destinations or to the origins of a spatial interaction model, for
instance the difference between the incoming flows of two models that
share their locations, the productions of a bipartite model, or a
variable of the locations such as their region. The locations (names and
positions) are taken from the model `sim`.

## Usage

``` r
location_autoplot(
  sim,
  value,
  locations = c("destination", "origin"),
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 100 * .Machine$double.eps^0.5,
  adjust_limits = FALSE,
  with_labels = FALSE,
  disk_alpha = 1,
  disk_size = 6,
  disk_colour = NULL,
  sign_colours = NULL,
  background = NULL
)
```

## Arguments

- sim:

  a spatial interaction model object, which gives the names and the
  positions of the locations

- value:

  a vector with one value per location of `sim`, numeric or categorical,
  evaluated with data masking in the variables of the locations (see
  Details)

- locations:

  the locations to which the values are attached, `"destination"`
  (default) or `"origin"` (the same locations for a non bipartite model)

- with_names:

  specifies whether the graphical representation includes location names
  (`FALSE` by default)

- with_positions:

  specifies whether the graphical representation is a map based on the
  location positions (`FALSE` by default)

- cut_off:

  locations whose absolute value is below `cut_off` are not drawn on the
  map (`with_positions = TRUE`, numeric values only). The cut-off is
  absolute, in the unit of the values. The default value,
  `100 * sqrt(.Machine$double.eps)` (about 1.5e-6), only removes the
  numerical zeros.

- adjust_limits:

  if `FALSE` (default value), the limits of the position-based graph are
  not adjusted after removing graphical primitives. This eases
  comparison between graphical representations with different cut-off
  values. If `TRUE`, limits are adjusted to the data using the standard
  ggplot2 behaviour.

- with_labels:

  if `FALSE` (default value) names are displayed using plain text. If
  `TRUE`, names are shown using labels.

- disk_alpha:

  transparency of the disks of the map (`with_positions = TRUE`), a
  value between 0 (transparent) and 1 (opaque, the default)

- disk_size:

  size of the largest disk of the map (`with_positions = TRUE`), a
  positive number (6 by default), as with the `max_size` parameter of
  [`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html),
  or size of all the disks for categorical values

- disk_colour:

  colour of the disks of the map of non negative numeric values: a
  single colour, `NULL` (default) for the default colour of the theme

- sign_colours:

  colours of the disks of the map of numeric values with negative
  values: a character vector of two colours named `"+"` (non negative
  values) and `"-"` (negative values), e.g.
  `c("+" = "darkred", "-" = "steelblue")`. The default `NULL` gives the
  colours of the default fill scale of ggplot2.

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

`value` is evaluated in the variables of the locations chosen by
`locations` (see
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)),
with data masking as in dplyr: it can be a variable, an expression based
on the variables, or any vector with one value per location, in the
order of the locations of the model. A variable of the locations takes
precedence over an object of the same name in the calling environment:
use `.env$x` to designate the object and `.data$x` the variable.

`value` can be numeric (without missing or infinite values) or
categorical (a factor, a character vector or a logical vector, possibly
with missing values). As with
[`ggplot2::aes()`](https://ggplot2.tidyverse.org/reference/aes.html),
the expression gives the title of the legend (between vertical bars for
signed values) or of the vertical axis of the bar and dot plots: change
it with
[`ggplot2::labs()`](https://ggplot2.tidyverse.org/reference/labs.html),
e.g. `labs(size = "...")` for the disks of numeric values,
`labs(fill = "...")` for categorical values and `labs(y = "...")` for
the bar and dot plots.

If `with_positions` is `FALSE` (default value), numeric values are
displayed with a bar plot (one bar per location), as the `"destination"`
representation of
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
and categorical values with a dot plot (one point per location, at the
level of its value): from left to right in the order of the locations,
as the columns (destinations) or the rows (origins) of the flow matrix.
When `with_names` is `TRUE`, the location names are used to label the
horizontal axis, vertically when they would overlap otherwise.

If `with_positions` is `TRUE`, the function draws a disk at each
location. When all the values are non negative, the area of a disk is
proportional to the value of its location, as in the `"destination"` and
`"attractiveness"` maps of
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md).
When some values are negative, the area of a disk is proportional to the
absolute value of its location and its colour gives the sign of the
value, as in the maps of
[`autoplot.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md).
Only locations whose absolute value is above `cut_off` are drawn. For
categorical values, all the disks have the same size, `disk_size`, and
their colour gives the value; the locations with a missing value are not
drawn. When `with_names` is `TRUE`, the names of the locations are added
to the map (as labels if `with_labels` is `TRUE`, see
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)).
The largest value (in absolute value) gives a disk of size `disk_size`,
and `disk_alpha` sets the transparency of the disks.

The disks of non negative values have the default colour of the theme
(black with the default theme), or the colour `disk_colour`. The colours
of the signs are set by `sign_colours`. The colour of the disks is their
fill: change the colours of the categories with a fill scale, such as
[`ggplot2::scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html).
For categorical values, the default fill scale of ggplot2 applies (or
the palette of the theme): a hue palette for unordered values and
viridis for ordered factors. A palette distinguishable by colour blind
readers is obtained with
`ggplot2::scale_fill_manual(values = grDevices::palette.colors())`, the
Okabe-Ito palette, which has 9 colours. Beyond about 8 categories, the
colours become hard to tell apart whatever the palette.

## See also

[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)
for the incoming flows and the attractivenesses,
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md),
[`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md),
[`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md),
[`production()`](https://fabrice-rossi.github.io/blvim/reference/production.md),
and
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
for an overview of the graphical representations of the package

## Examples

``` r
cities <- french_cities[1:10, ]
positions <- as.matrix(cities[c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- log(cities$area)
locations <- list(
  names = cities$name, positions = positions,
  variables = data.frame(
    region = factor(cities$region),
    population = cities$population
  )
)
short_range <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
  origin_data = locations, destination_data = locations,
  bipartite = FALSE
)
long_range <- blvim(distances, production, 1.5, 1 / 150, attractiveness,
  origin_data = locations, destination_data = locations,
  bipartite = FALSE
)
## difference of the incoming flows of the two models
gain <- destination_flow(long_range) - destination_flow(short_range)
location_autoplot(long_range, gain, with_names = TRUE)

location_autoplot(long_range, gain,
  with_positions = TRUE,
  with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## other colours of the signs
location_autoplot(long_range, gain,
  with_positions = TRUE,
  sign_colours = c("+" = "darkred", "-" = "steelblue")
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## a non negative value: the incoming flows from the other locations
external_flow <- destination_flow(long_range) - diag(flows(long_range))
location_autoplot(long_range, external_flow,
  with_positions = TRUE,
  with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## variables of the locations
location_autoplot(long_range, population / 1000,
  with_positions = TRUE, with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

location_autoplot(long_range, region, with_names = TRUE)

location_autoplot(long_range, region,
  with_positions = TRUE, with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")
```
