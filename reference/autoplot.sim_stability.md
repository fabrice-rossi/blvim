# Create a complete ggplot for the stability analysis of an equilibrium

This function graphically represents the result of the stability
analysis of an equilibrium computed by
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
either its spectrum or one of its eigenvectors. It is based on the data
frame representation produced by
[`fortify.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_stability.md).

## Usage

``` r
# S3 method for class 'sim_stability'
autoplot(
  object,
  type = c("spectrum", "eigenvector"),
  which = 1,
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 0.01,
  adjust_limits = FALSE,
  with_labels = FALSE,
  ...,
  disk_alpha = 1,
  disk_size = 6,
  kind_colours = NULL,
  sign_colours = NULL,
  background = NULL
)
```

## Arguments

- object:

  the stability analysis of an equilibrium, an object of class
  `sim_stability` produced by
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)

- type:

  the type of graphical representation, `"spectrum"` (default) or
  `"eigenvector"`, see details

- which:

  the rank of the eigenvector displayed when `type = "eigenvector"`
  (default: 1, the slowest direction)

- with_names:

  specifies whether the graphical representation of an eigenvector
  includes destination names (`FALSE` by default)

- with_positions:

  specifies whether the graphical representation of an eigenvector is
  based on destination positions (`FALSE` by default)

- cut_off:

  relative cut-off limit for inclusion of a destination in the
  position-based representation of an eigenvector (default: 0.01), see
  details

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

  transparency of the disks of the position-based representation of an
  eigenvector, a value between 0 (transparent) and 1 (opaque, the
  default)

- disk_size:

  size of the largest disk of the position-based representation of an
  eigenvector, a positive number (6 by default), as with the `max_size`
  parameter of
  [`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html)

- kind_colours:

  colours of the points of the spectrum (`type = "spectrum"`): a
  character vector of two colours named `"eigenvalue"` and
  `"transverse rate"`, e.g.
  `c(eigenvalue = "black", "transverse rate" = "grey60")`. The default
  `NULL` gives the colours of the default colour scale of ggplot2.

- sign_colours:

  colours of the disks of the position-based representation of an
  eigenvector: a character vector of two colours named `"+"` (positive
  components) and `"-"` (negative components), e.g.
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

With `type = "spectrum"` (default value), the function displays all the
rates of the linear dynamics around the equilibrium in decreasing order:
the eigenvalues associated to the active destinations and the transverse
rates of the inactive destinations, distinguished by colour. The
equilibrium is stable if all of them are negative (below the dashed
line), and the stability margin is the leftmost rate. `kind_colours`
sets the colours of the two kinds of rates.

With `type = "eigenvector"`, the function displays the eigenvector of
rank `which`, that is the eigenvector associated to the `which`-th
largest eigenvalue. The default `which = 1` corresponds to the slowest
direction of return to the equilibrium: after a small perturbation, the
deviation from the equilibrium ends up along this eigenvector. An
eigenvector describes a transfer of attractiveness between the
destinations: the eigenvectors are only defined up to their sign, so
only the relative signs of their components are meaningful, the
destinations with positive components gaining attractiveness when the
others lose some, and vice versa. The inactive destinations have zero
components. See
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
for an interpretation of the eigenvectors.

If `with_positions` is `FALSE` (default value), the components of the
eigenvector are displayed with a bar plot (one bar per destination, from
left to right in the order of the destinations, as the columns of the
flow matrix in
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)).
When `with_names` is `TRUE`, the destination names are used to label the
horizontal axis, vertically when they would overlap otherwise.

If `with_positions` is `TRUE`, the function draws a disk at the position
of each destination (see
[`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)),
whose area is proportional to the absolute value of the component and
whose colour is its sign. Only destinations whose component is above
`cut_off` times the largest component in absolute value are included: as
the scale of an eigenvector is arbitrary, `cut_off` is relative, as for
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md),
and its default value of 0.01 removes the negligible components. When
`with_names` is `TRUE`, the names of those destinations are added as in
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md).
The largest component gives a disk of size `disk_size`, and `disk_alpha`
sets the transparency of the disks. `sign_colours` sets the colours of
the two signs.

## See also

[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`fortify.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_stability.md),
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md),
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
stability <- sim_stability(model)
ggplot2::autoplot(stability)

ggplot2::autoplot(stability, "eigenvector", with_names = TRUE)

ggplot2::autoplot(stability, "eigenvector", with_positions = TRUE) +
  ggplot2::coord_sf(crs = "epsg:4326")

## other colours
ggplot2::autoplot(stability,
  kind_colours = c(eigenvalue = "black", "transverse rate" = "grey60")
)

ggplot2::autoplot(stability, "eigenvector",
  with_positions = TRUE,
  sign_colours = c("+" = "darkred", "-" = "steelblue")
) +
  ggplot2::coord_sf(crs = "epsg:4326")
```
