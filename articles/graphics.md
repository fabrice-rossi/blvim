# Graphical Representations

blvim provides graphical representations of its main objects: spatial
interaction models, collections of models, diagnostics of the algorithms
and analyses of the equilibria. They are all built with
[ggplot2](https://ggplot2.tidyverse.org/), as methods of its
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
generic, completed by three functions:
[`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md),
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
and
[`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md).
Each of them returns a ggplot object, which can be modified as usual,
with labels, themes, coordinate systems, scales or additional layers.
The data behind most of the figures are obtained with the
[`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
methods of the same objects.

This vignette gives an overview of these tools on a small example. The
details are given in the documentation of each function, while the other
vignettes use the figures to analyse models:
[`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md)
for a complete analysis,
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
for collections of models and
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
for the stability of the equilibria.

## Overview

The following table lists the objects that can be represented, the
functions that produce them and the functions that represent them.

| Object | Obtained with | Represented with | Representations |
|:---|:---|:---|:---|
| `sim` | [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md), [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) | flows, destination flows, attractivenesses, nodal flows, main flows |
| `sim` and a vector |  | [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md) | any value of the destinations or of the origins |
| `blvim_logs` | [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md) | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) | final potentials of the runs of [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) |
| `blvim_history` | [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md) | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) | iterations of the runs of [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) |
| `sim_stability` | [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md) | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) | rates and eigenvectors of the linear dynamics |
| `sim_sensitivity` | [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md) | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) | derivatives of the attractivenesses |
| `sim_list` | [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md), [`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md) | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) | variability of the flows, destination flows or attractivenesses, activity and co-activation of the destinations, shares of the nodal, main and present flows |
| `sim_df` | [`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md) | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) | one value per model on the parameter grid |
| `sim_df` | [`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md) | [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md) | one model per panel |
| `sim_df` | [`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md) | [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md) | variability of a group of models per panel |

The representations of the locations share a set of arguments,
summarised below.

| Argument | Role | Functions |
|:---|:---|:---|
| `flows` | the represented quantity | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for `sim` and `sim_list`, [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md), [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md) |
| `with_names` | names of the locations | all but the diagnostics and [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for `sim_df` |
| `with_positions` | maps instead of abstract representations | same |
| `with_labels` | names as labels on the maps | same |
| `cut_off` | smallest value represented on the maps | same |
| `adjust_limits` | limits of the maps after the cut-off | same |
| `show_destination`, `show_attractiveness`, `show_production` | disks on the flow maps | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for `sim`, [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md) |
| `flow_transform`, `flow_linewidth`, `flow_alpha` | scale and transparency of the individual flows | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for `sim` and `sim_list`, [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md), [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md) |
| `...` | parameters of the layer of the flow maps | same |
| `name_avoid_flows`, `name_locations` | arrows avoided by the names and named locations on the flow maps | same |
| `disk_size`, `disk_alpha` | size of the largest disk and transparency of the disks | all the functions that draw maps with disks |
| `main_tolerance` | tolerance of the main flows | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for `sim` and `sim_list`, [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md), [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md) |
| `presence_threshold` | threshold of the present flows | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for `sim_list`, [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md) |
| `coactivation_measure`, `coactivation_min_variation` | measure of the co-activation and destinations represented | same |
| `qmin`, `qmax`, `normalisation` | quantiles of the variability | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for `sim_list`, [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md) |
| `key`, `fw_params` | panels | [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md), [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md) |

`cut_off` follows two rules. For the values that have a unit (flows,
destination flows, attractivenesses, the values of
[`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md)),
it is absolute, in that unit, and its default value is tiny (about
\\1.5\times10^{-6}\\): it only removes the numerical zeros, such as the
inactive destinations. For the eigenvectors of
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
and the derivatives of
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md),
whose scale is arbitrary or differs between the parameters, it is
relative to the largest absolute value, with a default value of 0.01.

## A Running Example

``` r

library(blvim)
## we use ggplot2 for graphical representations
library(ggplot2)
## the minimal theme of ggplot2 for all the figures
theme_set(theme_minimal())
```

We use the first 15 French cities of the `french_cities` data set, as in
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md),
in a non-bipartite setting with unit productions, with \\\alpha=1.25\\
and a cost scale \\1/\beta\\ of 125 km, and the best of 20 runs of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
from random starting points. The graphical representations use the names
and the positions of the cities, given here when the model is built. The
positions are the longitudes and latitudes of the town halls, whose
columns are renamed `longitude` and `latitude`: the axis titles of the
maps come from these names. The other runs are kept (`keep_runs = TRUE`)
and the iterations of the gradient ascent are recorded
(`history = TRUE`), for the diagnostics.

``` r

distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
locations <- list(names = french_cities$name[1:15], positions = positions)
set.seed(1)
model <- blvim(distances, production, 1.25, 1 / 125, blvim_initialise(n = 20),
  bipartite = FALSE, origin_data = locations, destination_data = locations,
  control = blvim_gradient_control(history = TRUE), keep_runs = TRUE
)
```

## One Model

The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of a model represents, according to its `flows` argument, the
flows between the locations (`"full"`, the default), the flows received
by the destinations (`"destination"`), their attractivenesses
(`"attractiveness"`), the nodal flows (`"nodal"`, non-bipartite models
only) or the main flows (`"main"`). Each of them has an abstract
representation and, with `with_positions = TRUE`, a map.

### Abstract Representations

By default, the flows are shown as a matrix, with the origins in rows
and the destinations in columns, in the order of the model, and the
colour of each cell gives the flow. `with_names = TRUE` replaces the
indexes of the locations by their names.

``` r

autoplot(model, with_names = TRUE)
```

![Flow matrix of the 15 cities, origins in rows and destinations in
columns. The diagonal cells of the seven active cities (Paris,
Marseille, Lyon, Toulouse, Nantes, Strasbourg and Bordeaux) are light
blue. The columns of the eight other cities are dark, and their rows
have a light cell in the column of Paris (Lille, Reims and Le Havre),
Marseille (Nice, Montpellier and Toulon), Nantes (Rennes) or Lyon
(Saint-Étienne).](graphics_files/figure-html/full_matrix-1.png)

The destination flows and the attractivenesses are shown as bar plots,
here the destination flows. As in the flow matrix, the destinations are
shown from left to right in their order, with vertical names when they
would overlap. At equilibrium, the flow received by each destination is
its attractiveness multiplied by its conversion factor (see
[`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)).
Here, the conversion factors are equal to 1: the two bar plots are
almost identical when the algorithm has converged (see
[`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md)).

``` r

autoplot(model, "destination", with_names = TRUE)
```

![Bar plot of the destination flows, one bar per city in the order of
the columns of the flow matrix, with vertical names. Paris and Marseille
receive about 4.5, Nantes and Lyon about 1.7, Bordeaux, Strasbourg and
Toulouse slightly less than 1, and the eight other cities
nothing.](graphics_files/figure-html/destination_bars-1.png)

The nodal flows are the largest flows of the locations that are not
terminals (see
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
and
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)).
The `"nodal"` representation is the flow matrix restricted to them: each
row has at most one non-zero cell.

``` r

autoplot(model, "nodal", with_names = TRUE)
```

![Matrix of the nodal flows, dark except for eight cells: Nice,
Montpellier and Toulon send their nodal flow to Marseille, Lille, Reims
and Le Havre to Paris, Rennes to Nantes and Saint-Étienne to Lyon. The
rows of the seven active cities are
empty.](graphics_files/figure-html/nodal_matrix-1.png)

The main flows of an origin are its flows to its main destinations,
those that receive at least `1 - main_tolerance` times its largest flow
(0.9 with the default `main_tolerance = 0.1`, see
[`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)).
Contrarily to the nodal flows, they are defined for all the models,
bipartite or not, and for all the origins, terminals included. The
`"main"` representation is the flow matrix restricted to them: each row
has at least one non-zero cell, and several ones when the largest flows
of an origin are tied or almost tied. In a non-bipartite model, the flow
of a location to itself competes as any other flow: here,
`autoplot(model, "main", with_names = TRUE)` shows the nodal flows of
the previous matrix and the diagonal cells of the seven active cities,
which are their own main destinations.

### Maps

With `with_positions = TRUE`, the flows are drawn as arrows from the
origins to the destinations, whose width is proportional to the flow.
The positions of the French cities are longitudes and latitudes:
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html) gives
the map a correct aspect ratio (it needs the sf package). The axes are
named after the columns of the positions, here `longitude` and
`latitude`.

The maps are drawn over the country borders of [Natural
Earth](https://www.naturalearthdata.com/) (public domain data), given by
the rnaturalearth and rnaturalearthdata packages when they are
installed, with the `background` argument: this layer is drawn below the
flows and the disks, without changing the limits of the map, those of
the locations. The `xlim` and `ylim` arguments of
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html) extend
them to the whole of mainland France (without Corsica, where the data
have no city), on all the maps, including those of several panels.

``` r

has_borders <- requireNamespace("rnaturalearth", quietly = TRUE) &&
  requireNamespace("rnaturalearthdata", quietly = TRUE)
country_borders <- if (has_borders) {
  geom_sf(
    data = rnaturalearth::ne_countries(
      scale = "medium", continent = "Europe", returnclass = "sf"
    ),
    fill = "grey95", colour = "grey70", linewidth = 0.2,
    inherit.aes = FALSE
  )
}
## the limits of the maps (in degrees): mainland France, with the margins
## added by coord_sf(), leaving out Corsica, where the data have no city
france <- list(longitude = c(-5.2, 7.8), latitude = c(42.3, 51.1))
```

``` r

autoplot(model, with_positions = TRUE, background = country_borders) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the flows as arrows, with longitude and latitude axes. Thick
arrows converge on Paris from the north and the west, on Marseille from
the west and the east, and on Nantes from the north. Many thinner arrows
join the other cities. The country borders are drawn in light grey under
the map.](graphics_files/figure-html/full_map-1.png)

The map can show the attractivenesses (`show_attractiveness = TRUE`) or
the destination flows (`show_destination = TRUE`) as disks centred on
the destinations, and the productions of the origins
(`show_production = TRUE`). The areas of the disks are proportional to
the values, the largest one having the size `disk_size` (6 by default),
and the arrows stop before the disks, so that their heads remain
visible. With `with_names = TRUE`, the names of the destinations are
added (of the origins when only the productions are shown), limited, as
the disks, to the values above the cut-off (see the
[overview](#overview); its default value only removes the numerical
zeros): here, only the active cities are named.

``` r

autoplot(model,
  with_positions = TRUE, show_attractiveness = TRUE, with_names = TRUE,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![The same map with a disk on each active city, whose size gives its
attractiveness, and the names of these cities. Paris and Marseille have
the largest disks, Nantes and Lyon medium ones, Bordeaux, Strasbourg and
Toulouse small ones. The arrows stop before the disks. The country
borders are drawn in light grey under the
map.](graphics_files/figure-html/full_map_disks-1.png)

The destination flows and the attractivenesses alone are shown as disks
whose area is proportional to the value: a zero value gives no disk.

``` r

autoplot(model, "destination",
  with_positions = TRUE, with_names = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the destination flows, with black disks on the seven active
cities and their names. Paris and Marseille have the largest disks,
Nantes and Lyon medium ones, Bordeaux, Strasbourg and Toulouse small
ones. The country borders are drawn in light grey under the
map.](graphics_files/figure-html/destination_map-1.png)

The nodal flows link each location that is not a terminal to the
location to which it sends its largest flow. Here, the terminals are the
active destinations, and the map shows their catchment areas.

``` r

autoplot(model, "nodal",
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the nodal flows, with the destination flows as disks. Three
thick arrows converge on Paris, from Le Havre, Lille and Reims, and
three on Marseille, from Montpellier, Nice and the nearby Toulon. A thin
arrow joins Rennes to Nantes and a short one Saint-Étienne to Lyon.
Bordeaux, Toulouse and Strasbourg receive no nodal flow. The country
borders are drawn in light grey under the
map.](graphics_files/figure-html/nodal_map-1.png)

If the ggrepel package is installed, the names of the flow maps are kept
away from the largest arrows: those whose flow is at least the fraction
`name_avoid_flows` of the largest drawn flow (0.25 by default, 0 for all
the drawn arrows). `name_avoid_flows = NA` turns this off for one map,
and `options(blvim.name_avoid_flows = NA)` for all of them; the width of
the zones avoided along the arrows is set by the option
`blvim.name_avoid_size` (see `?blvim-package`). By default, the named
locations are those of the values above the cut-off, and some arrows
start from unnamed cities. With `name_locations = "all"`, every location
at an end of a drawn arrow is also named, here the cities that send
their nodal flows to the active ones.

``` r

autoplot(model, "nodal",
  with_positions = TRUE, show_attractiveness = TRUE, with_names = TRUE,
  name_locations = "all",
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![The map of the nodal flows with the attractivenesses as disks and the
names of the 15 cities, each next to its city and off the arrows. Lille,
Le Havre and Reims are named at the start of the three thick arrows that
converge on Paris, Montpellier and Nice at the start of those that
converge on Marseille, and Toulon just below Marseille. Rennes is named
above the thin arrow to Nantes and Saint-Étienne below the short arrow
to Lyon. Bordeaux, Toulouse and Strasbourg have a disk but no arrow. The
country borders are drawn in light grey under the
map.](graphics_files/figure-html/nodal_map_all_names-1.png)

The terminals can also be shown on a map of all the flows, by colouring
the disks with `disk_colour_by` (see [Colours Mapped to
Values](#colours-mapped-to-values) below) and the logical vector given
by
[`is_terminal()`](https://fabrice-rossi.github.io/blvim/reference/is_terminal.md)
([`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)
gives their indexes). The disks of the attractivenesses and of the
destination flows are limited to the active destinations, all terminals
here: the disks of the productions (`show_production = TRUE`), equal for
all the cities, mark them all. The vector is taken from the calling
environment, as the locations have no variable of this name
(`.env$terminal` designates it otherwise).

``` r

terminal <- is_terminal(model)
autoplot(model,
  with_positions = TRUE, show_production = TRUE, with_names = TRUE,
  disk_colour_by = terminal, disk_size = 4,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of all the flows with a disk of the same size on each of the 15
cities, coloured by whether the city is a terminal (legend terminal,
FALSE in red and TRUE in blue), and their names. The seven terminals,
Paris, Marseille, Lyon, Toulouse, Nantes, Strasbourg and Bordeaux, are
blue. The eight other cities are red: Lille, Le Havre and Reims, with
thick arrows to Paris, Nice and Montpellier, with thick arrows to
Marseille, Toulon, next to Marseille, Rennes, with an arrow to Nantes,
and Saint-Étienne, next to Lyon. The country borders are drawn in light
grey under the
map.](graphics_files/figure-html/full_map_terminals-1.png)

The map of the main flows links each origin to its main destinations,
also in bipartite models. As the zero-length segments of the flow maps,
the main flow of a location to itself is not drawn: a city whose main
destination is itself has no outgoing arrow. With the default tolerance
(0.1), the main destinations of this model are unique, and the seven
active cities are their own main destinations: they keep most of their
trips and have no arrow. The eight arrows are those of the cities that
mainly go elsewhere, here the nodal flows.

``` r

autoplot(model, "main",
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
  name_locations = "all",
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the main flows with the default tolerance, with the destination
flows as disks on the seven active cities and the names of the 15
cities. Thick arrows converge on Paris from Lille, Le Havre and Reims,
and on Marseille from Montpellier and Nice (the arrow from the nearby
Toulon is hidden by the disk of Marseille); thin arrows join Rennes to
Nantes and Saint-Étienne to Lyon. Paris, Marseille, Lyon, Toulouse,
Nantes, Strasbourg and Bordeaux, their own main destinations, have no
outgoing arrow. The country borders are drawn in light grey under the
map.](graphics_files/figure-html/main_map_default-1.png)

A larger tolerance reveals the secondary destinations that receive
almost as much as the main one. With `main_tolerance = 0.7`, the
destinations that receive at least 30% of the largest flow of an origin
are also drawn: Rennes and Saint-Étienne send their trips to two cities,
and Toulouse, its own main destination, now has an arrow to its second
destination.

``` r

autoplot(model, "main",
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
  name_locations = "all", main_tolerance = 0.7,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the main flows with a tolerance of 0.7, with the destination
flows as disks and the names of the 15 cities. As on the map of the
nodal flows, thick arrows converge on Paris from Lille, Le Havre and
Reims, and on Marseille from Montpellier, Nice and the nearby Toulon, an
arrow joins Rennes to Nantes and a short one Saint-Étienne to Lyon.
Thinner arrows show secondary destinations: from Rennes to Paris, from
Saint-Étienne to Marseille and from Toulouse to Marseille. Bordeaux,
Strasbourg and the other active cities have no outgoing arrow. The
country borders are drawn in light grey under the
map.](graphics_files/figure-html/main_map-1.png)

### Selecting and Scaling the Flows

The flows of the BLV models are often concentrated on a few
destinations, and the smaller flows are hardly visible. Two arguments
change the scale of the individual flows (`"full"`, `"nodal"` and
`"main"`): `flow_transform` transforms it, for instance with `"sqrt"`,
which reveals the smaller flows, and `flow_linewidth` sets the widths of
the thinnest and of the thickest lines on the maps (from 0 to 1.5 by
default).

``` r

autoplot(model,
  with_positions = TRUE, show_attractiveness = TRUE,
  flow_transform = "sqrt", flow_linewidth = c(0, 2),
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![The flow map with a square root scale and wider lines: arrows join
almost all the pairs of cities, the thickest ones still converging on
Paris, Marseille and Nantes. The country borders are drawn in light grey
under the map.](graphics_files/figure-html/full_map_sqrt-1.png)

`flow_transform` applies also to the colours of the flow matrix.

``` r

autoplot(model, with_names = TRUE, flow_transform = "sqrt")
```

![The flow matrix with a square root colour scale: the small flows to
the active cities appear as dark blue cells in their columns, while the
columns of the eight inactive cities remain uniformly
dark.](graphics_files/figure-html/full_matrix_sqrt-1.png)

On the maps, `cut_off` removes the arrows whose flow is below its value
(and the disks of the destinations whose value is below it).

``` r

autoplot(model,
  with_positions = TRUE, show_attractiveness = TRUE, cut_off = 0.05,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![The flow map with the attractivenesses, restricted to the flows above
0.05: about twenty arrows remain, the thick ones to Paris, Marseille and
Nantes and a few thinner ones, for instance between Bordeaux and
Toulouse. The limits of the map are unchanged. The country borders are
drawn in light grey under the
map.](graphics_files/figure-html/full_map_cut_off-1.png)

The limits of the map are those of all the locations, whatever the
cut-off, so that maps with different cut-off values can be compared.
Above, the cut-off removes arrows but no location. With a larger
cut-off, here on the destination flows, the remaining disks can occupy a
small part of the map: only four cities receive more than 1.5, and the
map keeps the empty space of the northern and eastern cities (this map
and the next one, which illustrate the limits, are drawn with the limits
of the locations and without the borders).

``` r

autoplot(model, "destination",
  with_positions = TRUE, with_names = TRUE, cut_off = 1.5
) +
  coord_sf(crs = "epsg:4326")
```

![Map of the destination flows above 1.5: four disks, on Paris, Nantes,
Lyon and Marseille, with their names. The axes still range from 2°W to
8°E and from 43°N to 51°N, leaving the north and the east of the map
empty.](graphics_files/figure-html/destination_map_cut_off-1.png)

With `adjust_limits = TRUE`, the limits are adjusted by ggplot2 to the
represented elements (and to their names): the map zooms on the four
cities.

``` r

autoplot(model, "destination",
  with_positions = TRUE, with_names = TRUE, cut_off = 1.5,
  adjust_limits = TRUE
) +
  coord_sf(crs = "epsg:4326")
```

![The same map with adjusted limits: the axes now range from about 2°W
to 5.5°E and from 43°N to 49°N, and the four disks with their names fill
the map, Paris at the top, Nantes on the left, Lyon on the right and
Marseille at the
bottom.](graphics_files/figure-html/destination_map_adjust_limits-1.png)

### The Arrows

The arrows of the maps are drawn by a dedicated layer, whose parameters
are given in the `...` argument of
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html):

- `arrow` gives the arrowheads, as
  [`ggplot2::arrow()`](https://rdrr.io/r/grid/arrow.html), or removes
  them with `NULL`. The length of the arrowheads is the one of the
  thinnest lines: they grow with the width of the lines;
- `separation` is the distance in mm between the arrows of the two-way
  flows of non-bipartite models (0.5 by default), drawn side by side,
  and `NULL` draws them on top of each other;
- `gap` is the distance in mm between the end of the arrows and the
  border of the disks (0.75 by default);
- `exclusion_radius` is the smallest distance in mm between the end of
  the arrows and the locations (1.5 by default), so that the arrowheads
  that converge on a location without disk do not overlap. It can also
  be a grid unit relative to the panel, such as `unit(0.03, "snpc")` (3
  % of its smaller side). With arrowheads relative to the panels, small
  on the many panels of
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md),
  a smaller radius (e.g. 1 mm) avoids large empty zones around the
  locations that receive many flows.

The arrows have the default colour of the theme, black with the default
theme: the `flow_colour` argument changes it (see also
[Colours](#colours) below). The arrows and the disks are opaque by
default. The `flow_alpha` and `disk_alpha` arguments set their
transparency, from 0 (transparent) to 1 (opaque): semi-transparent
arrows keep the names readable where they cross them.

For instance, the following map shows only the flows above 0.02, with a
larger separation of the two-way flows, longer and narrower arrowheads,
a larger exclusion radius and a semi-transparent colour.

``` r

autoplot(model,
  with_positions = TRUE, show_attractiveness = TRUE, with_names = TRUE,
  cut_off = 0.02, arrow = arrow(length = unit(2, "mm"), angle = 20),
  separation = 1, exclusion_radius = 3, flow_colour = "darkblue",
  flow_alpha = 0.6,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Flow map restricted to the flows above 0.02, with semi-transparent
dark blue arrows with long and narrow heads, which stop further away
from the cities. The two-way flows, for instance between Bordeaux and
Toulouse or between Lyon and Marseille, are drawn as two parallel
arrows. The country borders are drawn in light grey under the
map.](graphics_files/figure-html/full_map_arrows-1.png)

### Names and Labels

On the maps, the names are drawn as text, or as labels with
`with_labels = TRUE`. If the ggrepel package is installed, its layers
are used instead of the ones of ggplot2: the names do not overlap and
are kept away from the disks and from the largest arrows (see
`name_avoid_flows` above).

``` r

autoplot(model, "attractiveness",
  with_positions = TRUE, with_names = TRUE, with_labels = TRUE,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the attractivenesses with the names of the seven active cities
in framed labels, placed next to the disks without covering them. The
country borders are drawn in light grey under the
map.](graphics_files/figure-html/destination_map_labels-1.png)

### Any Value of the Locations

[`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md)
represents any value of the destinations (by default) or of the origins
(`locations = "origin"`, useful for bipartite models), with the
representations of the destination flows: a bar plot or, with
`with_positions = TRUE`, a map. When some values are negative, the area
of the disks is proportional to their absolute value and their colour
gives their sign. For instance, the balance of each city, the flow it
receives minus its production, shows which cities attract visitors from
the others.

``` r

balance <- destination_flow(model) - production(model)
location_autoplot(model, balance,
  with_positions = TRUE, with_names = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the balance of the cities, the area of each disk giving its
absolute value and its colour its sign. Paris and Marseille have large
positive disks, Nantes and Lyon small positive ones. The eight inactive
cities have medium negative disks (a balance of -1), and Bordeaux,
Strasbourg and Toulouse tiny negative ones. The country borders are
drawn in light grey under the
map.](graphics_files/figure-html/location_autoplot-1.png)

The values can also be categorical (a factor, a character or a logical
vector): the disks have then the same size and their colour gives the
value, while the bar plot is replaced by a dot plot. For instance,
colouring each city by the destination to which it sends its largest
flow shows the catchment areas of the destinations.

``` r

main_destination <- destination_names(model)[apply(flows(model), 1, which.max)]
location_autoplot(model, main_destination, "origin",
  with_positions = TRUE, with_names = TRUE,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  labs(fill = "main destination")
```

![Map of the cities coloured by their main destination, the destination
to which they send their largest flow. Lille, Le Havre, Reims and Paris
go mainly to Paris, Rennes and Nantes to Nantes, Lyon and Saint-Étienne
to Lyon, Montpellier, Marseille, Nice and Toulon to Marseille, while
Bordeaux, Toulouse and Strasbourg are their own main destinations. The
country borders are drawn in light grey under the
map.](graphics_files/figure-html/location_autoplot_categorical-1.png)

This map complements the map of the main flows (`flows = "main"` with
`main_tolerance = 0`, see above), which draws the arrows from each city
to its main destination but no arrow for the cities that are their own
main destination: here, each city has a colour, including the active
cities.

The value is evaluated with data masking in the variables of the
locations (see
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)),
as in dplyr: with a `population` variable,
`location_autoplot(model, population / 1000, with_positions = TRUE)`
maps the population of the cities in thousands, and with a `region`
factor, `location_autoplot(model, region, with_positions = TRUE)`
colours them by region. As with
[`aes()`](https://ggplot2.tidyverse.org/reference/aes.html), the legends
are named after the expression given as value:
[`labs()`](https://ggplot2.tidyverse.org/reference/labs.html) changes
their titles, as `labs(fill = "main destination")` in the previous map
(`size` for the disks of numeric values).

## Diagnostics of the Algorithms

### Multiple Runs

When
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) is
started from several points,
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
describes its runs, and the
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of the result shows their final potentials by decreasing value.
Each plateau corresponds to a final configuration, and its width to the
number of runs that reach it. The colour gives the status of the runs.
Here, the 20 runs reach 19 distinct maxima of the potential: the best of
the 20 runs may not be the global maximum.

``` r

logs <- sim_logs(model)
autoplot(logs)
```

![Staircase of the final potentials of the 20 runs, all converged, from
about -6.45 for the best run down to about -8.2 for the worst one.
Almost all the steps have a width of one
run.](graphics_files/figure-html/logs_staircase-1.png)

With `type = "scatter"`, the final potential of each run is shown as a
function of its cost, the number of evaluations of the potential.

``` r

autoplot(logs, type = "scatter")
```

![Final potential of the 20 runs against their number of evaluations,
between about 20 and 110, without clear relation between the
two.](graphics_files/figure-html/logs_scatter-1.png)

### Iterations

When the iterations are recorded, with the `history` parameter of
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md),
[`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
gives them, for the selected model and the runs kept with
`keep_runs = TRUE` (see
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)).
The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of the result shows the selected quantities as functions of the
iteration number, on a logarithmic scale: by default, the duality gap,
the distance to the final potential, the accepted step and the number of
active destinations.

``` r

history <- sim_history(sim_runs(model))
autoplot(history, what = c("gap", "n_active"))
```

![Two panels of lines against the iteration number, one line per run, on
a logarithmic scale. Left: the duality gap decreases from about 40 to
below 2e-5 in 15 to 85 iterations. Right: the number of active
destinations drops by steps from 15 to its final value, between 5 and 8,
in the first 20 iterations.](graphics_files/figure-html/history-1.png)

## Stability and Sensitivity

[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
analyses the stability of an equilibrium under the linear dynamics, and
its
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method shows the rates of the dynamics (`type = "spectrum"`, the
default) or one of its eigenvectors (`type = "eigenvector"`), here the
slowest direction of return to the equilibrium. As the sign of an
eigenvector is arbitrary, the colour gives the relative signs of its
components. See
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
for their interpretation.

``` r

stability <- sim_stability(model)
autoplot(stability)
```

![Rates of the linear dynamics in decreasing order: six eigenvalues from
about -0.22 to -0.87 and eight transverse rates equal to -1, all below
the dashed zero
line.](graphics_files/figure-html/stability_spectrum-1.png)

``` r

autoplot(stability, "eigenvector",
  with_positions = TRUE, with_names = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the slowest direction: disks of positive sign on Toulouse (the
largest), Nantes and Lyon, of negative sign on Bordeaux (large),
Marseille and Paris (small). Strasbourg is not shown. The country
borders are drawn in light grey under the
map.](graphics_files/figure-html/stability_eigenvector-1.png)

[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
computes the derivatives of the attractivenesses with respect to
\\\alpha\\ and \\\beta\\. Its
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method shows them in two panels, as bar plots one above the other or,
with `with_positions = TRUE`, as maps side by side. Each panel has its
own scale, as the two derivatives can have very different orders of
magnitude. The elasticities given by
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
with `elasticity = TRUE` have no unit: on the maps, they are shown on
the same scale in both panels (see
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)).

``` r

sensitivity <- sim_sensitivity(model)
autoplot(sensitivity, with_names = TRUE)
```

![Two bar plots of the derivatives of the attractivenesses, one bar per
city, for alpha at the top and beta at the bottom. For alpha, Paris and
Marseille have positive derivatives, about 2 and 2.6, while Lyon,
Toulouse, Nantes and Strasbourg have negative ones. The signs are
reversed for beta, with values of a few hundreds. The inactive cities
have zero derivatives.](graphics_files/figure-html/sensitivity-1.png)

## Collections of Models

We compute now the models of a grid of 100 pairs of parameters
\\(\alpha, \beta)\\, with the greedy search of the global maximum of the
potential (see
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)),
and put them in a data frame with
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md).

``` r

models <- grid_blvim(distances, production,
  alphas = seq(1.05, 1.5, length.out = 10),
  betas = 1 / seq(25, 250, length.out = 10),
  bipartite = FALSE, origin_data = locations, destination_data = locations,
  search = "greedy"
)
models_df <- sim_df(models)
```

### Values over the Parameter Grid

The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of a `sim_df` shows one value per model, by default its diversity
(see
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)),
as a function of the cost scale \\1/\beta\\ and of \\\alpha\\.

``` r

autoplot(models_df)
```

![Heatmap of the diversity of the 100 models, with 1/beta from 25 to 250
on the horizontal axis and alpha from 1.05 to 1.5 on the vertical axis.
The diversity is 15 (light blue) for the smallest cost scales and
decreases towards 1 or 2 (dark) when 1/beta and alpha
increase.](graphics_files/figure-html/sim_df-1.png)

The value is an expression evaluated in the data frame, for instance a
column added to it, here the number of active destinations of each model
(see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).
The legend is named after the expression, and `labs(fill = )` changes
its title.

``` r

models_df$active <- rowSums(grid_sim_active(models_df$sim))
autoplot(models_df, active) +
  labs(fill = "active\ndestinations")
```

![Heatmap of the number of active destinations, with the same structure:
15 on the left, decreasing to one or two on the right, faster for large
alpha.](graphics_files/figure-html/sim_df_active-1.png)

### Variability of a Collection

The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of a `sim_list` shows the variability of the models of the
collection, with quantiles of their flows (the median and the quantiles
of levels `qmin` and `qmax`, 0.05 and 0.95 by default). The flow matrix
shows them as nested squares, here for the models with \\1/\beta\\ equal
to 75 or 100 km: a light blue square for the upper quantile, a dark blue
one for the lower quantile and the black outline of the median, their
areas being proportional to the quantiles. A zero quantile gives no
square: a cell without dark square corresponds to a flow that vanishes
in some models, and a cell with only a light square to a flow that
vanishes in most of them. By default, the flows of each origin are
divided by its production (`normalisation = "origin"`), so that each row
shows the shares of the trips of an origin: the variability of the small
origins stays visible when the productions are very different.
`normalisation = "none"` shows the flows themselves, rescaled by their
largest quantile, and `normalisation = "full"` the flows divided by the
total production.

``` r

intermediate <- models[round(1 / models_df$beta) %in% c(75, 100)]
autoplot(intermediate, with_names = TRUE)
```

![Matrix of nested squares, origins in rows and destinations in columns,
for the 20 models with 1/beta equal to 75 or 100 km. On the diagonal,
Paris, Marseille, Lyon, Toulouse, Strasbourg, Bordeaux and Rennes have
large dark blue squares: they keep most of their trips in all the
models. Nice, Nantes, Lille, Reims and Le Havre have light blue squares
with a large black outline (they keep their trips in most models), and
Montpellier, Toulon and Saint-Étienne only light squares. Toulon sends
almost all its trips to Marseille in most models (a large dark square),
Montpellier most of them and Nice about half; Saint-Étienne sends most
of its trips to Lyon. Lille, Reims and Le Havre have small dark squares
inside large light ones in the Paris column: they send a small part of
their trips to Paris, and almost all of them in a few models. Nantes
always sends a part of its trips to Rennes, and Rennes to Nantes in most
models.](graphics_files/figure-html/sim_list_full-1.png)

The destination flows and the attractivenesses are shown as crossbars:
each box spans the destination from its lower quantile to its upper
quantile, and its middle bar is the median.

``` r

autoplot(intermediate, "destination", with_names = TRUE)
```

![Crossbars of the destination flows of the same models, one per city,
with vertical names. Marseille receives from 2.1 to 4.4 (median 3.7) and
Paris from 1 to 4.4 (median 1.3). Lyon, Nantes, Rennes and Saint-Étienne
range from 0 to about 2, with medians of about 1.9, 1, 1 and 0.
Toulouse, Strasbourg and Bordeaux receive about 1 in all the models,
Nice, Lille, Reims and Le Havre between 0 and 1, Montpellier between 0
and 0.8 (median 0), and Toulon almost
nothing.](graphics_files/figure-html/sim_list_destination_bars-1.png)

On maps, they are shown with nested disks, with the same encoding as the
nested squares. The names avoid the largest disks, as on the maps of a
model.

``` r

autoplot(intermediate, "destination",
  with_positions = TRUE, with_names = TRUE,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the quantiles of the destination flows of the same models, as
nested disks on each city, with the names of the cities. Marseille and
Paris have the largest disks, with a dark core, as Toulouse, Bordeaux
and Strasbourg. Lyon, Nantes, Rennes, Nice, Lille, Reims and Le Havre
have light disks with a black outline but no dark core, Saint-Étienne
and Montpellier only a light disk, and Toulon a tiny light disk. The
country borders are drawn in light grey under the
map.](graphics_files/figure-html/sim_list_destination_map-1.png)

The map of the flows draws the median flows as black arrows, over light
blue lines whose widths give the upper quantiles: the light lines
without black arrow correspond to flows that exist in some models only.
The lower quantile is not drawn on the map (it is on the matrix): a flow
present in all the models is best seen with the shares of the present
flows (`flows = "presence"`, see below). The arrows have the arguments
of the maps of a model (`cut_off`, `flow_transform`, `flow_linewidth`,
`flow_alpha` and the parameters of the arrows in `...`).

``` r

autoplot(intermediate,
  with_positions = TRUE, with_names = TRUE, cut_off = 0.02,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the flows of the same models above 0.02: black arrows for the
median flows over light blue lines for their 95% quantiles. Thick arrows
converge on Marseille from Toulon, Nice and Montpellier, and on Lyon
from Saint-Étienne. Thinner arrows join Lille, Reims and Le Havre to
Paris over wide light lines, and Nantes and Rennes in both directions.
Light lines without black arrow, for instance from Lyon to
Saint-Étienne, show flows that exist in some models only. The country
borders are drawn in light grey under the
map.](graphics_files/figure-html/sim_list_flow_map-1.png)

The two directions of a pair of cities often appear together, side by
side. Between two cities active in the same models, the flows go both
ways in each model, as every city produces trips. Between two cities
active in alternation, such as Nantes and Rennes here, the direction
changes with the models: Nantes sends a large part of its trips to
Rennes in the models where Nantes is not a centre, and Rennes to Nantes
in those where Rennes is not one. The co-activation of the destinations,
below, shows which ones alternate.

In the collections of models of the Boltzmann-Lotka-Volterra model, the
main variation of the destinations is often whether they are active at
all. `flows = "activity"` shows the share of the models in which each
destination is active (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)),
with a bar plot or, here, a map, whose largest disk corresponds to a
destination active in all the models.

``` r

autoplot(intermediate, "activity",
  with_positions = TRUE, with_names = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the share of the 20 models in which each city is active, as
black disks. Paris, Marseille, Toulouse, Strasbourg and Bordeaux, active
in all the models, have the largest disks, followed by Rennes (0.9) and
Lyon (0.8). Lille, Nantes, Reims, Le Havre and Nice are active in about
half of the models, Montpellier and Saint-Étienne in about a third, and
Toulon in one model. The country borders are drawn in light grey under
the map.](graphics_files/figure-html/sim_list_activity_map-1.png)

### Co-activation of the Destinations

The share of activity of each destination does not say whether the
destinations are active in the same models: a central city active alone
in some models and a pair of cities active together in the other ones
can have similar shares, while the pair is not made of two independent
centres. `flows = "coactivation"` shows how the activity of the
destinations varies jointly (see
[`grid_sim_coactivation()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_coactivation.md)),
with a heatmap of the correlations of their activity: blue cells for
destinations active in the same models, red cells for destinations
active in alternation, which reveals the competitions between centres.
The diagonal gives the share of the models in which each destination is
active. Only the destinations whose activity varies are shown, those
active in at least 5% of the models and inactive in at least 5% of them
(`coactivation_min_variation`): the caption names the other ones. The
destinations are ordered so that the groups of destinations active
together are contiguous.

``` r

autoplot(intermediate, "coactivation", with_names = TRUE)
```

![Heatmap of the correlations of the activity of 10 cities over the 20
models, with their shares of activity on the diagonal. Most cells are
blue: Lille, Nice, Reims and Le Havre are active together (correlations
from 0.73 to 1), with Nantes and Montpellier. Three cells are red: Lyon
and Saint-Étienne (-0.68), Rennes and Saint-Étienne (-0.45), Nantes and
Rennes (-0.30). The caption names the cities active in all the models:
Paris, Marseille, Toulouse, Strasbourg and
Bordeaux.](graphics_files/figure-html/sim_list_coactivation-1.png)

The blue block comes from the parameters: when the cost scale and the
returns to scale allow many centres, all the small ones are active
together. The red cells are the competitions: Saint-Étienne is a centre
in the models where Lyon is not, and Nantes and Rennes tend to
alternate. `coactivation_measure = "conditional"` gives, in percent, the
share of the models in which the destination of the column is active
among those in which the destination of the row is active. This measure
is not symmetric and shows the nesting of the centres: a 100 means that
the destination of the column is always active when the destination of
the row is. The colour compares this share with the share of activity of
the destination of the column over all the models, on its diagonal cell:
red when the destination of the row makes it rarer (never active
together for the darkest red), blue when it makes it more frequent.

``` r

autoplot(intermediate, "coactivation",
  with_names = TRUE, coactivation_measure = "conditional"
)
```

![Heatmap of the conditional activity of the same 10 cities, in percent.
The rows of Toulon and Montpellier are dark blue, mostly 100: when these
small centres are active, the others are too. The row of Saint-Étienne
is light red at Lyon (43% against 80% over all the models), and the row
of Lyon light red at Saint-Étienne (19% against
35%).](graphics_files/figure-html/sim_list_conditional_activity-1.png)

### Nodal, Main and Present Flows of a Collection

`flows = "nodal"` (non-bipartite models only), `flows = "main"` and
`flows = "presence"` show, for each pair of locations, the share of the
models of the collection in which the flow is a nodal flow, a main flow
(with the tolerance `main_tolerance`) or a present flow, i.e. a flow
that carries at least `presence_threshold` of the trips of its origin
(5% by default). Without positions, the shares are shown as a matrix,
with the origins in rows and the destinations in columns, the pairs that
are never nodal (or main, or present) being empty. On a map, each pair
is drawn as an arrow whose width gives the share, on a fixed scale from
0 to 1 (legend “share”), so that the maps of different collections can
be compared. As for the other representations of the collections,
`cut_off` removes the pairs whose share is below it: by default, every
flow that is nodal (or main, or present) in at least one model is drawn.
The quantiles and the normalisation are not used.

``` r

autoplot(intermediate, "nodal",
  with_positions = TRUE, with_names = TRUE, name_locations = "all",
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the share of the 20 models in which each flow is a nodal flow,
as arrows whose width gives the share, with the names of their ends.
Thick arrows join Toulon to Marseille (0.9) and Saint-Étienne to Lyon
(0.8), medium ones Montpellier (0.65) and Nice (0.5) to Marseille, and
thin ones Lille, Reims and Le Havre to Paris and Nantes to Rennes (0.25
to 0.3). The other cities send no nodal flow in any model. The country
borders are drawn in light grey under the
map.](graphics_files/figure-html/sim_list_nodal_map-1.png)

The matrix of the main flows also shows the flows of the cities to
themselves, on its diagonal: the share of the models in which a city is
its own main destination. Each row adds up to at least one, as each city
has at least one main destination in each model, and to more when a city
splits its trips almost evenly between several destinations (here Nice,
in one model).

``` r

autoplot(intermediate, "main", with_names = TRUE)
```

![Matrix of the share of the 20 models in which each flow is a main
flow, origins in rows and destinations in columns, from light blue
(small shares) to dark blue (all the models), the other cells being
empty. The diagonal cells of Paris, Marseille, Lyon, Toulouse,
Strasbourg, Bordeaux and Rennes are dark: these cities are always their
own main destination. The diagonal cells of Lille, Nantes, Reims and Le
Havre are medium dark (about 0.7), those of Nice and Montpellier medium,
and those of Saint-Étienne and Toulon light. Off the diagonal, the cells
of the nodal flows: Toulon and Saint-Étienne to Marseille and Lyon
(dark), Montpellier and Nice to Marseille (medium), Lille, Reims and Le
Havre to Paris and Nantes to Rennes
(light).](graphics_files/figure-html/sim_list_main_matrix-1.png)

The present flows show which flows are certain in the collection,
whatever their size, and which ones appear in some models only: a thick
arrow is a flow present in all the models, even when it is small. Here,
with a threshold of 10% of the trips of the origins, the flows of Reims
to Paris and of Montpellier, Toulon and Nice to Marseille are present in
all the models or almost, those of Lille and Le Havre to Paris in 60% of
them, while the flows between Nantes and Rennes, and between Lyon and
Saint-Étienne, go in one direction or the other depending on the models.

``` r

autoplot(intermediate, "presence",
  with_positions = TRUE, with_names = TRUE, presence_threshold = 0.1,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the share of the 20 models in which each flow carries at least
10% of the trips of its origin, as arrows whose width gives the share,
with the names of the cities. The thickest arrows (all the models) go
from Reims to Paris and from Montpellier and Toulon to Marseille, and
from Nice to Marseille (0.95). Nantes sends to Rennes in 90% of the
models and Rennes to Nantes in 55%, Saint-Étienne to Lyon in 80% and
Lyon to Saint-Étienne in 35%. Lille and Le Havre send to Paris in 60% of
the models. Thin arrows join Saint-Étienne, Lyon and Toulouse to
Marseille, Le Havre to Rennes and Nantes to Paris. The country borders
are drawn in light grey under the
map.](graphics_files/figure-html/sim_list_presence_map-1.png)

### One Panel per Model

[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
represents each model of a `sim_df` in its own panel, with the
representations of
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
for a model and the same arguments. The `key` argument identifies the
models in the titles of the panels, and `fw_params` gives the parameters
of
[`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html).
As this representation is meant for a few models, it is limited to 25
models by default (`max_sims`).

``` r

selected <- round(models_df$alpha, 2) == 1.25 &
  round(1 / models_df$beta) %in% c(50, 100, 150, 200)
some_models <- models_df[selected, ]
grid_autoplot(some_models, 1 / beta,
  with_positions = TRUE, show_attractiveness = TRUE,
  flow_transform = "sqrt", fw_params = list(labeller = "label_both"),
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![Four maps of the flows with attractiveness disks, for alpha equal to
1.25 and 1/beta equal to 50, 100, 150 and 200 km. At 50 km, almost all
cities have disks and short arrows join neighbours. When 1/beta
increases, the disks concentrate on fewer cities, until only Paris and
Marseille remain at 200 km, receiving thick arrows from all the other
cities. The country borders are drawn in light grey under the
maps.](graphics_files/figure-html/grid_autoplot-1.png)

On the maps of neighbouring panels, the labels of the longitudes can
overlap (e.g. “8°E” and “2°W” side by side), and
`guide_axis(check.overlap = TRUE)` has no effect with
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html). The
previous figure, as the next one, removes the graduations of the axes,
with `theme(axis.text = element_blank(), axis.ticks = element_blank())`.
Fewer breaks also avoid the overlap, with
`scale_x_continuous(n.breaks = 3)`, which works with
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html). This
scale replaces the one that holds the limits of the maps (ggplot2
reports it), whose limits are then adjusted to the drawn elements, as
with `adjust_limits = TRUE`, unless
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html) sets
them, as on these maps.

### One Panel per Group of Models

[`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
partitions the models of a `sim_df` according to its `key` argument, and
shows the variability of each group in its own panel, with the
representations of
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
for a collection. Here, we group the models by ranges of the cost scale,
and show the share of the models of each group in which each destination
is active.

``` r

models_df$scale <- cut(1 / models_df$beta, c(0, 100, 175, 250),
  labels = c("short", "medium", "long")
)
grid_var_autoplot(models_df, scale,
  flows = "activity", with_positions = TRUE, disk_size = 4,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![Three maps of the share of the models in which each city is active,
for the short, medium and long cost scales. Short: disks on all the
cities, the largest on Paris, Marseille, Toulouse, Strasbourg, Bordeaux
and Rennes. Medium: large disks on Paris and Marseille, medium ones on
Bordeaux, Strasbourg, Lyon, Toulouse and Rennes, a small one on Nantes,
tiny or no disks on the other cities. Long: large disks on Paris and
Marseille and a tiny one on Lyon. The country borders are drawn in light
grey under the
maps.](graphics_files/figure-html/grid_var_autoplot-1.png)

## The Data behind the Figures

The [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
methods of the models, of the collections and of the analyses of the
equilibria give the data frames used by their
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
methods, with the corresponding arguments. They can be used to build
other figures. The destinations are identified by their index,
`destination_idx`, the values being in a column named after the quantity
(here `destination`, the incoming flows).

``` r

head(fortify(model, flows = "destination", with_names = TRUE))
#>   destination_idx destination      name
#> 1               1   4.6154270     Paris
#> 2               2   4.4869451 Marseille
#> 3               3   1.6355414      Lyon
#> 4               4   0.8044383  Toulouse
#> 5               5   0.0000000      Nice
#> 6               6   1.7158267    Nantes
```

With `with_positions = TRUE`, the data frames contain the positions of
the locations (in their first columns), and only the values above the
cut-off. The individual flows are identified by the indexes of their
origin and destination, and by their names with `with_names = TRUE`.

``` r

head(fortify(model, flows = "full", with_positions = TRUE, cut_off = 0.01))
#>   longitude latitude   xend    yend origin_idx destination_idx       flow
#> 1    2.3525  48.8564 2.3525 48.8564          1               1 0.97445700
#> 2    4.8350  45.7676 2.3525 48.8564          3               1 0.06347193
#> 3    1.4442  43.6046 2.3525 48.8564          4               1 0.02455326
#> 4   -1.5543  47.2184 2.3525 48.8564          6               1 0.13385365
#> 5    7.7520  48.5733 2.3525 48.8564          8               1 0.12944441
#> 6   -0.5794  44.8379 2.3525 48.8564          9               1 0.05351622
```

[`flows_df()`](https://fabrice-rossi.github.io/blvim/reference/flows_df.md)
gives more control on the extraction of the flows,
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
gives the graph of the nodal flows and
[`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)
the main flows.

## Customising the Figures

As the figures are ggplot objects, labels, themes, coordinate systems
and scales can be added as usual, as in the previous figures. For
instance, the following map uses larger disks, a title and another
theme.

``` r

autoplot(model, "attractiveness",
  with_positions = TRUE, with_names = TRUE, disk_size = 10,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  labs(title = "Attractiveness") +
  theme_light()
```

![Map of the attractivenesses on a light theme, with the title
Attractiveness: large black disks on Paris and Marseille, medium ones on
Nantes and Lyon, small ones on Bordeaux, Strasbourg and Toulouse. The
country borders are drawn in light grey under the
map.](graphics_files/figure-html/custom-1.png)

Most figures use the default scales of ggplot2. A few scales are set by
the functions themselves: ggplot2 reports that they are replaced when
another scale is added for the same aesthetic, and their settings are
lost:

- the linewidth scale of the flow maps implements `flow_transform` and
  `flow_linewidth`: use these arguments rather than a linewidth scale;
- the fill scale of the flow matrix implements `flow_transform`, when it
  is not the identity;
- the discrete position scales of the abstract representations order the
  locations and give their names;
- the continuous position scales of the maps hold their limits, those of
  all the locations (unless `adjust_limits = TRUE`): with another
  position scale, such as `scale_x_continuous(n.breaks = 3)` for panels
  (see above), the limits are adjusted to the drawn elements;
- all the disks use an area scale
  ([`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html)):
  use `disk_size` to change the size of the largest disk, as in the
  previous figure;
- the variability plots of the collections use manual fill and colour
  scales for the quantiles: use `quantile_colours` to change their
  colours;
- the maps of signed values (eigenvectors, derivatives,
  [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md))
  use a fill scale that shows both signs even when only one is present:
  use `sign_colours` to change their colours.

### Colours

The colours of the figures are set by arguments of the plotting
functions, rather than by scales added to the plots. Each argument is a
single colour (a name such as `"darkred"` or a hexadecimal code such as
`"#08519c"`), or a vector of colours named after the categories it
colours, in any order:

| argument | colours | functions |
|----|----|----|
| `flow_colour` | the arrows of the flow maps | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html), [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md) |
| `disk_colour` | the disks, when they have a single kind | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html), [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md), [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md), activity maps of the collections |
| `location_colours` | `c(origin = , destination = )`: the productions and the destination values shown together (bipartite models) | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html), [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md) |
| `sign_colours` | `c("+" = , "-" = )`: the maps of signed values | [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md), [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for stability and sensitivity |
| `kind_colours` | `c(eigenvalue = , "transverse rate" = )`: the spectrum | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for stability |
| `quantile_colours` | `c(upper = , median = , lower = )`: the quantiles of the variability plots | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) for collections, [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md) |

By default, the arrows and the disks of a single kind have the default
colour of the theme (its ink, black with the default theme), the
categories the colours of the default scales of ggplot2, and the
quantiles are light and dark blue around a median of the colour of the
theme (`median = NA`). The default colours follow the theme even when it
is added after the plot is built, as in the previous figure. A colour
argument given to a figure that does not use it gives a warning, for
instance `flow_colour` for a map of the attractivenesses. The colours
can also show values of the locations or of the flows, see the next
section.

The following map uses grey arrows to bring out the dark red disks of
the attractivenesses.

``` r

autoplot(model,
  with_positions = TRUE, show_attractiveness = TRUE, with_names = TRUE,
  flow_colour = "grey50", disk_colour = "darkred",
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Flow map with grey arrows and dark red disks proportional to the
attractivenesses, the largest on Paris and Marseille. The country
borders are drawn in light grey under the
map.](graphics_files/figure-html/colours-1.png)

The named vectors need all their names: here, the slowest direction of
the stability analysis with positive components in dark red and negative
ones in blue.

``` r

autoplot(sim_stability(model), "eigenvector",
  with_positions = TRUE, with_names = TRUE,
  sign_colours = c("+" = "darkred", "-" = "steelblue"),
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the slowest direction of the stability analysis, with dark red
disks for the positive components and blue disks for the negative ones.
The country borders are drawn in light grey under the
map.](graphics_files/figure-html/colours_signs-1.png)

The disks of the maps are drawn with the shape 21 of
[`geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html),
and their colour is their fill. The colours of the categorical values of
[`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md),
which have no colour argument, are changed with a fill scale, for
instance `scale_fill_manual(values = grDevices::palette.colors())` for
the Okabe-Ito palette, which colour blind readers can distinguish.

### Colours Mapped to Values

The colours of the maps of a model can also show values, such as the
region of the cities, while the sizes of the disks and the widths of the
arrows keep showing the flows. Two arguments of
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
and
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
map a value to the colours, as
[`aes()`](https://ggplot2.tidyverse.org/reference/aes.html) does in
ggplot2, but they are evaluated in two different places:

| argument | colours | evaluated in | names |
|----|----|----|----|
| `disk_colour_by` | the disks, when they have a single kind | the variables of the locations of the disks | the variables, as is: `region` |
| `flow_colour_by` | the arrows of the flow maps | the data frame of the individual flows | its columns: `origin_idx`, `destination_idx`, `flow`, and the variables prefixed by the end of the flow: `origin_region`, `destination_region` |

The disks belong to locations, so `disk_colour_by` sees the variables of
the locations, those of the destinations for the incoming flows and the
attractivenesses, and those of the origins for the productions. The
arrows link two locations, so `flow_colour_by` must say which end it
uses.

We first give the cities two variables, their region (the numeric codes
of `french_cities` turned into a factor of names) and their population.
In a non-bipartite model, the origins and the destinations are the same
locations, and `destination_variables<-` sets the variables of both.

``` r

region_names <- c(
  "11" = "Île-de-France", "28" = "Normandie", "32" = "Hauts-de-France",
  "44" = "Grand Est", "52" = "Pays de la Loire", "53" = "Bretagne",
  "75" = "Nouvelle-Aquitaine", "76" = "Occitanie",
  "84" = "Auvergne-Rhône-Alpes", "93" = "Provence-Alpes-Côte d'Azur"
)
destination_variables(model) <- data.frame(
  region = factor(region_names[as.character(french_cities$region[1:15])]),
  population = french_cities$population[1:15]
)
```

The names available to `flow_colour_by` are the columns of the data
frame of the individual flows given by
[`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html) with
`with_variables = TRUE` (and `with_positions = TRUE`,
`with_names = TRUE`, as `flow_colour_by` sees them all).

``` r

names(fortify(model,
  with_positions = TRUE, with_names = TRUE, with_variables = TRUE
))
#>  [1] "longitude"              "latitude"               "xend"                  
#>  [4] "yend"                   "origin_idx"             "destination_idx"       
#>  [7] "flow"                   "origin_name"            "destination_name"      
#> [10] "origin_region"          "origin_population"      "destination_region"    
#> [13] "destination_population"
```

The disks are coloured by the region of the cities with
`disk_colour_by = region`, here on the map of the nodal flows.

``` r

autoplot(model, "nodal",
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
  disk_colour_by = region,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the nodal flows with the destination flows as disks, coloured
by the region of the seven active cities, with a legend of the seven
regions. The black arrows converge on Paris (from Lille, Reims and Le
Havre), Marseille (from Nice, Montpellier and Toulon) and Nantes (from
Rennes); the short arrow from Saint-Étienne to Lyon is hidden by the
disk of Lyon. The country borders are drawn in light grey under the
map.](graphics_files/figure-html/colour_by_disks-1.png)

The arrows are coloured by the region of the destination of the flows
with `flow_colour_by = destination_region`: on the nodal flows, this
shows the regions whose cities attract the visitors of the others. The
disks and the arrows use different scales of ggplot2 (`fill` and
`colour`), trained on different values: a single scale for both
aesthetics gives the same colour to a region on the disks and on the
arrows, and a common title merges the two legends.

``` r

autoplot(model, "nodal",
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
  disk_colour_by = region, flow_colour_by = destination_region,
  background = country_borders
) +
  scale_colour_discrete(aesthetics = c("colour", "fill")) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  labs(colour = "region", fill = "region")
```

![The same map with the arrows coloured by the region of their
destination, with the colours of the disks: the arrows that converge on
Paris have the colour of Île-de-France, those on Marseille the colour of
Provence-Alpes-Côte d'Azur and the arrow from Rennes to Nantes the
colour of Pays de la Loire. A single legend shows the colours of the
regions. The country borders are drawn in light grey under the
map.](graphics_files/figure-html/colour_by_arrows-1.png)

Both arguments accept any expression of their names, evaluated with data
masking as in dplyr. Here, the flows within a region are separated from
the flows between regions, with chosen colours and labels. The indexes
of the locations are available even without variables: with the nodal
flows, `flow_colour_by = factor(destination_idx)` shows the catchment
area of each terminal. Numeric values, such as
`disk_colour_by = population / 1000`, get a continuous scale,
e.g. [`scale_fill_viridis_c()`](https://ggplot2.tidyverse.org/reference/scale_viridis.html),
but categorical values with a few levels are easier to read, especially
on thin arrows.

``` r

autoplot(model,
  with_positions = TRUE, cut_off = 0.02,
  flow_colour_by = origin_region == destination_region,
  background = country_borders
) +
  scale_colour_manual(
    values = c("TRUE" = "darkred", "FALSE" = "grey60"),
    labels = c("TRUE" = "within a region", "FALSE" = "between regions")
  ) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  labs(colour = "flows")
```

![Flow map of the flows above 0.02, the arrows within a region in dark
red and the arrows between regions in grey. Thick dark red arrows join
Nice and Toulon to Marseille and Saint-Étienne to Lyon, and thin ones
Montpellier to Toulouse and Reims to Strasbourg, while most arrows, such
as those to Paris, are grey. The country borders are drawn in light grey
under the map.](graphics_files/figure-html/colour_by_expression-1.png)

An unknown name gives an error that lists the available names. A mapping
cannot be combined with the fixed colour of the same elements
(`disk_colour` or `flow_colour`), nor `disk_colour_by` with the disks of
the productions and of the destination values shown together, whose
colour gives their kind.
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
accepts the same arguments, evaluated for each model of the collection.
