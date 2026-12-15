# Case study: settlements of the Khabur Triangle

``` r

library(blvim)
library(ggplot2)
## the minimal theme of ggplot2 for all the figures
theme_set(theme_minimal())
```

This case study applies the model to the archaeological sites of the
Khabur Triangle (north-eastern Syria) during the Middle Bronze Age
(2000-1600 BC) and the Iron Age (1200-600 BC). With 259 and 276 sites,
the data sets are larger than the French cities of the other examples,
which makes the choice of the starting points of the calculations
decisive and their cost noticeable: this article shows how the greedy
search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
and parallel computation address both, before using the collections of
models to find the sites that the model singles out as centres.

The data were used by Davies et al. (2014) with a related model, whose
production follows the attractiveness and which is integrated over a
fixed horizon (see
[`?khabur_mba_sites`](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md)
for the reference). We use their data with the model of the package, at
its equilibria: the results are not those of the paper.

## Data

The sites are given with a rough estimate of their size, in hectares,
and the waterways of the region. Some sites have no name, and some names
are shared by distinct sites: we label them by their identifier. The
maps show the relief of the region as a shading, computed from the SRTM
elevation model (NASA, Terrain Tiles of the AWS Open Data registry) by
the script `khabur/relief.R` of the article, which stores it in
`khabur/relief.rds`.

``` r

site_labels <- function(sites) {
  label <- ifelse(is.na(sites$name), paste("site", sites$id), sites$name)
  shared <- duplicated(label) | duplicated(label, fromLast = TRUE)
  label[shared] <- paste0(label[shared], " (", sites$id[shared], ")")
  label
}
khabur_mba_sites$label <- site_labels(khabur_mba_sites)
khabur_ia_sites$label <- site_labels(khabur_ia_sites)
mba_data <- location_data(khabur_mba_sites,
  names = label, positions = c(longitude, latitude), variables = size
)
ia_data <- location_data(khabur_ia_sites,
  names = label, positions = c(longitude, latitude), variables = size
)
rivers <- geom_path(
  data = khabur_rivers, aes(longitude, latitude, group = part),
  colour = "steelblue", linewidth = 0.3, inherit.aes = FALSE
)
## the shading of the relief, from 0 (dark) to 255 (light), lightened
## towards white so that the points and the names stay readable
relief_data <- readRDS("khabur/relief.rds")
relief <- with(relief_data, annotation_raster(
  as.raster(1 - 0.5 * (1 - shading / 255)),
  xmin = extent[["xmin"]], xmax = extent[["xmax"]],
  ymin = extent[["ymin"]], ymax = extent[["ymax"]],
  interpolate = TRUE
))
```

``` r

all_sites <- rbind(
  data.frame(khabur_mba_sites, period = "Middle Bronze Age"),
  data.frame(khabur_ia_sites, period = "Iron Age")
)
all_sites$period <- factor(all_sites$period,
  levels = c("Middle Bronze Age", "Iron Age")
)
ggplot(all_sites, aes(longitude, latitude)) +
  relief +
  rivers +
  geom_point(aes(size = size), alpha = 0.6) +
  facet_wrap(vars(period), ncol = 1) +
  scale_size_area(max_size = 6) +
  ## the extent of the relief: the rivers go further south
  coord_quickmap(
    xlim = relief_data$extent[c("xmin", "xmax")],
    ylim = relief_data$extent[c("ymin", "ymax")],
    expand = FALSE
  ) +
  labs(size = "size (ha)")
```

![Two maps of the sites of the Khabur Triangle, one above the other, for
the Middle Bronze Age and the Iron Age, as points whose size gives the
estimated size of the site, over the shaded relief and the rivers drawn
in blue. The sites cover the whole region, with a few large sites (up to
90 hectares in the Middle Bronze Age) and many small
ones.](khabur_files/figure-html/sites_map-1.png)

## Costs and interaction range

The travel costs between the sites (`khabur_mba_costs` and
`khabur_ia_costs`) account for the terrain; we convert them to walking
hours. Without population data, every site produces the same number of
trips (\\X_i = 1\\): the attractiveness of a site comes only from its
position in the network of sites.

``` r

mba_costs <- khabur_mba_costs / 3600
ia_costs <- khabur_ia_costs / 3600
mba_prod <- rep(1, nrow(mba_costs))
ia_prod <- rep(1, nrow(ia_costs))
```

The mean cost between two sites of the Middle Bronze Age is 9.5 hours,
while the nearest neighbour of a site is at 28 minutes (median). The
interaction range \\1/\beta\\ is therefore best chosen from what it
means for the trips.
[`calibrate_beta()`](https://fabrice-rossi.github.io/blvim/reference/calibrate_beta.md)
gives the values of \\\beta\\ at which the trips of the model with equal
attractivenesses have a given mean cost, or a given share of trips that
stay in their site:

``` r

## ranges (in hours) of trips of 1, 2 and 4 hours on average
1 / calibrate_beta(mba_costs, mba_prod, mean_cost = c(1, 2, 4))
#> [1] 0.7454374 1.3365804 2.9337171
## ranges at which half or 90 % of the trips stay in their site
1 / calibrate_beta(mba_costs, mba_prod, local_share = c(0.5, 0.9))
#> [1] 0.4319497 0.1316405
```

We explore ranges from a quarter of an hour, where most trips stay in
their site or go to a close neighbour, to eight hours, beyond a day’s
walk to and from a site, with values of \\\alpha\\ from 1.1 to 1.8: for
\\\alpha \le 1\\ (no increasing returns to scale) the model has a single
maximum, in which all the sites keep some attractiveness.

``` r

alphas <- seq(1.1, 1.8, by = 0.1)
ranges <- exp(seq(log(0.25), log(8), length.out = 10))
betas <- 1 / ranges
round(ranges, 2)
#>  [1] 0.25 0.37 0.54 0.79 1.17 1.71 2.52 3.70 5.44 8.00
```

## Greedy search and parallel computation

For each pair of parameters, the model has many local maxima of its
potential, and the equilibrium is the best maximum that can be found.
The greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
follows the values of \\\beta\\ for each value of \\\alpha\\, moves the
active sites (killing, reactivating, swapping), and restarts each model
from the maxima of its neighbours on the grid. On these grids, it is the
costly part of the calculation, and it can run in parallel: with a
parallel plan of the future package, the values of \\\alpha\\ are
searched in parallel, then the restarts from the neighbours are
sequential.

``` r

future::plan(future::multisession, workers = 8)
set.seed(0)
mba_models <- grid_blvim(mba_costs, mba_prod, alphas, betas,
  bipartite = FALSE, search = "greedy",
  origin_data = mba_data, destination_data = mba_data
)
set.seed(0)
ia_models <- grid_blvim(ia_costs, ia_prod, alphas, betas,
  bipartite = FALSE, search = "greedy",
  origin_data = ia_data, destination_data = ia_data
)
future::plan(future::sequential)
```

With 8 workers, the searches took 3.7 minutes for the Middle Bronze Age
and 3.3 minutes for the Iron Age, against 10.3 and 10.3 minutes without
parallel plan, with the same maxima. The gain is bounded by the number
of values of \\\alpha\\, one task each, and by the sequential restarts:
more workers than values of \\\alpha\\ are useless. The random numbers
of the search are drawn from streams created before the parallel
calculation, so that the results do not depend on the plan. For larger
grids, the same code runs on the nodes of a computing cluster with a
plan of the future.batchtools package.

To build this article quickly, the searches were run by the script
`khabur/compute.R`, which saves only the parameters and the
attractivenesses of the maxima. As in the French cities article, we
rebuild the models with
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
each from its stored maximum, with a starting point generator (see
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md))
that returns the maximum of the model of its context.

``` r

## the stored maximum of the model of the context
stored_maximum <- function(context, grid) {
  k <- which(
    abs(grid$parameters$alpha - context$alpha) < 1e-12 &
      abs(grid$parameters$beta - context$beta) < 1e-12
  )
  grid$Z[k, ]
}
rebuild_models <- function(costs, X, data, grid) {
  models <- grid_blvim(costs, X, alphas, betas,
    bipartite = FALSE,
    Z = blvim_initialise(stored_maximum, grid = grid),
    origin_data = data, destination_data = data
  )
  ## the rebuilt models are the stored maxima
  stopifnot(
    isTRUE(all.equal(grid_sim_potential(models), grid$potential)),
    rowSums(grid_sim_active(models)) == grid$n_active
  )
  models
}
mba_models <- rebuild_models(mba_costs, mba_prod, mba_data, maxima$grids$mba)
ia_models <- rebuild_models(ia_costs, ia_prod, ia_data, maxima$grids$ia)
mba_df <- sim_df(mba_models)
ia_df <- sim_df(ia_models)
```

The number of active sites decreases quickly with the range: from
hundreds of small centres when the trips are short, to a single centre
for the longest ranges.

``` r

mba_df$active_sites <- rowSums(grid_sim_active(mba_models))
autoplot(mba_df, active_sites) +
  scale_x_log10() +
  scale_fill_viridis_c(trans = "log10") +
  labs(x = "range (hours)", fill = "active\nsites")
```

![Heat map of the number of active sites of the Middle Bronze Age
models, with the range (1 / beta, in hours) on the horizontal axis and
alpha on the vertical axis. The number is large for the shortest ranges
and decreases to one active site for ranges of several hours, faster for
larger values of alpha.](khabur_files/figure-html/active_sites-1.png)

## The starting point matters

When \\\alpha \> 1\\, the maximum reached by an ascent depends on its
starting point. We compare the greedy search with two single starts:
equal attractivenesses (the default of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)),
and the observed sizes of the sites, a natural choice for archaeological
data.

``` r

mba_balanced <- grid_blvim(mba_costs, mba_prod, alphas, betas,
  bipartite = FALSE
)
mba_sizes <- grid_blvim(mba_costs, mba_prod, alphas, betas,
  bipartite = FALSE, Z = khabur_mba_sites$size
)
ia_balanced <- grid_blvim(ia_costs, ia_prod, alphas, betas, bipartite = FALSE)
ia_sizes <- grid_blvim(ia_costs, ia_prod, alphas, betas,
  bipartite = FALSE, Z = khabur_ia_sites$size
)
```

For each model, we compute the relative gap between the potential of the
single start and the potential of the greedy search (a positive gap is a
lower potential) and the difference in the number of active sites.

``` r

start_gaps <- function(single, greedy, start, period) {
  reference <- grid_sim_potential(greedy)
  data.frame(
    alpha = vapply(single, return_to_scale, numeric(1)),
    range = 1 / vapply(single, inverse_cost, numeric(1)),
    gap = (reference - grid_sim_potential(single)) / pmax(1, abs(reference)),
    extra_sites = rowSums(grid_sim_active(single)) -
      rowSums(grid_sim_active(greedy)),
    start = start,
    period = period
  )
}
gaps <- rbind(
  start_gaps(mba_balanced, mba_models, "equal", "Middle Bronze Age"),
  start_gaps(mba_sizes, mba_models, "sizes", "Middle Bronze Age"),
  start_gaps(ia_balanced, ia_models, "equal", "Iron Age"),
  start_gaps(ia_sizes, ia_models, "sizes", "Iron Age")
)
gaps$period <- factor(gaps$period,
  levels = c("Middle Bronze Age", "Iron Age")
)
gaps$class <- cut(gaps$gap,
  breaks = c(-Inf, -1e-9, 1e-9, 0.01, 0.1, Inf),
  labels = c("better", "same", "below 1 %", "1 to 10 %", "above 10 %")
)
table(gaps$class, gaps$start, gaps$period)
#> , ,  = Middle Bronze Age
#> 
#>             
#>              equal sizes
#>   better         1     0
#>   same           3     0
#>   below 1 %     29     8
#>   1 to 10 %     35    47
#>   above 10 %    12    25
#> 
#> , ,  = Iron Age
#> 
#>             
#>              equal sizes
#>   better         0     0
#>   same           0     0
#>   below 1 %     30    10
#>   1 to 10 %     38    47
#>   above 10 %    12    23
```

``` r

ggplot(gaps, aes(factor(round(range, 2)), factor(alpha), fill = class)) +
  geom_tile() +
  facet_grid(rows = vars(period), cols = vars(start)) +
  scale_fill_viridis_d(drop = FALSE) +
  labs(x = "range (hours)", y = "alpha", fill = "relative gap") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))
```

![Four heat maps, for the two periods (rows) and the two single starts
(columns), of the class of the relative gap between the potential of the
single start and the potential of the greedy search, with the range on
the horizontal axis and alpha on the vertical axis. The single starts
almost never reach the maximum of the greedy search: the gap is below 1
percent for the longest ranges, and between 1 and 10 percent or above
for the shorter ones.](khabur_files/figure-html/start_gap_maps-1.png)

``` r

ggplot(gaps, aes(factor(round(range, 2)), factor(alpha), fill = extra_sites)) +
  geom_tile() +
  facet_grid(rows = vars(period), cols = vars(start)) +
  scale_fill_gradient2() +
  labs(x = "range (hours)", y = "alpha", fill = "extra\nactive\nsites") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))
```

![Four heat maps, for the two periods and the two single starts, of the
difference between the number of active sites of the single start and of
the greedy search, with the range on the horizontal axis and alpha on
the vertical axis.](khabur_files/figure-html/start_site_maps-1.png)

The single starts almost never reach the maximum of the greedy search:
in the Middle Bronze Age, the equal start finds a slightly better
maximum in one model (the greedy search is a heuristic) and the same one
in three models of the longest ranges; in all the others its potential
is lower, by more than 10 % in about one model in seven. The start from
the observed sizes is even further from the best maxima: the
configuration of the large sites is not close to an equilibrium of the
model. The numbers of active sites differ too: the equal start keeps too
many centres for the shortest ranges and too few for the intermediate
ones, while the start from the sizes ends in general with too few,
except for the shortest range. Conclusions drawn from single starts,
such as the number of centres, depend on the starting point more than on
the parameters.

Random starting points do not help much at this size: with 100 random
starting points per model (computed by `khabur/compute.R`), the
potential is lower than with the greedy search for 61 of the 80 models
of the Middle Bronze Age and 61 of the Iron Age. It is higher for 1 and
2 models: the greedy search is not guaranteed to find the global maximum
either.

## Centres over a plausible region

The parameters are not known: we consider the models whose range is
between one and four hours of walking, and whose \\\alpha\\ is between
1.2 and 1.6, as a plausible region, and study the variability of the
models over it with the representations of collections of
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md).

``` r

plausible <- function(models_df) {
  range <- 1 / models_df$beta
  keep <- range >= 1 & range <= 4 &
    models_df$alpha >= 1.2 - 1e-9 & models_df$alpha <= 1.6 + 1e-9
  sim_column(models_df[keep, ])
}
mba_plausible <- plausible(mba_df)
ia_plausible <- plausible(ia_df)
length(mba_plausible)
#> [1] 20
```

The activity map gives the share of the models in which each site is
active. No site is a centre in all the plausible models: the centres
change with the parameters, in the Middle Bronze Age even more than in
the Iron Age, where Tell Hamoukar, in the east, is active in about two
thirds of them.

``` r

autoplot(mba_plausible, "activity",
  with_positions = TRUE, with_names = TRUE,
  background = list(relief, rivers)
) +
  coord_quickmap() +
  labs(title = "Middle Bronze Age")
```

![Map of the share of the plausible Middle Bronze Age models in which
each site is active, over the shaded relief and the
rivers.](khabur_files/figure-html/activity_mba-1.png)

``` r

autoplot(ia_plausible, "activity",
  with_positions = TRUE, with_names = TRUE,
  background = list(relief, rivers)
) +
  coord_quickmap() +
  labs(title = "Iron Age")
```

![Map of the share of the plausible Iron Age models in which each site
is active, over the shaded relief and the
rivers.](khabur_files/figure-html/activity_ia-1.png)

The co-activation heatmap shows which centres compete: two sites active
in alternation (red) share the same catchment, while two sites active
together (blue) are distinct centres. For instance, in the Iron Age,
al-Saudiya is only active in models where Tell Hamoukar, 36 minutes
away, is not; four sites spread over the region (Tell Doukri, Tell Oum
Ourhafa, site 125 and al-Andalus) are active together, at a range of
1.17 hours: the first three in exactly the same models (alpha from 1.2
to 1.5), al-Andalus in one more (alpha = 1.6). With only 20 models, a
site active in a single model would be kept by the default threshold (5
% of the models): we keep the sites active, and inactive, in at least 20
% of the models (`coactivation_min_variation`).

``` r

autoplot(mba_plausible, "coactivation",
  with_names = TRUE, coactivation_min_variation = 0.2
) +
  labs(title = "Middle Bronze Age")
```

![Heatmap of the correlations of the activity of the sites of the Middle
Bronze Age whose activity varies over the plausible
models.](khabur_files/figure-html/coactivation_mba-1.png)

``` r

autoplot(ia_plausible, "coactivation",
  with_names = TRUE, coactivation_min_variation = 0.2
) +
  labs(title = "Iron Age")
```

![Heatmap of the correlations of the activity of the sites of the Iron
Age whose activity varies over the plausible
models.](khabur_files/figure-html/coactivation_ia-1.png)

With hundreds of sites, each sending its trips to several centres, the
maps of the flows of a collection (`flows = "presence"` or the quantiles
of the flows) are too dense to be read: the activity and the
co-activation of the sites summarise them.

## Centres and observed sizes

The model singles out sites by their position only. We compare the share
of the plausible models in which each site is active with its observed
size.

``` r

size_comparison <- function(plausible_models, sites) {
  activity <- colMeans(grid_sim_active(plausible_models))
  largest <- order(sites$size, decreasing = TRUE)[1:10]
  list(
    correlation = cor(activity, sites$size, method = "spearman"),
    largest = data.frame(
      site = sites$label[largest],
      size = sites$size[largest],
      activity = round(activity[largest], 2)
    ),
    centres = data.frame(
      site = sites$label[activity > 0],
      size = sites$size[activity > 0],
      activity = round(activity[activity > 0], 2)
    )
  )
}
mba_comparison <- size_comparison(mba_plausible, khabur_mba_sites)
ia_comparison <- size_comparison(ia_plausible, khabur_ia_sites)
mba_comparison$correlation
#> [1] -0.06772281
mba_comparison$largest
#>                                    site size activity
#> Tell Leilan                 Tell Leilan   90        0
#> Tell Farfara               Tell Farfara   80        0
#> Tell Brak                     Tell Brak   45        0
#> Tell Muhammed Diyab Tell Muhammed Diyab   35        0
#> Tell Muzan                   Tell Muzan   35        0
#> al-Andalus                   al-Andalus   30        0
#> Dumdum                           Dumdum   27        0
#> Hansa                             Hansa   25        0
#> Tell Hamidiyah           Tell Hamidiyah   24        0
#> Hameid                           Hameid   23        0
mba_comparison$centres[order(-mba_comparison$centres$activity), ]
#>                                      site size activity
#> Smihan Gharbi               Smihan Gharbi  0.7     0.45
#> Tell Jamil                     Tell Jamil  3.0     0.35
#> Tell al-Sara                 Tell al-Sara  1.0     0.35
#> Tell al-Fakhkhariyah Tell al-Fakhkhariyah 18.0     0.35
#> Tell Ghazal Foqani     Tell Ghazal Foqani  1.5     0.35
#> Kulurah                           Kulurah  2.0     0.30
#> Qirri                               Qirri  0.5     0.25
#> Diab                                 Diab  1.0     0.25
#> Hamara                             Hamara  1.6     0.25
#> Tell Jamous                   Tell Jamous  0.4     0.20
#> Tell Baarair Kebir     Tell Baarair Kebir  0.3     0.20
#> Tell Moujarjaa             Tell Moujarjaa  0.5     0.20
#> Ouliyé                             Ouliyé  3.0     0.20
#> Uraymish                         Uraymish  0.9     0.20
#> Sharmouk                         Sharmouk  6.0     0.20
#> Koubeiba                         Koubeiba  2.6     0.20
#> Tell Hallaq                   Tell Hallaq  2.3     0.10
#> Tell Hanoua                   Tell Hanoua  4.0     0.10
#> Tell Rhazal Tahtani   Tell Rhazal Tahtani  1.0     0.10
#> Sultan et-Tellul         Sultan et-Tellul  7.5     0.10
#> Tell Abu Bakr               Tell Abu Bakr  2.5     0.10
#> Tell Jhach                     Tell Jhach  0.5     0.05
#> Tell Doukri 2               Tell Doukri 2  1.0     0.05
#> 'Arida Fawqani             'Arida Fawqani  1.2     0.05
#> Kharab al-'Id               Kharab al-'Id  3.0     0.05
#> Qabbaniyat Awda           Qabbaniyat Awda  4.0     0.05
#> Rad Shaqrah                   Rad Shaqrah  1.0     0.05
ia_comparison$correlation
#> [1] -0.0009226588
ia_comparison$largest
#>                              site size activity
#> Tell Hamidiya       Tell Hamidiya 24.0        0
#> Tell al 'ID           Tell al 'ID 19.0        0
#> Tell Badan             Tell Badan 17.5        0
#> Tell Effendi         Tell Effendi 17.0        0
#> Tell Halaf             Tell Halaf 14.0        0
#> Tell Beydar           Tell Beydar 12.0        0
#> Tell Barri             Tell Barri  9.0        0
#> Khirbat al-Shiha Khirbat al-Shiha  7.5        0
#> Tell Tamr               Tell Tamr  7.3        0
#> Tell Arbid             Tell Arbid  7.0        0
ia_comparison$centres[order(-ia_comparison$centres$activity), ]
#>                                      site size activity
#> Tell Hamoukar               Tell Hamoukar  3.1     0.65
#> Tell Kourdiss               Tell Kourdiss  2.0     0.35
#> Rehaya                             Rehaya  5.0     0.35
#> Tell al-Fakhkhariyah Tell al-Fakhkhariyah  3.0     0.30
#> Siha Kabira                   Siha Kabira  5.0     0.30
#> al-Andalus                     al-Andalus  6.0     0.25
#> Tell Doukri                   Tell Doukri  0.3     0.20
#> Tell Rashid                   Tell Rashid  0.6     0.20
#> Tell Oum Ourhafa         Tell Oum Ourhafa  1.5     0.20
#> site 125                         site 125  0.8     0.20
#> Tell Baarair Kebir     Tell Baarair Kebir  0.6     0.15
#> Tell Hassek                   Tell Hassek  6.2     0.15
#> site 56                           site 56  0.8     0.15
#> al-Saudiya                     al-Saudiya  3.1     0.15
#> site 145                         site 145  1.5     0.15
#> site 154                         site 154  2.4     0.15
#> Tell Qattiné (2)         Tell Qattiné (2)  5.0     0.10
#> Tell Aaradé                   Tell Aaradé  1.0     0.10
#> Ain el Qerd                   Ain el Qerd  2.4     0.10
#> site 65                           site 65  0.4     0.10
#> Tell Jamous                   Tell Jamous  0.4     0.05
#> site 155                         site 155  0.8     0.05
#> site 157                         site 157  1.0     0.05
#> site 158                         site 158  1.5     0.05
#> Bazouna Kabira             Bazouna Kabira  5.0     0.05
```

None of the ten largest sites of either period is ever a centre of the
plausible models, and the rank correlation between the activity of the
sites and their size is close to zero (-0.07 for the Middle Bronze Age
and 0 for the Iron Age). With the same production for all the sites and
costs that account only for the terrain, the centrality of a site in the
network of sites does not explain its size: the model gives the centres
that the geography alone would favour, a reference against which the
observed hierarchy can be compared, rather than a reconstruction of it.
Productions estimated from the sizes would make the comparison circular;
costs that account for the crossing of rivers, or for the time spent at
a site, are possible refinements: Davies et al. (2014) add a cost for
each river crossed, counted with the waterways of `khabur_rivers`.

## Reference

Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and Radner,
K. (2014). Application of an entropy maximizing and dynamics model for
understanding settlement structure: the Khabur Triangle in the Middle
Bronze and Iron Ages. *Journal of Archaeological Science* 43, 141-154.
<https://doi.org/10.1016/j.jas.2013.12.014>
