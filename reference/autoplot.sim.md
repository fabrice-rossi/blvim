# Create a complete ggplot for a spatial interaction model

This function graphically represents the flows of a spatial interaction
model, in different direct or aggregated forms.

## Usage

``` r
# S3 method for class 'sim'
autoplot(
  object,
  flows = c("full", "destination", "attractiveness", "nodal", "main"),
  with_names = FALSE,
  with_positions = FALSE,
  show_destination = FALSE,
  show_attractiveness = FALSE,
  show_production = FALSE,
  cut_off = 100 * .Machine$double.eps^0.5,
  adjust_limits = FALSE,
  with_labels = FALSE,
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

- object:

  a spatial interaction model object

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

- ...:

  additional parameters, see details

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
  once (in each panel of
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)).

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

The graphical representation depends on the values of `flows` and
`with_positions`. It is based on the data frame representation produced
by
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md).

If `with_positions` is `FALSE` (default value), the graphical
representations are "abstract". Depending on `flows` we have the
following representations:

- `"full"`: this is the default case for which the full flow matrix is
  represented. It is extracted from the spatial interaction model with
  [`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md)
  and displayed using a matrix representation with origin locations in
  rows and destination locations in columns. The colour of a cell
  corresponds to the intensity of a flow between the corresponding
  locations. To mimic the standard top-to-bottom reading order of a flow
  matrix, the top row of the graphical representation corresponds to the
  first origin location.

- `"destination"`: the function computes the incoming flows for
  destination locations (using
  [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md))
  and represents them with a bar plot (each bar is proportional to the
  incoming flow);

- `"attractiveness"`: the function uses a bar plot to represent the
  attractivenesses of the destination locations (as given by
  [`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)).
  This is interesting for dynamic models where those values are updated
  during the iterations (see
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  for details). When the calculation has converged (see
  [`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md)),
  the incoming flow of each destination is its attractiveness multiplied
  by its conversion factor (see
  [`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)):
  the `"destination"` and `"attractiveness"` graphics are then almost
  identical when all the conversion factors are equal to one (the
  default), identical up to scale when they are equal, and different
  otherwise.

- `"nodal"`: as for `"full"`, the flow matrix is represented, but only
  with the nodal flows, the other flows being set to zero. The nodal
  flows are the largest flows of the locations that are not terminals,
  according to Nystuen and Dacey's definition (see
  [`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
  and
  [`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)).
  They are only defined for non bipartite models.

- `"main"`: as for `"nodal"`, the flow matrix is represented, but only
  with the main flows, the other flows being set to zero. The main flows
  of an origin are the flows to its main destinations, those to which it
  sends at least `1 - main_tolerance` times its largest flow (see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)):
  each row has at least one non zero cell, and several ones when the
  largest flows of the origin are tied or almost tied. Contrarily to the
  nodal flows, the main flows are defined for all the models, bipartite
  or not, and for all the origins. In non bipartite models, the flow of
  a location to itself competes as any other flow: the main destination
  of a location can be itself (a cell of the diagonal).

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

When the `with_positions` parameter is `TRUE`, the location positions
([`location_positions()`](https://fabrice-rossi.github.io/blvim/reference/location_positions.md))
are used to produce more "geographically informed" representations. Note
that if no positions are known for the locations, using
`with_positions = TRUE` is an error. Depending on `flows` we have the
following representations:

- `"full"`: this is the default case for which the full flow matrix is
  represented. Positions for both origin and destination locations are
  needed. The representation uses arrows from origin location positions
  to destination location positions. The thickness of the lines
  (`linewidth` aesthetic) is proportional to the flows, from 0 for the
  smallest flow to 1.5 for the largest one (this can be changed with
  `flow_linewidth`). Only segments that carry a flow above the `cut_off`
  value are included. When the spatial interaction model is not
  bipartite (see
  [`sim_is_bipartite()`](https://fabrice-rossi.github.io/blvim/reference/sim_is_bipartite.md)),
  zero-length segments corresponding to self-exchanges are removed. The
  segments are drawn by a layer similar to
  [`ggplot2::geom_segment()`](https://ggplot2.tidyverse.org/reference/geom_segment.html),
  to which the additional parameters in `...` are passed (they must be
  named): `arrow` (see
  [`ggplot2::arrow()`](https://rdrr.io/r/grid/arrow.html), `NULL` to
  remove the arrowheads), `arrow.fill`, `lineend` and `linejoin`. The
  segments have the default colour of the theme (black with the default
  theme), the colour `flow_colour`, or colours that show a value of the
  flows (`flow_colour_by`, see the section "Colours mapped to values").
  They are opaque by default: `flow_alpha` sets their transparency (e.g.
  to keep the names readable where they overlap the arrows). The length
  of the arrowheads given by `arrow` (1.5 mm by default) is the one of
  the thinnest lines: the arrowheads grow with the width of the lines
  (by this width), but take at most half of the visible length of the
  segments. When the flows in both directions between two locations are
  drawn (in non bipartite models), the two segments are drawn side by
  side, separated by `separation` mm (0.5 by default, `NULL` to draw
  them on top of each other). In addition to the individual flows, the
  representation can include location-based information. If
  `show_production` is `TRUE`, the production constraints (obtained by
  [`production()`](https://fabrice-rossi.github.io/blvim/reference/production.md))
  are shown as disks centred on the origin locations. If
  `show_destination` is `TRUE`, incoming flows (obtained by
  [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md))
  are shown as disks centred on the destination locations. If
  `show_attractiveness` is `TRUE`, attractivenesses (obtained by
  [`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md))
  are shown as disks centred on the destination locations.
  `show_destination` and `show_attractiveness` are not compatible (only
  one can be `TRUE`). `show_production` is compatible with
  `show_destination` or `show_attractiveness` for bipartite models only
  (see
  [`sim_is_bipartite()`](https://fabrice-rossi.github.io/blvim/reference/sim_is_bipartite.md)).
  The areas of the disks are proportional to the values they represent
  ([`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html)),
  the largest value giving a disk of size `disk_size` (6 by default).
  The disks are opaque by default: `disk_alpha` sets their transparency.
  They have the default colour of the points of the theme (black with
  the default theme), the colour `disk_colour`, or colours that show a
  value of the locations (`disk_colour_by`, see the section "Colours
  mapped to values"). When both productions and destination values are
  shown, the disks are coloured by kind of location instead, with the
  colours of `location_colours` (by default those of the default fill
  scale of ggplot2). When disks are used, the segments stop at `gap` mm
  (0.75 by default) from their border, so that the arrowheads remain
  visible. Use `disk_size` rather than adding a size scale to the plot,
  which would replace the scale built by the function (ggplot2 reports
  it): the segments still stop at the border of the disks with another
  size scale, assuming the default stroke of
  [`ggplot2::geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html).
  With or without disks, the segments are kept at `exclusion_radius` mm
  (another parameter in `...`, 1.5 by default, 0 to draw the segments up
  to the locations) from the locations, so that the arrowheads that
  converge on a location without disk do not overlap: the segments stop
  at the furthest of this distance and of `gap` mm from the disk.

- `"nodal"`: the representation is the one of `"full"` (including the
  optional disks), restricted to the nodal flows (see above). Each
  location that is not a terminal is linked to the location to which it
  sends its largest flow: in a model where the terminals are the active
  destinations, this shows the catchment areas of the destinations. As
  all the nodal flows are significant, the thickness of the lines starts
  by default at 0.25 instead of 0.

- `"main"`: the representation is the one of `"nodal"` (including the
  optional disks and the thickness of the lines starting at 0.25),
  restricted to the main flows (see above): each origin is linked to its
  main destinations, which shows where the trips of each location mainly
  go, also in bipartite models. As the zero-length segments of `"full"`,
  the main flow of a location to itself (in non bipartite models) is not
  drawn: a location whose main destination is itself has no outgoing
  arrow (it has outgoing arrows when other destinations are almost tied
  with itself).

- `"destination"`: the function draws a disk at each destination
  location, with an area proportional to the incoming flow at this
  destination location (using
  [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md)).
  Only destinations with an incoming flow above the `cut_off` value are
  included. As above, the disks are opaque and of the colour of the
  theme by default (see `disk_alpha` and `disk_colour`), and the size of
  the largest disk is given by `disk_size`.

- `"attractiveness"`: the function draws a disk at each destination
  location, with an area proportional to the attractiveness of the
  destination. When the calculation has converged (see
  [`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md)),
  the `"destination"` and `"attractiveness"` graphics are almost
  identical when all the conversion factors are equal to one (see
  [`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)),
  and differ by these factors otherwise. Only destinations with an
  attractiveness above the `cut_off` value are included.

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

## Colours mapped to values

On the maps, the colours of the disks and of the arrows can show a value
of the locations or of the flows, such as a region, while the sizes of
the disks and the widths of the arrows keep showing the flows:

- `disk_colour_by` colours the disks by a value of their locations. It
  is evaluated in the variables of the locations of the disks
  ([`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)),
  designated by their names, e.g. `disk_colour_by = region` for a
  `region` variable;

- `flow_colour_by` colours the arrows by a value of the flows. It is
  evaluated in the data frame of the individual flows (see
  [`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)),
  where the variables of the locations are prefixed by the end of the
  flow: `flow_colour_by = destination_region` shows where each region
  draws its visitors from, `origin_region` where each region sends its
  trips, and `origin_region == destination_region` separates the flows
  within the regions from the flows between them. The indexes of the
  locations are always available, even without variables: with
  `flows = "nodal"`, `flow_colour_by = factor(destination_idx)` shows
  the catchment area of each terminal, and with `flows = "main"` the
  main destination of each origin.

Both arguments use data masking, as in dplyr: they accept a name, an
expression of the names (computed values), or a vector with one value
per location or per flow. A name of the data takes precedence over an
object of the same name in the calling environment: use `.env$x` to
designate the object. An unknown name gives an error that lists the
available names. Run
`fortify(object, with_positions = TRUE, with_names = TRUE, with_variables = TRUE)`
to see the columns available to `flow_colour_by`.

The values can be categorical (a factor, a character or logical vector)
or numeric: convert numeric codes, such as the codes of the regions of
[french_cities](https://fabrice-rossi.github.io/blvim/reference/french_cities.md),
to factors with [`factor()`](https://rdrr.io/r/base/factor.html). The
disks use the fill scale and the arrows the colour scale of ggplot2,
with their default palettes, so that both can be changed by adding a
scale to the plot, e.g.
[`ggplot2::scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
and
[`ggplot2::scale_colour_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html),
or
[`ggplot2::scale_colour_viridis_c()`](https://ggplot2.tidyverse.org/reference/scale_viridis.html)
for numeric values. A palette distinguishable by colour blind readers is
obtained with `values = grDevices::palette.colors()` (Okabe-Ito, 9
colours). Thin arrows are hard to tell apart by colour: prefer a few
categories, and thicker lines (`flow_linewidth`). The titles of the
legends are the expressions, which can be changed with
[`ggplot2::labs()`](https://ggplot2.tidyverse.org/reference/labs.html)
(`fill` for the disks, `colour` for the arrows).

A mapping cannot be combined with the fixed colour of the same elements
(`disk_colour`, `flow_colour`), and `disk_colour_by` cannot be used when
the productions and the destination values are both shown, as the colour
of the disks gives then their kind (see `location_colours`).

## See also

[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)
for the underlying data,
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
for collections of models,
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
for models in a data frame,
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
for the nodal flows and
[`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)
for the main flows.

## Examples

``` r
positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])
flows <- blvim(distances, production, 1.5, 1 / 150, attractiveness,
  origin_data = list(
    names = french_cities$name[1:10],
    positions = positions
  ),
  destination_data = list(
    names = french_cities$name[1:10],
    positions = positions
  ),
  bipartite = FALSE
)
ggplot2::autoplot(flows)

## bar plots should be almost identical if convergence occurred
sim_converged(flows)
#> [1] TRUE
ggplot2::autoplot(flows, "destination")

ggplot2::autoplot(flows, "attractiveness")

## names inclusion
ggplot2::autoplot(flows, "destination", with_names = TRUE)

ggplot2::autoplot(flows, with_names = TRUE)

## positions
ggplot2::autoplot(flows, "attractiveness", with_positions = TRUE) +
  ggplot2::coord_sf(crs = "epsg:4326")

ggplot2::autoplot(flows, "destination",
  with_positions = TRUE,
  with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

ggplot2::autoplot(flows, "destination",
  with_positions = TRUE,
  with_names = TRUE, with_labels = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

ggplot2::autoplot(flows, with_positions = TRUE) +
  ggplot2::coord_sf(crs = "epsg:4326")

## line widths proportional to the square root of the flows
ggplot2::autoplot(flows, with_positions = TRUE, flow_transform = "sqrt") +
  ggplot2::coord_sf(crs = "epsg:4326")

## thicker lines
ggplot2::autoplot(flows, with_positions = TRUE, flow_linewidth = c(0, 3)) +
  ggplot2::coord_sf(crs = "epsg:4326")

## longer and closed arrowheads
ggplot2::autoplot(flows,
  with_positions = TRUE,
  arrow = ggplot2::arrow(length = ggplot2::unit(2.5, "mm"), type = "closed")
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## individual flows combined with destination flows: the segments stop at
## the border of the disks, whatever their size (here larger disks)
ggplot2::autoplot(flows,
  with_positions = TRUE,
  show_destination = TRUE, disk_size = 10
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## colours of the arrows and of the disks
ggplot2::autoplot(flows,
  with_positions = TRUE, show_destination = TRUE,
  flow_colour = "grey40", disk_colour = "darkred"
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## semi-transparent arrows and disks, under the names
ggplot2::autoplot(flows,
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
  flow_alpha = 0.5, disk_alpha = 0.5
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## more space around the locations for the arrowheads
ggplot2::autoplot(flows, with_positions = TRUE, exclusion_radius = 3) +
  ggplot2::coord_sf(crs = "epsg:4326")

## two-way flows, drawn side by side: a model with more active destinations,
## without the smallest flows, with thicker lines and a wider separation
two_way <- blvim(distances, production, 1.2, 1 / 150, attractiveness,
  origin_data = list(
    names = french_cities$name[1:10],
    positions = positions
  ),
  destination_data = list(
    names = french_cities$name[1:10],
    positions = positions
  ),
  bipartite = FALSE
)
ggplot2::autoplot(two_way,
  with_positions = TRUE, show_destination = TRUE, cut_off = 0.05,
  flow_linewidth = c(0.5, 2.5), separation = 1
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## no arrowheads, two-way flows on top of each other
ggplot2::autoplot(flows,
  with_positions = TRUE,
  show_destination = TRUE,
  arrow = NULL, separation = NULL
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## nodal flows (largest flows of the non terminal locations) combined with
## the attractivenesses
ggplot2::autoplot(flows, "nodal",
  with_positions = TRUE,
  show_attractiveness = TRUE, with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## colours mapped to values (see the section "Colours mapped to values"):
## variables of the locations, here the region of each city as a factor
destination_variables(two_way) <- data.frame(
  region = factor(french_cities$region[1:10]),
  population = french_cities$population[1:10]
)
## the names available to flow_colour_by: the columns of the flows
names(ggplot2::fortify(two_way,
  with_positions = TRUE, with_names = TRUE, with_variables = TRUE
))
#>  [1] "longitude"              "latitude"               "xend"                  
#>  [4] "yend"                   "origin_idx"             "destination_idx"       
#>  [7] "flow"                   "origin_name"            "destination_name"      
#> [10] "origin_region"          "origin_population"      "destination_region"    
#> [13] "destination_population"
## disks coloured by the region of the destinations (unprefixed variable),
## arrows by the region of the destination of the flows (prefixed column)
ggplot2::autoplot(two_way,
  with_positions = TRUE, show_destination = TRUE, cut_off = 0.05,
  disk_colour_by = region, flow_colour_by = destination_region
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## flows within a region or between regions, with chosen colours
ggplot2::autoplot(two_way,
  with_positions = TRUE, cut_off = 0.05,
  flow_colour_by = origin_region == destination_region
) +
  ggplot2::scale_colour_manual(
    values = c("TRUE" = "darkred", "FALSE" = "grey60"),
    labels = c("TRUE" = "within", "FALSE" = "between")
  ) +
  ggplot2::labs(colour = "flows") +
  ggplot2::coord_sf(crs = "epsg:4326")

## main flows: the destinations that receive at least 90% of the largest
## flow of each city (the arrows of the cities whose main destination is
## themselves are not drawn)
ggplot2::autoplot(two_way, "main",
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE
) +
  ggplot2::coord_sf(crs = "epsg:4326")

## only the largest flow of each city
ggplot2::autoplot(two_way, "main", main_tolerance = 0, with_names = TRUE)

## catchment areas: each nodal flow coloured by its destination (no variable
## needed), with a computed value for the disks
ggplot2::autoplot(two_way, "nodal",
  with_positions = TRUE, show_destination = TRUE,
  flow_colour_by = factor(destination_idx),
  disk_colour_by = population > 3e5
) +
  ggplot2::coord_sf(crs = "epsg:4326")
```
