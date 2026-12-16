# Case study: road distances between European cities

``` r

library(blvim)
library(ggplot2)
## the minimal theme of ggplot2 for all the figures
theme_set(theme_minimal())
```

This case study applies the exploration tools of
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
(collections of models computed by
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
variability plots, co-activation of the destinations, clustering and
representative models) to real distances, the road distances between 21
European cities, with a non-bipartite model in which each city is both
an origin and a destination.

## Data

The `eurodist` data set of R gives the road distances between 21 cities
in Europe. We use approximate coordinates of those cities obtained from
[OpenStreetMap](https://www.openstreetmap.org/).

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
map.](european-cities_files/figure-html/european_city_map-1.png)

## Models

We fit a collection of SIMs with a wide range of values for both
parameters, with the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
as in
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md).

``` r

set.seed(0)
euro_models <- grid_blvim(eurodist_mat,
  rep(1, 21),
  alphas = seq(1.05, 1.75, length.out = 30),
  betas = 1 / seq(50, 750, length.out = 30),
  bipartite = FALSE,
  iter_max = 4000,
  search = "greedy"
)
```

``` r

destination_positions(euro_models) <- as.matrix(eurodist_coord[1:2])
euro_models_df <- sim_df(euro_models)
```

All the models converged, and the selected runs (the runs that give the
maxima retained for the models, see
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md))
need at most 237 iterations, as most of them start from the maximum of a
neighbouring model. Convergence is almost immediate for large values of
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
240 iterations). The upper right triangle (large cost scale, especially
for large return to scale) is uniformly dark: convergence takes a few
iterations. Slower convergence (100 to 200 iterations) occurs in a
diagonal band going from a cost scale of about 230 for the largest
return to scale to about 750 for the smallest one. The slowest model
(about 240 iterations) lies in this band, at a cost scale of about 510
and a return to scale of about
1.15.](european-cities_files/figure-html/euro_cities_iterations-1.png)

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
ones).](european-cities_files/figure-html/euro_cities_diversity-1.png)

## Variability plot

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
the
models.](european-cities_files/figure-html/euro_cities_variability-1.png)

Destination flows tell the same story. Notably, most of the cities have
a null median incoming flow, apart from Lyon, Athens and Stockholm. In
addition, most of the cities have a 0.95 quantile of 1, which
corresponds to local configurations, that is situations in which
\\\beta\\ is large enough to prevent any external flows. Only Brussels
and Hook of Holland stand out (in addition to Lyon).

``` r

autoplot(euro_models, flows = "destination", with_names = TRUE)
```

![A bar chart displaying flow statistics for 21 European destinations.
Lyon dominates the chart with a significantly longer bar than any other
city, ranging from 1 to 21 (with a median over 18). Hook of Holland and
Brussels show moderate upper flow levels (approximately 7 and 5,
respectively), with a zero median. Athens (close to 1) and Stockholm
(about 0.75) are the only other cities with a non-zero median incoming
flow. All other cities have a zero median flow and an upper incoming
flow close to
one.](european-cities_files/figure-html/euro_cities_dest_var-1.png)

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
Lyon, as well as the extreme positions of Athens and Stockholm, the
other cities with a non-zero median incoming flow, as they keep their
own production in many models. The country borders are drawn in light
grey under the
map.](european-cities_files/figure-html/euro_cities_dest_var_geo-1.png)

## Co-activation

The co-activation of the cities tells whether the cities that receive
flows in some models are active in the same models. Their correlations
(see
[`grid_sim_coactivation()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_coactivation.md))
are all positive or close to zero: no two cities alternate in this
collection. The activity of the cities is mostly driven by the cost
scale: when it decreases, more and more cities are active, in an almost
fixed order. The conditional measure of the co-activation heatmap
(`coactivation_measure = "conditional"`, see
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md))
shows this nesting: each cell gives, in percent, the share of the models
in which the city of the column is active among those in which the city
of the row is active. Its colour compares this share with the share of
activity of the city of the column over all the models (on its diagonal
cell): blue when the city of the row makes it more frequent, red when it
makes it rarer.

``` r

autoplot(euro_models, "coactivation",
  with_names = TRUE, coactivation_measure = "conditional"
)
```

![Heatmap of the conditional activity of 20 cities, in percent, with
their shares of activity on the diagonal, from 6% (Calais and Cologne)
to 71% (Athens). Most cells are dark blue (100). The rows of the cities
with the smallest shares (Calais, Cologne, Paris, Geneva, Marseille and
Milan) are mostly 100, and the columns of Athens, Gibraltar and
Stockholm almost entirely; the rows of these three cities are light
(between 9 and 74) except between themselves. Hook of Holland stands
out: its row is light (20 to 69) except for Athens, Gibraltar and
Stockholm, and its column is light (30 to 37) for Brussels, Copenhagen,
Barcelona, Munich, Hamburg and Cherbourg. The caption names Lyon, active
in all the
models.](european-cities_files/figure-html/euro_cities_coactivation-1.png)

Lyon, active in all the models, is not shown. Athens, Stockholm and
Gibraltar are active in almost all the models in which another city than
Lyon is active: their columns are almost full of 100. At the other end,
Calais and Cologne are active only in the models where all the cities
are (for the smallest cost scales), and the rows of Paris, Geneva,
Marseille and Milan are 100 except for the cities active in even fewer
models (and Hook of Holland). Hook of Holland is the exception. It is
active, with Lyon, in configurations with a few active cities, where it
receives the flows of the northern cities. When the cost scale
decreases, it gives way to closer cities, such as Brussels, Hamburg and
Copenhagen, and it is active again only in the most local
configurations, where all the cities are. Its activity is therefore
almost independent of theirs: their cells are close to the share of
activity of their column (for instance 30% for Hook of Holland among the
models in which Brussels is active, against 32% over all the models)
instead of the 100 of the nested cities.

## Clustering

We apply the same clustering strategy as with the artificial data: 16
clusters obtained with hierarchical clustering using the Ward criterion.

``` r

euro_models_dist <- sim_distance(euro_models, "destination")
euro_models_hc <- hclust(euro_models_dist, method = "ward.D2")
```

The dendrogram clearly shows three main clusters, but as explained in
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md),
the role of clustering is to facilitate exploration of the result space
rather than to identify distinct clusters.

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
classes.](european-cities_files/figure-html/euro_cities_dendrogram-1.png)

The clusters are well organised on the parameter set.

``` r

euro_models_df$cluster <- as.factor(cutree(euro_models_hc, k = 16))
autoplot(euro_models_df, cluster) +
  theme(legend.position = "bottom") +
  guides(fill = guide_legend(nrow = 2))
```

![A heatmap showing the distribution of 16 clusters across a parameter
space defined by alpha (y-axis) and 1/beta (x-axis) for European city
models. The clusters are organised in regular successive diagonal bands,
going from cluster 1 on the left (1/beta below about 120) to cluster 15
(pink) which dominates the right side of the space (1/beta above about
400 for the largest values of alpha, and about 750 for small ones),
preceded by bands of clusters 11, 12 and 14. Cluster 13 is a band at the
bottom (alpha below about 1.35 and 1/beta between about 340 and 630),
and cluster 16 occupies a thin strip at the bottom right (the smallest
values of alpha and 1/beta between about 580 and
750).](european-cities_files/figure-html/euro_cities_df_cluster-1.png)

The greedy search matters here. In our runs, when we fitted each model
independently from 100 random starting points generated by
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
(shared by all the parameter pairs with `shared_start = TRUE`), about
one model in ten reached a strictly lower potential than the maximum
found by the greedy search, which took less than half the time. In most
cases, the better configuration lets one more isolated city keep its own
production, Athens or Stockholm, in addition to the flows sent to Lyon:
those maxima are rarely reached from random starting points, even with
100 of them, and increasing their number is not an efficient remedy.
With random starting points, the clustering also showed a small cluster
in which Copenhagen appears as a secondary destination: it disappears
with the greedy search, as a configuration in which Stockholm keeps its
own production instead has a higher potential. The greedy search is not
guaranteed to find the global maximum either (the random starting points
found a slightly better maximum, by less than 1 %, for about 2 % of the
models), so the boundaries between the regions of the parameter space
and the small clusters must still be interpreted with care: they may be
artefacts of the optimisation rather than properties of the model.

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
Brussels in cluster 5), together with small disks at peripheral cities,
fewer and fewer from cluster 5 to cluster 16, such as Stockholm, Athens
and Gibraltar. In clusters 11, 12, 14 and 15, a single large disk at
Lyon dominates the map, with only small disks at Stockholm, Athens and
Gibraltar (11), at Athens and Stockholm (12), at Athens (14) or none
(15). The country borders are drawn in light grey under the
map.](european-cities_files/figure-html/euro_cities_cluster_var_geo-1.png)

Those behaviours are visible both at the destination flow level (above)
and at the flow level (below):

- Cluster 1 corresponds to fully local situations: each city keeps its
  own production (hence the diagonal flow matrix).
- Clusters 2 to 4 maintain a strong diagonal (self) flow, with a
  progressive shift towards sending flow to Brussels and Lyon. Central
  cities such as Paris and Geneva, then Marseille and Milan, stop
  receiving flows.
- Clusters 5 to 8 are intermediate situations where Lyon shares the
  incoming flows with a northern hub, Hook of Holland (6, 7 and 8) or
  Brussels (5), while peripheral cities, e.g., Athens, Lisbon, Madrid,
  Rome, Stockholm and Vienna, keep their own production.
- Clusters 9, 10, 13 and 16 are situations where both Lyon and Hook of
  Holland share incoming flows, with Lyon receiving the larger part.
  Fewer and fewer external cities keep their production: Athens,
  Gibraltar, Madrid and Stockholm in cluster 9, Athens, Gibraltar and
  Stockholm in clusters 10 and 13, and Athens only in cluster 16.
- Clusters 11, 12, 14 and 15 show Lyon as the dominating city, with only
  Stockholm, Athens and Gibraltar (11), Athens and Stockholm (12) or
  Athens
  14. keeping their own production. In cluster 15, by far the largest
      one, Lyon receives all the flows.

``` r

grid_var_autoplot(euro_models_df, cluster)
```

![A 4x4 panel of 16 matrix plots showing flow variability for each
cluster of European city models. Cluster 1 shows a pure diagonal,
representing internal city flows. Clusters 2-4 keep strong activity
along the diagonal, with emerging vertical lines at Brussels and Lyon.
Clusters 5-10, 13 and 16 show two vertical hub lines at Lyon and at Hook
of Holland (or Brussels in cluster 5), with fewer and fewer diagonal
squares. Clusters 11, 12, 14 and 15 exhibit high central dominance with
a single thick vertical line at the Lyon
destination.](european-cities_files/figure-html/euro_cities_cluster_var_flow-1.png)

## Medoids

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
and Lyon) in clusters 5 to 10, 13 and 16, and a single line at Lyon in
clusters 11, 12, 14 and 15. This is consistent with previous
analyses.](european-cities_files/figure-html/euro_cities_cluster_medoid_flow-1.png)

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
map.](european-cities_files/figure-html/euro_cities_cluster_medoid_inflow_pos-1.png)

``` r

grid_autoplot(euro_models_centre_df,
  with_positions = TRUE, arrow = arrow(length = unit(0.015, "npc")),
  exclusion_radius = 1, flow_linewidth = c(0, 0.75),
  background = country_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![A 4x4 grid of 16 dot and arrow representations showing the flows of
the medoid of each cluster. The plots complement the previous analyses
by emphasising the exchange patterns. Cluster 1 shows almost no arrows,
as the flows are local. There are then two main regimes. Clusters 2 to
10, 13 and 16 correspond approximately to a dual regime with exchanges
in the north of Europe, dominated by Brussels or Hook of Holland, and
exchanges in the south of Europe, dominated by Lyon, the southern part
attracting more and more flows from cluster to cluster. Clusters 11, 12,
14 and 15 display the other regime, a star centred on Lyon which
receives almost all the circulating flow. The country borders are drawn
in light grey under the
map.](european-cities_files/figure-html/euro_cities_cluster_medoid_flow_geo-1.png)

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
map.](european-cities_files/figure-html/euro_cities_cluster_one_medoid-1.png)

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
Brussels, from Calais, Cherbourg, Cologne, Hamburg, Hook of Holland and
Paris, and one towards Lyon, from Geneva, Milan and Marseille.
Peripheral nodes such as Lisbon, Madrid, Gibraltar, Rome and Vienna are
connected by only very thin, faint lines, as they keep most of their own
production. This illustrates a typical case of north and south
exchanges. The country borders are drawn in light grey under the
map.](european-cities_files/figure-html/euro_cities_cluster_five_medoid-1.png)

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
map.](european-cities_files/figure-html/euro_cities_cluster_four_content-1.png)
