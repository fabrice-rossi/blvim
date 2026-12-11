# Create a complete variability plot for a collection of spatial interaction models

This function graphically represents the variability of the flows
represented by the spatial interaction models contained in a collection
(a `sim_list` object).

## Usage

``` r
# S3 method for class 'sim_list'
autoplot(
  object,
  flows = c("full", "destination", "attractiveness", "activity", "nodal", "main"),
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 100 * .Machine$double.eps^0.5,
  adjust_limits = FALSE,
  with_labels = FALSE,
  qmin = 0.05,
  qmax = 0.95,
  normalisation = c("origin", "none", "full"),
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
  background = NULL
)
```

## Arguments

- object:

  a collection of spatial interaction models, a `sim_list`

- flows:

  `"full"` (default), `"destination"`, `"attractiveness"`, `"activity"`,
  `"nodal"` (non bipartite models only) or `"main"`, see details.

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
  active is below it. In the representations of the nodal and main
  flows, the pairs of locations are removed when their share is below
  the cut-off. The cut-off is absolute, in the unit of the represented
  values. The default value, `100 * sqrt(.Machine$double.eps)` (about
  1.5e-6), only removes the numerical zeros: all the flows that are
  nodal (or main) in at least one model are represented.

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

- ...:

  additional (named) parameters of the layer of the arrows, for
  `flows = "full"`, `"nodal"` or `"main"` with positions, see details

- flow_transform:

  transformation of the scale of the widths of the lines that represent
  the individual flows (`flows = "full"` with positions), see
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)

- flow_linewidth:

  range of the widths of the lines that represent the individual flows
  (`flows = "full"`, `"nodal"` or `"main"` with positions), see
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md):
  two non negative values, `NULL` (default) for `c(0, 1.5)` for
  `"full"`, and for `c(0.25, 1.5)` for `"nodal"` and `"main"` (whose
  widths go from a share of 0 to a share of 1)

- flow_alpha:

  transparency of the lines that represent the individual flows
  (`flows = "full"`, `"nodal"` or `"main"` with positions), a value
  between 0 (transparent) and 1 (opaque, the default)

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
  (`flows = "full"`, `"nodal"` or `"main"` with `with_positions = TRUE`
  and `with_names = TRUE`): a single number between 0 and 1, the names
  avoid the drawn arrows of the medians whose median is at least this
  fraction of the largest drawn median (of the shares whose share is at
  least this fraction of the largest drawn share for `"nodal"` and
  `"main"`; 0 for all the drawn arrows). `NULL` or `NA` disables this
  repulsion. The default value is given by the package option
  `blvim.name_avoid_flows`, 0.25 when it is not set: use
  `options(blvim.name_avoid_flows = NA)` to disable the repulsion
  globally. The width of the zones avoided along the arrows is set by
  the option `blvim.name_avoid_size` (the `point.size` of ggrepel, 1 by
  default, see
  [blvim-package](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md)).
  This argument has no effect without the ggrepel package, as the names
  are then placed next to the locations without repulsion.

- name_locations:

  the locations named on the flow maps with names (same cases as
  `name_avoid_flows`): `"values"` (default) names the destinations of
  the drawn flows, while `"all"` also names their origins, each location
  being named once (in each panel of
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)).

- main_tolerance:

  the relative tolerance of the main flows (`flows = "main"`), a single
  number in \\\[0, 1)\\ (0.1 by default): the main flows of an origin
  are its flows that are at least `1 - main_tolerance` times its largest
  flow, see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md).
  A warning is issued when it is given for another representation.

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

The graphical representation depends on the values of `flows` and
`with_positions`. Except for `flows = "activity"`, `"nodal"` and
`"main"`, it is based on the data frame representation produced by
[`fortify.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_list.md):
the variations of the flows are represented via quantiles of their
distribution over the collection of models (computed with
[`quantile.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/quantile.sim_list.md)).
For instance, when `flows` is `"destination"`, the function computes the
quantiles of the incoming flows observed in the collection at each
destination. We consider three quantiles:

- a lower quantile `qmin` defaulting to 0.05;

- the median;

- an upper quantile `qmax` defaulting to 0.95.

The nested squares and disks described below use the same encoding of
the three quantiles: a light blue square or disk for the upper quantile,
a dark blue one for the lower quantile, and the outline of a square or
disk for the median, in the ink of the theme of the plot (black with the
default theme). Their areas are proportional to the represented values,
and a zero quantile gives no square or disk: a destination with no dark
disk receives no flow in some of the models, and a destination with only
a light disk in most of them. A legend explains the encoding. Its
colours are set by `quantile_colours` (use it rather than adding a fill
or colour scale, which would replace the manual scales built by the
function, ggplot2 reports it).

If `with_positions` is `FALSE` (default value), the graphical
representations are "abstract". Depending on `flows` we have the
following representations:

- `"full"`: the function displays the quantiles over the collection of
  models of the flows using nested squares
  ([`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md)).
  The graph is organised as a matrix with origin locations on rows and
  destination locations on columns. At each row and column intersection,
  three nested squares represent respectively the lower quantile, the
  median and the upper quantile of the distribution of the flows between
  the corresponding origin and destination locations over the collection
  of models, as described above. The quantiles are divided by their
  maximal value (unless `normalisation = "origin"`), so that the largest
  square almost fills its cell.

- `"destination"`: the function displays the quantiles over the
  collection of models of the incoming flows for each destination
  location (using
  [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md)).
  Quantiles are represented using
  [`ggplot2::geom_crossbar()`](https://ggplot2.tidyverse.org/reference/geom_linerange.html):
  each location is represented by a rectangle that spans from its lower
  quantile to its upper quantile. An intermediate thicker bar represents
  the median.

- `"attractiveness"`: the function displays the quantiles over the
  collection of models of the attractiveness of each destination
  location (as given by
  [`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)).
  The graphical representation is the same as for `"destination"`. This
  is interesting for dynamic models where those values are updated
  during the iterations (see
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  for details). When the calculations have converged (see
  [`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md)),
  the `"destination"` and `"attractiveness"` graphics are almost
  identical when all the conversion factors are equal to one (the
  default, see
  [`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)),
  and differ by these factors otherwise.

- `"activity"`: the function displays with a bar plot the share of the
  models of the collection in which each destination is active (see
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md),
  the share is computed with
  [`grid_sim_active()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_active.md)),
  from 0 to

1.  The activity of the destinations is only defined for models computed
    by
    [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
    In the collections of models of the Boltzmann-Lotka-Volterra model,
    the main variation of the destinations is often whether they are
    active: this representation shows it directly.

- `"nodal"`: for each pair of an origin and a destination, the function
  computes the share of the models of the collection in which the flow
  from the origin to the destination is a nodal flow (see
  [`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
  and the `"nodal"` representation of
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)),
  and displays these shares as a matrix with origin locations in rows
  and destination locations in columns. The colour of a cell gives the
  share, on a fixed scale from 0 to 1, from light blue to dark blue (the
  legend is titled "share"), and the pairs whose share is below
  `cut_off` give empty cells: with the default `cut_off`, every flow
  that is nodal in at least one model is shown. The nodal flows are only
  defined for non bipartite models.

- `"main"`: the same representation for the main flows (see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)
  and the `"main"` representation of
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)):
  the share of the models in which the flow is a main flow of its
  origin, i.e. is at least `1 - main_tolerance` times its largest flow.
  The main flows are defined for all the collections, bipartite or not.
  In non bipartite collections, the diagonal cells show the share of the
  models in which a location is a main destination of itself.

The quantiles are not used by `"activity"`, `"nodal"` and `"main"`: a
warning is issued when `qmin` or `qmax` is given for them, as for
`normalisation` with any representation but `"full"`.

When the `with_names` parameter is `TRUE`, the location names
([`location_names()`](https://fabrice-rossi.github.io/blvim/reference/location_names.md))
are used to label the axes of the graphical representation. If names are
not specified, they are replaced by indexes. In the matrix
representations of the flows, with the crossbars and in the bar plots,
the destinations are shown from left to right in their order, and their
names are displayed vertically when they would overlap otherwise (adding
a complete theme such as
[`ggplot2::theme_light()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)
cancels this setting).

When the `with_positions` parameter is `TRUE`, the location positions
([`location_positions()`](https://fabrice-rossi.github.io/blvim/reference/location_positions.md))
are used to produce more "geographically informed" representations. Note
that if no positions are known for the locations, using
`with_positions = TRUE` is an error. Depending on `flows` we have the
following representations:

- `"full"`: the individual flows are drawn as arrows from the origin
  locations to the destination locations, as in
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md).
  The width of each arrow is proportional to the median of the flow
  (from 0 to 1.5 by default, see `flow_linewidth`), and the arrow is
  drawn over a light blue line whose width is proportional to the upper
  quantile of the flow: this line shows how large the flow can be in the
  collection. Only the flows whose upper quantile is above `cut_off` are
  drawn (without their arrow when their median is below `cut_off`). The
  arrows are drawn by the layer used by
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
  with the same parameters: `flow_transform`, `flow_linewidth` and
  `flow_alpha`, and the parameters in `...` (they must be named), such
  as `arrow`, `separation`, `gap` or `exclusion_radius`. The light lines
  and the arrows have the colours of the upper quantile and of the
  median given by `quantile_colours`. The flows can be normalised as in
  the matrix representation (`normalisation`).

- `"destination"` and `"attractiveness"`: each destination location is
  represented by three nested disks centred on its position,
  representing respectively the lower quantile, the median and the upper
  quantile of the incoming flows or of the attractivenesses, as
  described above. Only the destinations whose upper quantile is above
  `cut_off` are drawn, and the quantiles below `cut_off` give no disk.

- `"activity"`: the function draws at each destination location a disk
  (of the default colour of the theme, or of the colour `disk_colour`)
  whose area is proportional to the share of the models in which the
  destination is active. The scale goes from 0 to 1, so that a
  destination active in all the models has the largest disk, and the
  maps of different collections can be compared. Only the destinations
  whose share is above `cut_off` are drawn.

- `"nodal"` and `"main"`: each pair of locations whose share (see above)
  is at least `cut_off` is drawn as an arrow from the origin to the
  destination, as in
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
  whose width gives the share on a fixed scale from 0 to 1 (from 0.25 to
  1.5 by default, see `flow_linewidth`), so that the maps of different
  collections can be compared; the legend of the widths is titled
  "share". The arrows have the ink of the theme (black with the default
  theme), the transparency `flow_alpha` and the parameters in `...`
  (`flow_transform` is not used, as the scale of the shares is fixed).
  As the zero-length segments of the other flow maps, the main flows of
  the locations to themselves are not drawn. With the default `cut_off`,
  every flow that is nodal (or main) in at least one model is drawn: a
  larger `cut_off`, e.g. 0.5, keeps only the flows that are nodal (or
  main) in a given share of the models.

The size of the largest disk is given by `disk_size` (6 by default), and
their transparency by `disk_alpha` (1, opaque disks, by default): use
these parameters rather than adding a size scale, which would replace
the area scale built by the function
([`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html),
ggplot2 reports it).

When both `with_positions` and `with_names` are `TRUE`, the names of the
destinations are added to the graphical representation (the destinations
of the drawn flows for `flows = "full"`, `"nodal"` and `"main"`). If
`with_labels` is `TRUE` the names are represented as labels instead of
plain text (see
[`ggplot2::geom_label()`](https://ggplot2.tidyverse.org/reference/geom_text.html)).
If the `ggrepel` package is installed, its functions are used instead of
`ggplot2` native functions, and the names are kept away from the disks,
whatever their size. On the flow maps, they are also kept away from the
largest arrows of the medians (see `name_avoid_flows`), or of the shares
for `"nodal"` and `"main"`, and `name_locations = "all"` also names the
origins of the drawn flows.

## See also

[`fortify.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_list.md),
[`quantile.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/quantile.sim_list.md),
[`grid_sim_active()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_active.md),
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md),
[`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md),
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
[`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)

## Examples

``` r
positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])
all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.1),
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
ggplot2::autoplot(all_flows, with_names = TRUE)

ggplot2::autoplot(all_flows, with_names = TRUE, normalisation = "none")

ggplot2::autoplot(all_flows,
  flows = "destination", with_names = TRUE,
  qmin = 0, qmax = 1
)

## share of the models in which each destination is active
ggplot2::autoplot(all_flows, flows = "activity", with_names = TRUE)

ggplot2::autoplot(all_flows,
  flows = "destination", with_positions = TRUE,
  qmin = 0, qmax = 1
) +
  ggplot2::coord_sf(crs = "epsg:4326")

ggplot2::autoplot(all_flows,
  flows = "destination", with_positions = TRUE,
  qmin = 0, qmax = 1,
  cut_off = 1.1
) +
  ggplot2::coord_sf(crs = "epsg:4326")

ggplot2::autoplot(all_flows,
  flows = "destination", with_positions = TRUE,
  with_names = TRUE,
  with_labels = TRUE,
  qmin = 0, qmax = 1,
  cut_off = 1.1
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## median flows over their 95% quantile
ggplot2::autoplot(all_flows,
  with_positions = TRUE, with_names = TRUE,
  cut_off = 0.05
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## other colours of the quantiles
ggplot2::autoplot(all_flows,
  with_positions = TRUE, cut_off = 0.05,
  quantile_colours = c(
    upper = "grey80", median = "darkred", lower = "grey40"
  )
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## activity map, with smaller disks
ggplot2::autoplot(all_flows,
  flows = "activity", with_positions = TRUE,
  with_names = TRUE, disk_size = 4
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## share of the models in which each flow is a nodal flow
ggplot2::autoplot(all_flows, flows = "nodal", with_names = TRUE)

ggplot2::autoplot(all_flows,
  flows = "nodal", with_positions = TRUE, with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## main flows present in at least half of the models
ggplot2::autoplot(all_flows,
  flows = "main", with_positions = TRUE, with_names = TRUE,
  cut_off = 0.5
) +
  ggplot2::coord_sf(crs = "epsg:4326")
```
