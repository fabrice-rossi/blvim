# Systematic exploration of the BLV solution space

``` r

library(blvim)
## we use ggplot2 for graphical representations
library(ggplot2)
## the minimal theme of ggplot2 for all the figures
theme_set(theme_minimal())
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
\\\sqrt{32}\approx 5.7\\, so a typical range for \\\frac{1}{\beta}\\
could be \\\[0.5, 4\]\\. However, in this simple example, all models
send their flows to the central location as soon as \\\frac{1}{\beta}\\
is slightly larger than 1, so we restrict \\\frac{1}{\beta}\\ to
\\\[0.5, 1.75\]\\ and \\\alpha\\ to \\\[1.05, 1.75\]\\.

The collection of models is computed by
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
as follows. As the potential of the model can have several local maxima
(see the Multiple Local Maxima section of
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)),
we use the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
(`search = "greedy"`, see the Greedy search section of its
documentation) rather than independent fits of the models (the default
`search = "independent"`). For each value of \\\alpha\\, the models are
computed in decreasing order of \\\beta\\, each one starting from the
maximum found for the previous value of \\\beta\\ (the first one from
the uniform attractivenesses `location_att`, among other starting
points), and a local search tries to remove, add or move active
destinations as long as the potential increases. Finally, each model is
restarted from the maxima of its neighbours in the grid. The search can
use random choices when the number of possible moves is large, hence the
seed. Even in this small and symmetric example, independent fits from
`location_att` would miss the maximum found by the greedy search for
about one model in four, mostly reaching a configuration with four hubs
instead of the one where all the flows go to the central location.

The location data could be given as parameters of the call
(`origin_data` and `destination_data`, as in
[`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md));
for a collection of models, they can also be set afterwards on the
resulting
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md),
for all the models at once, as we do here.

``` r

set.seed(0)
models <- grid_blvim(costs,
  location_prod,
  alphas = seq(1.05, 1.75, length.out = 25),
  betas = 1 / seq(0.5, 1.75, length.out = 25),
  location_att,
  bipartite = FALSE,
  iter_max = 5000,
  search = "greedy"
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

autoplot(models, with_names = TRUE)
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

### Co-activation of the destinations

The variability plots show which destinations receive flows over the
collection, not whether they receive them in the same models. The
co-activation heatmap (`flows = "coactivation"`, see
[`grid_sim_coactivation()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_coactivation.md)
and
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md))
shows the correlations of the activity of the destinations over the
models: blue cells for destinations active in the same models, red cells
for destinations active in alternation, with the share of the models in
which each destination is active on the diagonal. It only shows the
destinations active in at least 5% of the models and inactive in at
least 5% of them (`coactivation_min_variation`), as the measures of the
other ones would rest on too few models: here, the centre and the four
locations around it. The caption names the other ones, with their share
of activity.

``` r

autoplot(models, "coactivation", with_names = TRUE)
```

![Heatmap of the correlations of the activity of 5 locations over the
models, with their shares of activity on the diagonal: 90% for the
centre M and 11% for G, I, Q and S. M is dark red against the four other
locations (-0.95), which are dark blue between themselves (1). The
caption names the other locations, active in less than 5% of the models,
such as the corners A (3.4%) and E
(2.9%).](grid_files/figure-html/regular_grid_coactivation-1.png)

The centre and the four locations around it alternate: G, I, Q and S are
always active together, and almost every model has either M or these
four locations as active destinations, very seldom both (correlation
-0.95). The other locations are active in a few models only: about 3% of
them for the corners, less than 2% for the others.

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

|    alpha | beta | diversity | mean_cost | potential | iterations | converged | sim        |
|---------:|-----:|----------:|----------:|----------:|-----------:|:----------|:-----------|
| 1.050000 |    2 | 24.885892 | 0.5201414 | -12.63575 |         26 | TRUE      | c(0.6908…. |
| 1.079167 |    2 | 24.858255 | 0.5210869 | -12.96648 |         28 | TRUE      | c(0.6895…. |
| 1.108333 |    2 | 24.813232 | 0.5224677 | -13.27887 |         51 | TRUE      | c(0.6882…. |
| 1.137500 |    2 | 11.557781 | 0.7221542 | -13.43261 |         44 | TRUE      | c(0.7992…. |
| 1.166667 |    2 |  9.809959 | 0.7713779 | -13.16479 |         51 | TRUE      | c(0.7520…. |
| 1.195833 |    2 |  6.063860 | 0.9316181 | -12.81355 |         32 | TRUE      | c(0.6580…. |

[`summary()`](https://rdrr.io/r/base/summary.html) describes the columns
of the data frame other than the models, here the parameters and the
indicators, then the collection of models itself: its median, the model
whose flows are the closest to those of the other models (see
[`median.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/median.sim_list.md)),
the mean distance of the models to it (the distortion) and the number of
distinct sets of terminals (see
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)).

``` r

summary(models_df)
#> 
#> ── Summary of a SIM data frame of 625 models ───────────────────────────────────
#> 
#> ── Columns other than sim ──
#> 
#>      alpha            beta          diversity        mean_cost     
#>  Min.   :1.050   Min.   :0.5714   Min.   : 1.000   Min.   :0.5201  
#>  1st Qu.:1.225   1st Qu.:0.6957   1st Qu.: 1.000   1st Qu.:1.8744  
#>  Median :1.400   Median :0.8889   Median : 1.000   Median :1.8744  
#>  Mean   :1.400   Mean   :1.0142   Mean   : 1.597   Mean   :1.7892  
#>  3rd Qu.:1.575   3rd Qu.:1.2308   3rd Qu.: 1.000   3rd Qu.:1.8744  
#>  Max.   :1.750   Max.   :2.0000   Max.   :24.886   Max.   :1.8744  
#>    potential        iterations      converged     
#>  Min.   :-13.43   Min.   :  1.000   Mode:logical  
#>  1st Qu.: 12.68   1st Qu.:  1.000   TRUE:625      
#>  Median : 25.08   Median :  1.000                 
#>  Mean   : 21.27   Mean   :  4.218                 
#>  3rd Qu.: 31.94   3rd Qu.:  1.000                 
#>  Max.   : 40.17   Max.   :255.000                 
#> 
#> ── Summary of a collection of 625 spatial interaction models ──
#> 
#> All models have 25 origin locations and 25 destination locations.
#> 
#> ── Median representation ──
#> 
#> ── Median spatial interaction model 
#> Spatial interaction model with 25 origin locations and 25 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.546 and inverse cost scale (beta) = 2
#> ℹ The BLV model converged after 1 iterations.
#> 
#> ── Homogeneity 
#> distortion: 0.681
#> within variance: 240443.168
#> 
#> ── Terminals ──
#> 
#> The list has 10 different terminal configurations
```

The diversity is 1 for most of the models (89%): the flows go to a
single destination. The median model is one of them, with all the flows
going to the centre M, and the 625 models have only 10 distinct sets of
terminals.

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
to 25) is restricted to the bottom-left corner (α below about 1.15 and
1/β below 0.65). A band on the left (only the smallest 1/β for α between
1.4 and 1.5, up to 1/β = 1 when α is close to 1.05) has a diversity of
about 4. The rest of the parameter space, i.e. most of it, including all
the models with α above 1.5, is uniformly dark purple (diversity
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
branches join at a height of about 300. The left one is a very large
group of models at near-zero distance from each other; the small right
one splits again at heights of about 40 and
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
on the x-axis). Cluster 7 (blue) covers almost all the space. Cluster 6
(cyan) is a band on the left, reduced to the smallest 1/β for α between
1.4 and 1.5 and widening down to 1/β = 1 at α = 1.05, absent above α =
1.5. The other clusters occupy a few small blocks in the bottom-left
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

![A 3x3 grid of 9 flow variability plots, one per cluster. Clusters 1, 8
and 9 have a dominant diagonal (self-interaction); clusters 4, 5 and 6
send most flows to four hubs (G, I, Q and S), as do clusters 2 and 3,
with some local flows on the border; cluster 7 sends everything to the
centre M.](grid_files/figure-html/regular_grid_cluster_flow_var-1.png)

This gives a flow variation panel for each of the 9 clusters. The
representation outlines a collection of very distinct model classes:

- a model of central dominance (cluster 7)
- models with a dominant diagonal (mostly self-interaction, in clusters
  1, 8 and 9)
- models with four hubs at G, I, Q and S (clusters 4, 5 and 6), together
  with local centres on the border in clusters 2 and 3

The similarity between some of the panels (e.g. clusters 1 and 8, or 5
and 6) shows that some of the clusters could be merged.

We can gain further insight into the different behaviours using the
location positions, provided we focus on the destination flows.

``` r

grid_var_autoplot(models_df, cluster,
  flows = "destination",
  with_positions = TRUE, disk_size = 6
) +
  coord_fixed()
```

![A 3x3 grid of 9 position-based variability plots of the destination
flows. All the disks are dark blue with a black outline and almost no
light blue ring. Clusters 1 and 8 show small disks at almost all
positions, cluster 9 at about two thirds of them; clusters 2 to 6 show
large disks at (2,2), (2,4), (4,2) and (4,4), with small ones at the
corners and the middles of the edges for clusters 2 and 3 (and at the
centre for cluster 2), at the four corners for cluster 4 and at two of
them for cluster 5; cluster 7 shows a single large disk at the
centre.](grid_files/figure-html/regular_grid_cluster_flow_var_position-1.png)

The fact that the three nested disks almost coincide at each position
(the dark blue disk fills the median outline and hides the light blue
one) illustrates the quality of the clusters (this was also the case in
the previous visualisation, but less clearly). Indeed, this means that
the destination flows are almost constant in each cluster of models.
Moreover, this representation, while blind to the actual pairwise flows,
shows the structure of the clusters. In particular, it emphasises subtle
differences between clusters 4, 5 and 6 (the four corners receive flows
in cluster 4, two of them in cluster 5 and none in cluster 6), and
between clusters 1 and 8, as well as clusters 2 and 3 (the central
location receives flows only in clusters 1 and 2).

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
Medoids 1, 8 and 9 show a strong diagonal (self-interaction); medoids 2
to 6 show vertical dark bands at the hubs G, I, Q and S, with some
diagonal squares for medoids 2 and 3; medoid 7 has a single black column
at the centre
M.](grid_files/figure-html/regular_grid_model_centres_flows-1.png)

The function supports all the individual representations, for instance
flows with positions. On these small panels, the arrowheads are given
relative to the panels (in `npc` units), and the arrows stop at 1 mm
from the locations (`exclusion_radius`, 1.5 mm by default), so that the
locations that receive many flows are not surrounded by a large empty
zone.

``` r

grid_autoplot(models_centre_df,
  flows = "full", with_positions = TRUE,
  arrow = arrow(length = unit(0.015, "npc")), exclusion_radius = 1,
  flow_linewidth = c(0, 0.5)
) +
  coord_fixed()
```

![A 3x3 grid of 9 dot and arrow representations of the flows of the
cluster medoids, consistent with the previous figure: local flows for
medoids 1, 8 and 9, four hubs for medoids 2 to 6 (with local flows on
the border for 2 and 3), all flows to the centre for medoid
7.](grid_files/figure-html/regular_grid_model_centres_flows_positions-1.png)

Destination flows with positions are also supported.

``` r

grid_autoplot(models_centre_df, flows = "destination", with_positions = TRUE) +
  coord_fixed()
```

![A 3x3 grid of 9 dot representations of the destination flows of the
cluster medoids, consistent with the previous figures: a dot at almost
every position for medoids 1 and 8 and at about two thirds of them for
medoid 9, four large dots for medoids 2 to 6 (with small ones on the
border for 2 to 5), a single dot at the centre for medoid
7.](grid_files/figure-html/regular_grid_model_centres_dest_positions-1.png)

In this example, the structure of the result collection is quite simple
and was already captured to a large extent by the variability plots. In
more complex situations, the series of graphics are complementary and
give a better insight into the solution space.

## Computing large grids

The grid of this vignette is small enough to be computed sequentially.
Larger grids (more values of the parameters, more locations, more
starting points) can be computed in parallel with the
[future](https://future.futureverse.org/) framework: when the
`future.apply` package is installed,
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
(as well as the multiple starting points of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md))
spreads its calculations over the workers of the plan set with
[`future::plan()`](https://future.futureverse.org/reference/plan.html).
For instance, the grid of this vignette can be computed with four local
workers, with a progress bar:

``` r

future::plan(future::multisession, workers = 4)
set.seed(0)
models <- grid_blvim(costs,
  location_prod,
  alphas = seq(1.05, 1.75, length.out = 25),
  betas = 1 / seq(0.5, 1.75, length.out = 25),
  location_att,
  bipartite = FALSE,
  iter_max = 5000,
  search = "greedy",
  progress = TRUE
)
future::plan(future::sequential)
```

A few points are worth knowing (see the Parallel computation section of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
for details):

- the results do not depend on the plan: the random numbers (the
  starting points generated by
  [`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md),
  the random choices of the greedy search) are drawn as in a sequential
  calculation, so that the same seed gives the same models whatever the
  number of workers;
- with the independent search (`search = "independent"`, the default),
  all the models are computed in parallel. The greedy search follows the
  values of \\\beta\\ of each value of \\\alpha\\ in parallel, and then
  restarts the models from their neighbours sequentially: it uses at
  most as many workers as there are values of \\\alpha\\. It remains in
  general preferable to many random starting points (see the [European
  cities](https://fabrice-rossi.github.io/blvim/articles/european-cities.html)
  case study);
- with `progress = TRUE`, the progress of a parallel calculation is
  reported by the workers with the `progressr` package, when it is
  installed, with the handlers set by
  [`progressr::handlers()`](https://progressr.futureverse.org/reference/handlers.html),
  or a cli progress bar when none is set; the neighbour restarts of the
  greedy search, computed afterwards by the main process, have a second
  progress bar (cli);
- with workers on other machines, such as a `cluster` plan on the nodes
  of a computing cluster, set `gc = FALSE` in the plan, for instance
  `future::plan(future::cluster, workers = cl, gc = FALSE)`, which
  avoids an exchange with each worker after each of its futures;
- each worker uses a single thread of the linear algebra library (see
  the package options in `?blvim-package`).

## Further examples

Three case studies on the package website apply these tools to real
data. The first one, on the road distances between [European
cities](https://fabrice-rossi.github.io/blvim/articles/european-cities.html),
follows the steps of this vignette on a non-bipartite model. The second
one, with bipartite flows from the largest [French
cities](https://fabrice-rossi.github.io/blvim/articles/french-cities.html)
to the smallest ones, studies the effect of the production constraints.
The third one, on the archaeological sites of the [Khabur
Triangle](https://fabrice-rossi.github.io/blvim/articles/khabur.html),
explores models of hundreds of locations, with the greedy search
computed in parallel.
