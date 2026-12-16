# Case study: bipartite flows between French cities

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
variability plots, clustering) to a bipartite setting, in which origin
and destination locations differ, and studies the effect of the
production constraints on the models.

The maps are drawn over the country borders of [Natural
Earth](https://www.naturalearthdata.com/) (public domain data), given by
the rnaturalearth and rnaturalearthdata packages when they are
installed, as in
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md).
All the maps show the whole of mainland France, without Corsica where
the data have no city (limits of
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html)).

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

## Locations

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
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  labs(x = "longitude", y = "latitude")
```

![A geographic map of the 40 cities selected. The 20 largest cities are
origin locations and are spread somewhat evenly over France, except for
a large empty region in the middle of France. The 20 smallest cities are
destination locations. Half of them are clustered around Paris. Nine of
the remaining ones are located south of Paris, generally in the vicinity
of a large city. The country borders are drawn in light grey under the
map.](french-cities_files/figure-html/french_cities-1.png)

## Production effects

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
constraint. As in
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
and in the [European
cities](https://fabrice-rossi.github.io/blvim/articles/european-cities.md)
case study, the models are computed with the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md).

``` r

set.seed(0)
fr_models <- grid_blvim(frcosts,
  log(fr_prod),
  alphas = seq(1.05, 1.75, length.out = 30),
  betas = 1 / seq(5, 200, length.out = 30),
  iter_max = 40000,
  search = "greedy",
  origin_data = origin_data,
  destination_data = destination_data
)
```

This search takes several minutes. To build this article quickly, the
searches of the article were run by the script
`french-cities/compute.R`, which saves only the parameters and the
attractivenesses of the maxima found (the flows of 900 models would take
much more space). We rebuild the models with
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
each from its stored maximum, with a starting point generator (see
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md))
that returns the maximum of the model of its context: the ascents stop
at once. The same approach saves and restores any long calculation.

``` r

maxima <- readRDS("french-cities/maxima.rds")
## the stored maximum of the model of the context
stored_maximum <- function(context, grid) {
  k <- which(
    abs(grid$parameters$alpha - context$alpha) < 1e-12 &
      abs(grid$parameters$beta - context$beta) < 1e-12
  )
  grid$Z[k, ]
}
rebuild_models <- function(X, grid) {
  models <- grid_blvim(frcosts,
    X,
    alphas = seq(1.05, 1.75, length.out = 30),
    betas = 1 / seq(5, 200, length.out = 30),
    iter_max = 40000,
    Z = blvim_initialise(stored_maximum, grid = grid),
    origin_data = origin_data,
    destination_data = destination_data
  )
  ## the rebuilt models are the stored maxima
  stopifnot(
    isTRUE(all.equal(grid_sim_potential(models), grid$potential)),
    rowSums(grid_sim_active(models)) == grid$n_active
  )
  models
}
fr_models <- rebuild_models(log(fr_prod), maxima$grids$log_population)
fr_models_df <- sim_df(fr_models)
```

The diversities of the models are relatively small as shown below,
despite relatively short cost scales (the smallest value of
\\\frac{1}{\beta}\\ is 5 km). The degenerate patterns with bipartite
models are different from the diagonal ones obtained with non-bipartite
models. If we decrease the cost scale too much (i.e. if we use large
values of \\\beta\\), each origin location will send all of its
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
case.](french-cities_files/figure-html/french_cities_log_pop_diversity-1.png)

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
corresponding to cities that never receive any significant flows:
Vannes, La Roche-sur-Yon, Chelles, Corbeil-Essonnes, Épinay-sur-Seine,
Sartrouville and
Bondy.](french-cities_files/figure-html/french_cities_log_pop_flow_vars-1.png)

Random starting points have their limits in this bipartite case. With
100 random starting points shared by all the parameter pairs (computed
by `french-cities/compute.R` with `Z = blvim_initialise(n = 100)` and
`shared_start = TRUE`), 57 of the 900 models have a strictly lower
potential than with the greedy search (and 21 models with the population
as the production constraint, below). Most of these differences concern
the small city around Paris that receives the flow of Paris. These
cities are close to each other, so configurations that differ only by
this city have close potentials, and the random starting points select
one of them almost arbitrarily, producing small scattered clusters. With
the greedy search, which moves active destinations to nearby ones, the
active city around Paris changes in an orderly way with the parameters:
Saint-Ouen-sur-Seine (or Gennevilliers) for the smallest cost scales,
Sevran or Fontenay-sous-Bois for intermediate ones and Massy for the
largest ones. The other differences mostly let one more peripheral city
(Bayonne or Saint-Herblain) keep some incoming flow. The greedy search
is not guaranteed to reach the global maximum either: the random
starting points find a slightly higher potential (by less than 0.05 %)
for 1 of the models with the log population and 7 of those with the
population, with another city around Paris or one more peripheral city.

The geographic representation emphasises the fact that the bipartite
case induces a form of local selection rather than a global one. Indeed
all the destination “regions” are represented, but in each local zone,
only some cities receive a significant incoming flow.

``` r

autoplot(fr_models,
  flows = "destination", with_names = TRUE,
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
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
map.](french-cities_files/figure-html/french_cities_log_pop_dest_vars_geo-1.png)

The co-activation heatmap (see
[`grid_sim_coactivation()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_coactivation.md)
and
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md))
shows how these local selections depend on each other. With the
conditional measure, each cell gives, in percent, the share of the
models in which the city of the column is active among those in which
the city of the row is active. Its colour compares this share with the
share of activity of the city of the column over all the models (on its
diagonal cell): blue when the city of the row makes it more frequent,
red when it makes it rarer, down to the darkest red for cities never
active together.

``` r

autoplot(fr_models, "coactivation",
  with_names = TRUE, coactivation_measure = "conditional"
) +
  labs(title = "Log population")
```

![Heatmap of the conditional activity of 13 destination cities, in
percent, with their shares of activity on the diagonal, from 6% (Cholet
and Gennevilliers) to 88% (Arles). The cells between Massy,
Fontenay-sous-Bois, Sevran, Saint-Ouen-sur-Seine and Gennevilliers are
dark red (0). The row of Massy is red except for Arles (97), including
Vaulx-en-Velin (14) and Saint-Herblain (6). The rows of Bayonne,
Saint-Quentin, Cholet and Gennevilliers are dark blue (100) for Arles,
Vaulx-en-Velin, Saint-Herblain, Cagnes-sur-Mer and Albi, and dark red
for Massy and Fontenay-sous-Bois. The rows of Arles and Vaulx-en-Velin
are light, except for Massy in the row of Vaulx-en-Velin (5). The
caption names the cities active in less than 5% of the models: six of
them are never active, and Sartrouville is active in 4% of
them.](french-cities_files/figure-html/french_cities_log_pop_coactivation-1.png)

The cities around Paris compete for the flow of Paris: Massy,
Fontenay-sous-Bois, Sevran, Saint-Ouen-sur-Seine and Gennevilliers are
never active together. The correlations of their activity (the default
measure of the heatmap) are only between -0.08 and -0.37, as each of
these cities is active in a minority of the models: the conditional
measure shows their exclusion much more clearly. Massy also competes
with Vaulx-en-Velin and Saint-Herblain: when Massy is active,
Vaulx-en-Velin is active in 14% of the models only (against 79% over all
of them) and Saint-Herblain in 6% (against 66%). For the largest cost
scales, the models either share the flows between Arles and Massy or
send them all to Vaulx-en-Velin (clusters 11 and 13 below). Conversely,
when Bayonne, Saint-Quentin, Cholet or Gennevilliers are active, Arles,
Vaulx-en-Velin, Saint-Herblain, Cagnes-sur-Mer and Albi are active too,
and Massy and Fontenay-sous-Bois are not: these cities are active only
in the configurations with the most active cities, for the smallest cost
scales, where Saint-Ouen-sur-Seine, Gennevilliers or, more rarely,
Sevran receives the flow of Paris.

We then use the population size directly (with the same greedy search,
also precomputed and rebuilt from its maxima).

``` r

set.seed(0)
fr_models_direct <- grid_blvim(frcosts,
  fr_prod,
  alphas = seq(1.05, 1.75, length.out = 30),
  betas = 1 / seq(5, 200, length.out = 30),
  iter_max = 40000,
  search = "greedy",
  origin_data = origin_data,
  destination_data = destination_data
)
```

``` r

fr_models_direct <- rebuild_models(fr_prod, maxima$grids$population)
fr_models_direct_df <- sim_df(fr_models_direct)
```

We observe a trend of smaller diversities with a maximum of 6.97. The
dominance of Paris as a producer tends to limit the emergence of
multiple receivers and to concentrate the flows on a smaller number of
cities. However, the flows are never concentrated on a single city: the
minimal diversity is 1.92.

``` r

autoplot(fr_models_direct_df) +
  labs(title = "Population") +
  scale_fill_viridis_c()
```

![A heatmap plot showing the diversity of incoming flows relative to the
model parameters. The diversity decreases from about 7 for the smallest
cost scale to about 2, with diagonal regions of equal diversity as in
the previous representation, but with smaller values. A large region
covering most of the right half of the plot (cost scale above about 75
for the largest return to scale and about 190 for the smallest one) has
a fixed diversity close to
2.](french-cities_files/figure-html/french_cities_direct_pop_diversity-1.png)

In this case the flow from Paris becomes dominant. It is concentrated on
a single city around Paris, almost always Saint-Ouen-sur-Seine (Massy
only for the largest values of both parameters), which attracts in turn
the flows of most of the other origins. This makes Vaulx-en-Velin less
attractive, to the benefit of Saint-Ouen-sur-Seine and Arles. Overall,
fewer cities receive flows. This is revealed in the graphical
representation thanks to the origin-based normalisation of the flows,
the default of the variability plot.

``` r

autoplot(fr_models_direct, with_names = TRUE) +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)) +
  labs(title = "Population")
```

![A variability plot matrix for flows from large cities (y-axis) to
small cities (x-axis). Compared to the log population representation, it
shows more empty columns, i.e. flows concentrated on fewer destinations:
apart from Saint-Ouen-sur-Seine, the cities around Paris receive no
flow. The full column of squares associated with Vaulx-en-Velin has been
replaced by a column with large squares for the eastern cities only
(Lyon, Villeurbanne, Saint-Étienne, Dijon, Grenoble and Strasbourg). On
the contrary, Saint-Ouen-sur-Seine shows a full column of squares, as it
receives flows from almost all the large cities, with large black median
outlines for the northern and western ones and full dark blue squares
(flow received in all the models) from Paris and Le Havre. Arles keeps
its full column, with full dark blue squares from Marseille, Montpellier
and Nîmes, and Saint-Herblain receives the flows of Nantes, Rennes and
Angers.](french-cities_files/figure-html/french_cities_pop_flow_vars_norm-1.png)

This can also be seen on the destination flow variability plots,
especially by comparing both graphical representations.

``` r

autoplot(fr_models, with_names = TRUE, flows = "destination") +
  labs(title = "Log population")
```

![A bar chart displaying flow statistics for the 20 small French cities.
Vaulx-en-Velin dominates with a very long bar, up to the total
production (about 250), and a median of about 67. Arles (median about
63, up to about 128) and Massy (zero median, up to about 126) follow.
Only 3 cities out of 20 have a non-zero median incoming flow
(Vaulx-en-Velin, Arles and Saint-Herblain). 7 cities have no visible
bar: Vannes, La Roche-sur-Yon, Chelles, Corbeil-Essonnes,
Épinay-sur-Seine, Sartrouville and
Bondy.](french-cities_files/figure-html/french_cities_log_pop_bar_dest-1.png)

``` r

autoplot(fr_models_direct, with_names = TRUE, flows = "destination") +
  labs(title = "Population")
```

![A bar chart displaying flow statistics for the 20 small French cities.
Saint-Ouen-sur-Seine has the largest median incoming flow (about 3.4
million, with a bar from about 2.3 to 4.4 million), followed by Arles
(median about 2.7 million, from about 1.4 to 3.4 million): they are the
only cities that receive some flow in all the models. Only 4 cities have
a non-zero median incoming flow: Saint-Ouen-sur-Seine, Arles,
Vaulx-en-Velin and Saint-Herblain. 12 cities, including Massy, have no
visible
bar.](french-cities_files/figure-html/french_cities_pop_bar_dest-1.png)

Finally, the geographical representation shows the concentration of the
flows on fewer cities.

``` r

options("ggrepel.max.overlaps" = 20)
autoplot(fr_models_direct,
  flows = "destination", with_names = TRUE,
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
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
map.](french-cities_files/figure-html/french_cities_pop_geo_var-1.png)

The global normalisation, which divides all the flows by the total
population, emphasises Paris’ dominance and its preferred destination,
Saint-Ouen-sur-Seine, more strongly. This representation shows similar
patterns for Marseille with Arles and to a lesser extent for Lyon with
Vaulx-en-Velin, Toulouse with Albi and Nantes with Saint-Herblain.

``` r

autoplot(fr_models_direct, with_names = TRUE, normalisation = "full") +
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
and Vaulx-en-Velin, Toulouse and Albi, Nice and Cagnes-sur-Mer, and
Nantes and
Saint-Herblain.](french-cities_files/figure-html/french_cities_pop_flow_vars-1.png)

## Clustering

To investigate the differences between production constraints in more
detail, we can cluster the results. As shown by the dendrograms and the
cluster maps, the results are significantly influenced by the production
constraints. As in
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md),
we use 16 clusters in a quite arbitrary way.

``` r

fr_models_dist <- sim_distance(fr_models, "destination")
fr_models_hc <- hclust(fr_models_dist, method = "ward.D2")
```

``` r

plot(fr_models_hc, hang = -1, labels = FALSE)
```

![A Cluster Dendrogram for French city models using the ward.D2 method.
The first split, at a height of about 3100, isolates on the left a group
of models in which Massy and Arles receive most of the flows, itself
divided at about 650. The other models split at about 2600: a group of
identical models (all the flows go to Vaulx-en-Velin) is separated from
the rest, which splits at about 1350 and 750, and then into many smaller
groups.](french-cities_files/figure-html/french_cities_log_pop_dendro-1.png)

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
(1/beta below about 20) on the left to cluster 13 (all the flows to
Vaulx-en-Velin) in the upper right corner, with large bands for clusters
4 (1/beta between about 25 and 55), 10 and 11. Clusters 5, 6 and 8
occupy the upper middle part and clusters 7 and 9 the lower one.
Clusters 12, 14 and 15 form bands at the bottom right (alpha below about
1.4), and cluster 16 is a single
model.](french-cities_files/figure-html/french_cities_log_pop_cluster-1.png)

``` r

fr_models_direct_dist <- sim_distance(fr_models_direct, "destination")
fr_models_direct_hc <- hclust(fr_models_direct_dist, method = "ward.D2")
```

``` r

plot(fr_models_direct_hc, hang = -1, labels = FALSE)
```

![A Cluster Dendrogram for French city models using the ward.D2 method.
The first split, at a height of about 52 million, separates two large
groups. The left one, in which Saint-Ouen-sur-Seine and Arles receive
most of the flows, splits at about 17 million. The right one splits at
about 46 million into a small group of models in which Massy replaces
Saint-Ouen-sur-Seine and a large group with more active cities, further
divided at about 11 and 6
million.](french-cities_files/figure-html/french_cities_pop_dendro-1.png)

``` r

fr_models_direct_df$cluster <- as.factor(cutree(fr_models_direct_hc, k = 16))
autoplot(fr_models_direct_df, cluster) +
  theme(legend.position = "bottom") +
  guides(fill = guide_legend(nrow = 2)) +
  labs(title = "Population")
```

![A heatmap showing the distribution of 16 clusters across a parameter
space defined by alpha (y-axis) and 1/beta (x-axis) for French city
models. Cluster 1 occupies the left part (1/beta below about 10 to 15),
followed by diagonal bands for clusters 2 to 9. Clusters 13, 14 and 15
(flows shared between Saint-Ouen-sur-Seine and Arles) form successive
bands covering most of the right half of the plot, and cluster 16 (Massy
and Arles) the upper right corner. Clusters 10, 11 and 12 occupy the
bottom of the plot (alpha below about
1.5).](french-cities_files/figure-html/french_cities_pop_cluster-1.png)

The per-cluster variability plots are very informative. They show very
limited variability within each cluster (as expected) and display
different configurations. With the log population model, the number of
active destinations decreases from 10 (cluster 1) to configurations with
two or three active destinations (for instance cluster 11, Arles and
Massy, or cluster 14, Arles, Vaulx-en-Velin and Massy), and finally to a
single one, Vaulx-en-Velin, in cluster 13 (this aligns with the minimal
value of the diversity, which is 1). Several clusters differ mainly by
the active city around Paris, which changes with the parameters as
explained above: Saint-Ouen-sur-Seine in clusters 1, 4 and 7,
Gennevilliers in clusters 2 and 3, Sevran in clusters 5, 6 and 8,
Fontenay-sous-Bois in clusters 9, 10 and 12 and Massy in clusters 11, 14
and 15. With the direct population model, most of the configurations
with a large cost scale share the flows between Saint-Ouen-sur-Seine and
Arles (clusters 9, 13, 14 and 15, which differ by the shares of the two
cities), and there is no single site configuration: Massy replaces
Saint-Ouen-sur-Seine in cluster 16 only.

``` r

grid_var_autoplot(fr_models_df, cluster,
  flows = "destination",
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  theme(axis.text = element_blank(), axis.ticks = element_blank()) +
  labs(title = "Log population")
```

![A 4x4 panel showing destination flow disks for each of the 16 clusters
of small French cities. All the disks are dark blue and fill their black
median outline, without light blue ring, showing a very strong
homogeneity of the clusters. The flow distributions vary from 10 active
cities in cluster 1 to a single destination, Vaulx-en-Velin, in cluster
13. Clusters 8, 10, 12 and 15 share the same pattern of four active
cities (one city around Paris, Saint-Herblain, Vaulx-en-Velin and
Arles), cluster 11 shows two cities (one around Paris and Arles),
cluster 14 three cities (one around Paris, Vaulx-en-Velin and Arles) and
cluster 16 two cities (Saint-Herblain and a large disk for
Vaulx-en-Velin). The reduction in the number of active cities consists
first in reducing local redundancy (two close cities are replaced by a
single one) and then reducing the flow to cities on the border of the
map. The country borders are drawn in light grey under the
map.](french-cities_files/figure-html/french_cities_log_pop_cluster_var_geo-1.png)

``` r

grid_var_autoplot(fr_models_direct_df, cluster,
  flows = "destination",
  with_positions = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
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
map.](french-cities_files/figure-html/french_cities_pop_cluster_var_geo-1.png)
One could extend the analysis by investigating individual clusters, for
instance by displaying the median models or a selection of diverse
models.
