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
  ...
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

  cut-off limit for inclusion of a destination in the position-based
  representation of an eigenvector (default: 0.01)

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

With `type = "spectrum"` (default value), the function displays all the
rates of the linear dynamics around the equilibrium in decreasing order:
the eigenvalues associated to the active destinations and the transverse
rates of the inactive destinations, distinguished by colour. The
equilibrium is stable if all of them are negative (below the dashed
line), and the stability margin is the leftmost rate.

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
eigenvector are displayed with a bar plot (one bar per destination).
When `with_names` is `TRUE`, the destination names are used to label the
horizontal axis (adding
[`ggplot2::coord_flip()`](https://ggplot2.tidyverse.org/reference/coord_flip.html)
makes long names easier to read).

If `with_positions` is `TRUE`, the function draws a disk at the position
of each destination (see
[`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)),
whose area is proportional to the absolute value of the component and
whose colour is its sign. Only destinations whose component is above the
`cut_off` value in absolute value are included: as the eigenvectors have
a unit Euclidean norm, the default value of 0.01 removes the negligible
components. When `with_names` is `TRUE`, the names of those destinations
are added as in
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md).

## See also

[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`fortify.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_stability.md),
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md),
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
stability <- sim_stability(model)
ggplot2::autoplot(stability)

ggplot2::autoplot(stability, "eigenvector", with_names = TRUE) +
  ggplot2::coord_flip()

ggplot2::autoplot(stability, "eigenvector", with_positions = TRUE) +
  ggplot2::coord_sf(crs = "epsg:4326")
```
