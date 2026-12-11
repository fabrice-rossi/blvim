# Systematic exploration of the BLV solution space

``` r

library(blvim)
## we use ggplot2 for graphical representations
library(ggplot2)
```

One of the main objectives of the `blvim` package is to ease the
systematic exploration of the BLV model’s solution space when \\\alpha\\
and \\\beta\\ vary. This is supported by a collection of `grid_*`
functions.

## Locations and setup

We shall work with a regular grid of locations, in a symmetric
(non-bipartite) case.

``` r

locations <- expand.grid(x = 1:5, y = 1:5)
locations$name <- LETTERS[1:25]
ggplot(locations, aes(x, y, label = name)) +
  geom_text() +
  coord_fixed()
```

![A five by five grid showing the regularity of the location
positions.](grid_files/figure-html/regular_grid_example-1.png)

We use the Euclidean distance between the points as the interaction
costs.

``` r

costs <- as.matrix(dist(locations[c("x", "y")]))
```

And finally, we consider unitary productions and initial
attractivenesses.

``` r

location_prod <- rep(1, nrow(locations))
location_att <- rep(1, nrow(locations))
```

## Computing a collection of models

The main function for systematic exploration is
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
which computes a collection of spatial interaction models (the BLV
models obtained by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md))
for all pairwise combinations of \\\alpha\\ and \\\beta\\ provided.

For the \\\alpha\\ parameter, we generally recommend focussing on values
strictly larger than 1 (setting \\\alpha=1\\ significantly slows down
the convergence of the historical Boltzmann–Lotka–Volterra algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
but not of its default algorithm). For \\\beta\\, we aim to cover local
models (with a large \\\beta\\) and long-range ones (with a small
\\\beta\\). Here, distances between positions range from 1 to
approximately 7, so a typical range for \\\frac{1}{\beta}\\ could be
\\\[0.5, 4\]\\. However, in this simple example, all models send their
flows to the central location as soon as \\\frac{1}{\beta}\\ is slightly
larger than 1, so we restrict \\\frac{1}{\beta}\\ to \\\[0.5, 1.75\]\\
and \\\alpha\\ to \\\[1.05, 1.75\]\\.

The collection of models is computed by
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
as follows. Note that while we could specify the location data as
parameters of the call, it is generally simpler to do so on the
resulting
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md).

``` r

models <- grid_blvim(costs,
  location_prod,
  alphas = seq(1.05, 1.75, length.out = 25),
  betas = 1 / seq(0.5, 1.75, length.out = 25),
  location_att,
  bipartite = FALSE,
  iter_max = 5000
)
```

We now specify the location data.

``` r

destination_names(models) <- locations$name
destination_positions(models) <- as.matrix(locations[c("x", "y")])
```

An important point to note is that the
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)
returned by
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
is *homogeneous*: it uses the same cost matrix and the same location
data. This is enforced in the package because most of the exploration
methods proposed would not make sense for a heterogeneous collection of
spatial interaction models.

## Exploring the results

### Single model extraction

The
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)
object behaves like a read-only list. We can therefore extract any of
the models, for instance to display the corresponding flows, as
demonstrated below for the first model, using both the standard matrix
display and the position-based one.

``` r

autoplot(models[[1]]) +
  scale_fill_gradient(low = "white", high = "black") +
  coord_fixed()
```

![Matrix representation of the flows, with a dominant diagonal (strong
self-interactions) and a few weaker diagonal bands: most flows are
local.](grid_files/figure-html/regular_grid_model_1_matrix-1.png)

``` r

autoplot(models[[10]],
  flows = "full", with_positions = TRUE,
  arrow = arrow(length = unit(0.01, "npc")),
  flow_linewidth = c(0, 1)
) +
  coord_fixed()
```

![Dot and arrow representation of the flows on the five by five grid.
Four internal locations, at (2,2), (2,4), (4,2) and (4,4), act as hubs:
the other locations send most of their flows to the nearest hub or
hubs.](grid_files/figure-html/regular_grid_model_10_position_flows-1.png)

### Variability plot

The `sim_list` object has a
[`ggplot2::autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method that provides a variability plot. The aim is to display
statistics of the flows over the collection of spatial interaction
models in the list. The default representation focuses on individual
flows as shown below.

``` r

autoplot(models, with_names = TRUE) +
  theme_light()
```

![Variability plot of the flows, with origins A to Y on the y-axis and
destinations on the x-axis. Column M (the centre) contains, for every
origin, a large light blue square with a black outline of almost the
same size and no dark blue square: most models send all flows to M.
Columns G, I, Q and S contain smaller light blue squares of varying
sizes without outline, while all other columns are empty: those
locations receive almost no
flow.](grid_files/figure-html/regular_grid_variability_flows-1.png)

Each flow is represented by up to three nested squares whose areas are
proportional to statistics of the flow over the collection: a light blue
square for the 0.95 quantile, a black outline for the median and a dark
blue square for the 0.05 quantile (the quantiles can be chosen with the
`qmin` and `qmax` parameters). For instance, the M column shows the
flows received from all locations by location M (the centre point of the
locations). The black outlines correspond to the median of the flow
received by M over all the models: they are almost as large as the light
blue squares, while there is no dark blue square, as the 0.05 quantile
of those flows is zero. The light blue squares without outline of
columns G, I, Q and S show flows that appear in some models only, with a
zero median. The figure shows in particular that many of the locations
do not receive incoming flow in any model.

The position-based figure shows only the destination flows, using nested
disks with the same encoding to display statistics of those flows.

``` r

autoplot(models, flows = "destination", with_positions = TRUE) +
  coord_fixed()
```

![Position-based variability plot of the destination flows on the 5x5
grid. A large light blue disk at the centre (3,3) with a black outline
of almost the same size shows a high median flow, with no dark blue
disk. Smaller light blue disks without outline appear at (2,2), (2,4),
(4,2) and (4,4). The border of the grid is
empty.](grid_files/figure-html/regular_grid_variability_position-1.png)

The figure confirms that the external locations receive no flow. The
median flow received by M, the central location, is significantly larger
than other flows. The absence of dark blue disk for this location shows
that its 0.05 quantile is zero: for a few models in the list, the
central location does not receive any flow. This is illustrated for the
first model of the list in the figure above. Conversely, the four
locations around the centre receive flows in a minority of the models
only, as their median flow is zero.

### Statistics-oriented display

In addition to the variability of the flows, we can display a numerical
value for each spatial interaction model on a single plot. To facilitate
this, the collection of models first has to be integrated into a data
frame-like object. This is done with the
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
function.

``` r

models_df <- sim_df(models)
```

The result is a data frame with a special `sim` column that contains the
original
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)
object as well as the parameters used to build the model (\\\alpha\\ and
\\\beta\\), diagnostics on the
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
runs, and the Shannon
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)
of the models.

``` r

knitr::kable(head(models_df))
```

|    alpha | beta | diversity | potential | iterations | converged | sim        |
|---------:|-----:|----------:|----------:|-----------:|:----------|:-----------|
| 1.050000 |    2 |  24.88589 | -12.63575 |         27 | TRUE      | c(0.6908…. |
| 1.079167 |    2 |  24.85825 | -12.96648 |         31 | TRUE      | c(0.6895…. |
| 1.108333 |    2 |  24.81323 | -13.27887 |         48 | TRUE      | c(0.6882…. |
| 1.137500 |    2 |  24.72713 | -13.57363 |        157 | TRUE      | c(0.6873…. |
| 1.166667 |    2 |  23.24813 | -13.78705 |        266 | TRUE      | c(0.6809…. |
| 1.195833 |    2 |  14.51609 | -13.37524 |         93 | TRUE      | c(0.5875…. |

The
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
object has a
[`ggplot2::autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method which shows by default the diversities of the models.

``` r

autoplot(models_df) +
  scale_fill_viridis_c()
```

![Heatmap of the diversity of the models, with α (1.05 to 1.75) on the
y-axis and 1/β (0.5 to 1.75) on the x-axis. High diversity (yellow, up
to 25) is restricted to the bottom-left corner (α below 1.2 and 1/β
below 0.6). A band on the left (1/β below 0.65 at large α, up to 0.9
when α is close to 1.05) has a diversity of about 4. The rest of the
parameter space, i.e. most of it, is uniformly dark purple (diversity
1).](grid_files/figure-html/regular_grid_df_default-1.png)

The figure shows, for each combination of parameters \\\alpha\\ and
\\\beta\\, a coloured rectangle that represents the chosen numerical
value for the corresponding model. One can display any column of the
`sim_df` object, for instance the convergence status.

``` r

autoplot(models_df, converged)
```

![Heatmap of the convergence status of the models, organised as the
previous figure. The plot is uniformly salmon, as all models have
converged.](grid_files/figure-html/regular_grid_df_converged-1.png)

The
[`autoplot.sim_df()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_df.md)
function uses tidy evaluation, which enables the user to compute
interesting values on the fly, as in the following figure that displays
the number of terminals per model, according to the Nystuen and Dacey
definition.

``` r

autoplot(models_df, diversity(sim, "ND")) +
  scale_fill_viridis_c()
```

![Heatmap of the Nystuen and Dacey diversity, almost identical to the
previous diversity figure: high values in the bottom-left corner, about
4 in a band on the left and 1
elsewhere.](grid_files/figure-html/regular_grid_df_ND-1.png)

## Organising the results

### Clustering the models

The set of all models, while structured, can be difficult to understand
completely using only the tools presented above. To take the analysis
further, it may be useful to cluster the models and to display
representative elements of the clusters. To ease this task, we support
distance-based approaches (such as hierarchical clustering and
partitioning around medoids) via
[`sim_distance()`](https://fabrice-rossi.github.io/blvim/reference/sim_distance.md).
For instance, the following call computes all pairwise Euclidean
distances between the destination flows of the models in a
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md).

``` r

models_dist <- sim_distance(models, "destination")
```

This can then be used as the input of a hierarchical clustering.

``` r

models_hc <- hclust(models_dist, method = "ward.D2")
```

For the studied example, the structure of the model set is highly
specific, as a very large subset of them is the same model, with all the
flow sent to the central location. This is partly visible in the
dendrogram of the clustering, with the large cluster on the left.

``` r

plot(models_hc, hang = -1, labels = FALSE)
```

![Dendrogram of the Ward hierarchical clustering of the models. Two
branches join at a height of about 370. The left one is a very large
group of models at near-zero distance from each other; the small right
one splits again at heights of about 85 and
below.](grid_files/figure-html/regular_grid_hc_dendrogram-1.png)

Since we use clustering primarily to explore the result set, we can set
the number of clusters to an arbitrary value: we are not looking for a
clustering structure but rather we want to summarise the model set. A
small number of clusters will generally provide a summary that is too
crude, while a large number will be difficult to analyse. Here, we
arbitrarily chose 9 clusters.

The best way to integrate the clustering result for further analysis is
to add a new column to the
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
giving the class membership, as follows for instance:

``` r

models_df$cluster <- as.factor(cutree(models_hc, k = 9))
```

This can be immediately used in the standard
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
visualisation.

``` r

autoplot(models_df, cluster)
```

![Heatmap of the 9 clusters on the parameter space (α on the y-axis, 1/β
on the x-axis). Cluster 8 (purple) covers most of the space, i.e. all
but the left part. Cluster 5 (teal) is a vertical band on the left,
separated from cluster 8 by a pink staircase of cluster 9 at low α. The
other clusters occupy a few small blocks in the bottom-left
corner.](grid_files/figure-html/regular_grid_df_clusters-1.png)

### Showing cluster variability

Two functions are available in `blvim` to leverage any partition of a
collection of spatial interaction models. Both of them use
[`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)
to combine standard individual visualisations into an organised one. The
first function,
[`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md),
shows a variability representation for each of the groups identified by
a partitioning variable in a
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
object.

Using the clustering obtained above, we simply execute:

``` r

grid_var_autoplot(models_df, cluster)
```

![A 3x3 grid of 9 flow variability plots, one per cluster. Clusters 1,
2, 3 and 6 have a dominant diagonal (self-interaction); clusters 4, 5
and 7 send most flows to four hubs (G, I, Q and S); cluster 8 sends
everything to the centre M; cluster 9 sends flows to four other hubs (H,
L, N and
R).](grid_files/figure-html/regular_grid_cluster_flow_var-1.png)

This gives a flow variation panel for each of the 9 clusters. The
representation outlines a collection of very distinct model classes:

- a model of central dominance (cluster 8)
- models with a dominant diagonal (mostly self-interaction, in clusters
  1, 2, 3 and 6)
- models with four hubs at G, I, Q and S (clusters 4, 5 and 7)
- models with four hubs at H, L, N and R (cluster 9)

The similarity between some of the panels (e.g. clusters 1, 2 and 6)
shows that some of the clusters could be merged.

We can gain further insight into the different behaviours using the
location positions, provided we focus on the destination flows.

``` r

grid_var_autoplot(models_df, cluster,
  flows = "destination",
  with_positions = TRUE, disk_size = 4
) +
  coord_fixed()
```

![A 3x3 grid of 9 position-based variability plots of the destination
flows. All the disks are dark blue with a black outline and almost no
light blue ring. Clusters 1, 2 and 6 show small disks at almost all
positions, cluster 3 at about two thirds of them; clusters 4, 5 and 7
show large disks at (2,2), (2,4), (4,2) and (4,4), with small ones on
the border for 4 and 7; cluster 8 shows a single large disk at the
centre; cluster 9 shows four disks at (2,3), (3,2), (3,4) and
(4,3).](grid_files/figure-html/regular_grid_cluster_flow_var_position-1.png)

The fact that the three nested disks almost coincide at each position
(the dark blue disk fills the median outline and hides the light blue
one) illustrates the quality of the clusters (this was also the case in
the previous visualisation, but less clearly). Indeed, this means that
the destination flows are almost constant in each cluster of models.
Moreover, this representation, while blind to the actual pairwise flows,
shows the structure of the clusters. In particular, it emphasises subtle
differences between clusters 4, 5 and 7 (some border locations receive
flows in clusters 4 and 7 but not in cluster 5) and between clusters 1,
2 and 6 (the central location receives flows only in cluster 1).

### Finding representative models

In addition to the variability plots, one may want to extract some
representative examples from each cluster. The
[`median.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/median.sim_list.md)
function provides a solution based on the concept of generalised median
(also called *medoid*): the function returns, from a collection of
spatial interaction models in a
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md),
the one that is on average the closest to all the other models. The
distance used is one of the distances provided by
[`sim_distance()`](https://fabrice-rossi.github.io/blvim/reference/sim_distance.md).
It is recommended to use the same distance for clustering, but this is
not enforced by the function (as it applies to any
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)).
In practice, we use [`tapply()`](https://rdrr.io/r/base/tapply.html) to
compute a list of medoids, and then build a
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)
and a
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md).

``` r

models_centre <- sim_list(tapply(models, models_df$cluster,
  median,
  flows = "destination"
))
models_centre_df <- sim_df(models_centre)
```

This small collection of models can then be displayed exhaustively,
using
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md).
This function uses
[`ggplot2::facet_wrap()`](https://ggplot2.tidyverse.org/reference/facet_wrap.html)
to show a standard spatial interaction model graphical representation
(the ones provided by
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md))
for each of the models in a `sim_df`. For instance, one can get the
flows of all medoids as follows.

``` r

grid_autoplot(models_centre_df) +
  scale_fill_gradient(low = "white", high = "black") +
  coord_fixed()
```

![A 3x3 grid of 9 flow matrices, one per cluster medoid, in greyscale.
Medoids 1, 2, 3 and 6 show a strong diagonal (self-interaction); medoids
4, 5 and 7 show vertical dark bands at the hubs G, I, Q and S; medoid 8
has a single black column at the centre M; medoid 9 has four bands at H,
L, N and
R.](grid_files/figure-html/regular_grid_model_centres_flows-1.png)

The function supports all the individual representations, for instance
flows with positions.

``` r

grid_autoplot(models_centre_df,
  flows = "full", with_positions = TRUE,
  arrow = arrow(length = unit(0.015, "npc")),
  flow_linewidth = c(0, 0.5)
) +
  coord_fixed()
```

![A 3x3 grid of 9 dot and arrow representations of the flows of the
cluster medoids, consistent with the previous figure: local flows for
medoids 1, 2, 3 and 6, four hubs for medoids 4, 5, 7 and 9, all flows to
the centre for medoid
8.](grid_files/figure-html/regular_grid_model_centres_flows_positions-1.png)

Destination flows with positions are also supported.

``` r

grid_autoplot(models_centre_df, flows = "destination", with_positions = TRUE) +
  coord_fixed()
```

![A 3x3 grid of 9 dot representations of the destination flows of the
cluster medoids, consistent with the previous figures: a dot at almost
every position for medoids 1, 2 and 6, four large dots for medoids 4, 5,
7 and 9, a single dot at the centre for medoid
8.](grid_files/figure-html/regular_grid_model_centres_dest_positions-1.png)

In this example, the structure of the result collection is quite simple
and was already captured to a large extent by the variability plots. In
more complex situations, the series of graphics are complementary and
give a better insight into the solution space.

## Real-world examples

### European cities

Let us analyse the `eurodist` dataset, which consists of road distances
between 21 cities in Europe. We use approximate coordinates of those
cities obtained from [OpenStreetMap](https://www.openstreetmap.org/).

``` r

data("eurodist")
eurodist_names <- labels(eurodist)
eurodist_names[match("Lyons", eurodist_names)] <- "Lyon"
eurodist_names[match("Marseilles", eurodist_names)] <- "Marseille"
eurodist_mat <- as.matrix(eurodist)
colnames(eurodist_mat) <- eurodist_names
rownames(eurodist_mat) <- eurodist_names
eurodist_coord <- data.frame(
  longitude = c(
    23.7337556, 2.14541, 4.3386684, 1.8110332, -1.5839619,
    6.94851185, 12.56571, 6.12186775, -5.3482947, 10.1185387,
    4.1148457, -9.1655069, 4.83042935, -3.7034351, 5.3805535,
    8.90758575, 11.6032322, 2.3222823, 12.5451136, 18.0710935,
    16.37833545
  ),
  latitude = c(
    37.9726176, 41.31120535, 50.89415265, 50.9338734, 49.6456093,
    50.84446155, 55.67613, 46.20823855, 36.1113418, 53.57845325,
    51.96912755, 38.7076287, 45.7591956, 40.47785335, 43.28032785,
    45.48039615, 48.1235428, 48.8787706, 41.8983351, 59.3251172,
    48.1653537
  ),
  name = eurodist_names
)
```

The maps are drawn over the country borders of [Natural
Earth](https://www.naturalearthdata.com/) (public domain data), given by
the rnaturalearth and rnaturalearthdata packages when they are
installed. They are given to the maps of the models as a background
layer (`background` argument), drawn below the flows and the disks,
without changing the limits of the maps. The layer does not inherit the
aesthetics of the plot (`inherit.aes = FALSE`), so that it can also be
added to an ordinary ggplot, as in the next figure, where the limits of
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html)
restrict the map to the cities.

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
```

This yields the following map.

``` r

ggplot(eurodist_coord, aes(longitude, latitude, label = name)) +
  country_borders +
  geom_point() +
  ggrepel::geom_label_repel() +
  coord_sf(
    crs = "epsg:4326",
    xlim = range(eurodist_coord$longitude) + c(-2, 2),
    ylim = range(eurodist_coord$latitude) + c(-1, 1)
  )
```

![A geographical map of the 21 cities under study. Central cities
include Lyon and Geneva. On the extreme east, we have Stockholm in the
north and Athens in the south. On the extreme west, we have Gibraltar
and Lisbon, both in the south of the region. The country borders are
drawn in light grey under the
map.](grid_files/figure-html/european_city_map-1.png)

#### Models

We fit a collection of SIMs with a wide range of values for both
parameters. As the potential of the model can have several local maxima
(see the Multiple Local Maxima section of
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)),
each model is fitted from 100 random starting points generated by
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md),
and the run with the highest potential is kept. With
`shared_start = TRUE`, the same 100 starting points are used for all the
parameter pairs, which avoids spurious differences between neighbouring
models caused by different random starts.

``` r

set.seed(0)
euro_models <- grid_blvim(eurodist_mat,
  rep(1, 21),
  alphas = seq(1.05, 1.75, length.out = 30),
  betas = 1 / seq(50, 750, length.out = 30),
  Z = blvim_initialise(n = 100),
  bipartite = FALSE,
  iter_max = 4000,
  shared_start = TRUE
)
```

``` r

destination_positions(euro_models) <- as.matrix(eurodist_coord[1:2])
euro_models_df <- sim_df(euro_models)
```

All the models converged, and the selected runs need at most about a
thousand iterations. Convergence is almost immediate for large values of
the cost scale (on the right of the figure), where all the flows go to a
single city, and slowest in the transition region between configurations
with several active cities and the concentrated ones.

``` r

autoplot(euro_models_df, iterations) +
  scale_fill_viridis_c()
```

![A heatmap plot showing the iteration numbers of the selected runs
relative to two model parameters: alpha (return to scale) on the y-axis
(ranging from 1.05 to 1.75) and one over beta (cost scale) on the x-axis
(ranging from 50 to 750). Iteration numbers are represented by a colour
gradient, where dark purple indicates fast convergence (a few
iterations) and bright yellow indicates slow convergence (up to about
1000 iterations). The upper right triangle (large cost scale, especially
for large return to scale) is uniformly dark: convergence takes a few
iterations. Slightly slower convergence (a few hundred iterations)
occurs in a diagonal band going from a cost scale of about 250 for the
largest return to scale to about 750 for the smallest one, with a few
slower isolated models in this band, the slowest one at a return to
scale of about 1.44 and a cost scale of about
360.](grid_files/figure-html/euro_cities_iterations-1.png)

The full range of diversity possible with 21 cities is covered in the
parameter space, which indicates that extending the parameter range is
unlikely to uncover SIMs that differ significantly from those obtained
with the chosen range.

``` r

autoplot(euro_models_df, diversity) +
  scale_fill_viridis_c()
```

![A heatmap plot showing the diversity of incoming flows relative to two
model parameters: alpha (return to scale) on the y-axis (ranging from
1.05 to 1.75) and one over beta (cost scale) on the x-axis (ranging from
50 to 750). Diversity values are represented by a colour gradient, where
dark purple indicates a low diversity (starting at 1) and bright yellow
indicates maximal diversity (21). The plot shows that a large part of
the parameter space (more than a third of the models) corresponds to
concentrated flows into a single destination with a diversity of 1 (for
high values of the cost scale). A reduction of the cost scale induces an
increase of the diversity, with an additional less pronounced increase
associated with reducing the return to scale parameter: the regions of
equal diversity are diagonal bands. The diversity is maximal for a cost
scale below 50 to 100, depending on the return to scale parameter (the
threshold is about 100 for the smallest values of this parameter and 50
for the largest
ones).](grid_files/figure-html/euro_cities_diversity-1.png)

#### Variability plot

The flow variability plot outlines a few cities as potentially dominant.
Lyon is the strongest. This is explained by its central position on the
map. We expect to find it as the single dominant city in many
configurations. Hook of Holland and Brussels also appear, but to a
lesser extent. Athens and, to a lesser extent, Stockholm are frequently
the sole recipients of their own flow, probably owing to their isolated
positions.

``` r

autoplot(euro_models, with_names = TRUE)
```

![A variability plot matrix for flows between European cities. The
central destination, Lyon, is represented by a solid vertical column of
light blue squares with black median outlines, indicating high median
flow from all origins; a few of them (from Geneva, Marseille and Milan,
and Lyon itself) also have a dark blue core, i.e. a non-zero 0.05
quantile. Secondary hubs like Brussels and Hook of Holland show columns
of light blue squares without outline (zero median), mostly fed by
northern cities such as Calais, Cologne, Hamburg and Paris. The diagonal
is made of light blue squares without outline (self flows exist in some
models only), except for Athens and Stockholm which have black median
outlines. Most other cities receive little to no incoming flow across
the models.](grid_files/figure-html/euro_cities_variability-1.png)

Destination flows tell the same story. Notably, most of the cities have
a null median incoming flow, apart from Athens and Lyon. In addition,
most of the cities have a 0.95 quantile of 1, which corresponds to local
configurations, that is situations in which \\\beta\\ is large enough to
prevent any external flows. Only Brussels and Hook of Holland stand out
(in addition to Lyon).

``` r

autoplot(euro_models, flows = "destination", with_names = TRUE)
```

![A bar chart displaying flow statistics for 21 European destinations.
Lyon dominates the chart with a significantly longer bar than any other
city, ranging from 1 to 21 (with a median over 18). Hook of Holland and
Brussels show moderate upper flow levels (approximately 7 and 5,
respectively), with a zero median. Athens is the only other city with a
non-zero median incoming flow (close to 1). All other cities have a zero
median flow and an upper incoming flow close to
one.](grid_files/figure-html/euro_cities_dest_var-1.png)

``` r

autoplot(euro_models,
  flows = "destination", with_positions = TRUE,
  with_names = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326")
```

![A geographic plot of Europe where flow statistics for 21 cities are
represented by nested disks. Lyon features the largest disk at
approximately 5°E, 45°N, a light blue disk with a black median outline
of almost the same size and a small dark blue core, indicating it is the
primary destination hub. Secondary hubs like Brussels and Hook of
Holland are marked with medium-sized light blue disks without outline,
while most other cities, such as Rome and Madrid, appear as small light
blue disks. Stockholm and Athens are small disks with a black median
outline. The figure tells essentially the same story as the previous one
but in a geographic setting. This emphasises the central position of
Lyon, as well as the extreme position of Athens, the other city with a
non-zero median incoming flow, and of Stockholm, which also keeps its
own production in many models. The country borders are drawn in light
grey under the
map.](grid_files/figure-html/euro_cities_dest_var_geo-1.png)

#### Clustering

We apply the same clustering strategy as with the artificial data: 16
clusters obtained with hierarchical clustering using the Ward criterion.

``` r

euro_models_dist <- sim_distance(euro_models, "destination")
euro_models_hc <- hclust(euro_models_dist, method = "ward.D2")
```

The dendrogram clearly shows three main clusters, but as explained
above, the role of clustering is to facilitate exploration of the result
space rather than to identify distinct clusters.

``` r

plot(euro_models_hc, hang = -1, labels = FALSE)
```

![A Cluster Dendrogram for European city models using the ward.D2
method. The tree splits into two primary branches at a height of
approximately 310. The left branch contains a large group of identical
models (merged at a height of zero) joined by a few slightly different
ones below a height of 35, representing highly similar models. The right
branch splits again at a height of approximately 145 into two groups,
which are further subdivided into several smaller groups at heights
between 15 and 65, indicating higher variability among those model
classes.](grid_files/figure-html/euro_cities_dendrogram-1.png)

The clusters are well organised on the parameter set.

However, a closer look reveals a limitation of the multi-start strategy.
If we run
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
for each pair of parameters starting from the final configurations of
the neighbouring models in the grid, we obtain a configuration with a
strictly higher potential for about 90 of the 900 models (and for about
100 of them with 50 random starting points instead of 100): the selected
run is therefore not the global maximum of the potential for those
models. In most cases, the better configuration lets one more isolated
city keep its own production, Athens or Stockholm, in addition to the
flows sent to Lyon (for instance Lyon and Athens instead of Lyon alone,
in a part of cluster 15, or Lyon, Athens and Stockholm instead of Lyon
and Athens, in a part of cluster 14). Those maxima are apparently rarely
reached from random starting points, even with 100 of them. In
particular, all the models of cluster 11, in which Copenhagen appears as
a secondary destination, are affected: a configuration in which
Stockholm keeps its own production instead has a higher potential.
Increasing the number of random starting points is not an efficient
remedy. The boundaries between the regions of the parameter space and
the small clusters must therefore be interpreted with care: they may be
artefacts of the optimisation rather than properties of the model.

``` r

euro_models_df$cluster <- as.factor(cutree(euro_models_hc, k = 16))
autoplot(euro_models_df, cluster) +
  theme(legend.position = "bottom") +
  guides(fill = guide_legend(nrow = 2))
```

![A heatmap showing the distribution of 16 clusters across a parameter
space defined by alpha (y-axis) and 1/beta (x-axis) for European city
models. The clusters are organised in successive diagonal bands, going
from cluster 1 on the left (1/beta below about 120) to cluster 15 (pink)
which dominates the right side of the space (1/beta above about 390 for
the largest values of alpha, and about 650 for small ones), preceded by
a wide band of cluster 14. Cluster 16 occupies a thin strip at the
bottom right (the smallest values of alpha and 1/beta between about 550
and 750), and cluster 11 is a small block at the top (alpha above 1.5
and 1/beta between about 240 and
290).](grid_files/figure-html/euro_cities_df_cluster-1.png)

The variability plot shows mostly dark blue disks filling their median
outline, with no light blue ring. This means that the clusters are
relatively homogeneous in terms of destination flows, and thus median
flows will give a good idea of typical behaviours.

``` r

grid_var_autoplot(euro_models_df, cluster,
  flows = "destination",
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![A 4x4 panel showing destination flow disks for each of the 16 clusters
on a map of Europe. Almost all disks are dark blue with a black median
outline; only clusters 8 and 9 show one or two small light blue disks.
Cluster 1 shows small, uniform disks across all 21 city locations, while
in clusters 2-4 larger disks start to appear at Lyon and Brussels and
some central cities disappear. Clusters 5-10, 13 and 16 combine a large
disk at Lyon with a second hub in the north (Hook of Holland, or
Brussels in cluster 7), together with small disks at peripheral cities,
fewer and fewer from cluster 5 to cluster 16, such as Stockholm, Athens
and Gibraltar. In clusters 11, 12, 14 and 15, a single large disk at
Lyon dominates the map, with only small disks at Stockholm, Athens and
Gibraltar (11), at Athens and Stockholm (12), at Athens (14) or none
(15). The country borders are drawn in light grey under the
map.](grid_files/figure-html/euro_cities_cluster_var_geo-1.png)

Those behaviours are visible both at the destination flow level (above)
and at the flow level (below):

- Cluster 1 corresponds to fully local situations: each city keeps its
  own production (hence the diagonal flow matrix).
- Clusters 2 to 4 maintain a strong diagonal (self) flow, with a
  progressive shift towards sending flow to Brussels and Lyon. Central
  cities such as Paris and Geneva, then Marseille and Milan, stop
  receiving flows.
- Clusters 5 to 8 are intermediate situations where Lyon shares the
  incoming flows with a northern hub, Hook of Holland (5, 6 and 8) or
  Brussels (7), while peripheral cities, e.g., Athens, Lisbon, Madrid,
  Rome, Stockholm and Vienna, keep their own production.
- Clusters 9, 10, 12 and 16 are situations where both Lyon and Hook of
  Holland share incoming flows, with Lyon receiving the larger part.
  Fewer and fewer external cities keep their production: Athens,
  Gibraltar, Madrid and Stockholm in cluster 9, Athens, Gibraltar and
  Stockholm in clusters 10 and 12, and Athens only in cluster 16.
- Cluster 11 is a small cluster in which Lyon receives most of the flow,
  while Copenhagen is a secondary destination. As explained above, those
  models are not global maxima of the potential.
- Clusters 13, 14 and 15 show Lyon as the dominating city, with only
  Athens, Gibraltar and Stockholm (13) or Athens (14) keeping their own
  production. In cluster 15, by far the largest one, Lyon receives all
  the flows.

``` r

grid_var_autoplot(euro_models_df, cluster)
```

![A 4x4 panel of 16 matrix plots showing flow variability for each
cluster of European city models. Cluster 1 shows a pure diagonal,
representing internal city flows. Clusters 2-4 keep strong activity
along the diagonal, with emerging vertical lines at Brussels and Lyon.
Clusters 5-10, 12 and 16 show two vertical hub lines at Lyon and at Hook
of Holland (or Brussels in cluster 7), with fewer and fewer diagonal
squares. Clusters 11, 13, 14 and 15 exhibit high central dominance with
a single thick vertical line at the Lyon
destination.](grid_files/figure-html/euro_cities_cluster_var_flow-1.png)

#### Medoids

Finally, we look at medoids.

``` r

euro_models_centre <- sim_list(tapply(euro_models, euro_models_df$cluster,
  median,
  flows = "destination"
))
euro_models_centre_df <- sim_df(euro_models_centre)
```

The medoids confirm the analysis given above.

``` r

grid_autoplot(euro_models_centre_df) +
  scale_fill_gradient(low = "white", high = "black") +
  coord_fixed()
```

![4-by-4 faceted grid of flow matrices, one per cluster medoid. Each
heatmap shows origin nodes on the y-axis and destination nodes on the
x-axis. From the top-left facet to the bottom-right, the flows
transition from a diagonal distribution (local/internal flows) to sharp
vertical lines, indicating that all origins are sending their flows to a
few dominant destination 'hubs': two lines (Hook of Holland or Brussels,
and Lyon) in clusters 5 to 10, 12 and 16, and a single line at Lyon in
clusters 11, 13, 14 and 15. This is consistent with previous
analyses.](grid_files/figure-html/euro_cities_cluster_medoid_flow-1.png)

``` r

grid_autoplot(euro_models_centre_df,
  flows = "destination",
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![4-by-4 faceted grid of destination flows geographical representation,
one per cluster medoid. The representation is very similar to the
variability plots of the clusters confirming previous analyses. The
country borders are drawn in light grey under the
map.](grid_files/figure-html/euro_cities_cluster_medoid_inflow_pos-1.png)

``` r

grid_autoplot(euro_models_centre_df,
  with_positions = TRUE, arrow = arrow(length = unit(0.015, "npc")),
  flow_linewidth = c(0, 0.75), background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![A 4x4 grid of 16 dot and arrow representations showing the flows of
the medoid of each cluster. The plots complement the previous analyses
by emphasising the exchange patterns. Cluster 1 shows almost no arrows,
as the flows are local. There are then two main regimes. Clusters 2 to
10, 12 and 16 correspond approximately to a dual regime with exchanges
in the north of Europe, dominated by Brussels or Hook of Holland, and
exchanges in the south of Europe, dominated by Lyon, the southern part
attracting more and more flows from cluster to cluster. Clusters 11, 13,
14 and 15 display the other regime, a star centred on Lyon which
receives almost all the circulating flow. The country borders are drawn
in light grey under the
map.](grid_files/figure-html/euro_cities_cluster_medoid_flow_geo-1.png)

To further the analysis, one can focus on a particular medoid, for
instance cluster 1:

``` r

autoplot(euro_models_centre[[1]],
  flows = "full", with_positions = TRUE,
  arrow = arrow(length = unit(0.015, "npc")), background = country_borders
) +
  coord_sf(crs = "epsg:4326")
```

![A detailed spatial network plot showing directed flows. Thick black
arrows indicate the highest flows between close cities, while thin,
light-grey lines represent minor flows. The network is organised into
two distinct clusters of activity: in the north, around Brussels,
Calais, Cologne and Hook of Holland, and in the centre, between Lyon and
Geneva, with thin arrows reaching a few nearby cities. Flow values are
very small (below 0.05), as almost all the global flow is self-directed
and not shown on the figure. The country borders are drawn in light grey
under the
map.](grid_files/figure-html/euro_cities_cluster_one_medoid-1.png)

Or cluster 5:

``` r

autoplot(euro_models_centre[[5]],
  flows = "full", with_positions = TRUE,
  arrow = arrow(length = unit(0.015, "npc")), background = country_borders
) +
  coord_sf(crs = "epsg:4326")
```

![A high-intensity spatial network plot. Thick black lines dominate the
centre of the map, forming two stars of high-volume flows: one towards
Hook of Holland, from Copenhagen, Hamburg, Brussels, Cologne, Calais and
Paris, and one towards Lyon, from Geneva, Milan and Marseille.
Peripheral nodes such as Lisbon, Madrid, Gibraltar, Rome and Vienna are
connected by only very thin, faint lines, as they keep most of their own
production. This illustrates a typical case of north and south
exchanges. The country borders are drawn in light grey under the
map.](grid_files/figure-html/euro_cities_cluster_five_medoid-1.png)

Finally, one can randomly select a subset of the models in a cluster and
use
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
to display these models all at once. This offers a way to visually
assess the variability within that cluster. For instance, in the figure
below for cluster 4, most of the models are very similar, but some
differences exist, such as the weak flows to peripheral cities (Lisbon,
Gibraltar and Stockholm), which are present in some configurations only
(compare 4 to 8, for instance).

``` r

set.seed(0)
euro_models_idx <- sample(which(euro_models_df$cluster == 4), 16)
euro_models_cl4_sample <- euro_models[euro_models_idx]
euro_models_cl4_sample_df <- sim_df(euro_models_cl4_sample)
grid_autoplot(euro_models_cl4_sample_df,
  with_positions = TRUE,
  flow_linewidth = c(0, 1), background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![A faceted grid of network flow maps. Unlike the previous exploration,
this grid shows high stability across all 16 facets. In every panel, the
main flow arrows are nearly identical, converging on two main hubs,
Brussels in the north and Lyon in the centre, illustrating that the
cluster is largely homogeneous. Some panels (for instance 3, 7 and 8)
show additional thin arrows towards peripheral cities such as Lisbon,
Gibraltar and Stockholm. The country borders are drawn in light grey
under the
map.](grid_files/figure-html/euro_cities_cluster_four_content-1.png)

### French cities

We use the `french_cities` data set to illustrate the bipartite case
when origin and destination locations differ. Here we consider flows
from the largest French cities (in terms of population) to the smallest
ones. As shown below, the distribution of the smallest cities is not at
all uniform as they cluster around large ones, especially around Paris.

``` r

big_cities <- french_cities[1:20, ]
small_cities <- french_cities[102:121, ]
fr_cities <- rbind(big_cities, small_cities)
fr_cities$type <- c(rep("origin", 20), rep("destination", 20))
ggplot(
  fr_cities,
  aes(x = th_longitude, y = th_latitude, color = type)
) +
  country_borders +
  geom_point() +
  coord_sf(
    crs = "epsg:4326",
    xlim = range(fr_cities$th_longitude) + c(-1, 1),
    ylim = range(fr_cities$th_latitude) + c(-0.5, 0.5)
  ) +
  labs(x = "longitude", y = "latitude")
```

![A geographic map of the 40 cities selected. The 20 largest cities are
origin locations and are spread somewhat evenly over France, except for
a large empty region in the middle of France. The 20 smallest cities are
destination locations. Half of them are clustered around Paris. Nine of
the remaining ones are located south of Paris, generally in the vicinity
of a large city. The country borders are drawn in light grey under the
map.](grid_files/figure-html/french_cities-1.png)

#### Production effects

``` r

frcosts <- french_cities_distances[1:20, 102:121] / 1000
fr_prod <- french_cities$population[1:20]
positions <- as.matrix(french_cities[c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
origin_data <- list(
  names = french_cities$name[1:20],
  positions = positions[1:20, ]
)
destination_data <- list(
  names = french_cities$name[102:121],
  positions = positions[102:121, ]
)
```

As we have information about the cities, we may use it to drive the
model. In particular, population sizes are natural production
constraints. As France is somewhat centralised, Paris is by far the
largest city. The combined population of Marseille, Lyon and Toulouse is
smaller than the Paris population. In addition, there is a sharp drop in
population size between Toulouse, with roughly 500,000 inhabitants, and
Nice with 350,000 inhabitants.

Consequently, using population sizes directly as a production constraint
may lead to some extreme models. To investigate this, we use the global
analysis permitted by
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
and associated functions.

We first use the logarithm of the population as the production
constraint. As in the European example, each model is fitted from 100
random starting points shared by all the parameter pairs.

``` r

set.seed(0)
fr_models <- grid_blvim(frcosts,
  log(fr_prod),
  alphas = seq(1.05, 1.75, length.out = 30),
  betas = 1 / seq(5, 200, length.out = 30),
  Z = blvim_initialise(n = 100),
  iter_max = 40000,
  shared_start = TRUE,
  origin_data = origin_data,
  destination_data = destination_data
)
fr_models_df <- sim_df(fr_models)
```

The diversities of the models are relatively small as shown below,
despite relatively short cut-off distances (the smallest value of
\\\frac{1}{\beta}\\ is 5 km). The degenerate patterns with bipartite
models are different from the diagonal ones obtained with non-bipartite
models. If we decrease the cut-off distance too much (i.e. if we use
large values of \\\beta\\), each origin location will send all of its
production to its nearest neighbours. Here this leads to a maximum
diversity of 8.44 while in a non-bipartite case, we would expect a
maximum around 20 (for 20 cities).

``` r

autoplot(fr_models_df) +
  labs(title = "Log population") +
  scale_fill_viridis_c()
```

![A heatmap plot showing the diversity of incoming flows relative to two
model parameters: alpha (return to scale) on the y-axis (ranging from
1.05 to 1.75) and one over beta (cost scale) on the x-axis (ranging from
5 to 200). Diversity values are represented by a colour gradient, where
dark purple indicates a low diversity (starting at 1) and bright yellow
indicates maximal diversity (around 8.4). The plot shows a similar
pattern as previous similar figures, with regions of equal diversity
organised in diagonal bands: decreasing the cost scale or the return to
scale both increase the diversity, with more cities receiving some flow.
The maximal diversity is reached for the smallest cost scale (5), while
the diversity is 1 in the upper right corner (return to scale above
about 1.4 and cost scale above about 140). The diversities themselves
are significantly smaller than in the non-bipartite
case.](grid_files/figure-html/french_cities_log_pop_diversity-1.png)

With the `log` transform, the flow from Paris goes to one of the small
cities around Paris, which one depending on the model (mainly
Saint-Ouen-sur-Seine, Fontenay-sous-Bois, Sevran, Gennevilliers and
Massy). Note the absence of diagonal patterns. Vaulx-en-Velin and Arles
receive flows from almost all origin locations, owing to their
relatively central position in France for the former and to the absence
of competition in the south for the latter. However, their incoming
flows are much more variable than in non-bipartite settings with a
central location. Saint-Herblain collects the flows of the western
cities (Nantes, Rennes and Angers).

``` r

autoplot(fr_models, with_names = TRUE) +
  theme_light() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)) +
  labs(title = "Log population")
```

![A variability plot matrix for flows from large cities (y-axis) to
small cities (x-axis). One of the main differences with the
non-bipartite case is the absence of a dominant diagonal. Vaulx-en-Velin
and Arles have full columns of light blue squares, showing that they
receive flows from almost all origin locations, with large black median
outlines (high median flows) from the eastern cities for Vaulx-en-Velin
and from the southern ones for Arles, and small or no dark blue squares.
Saint-Herblain receives large median flows from Nantes, Rennes and
Angers. Paris sends its flow to several cities around Paris (large light
blue squares without outline for Saint-Ouen-sur-Seine,
Fontenay-sous-Bois, Sevran, Gennevilliers and Massy), and Massy also has
a column of light blue squares. The matrix also shows large empty zones
corresponding to cities that never receive any significant flows, for
instance Vannes, La Roche-sur-Yon, Chelles and
Bondy.](grid_files/figure-html/french_cities_log_pop_flow_vars-1.png)

The random starting points have their limits in this bipartite case. If
we restart the ascent of each model from the final configurations of its
neighbours in the grid, we obtain a strictly higher potential for about
100 models out of 900 (and for about 80 models with the population as
the production constraint, below). Most of these improvements replace
one small city around Paris by another one. These cities are close to
each other, so configurations that differ only by the city around Paris
that receives the flow have close potentials, and the random starting
points select one of them almost arbitrarily. The identity of the active
city around Paris is therefore not meaningful, and several of the
clusters below differ only in this respect. The other improvements
mostly let one more peripheral city (Bayonne or Saint-Herblain) keep
some incoming flow.

The geographic representation emphasises the fact that the bipartite
case induces a form of local selection rather than a global one. Indeed
all the destination “regions” are represented, but in each local zone,
only some cities receive a significant incoming flow.

``` r

autoplot(fr_models,
  flows = "destination", with_names = TRUE,
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  labs(title = "Log population")
```

![A geographic plot of France where flow statistics for the 20
destination cities are represented by nested disks. The cities receiving
flows are spread over the set of destination cities: several cities
around Paris, Saint-Quentin in the north, Saint-Herblain and Cholet in
the west, Vaulx-en-Velin (the largest light blue disk) in the east, and
Bayonne, Albi, Arles (the second largest disk) and Cagnes-sur-Mer in the
south. Only Vaulx-en-Velin, Arles and Saint-Herblain have a black median
outline, the other cities are light blue disks only (zero median flow).
The country borders are drawn in light grey under the
map.](grid_files/figure-html/french_cities_log_pop_dest_vars_geo-1.png)

We then use the population size directly (with the same random starting
points).

``` r

set.seed(0)
fr_models_direct <- grid_blvim(frcosts,
  fr_prod,
  alphas = seq(1.05, 1.75, length.out = 30),
  betas = 1 / seq(5, 200, length.out = 30),
  Z = blvim_initialise(n = 100),
  iter_max = 40000,
  shared_start = TRUE,
  origin_data = origin_data,
  destination_data = destination_data
)
fr_models_direct_df <- sim_df(fr_models_direct)
```

We observe a trend of smaller diversities with a maximum of 6.97. The
dominance of Paris as a producer tends to limit the emergence of
multiple receivers and to concentrate the flows on a smaller number of
cities.

``` r

autoplot(fr_models_direct_df) +
  labs(title = "Population") +
  scale_fill_viridis_c()
```

![A heatmap plot showing the diversity of incoming flows relative to the
model parameters. The diversity decreases from about 7 for the smallest
cost scale to 1 in the upper right corner (return to scale above about
1.55 and cost scale above about 170), with diagonal regions of equal
diversity as in the previous representation, but with smaller values. A
large region covering most of the right half of the plot (cost scale
above about 80 for the largest return to scale and about 150 for the
smallest one) has a fixed diversity close to
2.](grid_files/figure-html/french_cities_direct_pop_diversity-1.png)

In this case the flow from Paris becomes dominant. It is concentrated on
a single city around Paris, generally Saint-Ouen-sur-Seine or Massy,
which attracts in turn the flows of most of the other origins. This
makes Vaulx-en-Velin less attractive, to the benefit of
Saint-Ouen-sur-Seine (or Massy) and Arles. Overall, fewer cities receive
flows. This is revealed in the graphical representation thanks to the
origin-based normalisation of the flows, the default of the variability
plot.

``` r

autoplot(fr_models_direct, with_names = TRUE) +
  theme_light() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)) +
  labs(title = "Population")
```

![A variability plot matrix for flows from large cities (y-axis) to
small cities (x-axis). Compared to the log population representation, it
shows more empty columns, i.e. flows concentrated on fewer destinations:
apart from Saint-Ouen-sur-Seine and Massy, the cities around Paris
receive no flow. The full column of squares associated with
Vaulx-en-Velin has been replaced by a column with large squares for the
eastern cities only (Lyon, Villeurbanne, Saint-Étienne, Dijon, Grenoble
and Strasbourg). On the contrary, Saint-Ouen-sur-Seine shows a full
column of squares, as it receives flows from almost all the large
cities, with large black median outlines for the northern and western
ones and full dark blue squares (flow received in all the models) from
Paris and Le Havre. Arles keeps its full column, with full dark blue
squares from Marseille, Montpellier and Nîmes, and Saint-Herblain
receives the flows of Nantes, Rennes and
Angers.](grid_files/figure-html/french_cities_pop_flow_vars_norm-1.png)

This can also be seen on the destination flow variability plots,
especially by comparing both graphical representations.

``` r

autoplot(fr_models, with_names = TRUE, flows = "destination") +
  labs(title = "Log population")
```

![A bar chart displaying flow statistics for the 20 small French cities.
Vaulx-en-Velin dominates with a very long bar, up to the total
production (about 250), and a median of about 68. Arles (median about
54, up to about 128) and Massy (zero median, up to about 125) follow.
Only 3 cities out of 20 have a non-zero median incoming flow
(Vaulx-en-Velin, Arles and Saint-Herblain). 7 cities have no visible
bar: Vannes, La Roche-sur-Yon, Chelles, Corbeil-Essonnes,
Épinay-sur-Seine, Sartrouville and
Bondy.](grid_files/figure-html/french_cities_log_pop_bar_dest-1.png)

``` r

autoplot(fr_models_direct, with_names = TRUE, flows = "destination") +
  labs(title = "Population")
```

![A bar chart displaying flow statistics for the 20 small French cities.
Saint-Ouen-sur-Seine has the largest median incoming flow (about 3.2
million, with a bar up to about 4.3 million), followed by Arles (median
about 2.6 million). Massy has the longest bar (up to about 5.6 million)
but a zero median. Only 4 cities have a non-zero median incoming flow:
Saint-Ouen-sur-Seine, Arles, Vaulx-en-Velin and Saint-Herblain. 11
cities have no visible
bar.](grid_files/figure-html/french_cities_pop_bar_dest-1.png)

Finally, the geographical representation shows the concentration of the
flows on fewer cities.

``` r

options("ggrepel.max.overlaps" = 20)
autoplot(fr_models_direct,
  flows = "destination", with_names = TRUE,
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  labs(title = "Population")
```

![A geographic plot of France where flow statistics for the 20
destination cities are represented by nested disks. The cities receiving
flows are spread over the set of destination cities. Compared to the log
population case, the figure displays only one active city around Paris,
Saint-Ouen-sur-Seine (the largest disk), a reduced influence of
Vaulx-en-Velin and a large disk for Arles. Saint-Ouen-sur-Seine and
Arles are dark blue disks with a black outline, as they receive flows in
all the models, Vaulx-en-Velin and Saint-Herblain small light blue disks
with a black median outline, and the other cities small light blue disks
only. The country borders are drawn in light grey under the
map.](grid_files/figure-html/french_cities_pop_geo_var-1.png)

The global normalisation, which divides all the flows by the total
population, emphasises Paris’ dominance and its preferred destinations,
Saint-Ouen-sur-Seine and Massy, more strongly. This representation shows
similar patterns for Marseille with Arles and to a lesser extent for
Lyon with Vaulx-en-Velin, Toulouse with Albi and Nantes with
Saint-Herblain.

``` r

autoplot(fr_models_direct, with_names = TRUE, normalisation = "full") +
  theme_light() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)) +
  labs(title = "Population global normalisation")
```

![A variability plot matrix for flows from large cities (y-axis) to
small cities (x-axis). Compared to the normalised representation, it
shows far fewer large squares as the global flow is dominated by Paris,
followed by Marseille, Lyon and Toulouse. This manifests itself by the
presence of many small squares together with a large dark blue one
between Paris and Saint-Ouen-sur-Seine. There is also a relatively large
square between Marseille and Arles, as well as medium ones between Lyon
and Vaulx-en-Velin, Toulouse and Albi, and Nantes and
Saint-Herblain.](grid_files/figure-html/french_cities_pop_flow_vars-1.png)

#### Clustering

To investigate the differences between production constraints in more
detail, we can cluster the results. As shown by the dendrograms and the
cluster maps, the results are significantly influenced by the production
constraints. As in the previous analyses, we use 16 clusters in a quite
arbitrary way.

``` r

fr_models_dist <- sim_distance(fr_models, "destination")
fr_models_hc <- hclust(fr_models_dist, method = "ward.D2")
```

``` r

plot(fr_models_hc, hang = -1, labels = FALSE)
```

![A Cluster Dendrogram for French city models using the ward.D2 method.
The first split, at a height of about 3000, isolates a small group of
identical models on the left (all the flows go to Vaulx-en-Velin). The
other models split at about 2350 into two groups that are further
divided at about 1200 and 1350, and then into many smaller groups,
without clear gaps in the lower part of the
tree.](grid_files/figure-html/french_cities_log_pop_dendro-1.png)

``` r

fr_models_df$cluster <- as.factor(cutree(fr_models_hc, k = 16))
autoplot(fr_models_df, cluster) +
  theme(legend.position = "bottom") +
  guides(fill = guide_legend(nrow = 2)) +
  labs(title = "Log population")
```

![A heatmap showing the distribution of 16 clusters across a parameter
space defined by alpha (y-axis) and 1/beta (x-axis) for French city
models. The clusters are organised in diagonal bands, from cluster 1
(1/beta below about 20) on the left to cluster 15 (all the flows to
Vaulx-en-Velin) in the upper right corner, with large bands for clusters
3, 5, 9 and 14. Small clusters (for instance 7, 10, 11, 12, 13 and 16)
form scattered patches inside these bands: they differ from their
neighbours mainly by the active city around
Paris.](grid_files/figure-html/french_cities_log_pop_cluster-1.png)

``` r

fr_models_direct_dist <- sim_distance(fr_models_direct, "destination")
fr_models_direct_hc <- hclust(fr_models_direct_dist, method = "ward.D2")
```

``` r

plot(fr_models_direct_hc, hang = -1, labels = FALSE)
```

![A Cluster Dendrogram for French city models using the ward.D2 method.
The first split, at a height of about 75 million, isolates a small group
of models on the left (Massy receives most of the flows). The other
models split at about 50 million into two large groups, further divided
at about 17 and 36 million. A few tiny groups on the right merge at
large heights (about 20 million), corresponding to isolated
models.](grid_files/figure-html/french_cities_pop_dendro-1.png)

``` r

fr_models_direct_df$cluster <- as.factor(cutree(fr_models_direct_hc, k = 16))
autoplot(fr_models_direct_df, cluster) +
  theme(legend.position = "bottom") +
  guides(fill = guide_legend(nrow = 2)) +
  labs(title = "Population")
```

![A heatmap showing the distribution of 16 clusters across a parameter
space defined by alpha (y-axis) and 1/beta (x-axis) for French city
models. Cluster 1 occupies the left part (1/beta below about 20 to 40),
followed by diagonal bands for clusters 2 to 6. Cluster 7 (flows shared
between Saint-Ouen-sur-Seine and Arles) covers most of the right half of
the plot. The upper right corner is a patchwork of small clusters (9 to
16), which mainly differ by the active city around Paris, and by
Cagnes-sur-Mer replacing Arles for some of them, cluster 15 sending all
the flows to
Massy.](grid_files/figure-html/french_cities_pop_cluster-1.png)

The per-cluster variability plots are very informative. They show very
limited variability within each cluster (as expected) and display
different configurations. With the log population model, the number of
active destinations decreases from 10 (cluster 1) to configurations with
two or three active destinations (for instance cluster 9, Arles and
Massy, or cluster 14, Arles, Vaulx-en-Velin and Massy), and finally to a
single one, Vaulx-en-Velin, in cluster 15 (this aligns with the minimal
value of the diversity, which is 1). With the direct population model,
most of the configurations with a large cost scale share the flows
between Saint-Ouen-sur-Seine and Arles (cluster 7). Single site
configurations are rare (cluster 15, Massy). As explained above, several
small clusters differ only by the active city around Paris (for instance
clusters 5, 7, 8 and 10, or 9, 11, 12 and 13, for the log population
model, and clusters 7, 9, 10 and 14 for the direct population model).

``` r

grid_var_autoplot(fr_models_df, cluster,
  flows = "destination",
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank()) +
  labs(title = "Log population")
```

![A 4x4 panel showing destination flow disks for each of the 16 clusters
of small French cities. All the disks are dark blue and fill their black
median outline, without light blue ring, showing a very strong
homogeneity of the clusters. The flow distributions vary from 10 active
cities in cluster 1 to a single destination, Vaulx-en-Velin, in cluster
15. Clusters 5, 7, 8 and 10 share the same pattern of four active cities
(one city around Paris, Saint-Herblain, Vaulx-en-Velin and Arles),
cluster 11 shows two cities (one around Paris and Arles), cluster 14
three cities (one around Paris, Vaulx-en-Velin and Arles) and cluster 16
two cities (Saint-Herblain and a large disk for Vaulx-en-Velin). The
reduction in the number of active cities consists first in reducing
local redundancy (two close cities are replaced by a single one) and
then reducing the flow to cities on the border of the map. The country
borders are drawn in light grey under the
map.](grid_files/figure-html/french_cities_log_pop_cluster_var_geo-1.png)

``` r

grid_var_autoplot(fr_models_direct_df, cluster,
  flows = "destination",
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank()) +
  labs(title = "Population")
```

![A 4x4 panel showing destination flow disks for each of the 16 clusters
of small French cities. Almost all the disks are dark blue and fill
their black median outline (a single small light blue disk appears at
Cagnes-sur-Mer in cluster 7), showing a very strong homogeneity of the
clusters. The flow distributions vary from 9 active cities in cluster 1
to two in clusters 9 and 13 to 16, which concentrate the flows on a
large disk around Paris and on Arles, with Vaulx-en-Velin as a third
active city in cluster 10. A striking difference with the log population
model is that there is always a single active city around Paris,
Saint-Ouen-sur-Seine (Massy in cluster 16), whose disk is the largest of
the map in all the clusters. The country borders are drawn in light grey
under the
map.](grid_files/figure-html/french_cities_pop_cluster_var_geo-1.png)
One could extend the analysis by investigating individual clusters, for
instance by displaying the median models or a selection of diverse
models.
