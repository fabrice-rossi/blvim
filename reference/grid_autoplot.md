# Create a complete ggplot for spatial interaction models in a data frame

This function combines spatial interaction model representations similar
to the ones produced by
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)
into a single ggplot. It provides an alternative graphical
representation to the one produced by
[`autoplot.sim_df()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_df.md)
for collections of spatial interaction models in a `sim_df` object.

## Usage

``` r
grid_autoplot(
  sim_df,
  key,
  flows = c("full", "destination", "attractiveness", "nodal", "main"),
  with_names = FALSE,
  with_positions = FALSE,
  show_destination = FALSE,
  show_attractiveness = FALSE,
  show_production = FALSE,
  cut_off = 100 * .Machine$double.eps^0.5,
  adjust_limits = FALSE,
  with_labels = FALSE,
  max_sims = 25,
  fw_params = NULL,
  ...,
  flow_transform = "identity",
  flow_linewidth = NULL,
  flow_alpha = 1,
  disk_alpha = 1,
  disk_size = 6,
  flow_colour = NULL,
  disk_colour = NULL,
  location_colours = NULL,
  disk_colour_by = NULL,
  flow_colour_by = NULL,
  name_avoid_flows = getOption("blvim.name_avoid_flows", 0.25),
  name_locations = c("values", "all"),
  main_tolerance = 0.1,
  background = NULL
)
```

## Arguments

- sim_df:

  a data frame of spatial interaction models, an object of class
  `sim_df`

- key:

  the wrapping variable which acts as an identifier for spatial
  interaction models

- flows:

  `"full"` (default), `"destination"`, `"attractiveness"`, `"nodal"`
  (non bipartite models only) or `"main"`, see details.

- with_names:

  specifies whether the graphical representation includes location names
  (`FALSE` by default)

- with_positions:

  specifies whether the graphical representation is based on location
  positions (`FALSE` by default)

- show_destination:

  specifies whether the position-based `"full"` or `"nodal"` or `"main"`
  flow figure includes a representation of the destination flows
  (`FALSE` by default)

- show_attractiveness:

  specifies whether the position-based `"full"` or `"nodal"` or `"main"`
  flow figure includes a representation of the attractivenesses (`FALSE`
  by default)

- show_production:

  specifies whether the position-based `"full"` or `"nodal"` or `"main"`
  flow figure includes a representation of the productions (`FALSE` by
  default)

- cut_off:

  cut-off limit for inclusion of a graphical primitive when
  `with_positions = TRUE`. In the full flow matrix representation,
  segments are removed when their flow is smaller than the cut-off. In
  the attractiveness or destination representation, disks are removed
  when the corresponding value is below the cut-off. The cut-off is
  absolute, in the unit of the represented values. The default value,
  `100 * sqrt(.Machine$double.eps)` (about 1.5e-6), only removes the
  numerical zeros, such as the inactive destinations.

- adjust_limits:

  if `FALSE` (default value), the limits of the position-based graph are
  not adjusted after removing graphical primitives. This eases
  comparison between graphical representations with different cut-off
  values. If `TRUE`, limits are adjusted to the data using the standard
  ggplot2 behaviour.

- with_labels:

  if `FALSE` (default value) names are displayed using plain text. If
  `TRUE`, names are shown using labels.

- max_sims:

  the maximum number of spatial interaction models allowed in the
  `sim_df` data frame

- fw_params:

  parameters for the
  [`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)
  call (if non-`NULL`)

- ...:

  additional (named) parameters of the layer of the arrows of the flow
  maps, see
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)

- flow_transform:

  transformation of the scale that represents the individual flows
  (`flows = "full"`, `"nodal"` or `"main"`): the width of the lines when
  `with_positions` is `TRUE`, the colour of the cells otherwise. It is
  the name of a transformation (e.g. `"sqrt"`, or `"log10"` for which
  zero flows are missing values) or a transformation object, as for the
  `transform` parameter of
  [`ggplot2::scale_linewidth_continuous()`](https://ggplot2.tidyverse.org/reference/scale_linewidth.html).
  The default `"identity"` makes the representation proportional to the
  flows. As the flows of the BLV models are often concentrated on a few
  destinations, `"sqrt"` can reveal the smaller flows, which are hardly
  visible otherwise.

- flow_linewidth:

  range of the widths of the lines that represent the individual flows
  when `with_positions` is `TRUE` (`flows = "full"`, `"nodal"` or
  `"main"`): two non negative values, the widths of the smallest and of
  the largest flows, as for the `range` parameter of
  [`ggplot2::scale_linewidth_continuous()`](https://ggplot2.tidyverse.org/reference/scale_linewidth.html).
  The default `NULL` uses `c(0, 1.5)` for `"full"` and `c(0.25, 1.5)`
  for `"nodal"` and `"main"`. Use this parameter rather than adding a
  linewidth scale to the plot, which would replace the scale built from
  `flow_transform` and `flow_linewidth`.

- flow_alpha:

  transparency of the lines that represent the individual flows when
  `with_positions` is `TRUE` (`flows = "full"`, `"nodal"` or `"main"`),
  a value between 0 (transparent) and 1 (opaque, the default). It
  replaces the deprecated `alpha` parameter in `...`.

- disk_alpha:

  transparency of the disks when `with_positions` is `TRUE`
  (`flows = "destination"` or `"attractiveness"`, or disks added with
  `show_destination`, `show_attractiveness` or `show_production`), a
  value between 0 (transparent) and 1 (opaque, the default)

- disk_size:

  size of the largest disk when `with_positions` is `TRUE` (same cases
  as `disk_alpha`), a positive number (6 by default): the area of each
  disk is proportional to its value, the largest value giving a disk of
  this size, as with the `max_size` parameter of
  [`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html)

- flow_colour:

  colour of the lines that represent the individual flows when
  `with_positions` is `TRUE` (`flows = "full"`, `"nodal"` or `"main"`):
  a single colour, a name such as `"darkblue"` or a hexadecimal code
  such as `"#08519c"`. The default `NULL` gives the default colour of
  the theme of the plot (its ink, black with the default theme), even
  when the theme is added after the plot is built. It replaces the
  deprecated `colour` parameter in `...`.

- disk_colour:

  colour of the disks when `with_positions` is `TRUE` and the disks have
  a single kind: `flows = "destination"` or `"attractiveness"`, or disks
  of a single kind added with `show_destination`, `show_attractiveness`
  or `show_production`. A single colour, `NULL` (default) for the
  default colour of the theme.

- location_colours:

  colours of the disks when the productions and the destination values
  are both shown (`show_production = TRUE` with `show_destination` or
  `show_attractiveness`, bipartite models only): a character vector of
  two colours named `"origin"` (the productions) and `"destination"`
  (the incoming flows or the attractivenesses), e.g.
  `c(origin = "grey50", destination = "darkred")`. The default `NULL`
  gives the colours of the default fill scale of ggplot2.

- disk_colour_by:

  an expression whose value colours the disks, in the same cases as
  `disk_colour` (disks of a single kind), see "Colours mapped to values"
  below. It is evaluated with data masking in the **variables of the
  locations of the disks** (see
  [`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)),
  with their names as is: the variables of the destinations for the
  incoming flows and the attractivenesses, those of the origins for the
  productions. It must give one value per location, e.g. `region` or
  `population > 1e5`.

- flow_colour_by:

  an expression whose value colours the arrows of the flow maps
  (`flows = "full"`, `"nodal"` or `"main"` with
  `with_positions = TRUE`), see "Colours mapped to values" below. It is
  evaluated with data masking in the **columns of the individual
  flows**, those of
  `fortify(object, flows, with_positions = TRUE, with_names = TRUE, with_variables = TRUE)`:
  `origin_idx`, `destination_idx`, `flow`, `origin_name`,
  `destination_name`, the coordinates and the variables of both ends of
  the flows **prefixed** by `origin_` and `destination_` (e.g.
  `destination_region`). It must give one value per drawn flow.

- name_avoid_flows:

  the arrows avoided by the names on the flow maps with names
  (`flows = "full"`, `"nodal"` or `"main"` with `with_positions = TRUE`
  and `with_names = TRUE`): a single number between 0 and 1, the names
  avoid the drawn arrows whose flow is at least this fraction of the
  largest drawn flow (0 for all the drawn arrows). `NULL` or `NA`
  disables this repulsion. The default value is given by the package
  option `blvim.name_avoid_flows`, 0.25 when it is not set: use
  `options(blvim.name_avoid_flows = NA)` to disable the repulsion
  globally. The width of the zones avoided along the arrows is set by
  the option `blvim.name_avoid_size` (the `point.size` of ggrepel, 1 by
  default, see
  [blvim-package](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md)).
  This argument has no effect without the ggrepel package, as the names
  are then placed next to the locations without repulsion.

- name_locations:

  the locations named on the flow maps with names (same cases as
  `name_avoid_flows`): `"values"` (default) names the locations whose
  represented value is above `cut_off`, that is the locations of the
  disks, or without disks the destinations whose destination flow is
  above `cut_off`, while `"all"` also names every location at an end
  (origin or destination) of a drawn arrow, each location being named
  once (in each panel of `grid_autoplot()`).

- main_tolerance:

  the relative tolerance of the main flows (`flows = "main"`), a single
  number in \\\[0, 1)\\ (0.1 by default): the main flows of an origin
  are its flows that are at least `1 - main_tolerance` times its largest
  flow, see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md).
  With 0, only the largest flow of each origin is kept (all of them when
  they are exactly tied). A warning is issued when it is given for
  another representation.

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
the `sim_df` data frame. On the contrary, this function produces a full
graphical representation of each SIM. It is therefore limited to small
collections of SIMs (as specified by the `max_sims` parameter, which
defaults to 25).

Under the hood, the function uses
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)
and shares code with
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)
to have identical representations. It is simply based on the facet
wrapping facility of ggplot2. In particular, the `key` parameter is used
as the wrapping variable in the call to
[`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html).
If not specified, the function generates an `id` variable which ranges
from 1 to the number of SIMs in the `sim_df` data frame. If specified,
it is evaluated in the context of the data frame and used for wrapping.
Note that if the expression evaluates to identical values for different
SIMs, they will be drawn on the same panel of the final figure, which
may produce meaningless representations. Parameters of
[`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)
can be set using the `fw_params` parameter (in a list).

The colours of the maps can show values of the locations
(`disk_colour_by`) or of the flows (`flow_colour_by`), as in
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)
(see its section "Colours mapped to values"): the expressions are
evaluated for each model, in its variables of the locations (common to
the models of the collection, see
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md))
or in its individual flows, and all the panels share the same colour
scales.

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
many panels of `grid_autoplot()`, and a smaller radius (e.g. 1 mm)
avoids large empty zones around the locations that receive many flows.

## Names

When the `with_names` parameter is `TRUE`, the location names
([`location_names()`](https://fabrice-rossi.github.io/blvim/reference/location_names.md))
are used to label the axes of the graphical representation. If names are
not specified, they are replaced by indexes. In the matrix
representations of the flows and in the bar plots, the destinations are
shown from left to right in their order, and their names are displayed
vertically when they would overlap otherwise (adding a complete theme
such as
[`ggplot2::theme_light()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)
cancels this setting).

For the position-based representations and when `with_names` is `TRUE`,
the names of the destinations are added to the graphical representation.
If `with_labels` is `TRUE` the names are represented as labels instead
of plain text (see
[`ggplot2::geom_label()`](https://ggplot2.tidyverse.org/reference/geom_text.html)).
If the `ggrepel` package is installed, its functions are used instead of
`ggplot2` native functions, and the names are kept away from the disks,
whatever their size. When disks are used to show aggregated flows, the
names match the chosen locations: for destination flow and
attractiveness, destination locations are named, while for production,
origin locations are named (they can be both named when the model is
bipartite). On the flow maps (`"full"`, `"nodal"` and `"main"`), the
named locations are those whose represented value is above `cut_off`
(the disks, or the destinations whose destination flow is above
`cut_off` without disks): `name_locations = "all"` also names the
locations at an end of a drawn arrow. With ggrepel, the names of the
flow maps are also kept away from the largest arrows, those whose flow
is at least the fraction `name_avoid_flows` of the largest drawn flow
(0.25 by default).

## See also

[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
[`autoplot.sim_df()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_df.md),
[`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md),
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md),
and
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
for a presentation of the graphical representations.

## Examples

``` r
positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])
all_flows <- grid_blvim(distances, production, seq(1.05, 1.35, by = 0.1),
  seq(1, 2.5, by = 0.5) / 400,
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
## default display (flows as matrices) with a custom wrapping variable
grid_autoplot(all_flows_df, paste(alpha, "~", beta))

## with positions
grid_autoplot(all_flows_df,
  with_positions = TRUE, show_destination = TRUE,
  flow_linewidth = c(0, 1), disk_size = 2
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## catchment areas: nodal flows coloured by their destination, disks by
## the region of the destinations (a variable of the locations)
destination_variables(all_flows_df$sim) <- data.frame(
  region = factor(french_cities$region[1:10])
)
grid_autoplot(all_flows_df,
  flows = "nodal", with_positions = TRUE, show_destination = TRUE,
  flow_colour_by = factor(destination_idx), disk_colour_by = region,
  disk_size = 2
) +
  ggplot2::coord_sf(crs = "epsg:4326")

# \donttest{
## bar plots
grid_autoplot(all_flows_df, flows = "attractiveness")

## main flows (the destinations that receive at least 90% of the largest
## flow of each city)
grid_autoplot(all_flows_df,
  flows = "main", with_positions = TRUE, show_destination = TRUE,
  disk_size = 2
) +
  ggplot2::coord_sf(crs = "epsg:4326")

# }
```
