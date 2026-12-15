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

## A real-world example: European cities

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

### Models

We fit a collection of SIMs with a wide range of values for both
parameters, with the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
as for the regular grid.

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
1.15.](grid_files/figure-html/euro_cities_iterations-1.png)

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

### Variability plot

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
flow close to one.](grid_files/figure-html/euro_cities_dest_var-1.png)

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
map.](grid_files/figure-html/euro_cities_dest_var_geo-1.png)

### Co-activation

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
models.](grid_files/figure-html/euro_cities_coactivation-1.png)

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

### Clustering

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
750).](grid_files/figure-html/euro_cities_df_cluster-1.png)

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
destination.](grid_files/figure-html/euro_cities_cluster_var_flow-1.png)

### Medoids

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
Brussels, from Calais, Cherbourg, Cologne, Hamburg, Hook of Holland and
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

## Computing large grids

The grids of this vignette are small enough to be computed sequentially.
Larger grids (more values of the parameters, more locations, more
starting points) can be computed in parallel with the
[future](https://future.futureverse.org/) framework: when the
`future.apply` package is installed,
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
(as well as the multiple starting points of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md))
spreads its calculations over the workers of the plan set with
[`future::plan()`](https://future.futureverse.org/reference/plan.html).
For instance, the grid of the European cities can be computed with four
local workers, with a progress bar:

``` r

future::plan(future::multisession, workers = 4)
set.seed(0)
euro_models <- grid_blvim(eurodist_mat,
  rep(1, 21),
  alphas = seq(1.05, 1.75, length.out = 30),
  betas = 1 / seq(50, 750, length.out = 30),
  bipartite = FALSE,
  iter_max = 4000,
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
  general preferable to many random starting points (see the European
  cities above);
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

A second case study, with bipartite flows from the largest French cities
to the smallest ones and the effect of the production constraints, is
available on the [package
website](https://fabrice-rossi.github.io/blvim/articles/french-cities.html).
A third one, on the archaeological sites of the [Khabur
Triangle](https://fabrice-rossi.github.io/blvim/articles/khabur.html),
explores models of hundreds of locations, with the greedy search
computed in parallel.
