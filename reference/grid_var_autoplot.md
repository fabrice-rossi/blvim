# Create a complete variability plot for spatial interaction models in a data frame

This function combines variability representations of spatial
interaction models similar to the ones produced by
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
into a single ggplot. It provides an alternative graphical
representation to the ones produced by
[`autoplot.sim_df()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_df.md)
and by
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
for collections of spatial interaction models in a `sim_df` object.

## Usage

``` r
grid_var_autoplot(
  sim_df,
  key,
  flows = c("full", "destination", "attractiveness", "activity", "nodal", "main",
    "presence", "coactivation"),
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 100 * .Machine$double.eps^0.5,
  adjust_limits = FALSE,
  with_labels = FALSE,
  qmin = 0.05,
  qmax = 0.95,
  normalisation = c("origin", "none", "full"),
  fw_params = NULL,
  ...,
  flow_transform = "identity",
  flow_linewidth = NULL,
  flow_alpha = 1,
  disk_alpha = 1,
  disk_size = 6,
  quantile_colours = c(upper = "#9ecae1", median = NA, lower = "#3182bd"),
  disk_colour = NULL,
  name_avoid_flows = getOption("blvim.name_avoid_flows", 0.25),
  name_locations = c("values", "all"),
  main_tolerance = 0.1,
  presence_threshold = 0.05,
  coactivation_measure = c("correlation", "conditional"),
  coactivation_min_variation = 0.05,
  coactivation_values = NULL,
  background = NULL
)
```

## Arguments

- sim_df:

  a data frame of spatial interaction models, an object of class
  `sim_df`

- key:

  the wrapping variable which acts as a group identifier for spatial
  interaction models

- flows:

  `"full"` (default), `"destination"`, `"attractiveness"`, `"activity"`,
  `"nodal"` (non bipartite models only), `"main"`, `"presence"` or
  `"coactivation"`, see details.

- with_names:

  specifies whether the graphical representation includes location names
  (`FALSE` by default)

- with_positions:

  specifies whether the graphical representation is based on location
  positions (`FALSE` by default)

- cut_off:

  cut-off limit for inclusion of a graphical primitive, see details. In
  the flow representations, the flows are removed when their upper
  quantile is below the cut-off (after normalisation). In the
  destination flow or attractiveness maps, the disks are removed when
  the corresponding upper quantile is below the cut-off, and in the
  activity map when the share of the models in which the destination is
  active is below it. In the representations of the nodal, main and
  present flows, the pairs of locations are removed when their share is
  below the cut-off. The cut-off is absolute, in the unit of the
  represented values. The default value,
  `100 * sqrt(.Machine$double.eps)` (about 1.5e-6), only removes the
  numerical zeros: all the flows that are nodal (or main) in at least
  one model are represented. The bar plots and the crossbars of the
  destinations (without positions) and the co-activation heatmap do not
  use the cut-off: a warning is issued when it is given for them.

- adjust_limits:

  if `FALSE` (default value), the limits of the position-based graph are
  not adjusted after removing graphical primitives. This eases
  comparison between graphical representations with different cut-off
  values. If `TRUE`, limits are adjusted to the data using the standard
  ggplot2 behaviour.

- with_labels:

  if `FALSE` (default value) names are displayed using plain text. If
  `TRUE`, names are shown using labels.

- qmin:

  lower quantile, see details (default: 0.05)

- qmax:

  upper quantile, see details (default: 0.95)

- normalisation:

  when `flows="full"`, the flows can be normalised to sum to one for
  each origin location (`normalisation="origin"`, the default value),
  normalised to sum to one globally (`normalisation="full"`) or reported
  without normalisation (`normalisation="none"`). The default shows the
  variability of the flows of each origin whatever its production:
  without it, the origins with large productions set the scale of the
  figure and can hide the variability of the other ones.
  [`fortify.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_list.md)
  returns the flows without normalisation by default.

- fw_params:

  parameters for the
  [`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)
  call (if non-`NULL`)

- ...:

  additional (named) parameters of the layer of the arrows, for
  `flows = "full"`, `"nodal"`, `"main"` or `"presence"` with positions,
  see
  [`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md).
  Any other name is an error (in particular the parameters of
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  that this function does not have, such as `show_destination` or
  `flow_colour`).

- flow_transform:

  transformation of the scale of the widths of the lines that represent
  the individual flows (`flows = "full"` with positions), see
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)

- flow_linewidth:

  range of the widths of the lines that represent the individual flows
  (`flows = "full"`, `"nodal"`, `"main"` or `"presence"` with
  positions), see
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md):
  two non negative values, `NULL` (default) for `c(0, 1.5)` for
  `"full"`, and for `c(0.25, 1.5)` for `"nodal"`, `"main"` and
  `"presence"` (whose widths go from a share of 0 to a share of 1)

- flow_alpha:

  transparency of the lines that represent the individual flows
  (`flows = "full"`, `"nodal"`, `"main"` or `"presence"` with
  positions), a value between 0 (transparent) and 1 (opaque, the
  default)

- disk_alpha:

  transparency of the disks of the maps (`flows = "destination"`,
  `"attractiveness"` or `"activity"`, with positions), a value between 0
  (transparent) and 1 (opaque, the default)

- disk_size:

  size of the largest disk of the maps (same cases as `disk_alpha`), a
  positive number (6 by default), as with the `max_size` parameter of
  [`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html)

- quantile_colours:

  colours of the quantiles, in the representations of the flows
  (`flows = "full"`) and in the maps of the destination values
  (`flows = "destination"` or `"attractiveness"` with
  `with_positions = TRUE`): a character vector of three colours named
  `"upper"`, `"median"` and `"lower"`, in any order. The median can be
  `NA` (default) for the ink of the theme of the plot (black with the
  default theme), even when the theme is added after the plot is built.
  The default is light blue for the upper quantile and dark blue for the
  lower one. With positions and `flows = "full"`, the median colour is
  the colour of the arrows: it replaces the deprecated `colour`
  parameter in `...`.

- disk_colour:

  colour of the disks of the activity map (`flows = "activity"` with
  `with_positions = TRUE`): a single colour, `NULL` (default) for the
  default colour of the theme

- name_avoid_flows:

  the arrows avoided by the names on the flow maps with names
  (`flows = "full"`, `"nodal"`, `"main"` or `"presence"` with
  `with_positions = TRUE` and `with_names = TRUE`): a single number
  between 0 and 1, the names avoid the drawn arrows of the medians whose
  median is at least this fraction of the largest drawn median (of the
  shares whose share is at least this fraction of the largest drawn
  share for `"nodal"`, `"main"` and `"presence"`; 0 for all the drawn
  arrows). `NULL` or `NA` disables this repulsion. The default value is
  given by the package option `blvim.name_avoid_flows`, 0.25 when it is
  not set: use `options(blvim.name_avoid_flows = NA)` to disable the
  repulsion globally. The width of the zones avoided along the arrows is
  set by the option `blvim.name_avoid_size` (the `point.size` of
  ggrepel, 1 by default, see
  [blvim-package](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md)).
  This argument has no effect without the ggrepel package, as the names
  are then placed next to the locations without repulsion.

- name_locations:

  the locations named on the flow maps with names (same cases as
  `name_avoid_flows`): `"values"` (default) names the destinations of
  the drawn flows, while `"all"` also names their origins, each location
  being named once (in each panel of `grid_var_autoplot()`).

- main_tolerance:

  the relative tolerance of the main flows (`flows = "main"`), a single
  number in \\\[0, 1)\\ (0.1 by default): the main flows of an origin
  are its flows that are at least `1 - main_tolerance` times its largest
  flow, see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md).
  A warning is issued when it is given for another representation.

- presence_threshold:

  the threshold of the present flows (`flows = "presence"`), a single
  number in \\(0, 1\]\\ (0.05 by default): a flow is present in a model
  when it carries at least this share of the trips of its origin. A
  warning is issued when it is given for another representation.

- coactivation_measure:

  the measure of the co-activation of the destinations
  (`flows = "coactivation"`), `"correlation"` (default) or
  `"conditional"`, see details and
  [`grid_sim_coactivation()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_coactivation.md).
  A warning is issued when it is given for another representation.

- coactivation_min_variation:

  the smallest share of the models in which a destination represented in
  the co-activation heatmap (`flows = "coactivation"`) is active, and in
  which it is inactive, a single number in \\\[0, 0.5\]\\ (0.05 by
  default), see details. A warning is issued when it is given for
  another representation.

- coactivation_values:

  whether to write the values in the cells of the co-activation heatmap
  (`flows = "coactivation"`): `NULL` (default) writes them when at most
  20 destinations are represented, `TRUE` or `FALSE` always or never,
  see details. A warning is issued when it is given for another
  representation.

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

The rationale of
[`autoplot.sim_df()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_df.md)
is to display a single value for each spatial interaction model (SIM) in
the `sim_df` data frame. On the contrary, this function produces a
graphical representation of the variability of a partition of the SIMs
in the data frame, using
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
as the graphical engine.

The `key` parameter is used to partition the collection of SIMs. It can
be any expression which can be evaluated in the context of the `sim_df`
parameter. The function uses this parameter as the wrapping variable in
a call to
[`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html).
It also uses it as a way to specify a partition of the SIMs: each panel
of the final figure is essentially the variability graph generated by
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
for the subset of the SIMs in `sim_df` that match the corresponding
value of `key`.

Parameters of
[`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)
can be set using the `fw_params` parameter (in a list).

The representations and their parameters are those of
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md):
in particular, `flows = "activity"` shows the share of the models of
each group in which each destination is active, `flows = "nodal"`,
`flows = "main"` and `flows = "presence"` the share of the models of
each group in which each flow is a nodal flow (see
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md),
non bipartite models only), a main flow (see
[`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md))
or a present flow (a flow that carries at least `presence_threshold` of
the trips of its origin), and the flows can be drawn as arrows on a map
(`flows = "full"`, `"nodal"`, `"main"` or `"presence"` with
`with_positions = TRUE`). As there, the flows are normalised by origin
by default (`normalisation = "origin"`).

With `flows = "coactivation"`, each panel is the co-activation heatmap
of a group of models (see
[`grid_sim_coactivation()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_coactivation.md)).
All the panels show the same destinations, in the same order: the
destinations kept in at least one group (see
`coactivation_min_variation`), ordered by a hierarchical clustering of
their correlations over all the models. In a group where a destination
is not kept (its activity does not vary enough), its cells are grey
without value, and the diagonal gives its share of activity in the
group. The caption names the destinations that are not represented in
any panel.

On the maps of neighbouring panels, the labels of the longitudes can
overlap, and `ggplot2::guide_axis(check.overlap = TRUE)` has no effect
with
[`ggplot2::coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html).
Fewer breaks avoid the overlap, e.g.
`ggplot2::scale_x_continuous(n.breaks = 3)`, which works with
[`ggplot2::coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html):
this scale replaces the one that holds the limits of the maps (ggplot2
reports it), whose limits are then adjusted to the drawn elements, as
with `adjust_limits = TRUE`. Alternatively,
`ggplot2::theme(axis.text = ggplot2::element_blank(), axis.ticks = ggplot2::element_blank())`
removes the graduations of the axes.

## Arrows of the flow maps

On the flow maps (`flows = "full"`, `"nodal"` or `"main"` with
`with_positions = TRUE`), the segments are drawn by a layer similar to
[`ggplot2::geom_segment()`](https://ggplot2.tidyverse.org/reference/geom_segment.html),
to which the additional parameters in `...` are passed (they must be
named): `arrow` (see
[`ggplot2::arrow()`](https://rdrr.io/r/grid/arrow.html), `NULL` to
remove the arrowheads), `arrow.fill`, `lineend` and `linejoin`, and the
`separation`, `gap` and `exclusion_radius` described below. The segments
are opaque by default: `flow_alpha` sets their transparency (e.g. to
keep the names readable where they overlap the arrows).

The length of the arrowheads given by `arrow` (1.5 mm by default) is the
one of the thinnest lines: the arrowheads grow with the width of the
lines (by this width), but take at most half of the visible length of
the segments. When the flows in both directions between two locations
are drawn (in non bipartite models), the two segments are drawn side by
side, separated by `separation` mm (0.5 by default, `NULL` to draw them
on top of each other).

When disks are used, the segments stop at `gap` mm (0.75 by default)
from their border, so that the arrowheads remain visible. With or
without disks, the segments are kept at `exclusion_radius` mm (1.5 by
default, 0 to draw the segments up to the locations) from the locations,
so that the arrowheads that converge on a location without disk do not
overlap: the segments stop at the furthest of this distance and of `gap`
mm from the disk. The radius can also be a grid unit, such as
`unit(0.03, "snpc")` for 3 % of the smaller side of the panel. When the
arrowheads are relative to the panels (e.g.
`arrow = arrow(length = unit(0.015, "npc"))`), they are small on the
many panels of
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md),
and a smaller radius (e.g. 1 mm) avoids large empty zones around the
locations that receive many flows.

## See also

[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md),
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md),
[`autoplot.sim_df()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_df.md),
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md),
and
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
for an overview of the graphical representations of the package

## Examples

``` r
positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])
all_flows <- grid_blvim(distances, production, c(1.05, 1.25, 1.45),
  seq(1, 3, by = 0.5) / 400,
  attractiveness,
  bipartite = FALSE,
  epsilon = 0.1, iter_max = 1000,
  destination_data = list(
    names = french_cities$name[1:10],
    positions = positions
  ),
  origin_data = list(
    names = french_cities$name[1:10],
    positions = positions
  )
)
all_flows_df <- sim_df(all_flows)
## group models by value of alpha
grid_var_autoplot(all_flows_df, alpha)

## or by convergence status (showing destination)
grid_var_autoplot(all_flows_df, converged,
  flows = "destination",
  with_names = TRUE
)

## using positions
grid_var_autoplot(all_flows_df, alpha,
  flows = "destination",
  with_positions = TRUE, disk_size = 3
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## share of the models in which each destination is active, by value of
## alpha
grid_var_autoplot(all_flows_df, alpha,
  flows = "activity",
  with_positions = TRUE, disk_size = 3
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## share of the models in which each flow is a main flow, by value of alpha
grid_var_autoplot(all_flows_df, alpha,
  flows = "main",
  with_positions = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## co-activation of the destinations, by value of alpha
grid_var_autoplot(all_flows_df, alpha,
  flows = "coactivation", with_names = TRUE
)
```
