# Getting started with blvim: retail centres in Île-de-France

``` r

library(blvim)
## we use ggplot2 for graphical representations
library(ggplot2)
```

This tutorial walks through a complete analysis with `blvim`, from the
preparation of the data to the interpretation of an equilibrium of the
Boltzmann–Lotka–Volterra (BLV) model. It follows the original motivation
of the model: given the residents of a region and the travel times
between its cities, where do retail centres develop, and which areas do
they serve?

The introduction of the package (`README`) presents the basic functions
on a toy example; this tutorial focuses on the practical choices of an
analysis: units and scale of the costs, starting points of the
algorithm, checks of the results and conversion factors. The theory of
the model is presented in
[`vignette("theory")`](https://fabrice-rossi.github.io/blvim/articles/theory.md)
and
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md),
and the systematic exploration of the parameter space in
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md).

## Data

We consider the 45 cities of Île-de-France (the Paris region) included
in the `french_cities` data set. In a retail interpretation of the
model, the flows are shopping trips:

- the production \\X_i\\ of city \\i\\ is the number of trips made by
  its residents during a given period, here one trip per resident: its
  population in thousands;
- the flow \\Y\_{ij}\\ is the number of trips from city \\i\\ to city
  \\j\\, and the incoming flow of city \\j\\ is the number of visits it
  receives;
- the attractiveness \\Z_j\\ of city \\j\\ measures the size of its
  retail activity, for instance its shopping floor space, which is
  sustained by the visits it receives;
- the cost \\c\_{ij}\\ is the travel time by car from \\i\\ to \\j\\,
  taken from the `french_cities_times` data set. The times are given in
  seconds and we convert them into minutes.

``` r

idf <- french_cities$region == 11
cities <- french_cities[idf, ]
times <- french_cities_times[idf, idf] / 60
rownames(times) <- cities$name
colnames(times) <- cities$name
trips <- cities$population / 1000
```

The region is dominated by Paris, whose population is larger than that
of the 44 other cities combined.

``` r

head(cities[c("name", "population")])
#>                    name population
#> 1                 Paris    2113705
#> 21          Saint-Denis     148907
#> 32 Boulogne-Billancourt     120205
#> 36            Montreuil     110758
#> 38           Argenteuil     107135
#> 43             Nanterre      98119
sum(cities$population[-1])
#> [1] 3187427
```

Each city is both an origin (its residents) and a destination (its
shops): the model is therefore *non-bipartite* (`bipartite = FALSE`).
The travel times are not symmetric, which is not a problem for the
model. A part of the trips of the residents of a city stay in the city,
at no cost, as the diagonal of `times` is zero.

The names and the positions of the cities are not used by the model, but
they are needed by most of the representations of the results. They can
be given at creation with the `origin_data` and `destination_data`
arguments, as here, or set afterwards with `origin_positions<-()`,
`destination_positions<-()` and the other replacement functions, on a
model or on a whole collection of models (see
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)).
For a non-bipartite model, both arguments must be identical. The
positions are the longitudes and latitudes of the town halls, whose
columns are renamed `longitude` and `latitude`: the axis titles of the
maps come from these names.

``` r

positions <- as.matrix(cities[c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
locations <- list(names = cities$name, positions = positions)
```

## The cost scale

The parameter \\\beta\\ multiplies the costs in the model: \\1/\beta\\
is a cost scale, here a duration in minutes. A change of the unit of the
costs must therefore be compensated by a change of \\\beta\\, and a
range of \\\beta\\ that works for one data set has no reason to work for
another. A simple way to calibrate it is to compute the mean travel time
of the static model with uniform attractivenesses,
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
for several cost scales. With
[`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md)
and
[`costs()`](https://fabrice-rossi.github.io/blvim/reference/costs.md),
this is a one-liner.

``` r

mean_time <- function(model) {
  sum(flows(model) * costs(model)) / sum(flows(model))
}
scales <- c(1, 2, 3, 4, 5, 6, 8, 10, 15)
static_times <- sapply(scales, function(scale) {
  mean_time(static_blvim(times, trips, 1.2, 1 / scale,
    Z = rep(1, nrow(cities)), bipartite = FALSE
  ))
})
```

``` r

median_time <- median(times[upper.tri(times)])
ggplot(
  data.frame(scale = scales, mean_time = static_times),
  aes(scale, mean_time)
) +
  geom_line() +
  geom_point() +
  geom_hline(yintercept = median_time, linetype = "dashed") +
  labs(x = "cost scale (minutes)", y = "mean travel time (minutes)")
```

![Mean travel time of the static model, in minutes, as a function of the
cost scale, from 1 to 15 minutes. The curve starts at zero, rises slowly
up to a scale of 3 minutes, then almost linearly up to 13 minutes at a
scale of 8 minutes, and flattens towards 20 minutes at a scale of 15
minutes. A dashed horizontal line shows the median travel time between
two cities, 28 minutes.](tutorial_files/figure-html/cost_scale-1.png)

With a scale of one minute, the residents shop almost exclusively in
their own city. With a scale of 15 minutes, the mean trip lasts 20
minutes, getting closer to the median travel time between two cities of
the region (28 minutes, dashed line): the cost matters less and less.
The interesting cost scales are in between.

## A first equilibrium

The BLV model lets the attractivenesses adapt to the visits they
attract: at equilibrium, the incoming flow of each city, the number of
visits it receives, is its attractiveness multiplied by a conversion
factor, equal to one by default (see below).
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
computes such an equilibrium. We use \\\alpha = 1.2\\, a moderate return
to scale, and a cost scale of 4 minutes.

``` r

model <- blvim(times, trips, 1.2, 1 / 4,
  bipartite = FALSE,
  origin_data = locations, destination_data = locations
)
model
#> Spatial interaction model with 45 origin locations and 45 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.2 and inverse cost scale (beta) =
#> 0.25
#> ℹ The BLV model converged after 195 iterations.
```

Without initial attractivenesses,
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
starts from the productions of the cities (\\Z_j = X_j\\ in the
non-bipartite case): each city starts with as many visits as its
residents make trips, a natural guess. Before looking at the result, we
check that the algorithm converged.

``` r

sim_converged(model)
#> [1] TRUE
sim_diagnostic(model)
#> BLV model obtained with the "gradient" algorithm.
#> ℹ The algorithm converged after 195 iterations:
#> • Number of potential evaluations: 260.
#> • Duality gap: 0.004535561.
#> • Return status: "converged".
```

The duality gap measures how far the attractivenesses are from an
equilibrium (see
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)).

## Several starting points

The equilibria of the BLV model are the local maxima of a potential
function, and there are in general many of them: the result depends on
the starting point of the algorithm.
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
generates several starting points,
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
runs the algorithm from each of them and keeps the result with the
largest potential. Here, we use 50 points sampled by the default
generator.

``` r

set.seed(10)
random_model <- blvim(times, trips, 1.2, 1 / 4,
  Z = blvim_initialise(n = 50),
  bipartite = FALSE,
  origin_data = locations, destination_data = locations
)
summary(sim_logs(random_model))
#> 
#> ── Summary of 50 runs of blvim ──
#> 
#> • 50 of 50 runs converged.
#> • Status: converged (50).
#> • Iterations: median 2, range [2, 241].
#> • Evaluations: median 2, range [2, 318].
#> • Largest duality gap of the converged runs: 0.005283.
#> 
#> ── Final configurations 
#> 4 distinct configurations. The best one (potential 26387.05, 20 active
#> destinations) was reached by 1 of 50 runs.
#> The second best potential is 26036.58 (difference 350.5).
#>  configuration potential n_active runs share converged
#>              1   26387.0       20    1  0.02         1
#>              2   26036.6       12    1  0.02         1
#>              3   25695.2       10    1  0.02         1
#>              4   22939.2        1   47  0.94        47
#> ! The best configuration was reached by a single run: more starting
#> points might find a better one.
```

The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of the logs shows the final potentials of the runs in decreasing
order: each plateau is a final configuration, and its width is the
number of runs that reach it.

``` r

autoplot(sim_logs(random_model))
```

![Staircase plot of the final potentials of the 50 runs, by decreasing
value. The first three runs reach three distinct configurations with
potentials between about 25700 and 26400, and all the other runs reach
the same configuration, with a potential of about
22900.](tutorial_files/figure-html/random_runs-1.png)

Most of the random starting points end in the configuration where Paris
attracts all the trips of the region (a single active destination). The
best random run reaches a potential of 26387.0, lower than the one
obtained from the productions of the cities (26619.2). A good starting
point based on the data can therefore be more useful than many random
ones.

Both can be combined with a custom generator, a function of the
`context` of the model (see
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)).
The following one adds the productions of the cities to the points
sampled by the default generator (the centre of the simplex and `n - 1`
random points).

``` r

with_production <- function(context, ...) {
  random <- blvim_simplex_initialise(context, ...)$Z
  rbind(context$X / context$kappa, random)
}
set.seed(10)
model <- blvim(times, trips, 1.2, 1 / 4,
  Z = blvim_initialise(with_production, n = 49),
  bipartite = FALSE, keep_runs = TRUE,
  origin_data = locations, destination_data = locations
)
logs <- sim_logs(model)
logs$configuration[1:10]
#>  [1] 1 5 5 5 5 5 5 5 5 3
which(logs$selected)
#> [1] 1
```

The first run, started from the productions, is selected. With
`keep_runs = TRUE`, the models of all the runs are kept and the best
model of each distinct final configuration is available with
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
(and
[`sim_df_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_df_runs.md)),
which shows the variety of the solutions.

``` r

configurations <- sim_df_runs(model, unique = TRUE)
configurations[c("configuration", "potential", "n_active", "n_runs")]
#>   configuration potential n_active n_runs
#> 1             1  26619.19       21      1
#> 2             2  26036.58       12      1
#> 3             3  25695.16       10      1
#> 4             4  24933.97        5      1
#> 5             5  22939.17        1     46
```

## Reading the equilibrium

The attractivenesses at equilibrium show which cities host retail
centres.

``` r

Z <- attractiveness(model)
active <- Z > 1e-6 * sum(Z)
round(sort(Z[active], decreasing = TRUE))
#>                 Paris                Drancy    Asnières-sur-Seine 
#>                  2533                   656                   595 
#>  Boulogne-Billancourt           Saint-Denis       Vitry-sur-Seine 
#>                   161                   154                   139 
#>              Nanterre                Antony            Versailles 
#>                   119                   108                    85 
#>            Argenteuil               Créteil             Montreuil 
#>                    79                    78                    78 
#>    Évry-Courcouronnes                 Cergy   Champigny-sur-Marne 
#>                    72                    68                    61 
#> Saint-Maur-des-Fossés        Noisy-le-Grand                 Meaux 
#>                    61                    59                    56 
#>      Corbeil-Essonnes               Chelles       Rueil-Malmaison 
#>                    48                    47                    45
```

Only 21 of the 45 cities keep a positive attractiveness. As the
conversion factors are all equal to one (see below), the attractiveness
of a city equals its incoming flow at equilibrium: Paris attracts 48% of
the trips of the region, more than its share of the residents of the
region (40%). The other centres are spread across the suburbs. The map
below shows the flows between the cities (lines, flows smaller than 1
are not shown) and the incoming flows of the destinations (discs), with
the names of the active destinations.

``` r

autoplot(model,
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
  cut_off = 1
) +
  coord_sf(crs = "epsg:4326")
```

![A map of the cities of Île-de-France, with discs proportional to the
incoming flows of the active destinations, labelled by their names, and
lines showing the flows between the cities. Paris, in the centre, has by
far the largest disc. Drancy and Asnières-sur-Seine, north-east and
north-west of Paris, have the next largest discs and receive the largest
flows from their neighbours. Smaller centres are spread around Paris, up
to Cergy, Meaux and Évry-Courcouronnes on the outskirts of the
region.](tutorial_files/figure-html/idf_map-1.png)

Paris receives visitors from most cities: 39 of the 44 other cities send
it more than 1% of their trips. But where do the residents of each city
shop *mainly*? Central place theory answers with the nodal structure of
Nystuen and Dacey.
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)
finds the dominant cities, i.e. the cities that receive more than the
city to which they send their largest flow. In this model, they are
exactly the cities with a positive attractiveness.

``` r

setequal(names(terminals(model)), names(which(active)))
#> [1] TRUE
```

[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
gives the nodal flows, i.e. the largest flow of each other city. Here,
each of them goes directly to a retail centre, so they define the
catchment areas of the centres.

``` r

nodal <- nd_graph(model)
all(nodal$to %in% terminals(model))
#> [1] TRUE
catchments <- split(cities$name[nodal$from], cities$name[nodal$to])
lengths(catchments)
#>               Antony   Asnières-sur-Seine Boulogne-Billancourt 
#>                    1                    9                    1 
#>               Drancy                Paris 
#>                    9                    4
```

[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
represents the nodal flows with `flows = "nodal"`. Combined with the
attractivenesses, this gives a map of the catchment areas, which stand
out when the arrows are coloured by their destination. The argument
`flow_colour_by` colours the arrows by a value of the flows, evaluated
in the columns of the individual flows (those of
`fortify(model, with_positions = TRUE, with_names = TRUE)`), here the
name of their destination, `destination_name`.

``` r

autoplot(model, "nodal",
  with_positions = TRUE, show_attractiveness = TRUE, with_names = TRUE,
  flow_colour_by = destination_name
) +
  coord_sf(crs = "epsg:4326") +
  labs(colour = "centre")
```

![A map of the retail centres of Île-de-France, shown as discs whose
size grows with their attractiveness and labelled by their names, with
lines linking each other city to the centre where its residents mainly
shop, the line width growing with the flow and its colour giving the
centre, with a legend of the five centres. Drancy and
Asnières-sur-Seine, north-east and north-west of Paris, are linked to
about ten cities each, Paris to a few of its neighbours,
Boulogne-Billancourt and Antony to one city each, and the other centres
to no other city.](tutorial_files/figure-html/idf_nodal-1.png)

Paris is the main destination of only a few of its neighbours: the
residents of most cities shop mainly in a closer suburban centre, and
partly in Paris. The other 16 centres are the main destination of no
other city: more than half of their incoming flow comes from their own
residents.

Do the catchment areas follow the administrative borders? The cities
belong to the 8 departments of Île-de-France, given in `french_cities`.
We attach them to the model as a variable of the locations (for a
non-bipartite model, `destination_variables<-()` sets the variables of
the origins too). The disks are then coloured by the department of their
city with `disk_colour_by = department`, evaluated in the variables of
the locations, and the arrows by whether they stay in the department of
their origin, with an expression of the prefixed variables of their two
ends, `origin_department == destination_department`.

``` r

destination_variables(model) <- data.frame(department = cities$department)
```

``` r

autoplot(model, "nodal",
  with_positions = TRUE, show_attractiveness = TRUE,
  disk_colour_by = department,
  flow_colour_by = origin_department == destination_department
) +
  scale_colour_manual(
    values = c("TRUE" = "grey50", "FALSE" = "darkred"),
    labels = c("TRUE" = "same department", "FALSE" = "other department")
  ) +
  coord_sf(crs = "epsg:4326") +
  labs(colour = "nodal flow")
```

![The map of the nodal flows with the disks of the attractivenesses
coloured by department, and the arrows in grey when they stay in the
department of their origin and in dark red when they cross a border. The
arrows to Drancy and Asnières-sur-Seine are mostly grey, but those from
Sarcelles and Fontenay-sous-Bois to Drancy, from Épinay-sur-Seine,
Saint-Ouen-sur-Seine and Sartrouville to Asnières-sur-Seine, from Massy
to Antony and all the arrows to Paris are dark
red.](tutorial_files/figure-html/idf_departments-1.png)

10 of the 24 nodal flows cross a department border: the catchment areas
of the two large suburban centres extend over the neighbouring
departments, and Paris, a department on its own, draws its nodal flows
only from the other departments.

Two summaries characterise the concentration of the retail activity: the
diversity of the destinations (see
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md),
the exponential of the entropy of the incoming flows, which ranges from
1 when a single destination attracts everything to the number of
destinations when the flows are evenly spread), and the mean travel
time.

``` r

diversity(model)
#> [1] 7.529913
mean_time(model)
#> [1] 4.731604
```

The concentration of the retail activity in a few centres makes the
trips longer than in the static model with uniform attractivenesses (3.5
minutes).

## Changing the parameters

[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
computes the equilibria for all the combinations of a set of values of
\\\alpha\\ and \\\beta\\. With `shared_start = TRUE`, the starting
points are generated once and shared by all the models.
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
turns the result into a data frame with one row per model, to which we
add our own statistics.

``` r

set.seed(10)
models <- grid_blvim(times, trips,
  alphas = c(1.1, 1.2, 1.3), betas = 1 / c(3, 4, 5, 6),
  Z = blvim_initialise(with_production, n = 49),
  bipartite = FALSE, shared_start = TRUE,
  origin_data = locations, destination_data = locations
)
models_df <- sim_df(models)
models_df$scale <- 1 / models_df$beta
models_df$active <- sapply(models, function(m) {
  sum(attractiveness(m) > 1e-6 * sum(attractiveness(m)))
})
models_df$paris_share <- sapply(models, function(m) {
  attractiveness(m)[1] / sum(attractiveness(m))
})
models_df$mean_time <- sapply(models, mean_time)
format(models_df[c(
  "alpha", "scale", "active", "diversity", "paris_share", "mean_time"
)], digits = 2)
#>    alpha scale active diversity paris_share mean_time
#> 1    1.1     3     37      14.6        0.42       1.6
#> 2    1.2     3     28      11.7        0.42       2.2
#> 3    1.3     3     28      11.3        0.43       2.3
#> 4    1.1     4     30      10.7        0.45       3.5
#> 5    1.2     4     21       7.5        0.48       4.7
#> 6    1.3     4      7       3.3        0.59       8.1
#> 7    1.1     5     14       5.0        0.54       7.1
#> 8    1.2     5      3       2.4        0.65      10.7
#> 9    1.3     5      1       1.0        1.00      15.6
#> 10   1.1     6      3       2.4        0.66      11.2
#> 11   1.2     6      1       1.0        1.00      15.6
#> 12   1.3     6      1       1.0        1.00      15.6
```

[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
shows the models side by side, one panel per row of the data frame, here
with the incoming flows of the destinations on the map.

``` r

grid_autoplot(models_df,
  paste0("alpha = ", alpha, ", scale = ", scale),
  flows = "destination", with_positions = TRUE
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![Twelve small maps of Île-de-France, one per pair of parameters, with
alpha equal to 1.1, 1.2 and 1.3 in rows and the cost scale equal to 3,
4, 5 and 6 minutes in columns. Each map shows the incoming flows of the
destinations as discs. With a cost scale of 3 minutes, many small
centres surround a large disc for Paris. The number of centres decreases
to the right and to the bottom, and the last maps show a single disc,
Paris, from a cost scale of 5 minutes with alpha equal to 1.3 and of 6
minutes with alpha equal to
1.2.](tutorial_files/figure-html/idf_grid-1.png)

Larger values of \\\alpha\\ and of the cost scale \\1/\beta\\
concentrate the retail activity: fewer centres, a larger share for Paris
and longer trips. Above a cost scale of about 5 minutes, the retail
structure collapses into a single centre, Paris, all the sooner as
\\\alpha\\ is large. Small changes of the parameters can therefore lead
to completely different equilibria;
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
shows how to explore these changes on larger grids, and
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
how to measure the stability of an equilibrium and its sensitivity to
the parameters.

## Conversion factors

So far, one unit of attractiveness was sustained by one visit in all the
cities. In practice, the number of visits needed to sustain the same
attractiveness varies between places: when the attractiveness is
interpreted as a shopping floor space, for instance, a unit of floor
space needs more visitors where it is more costly to run. The conversion
factors \\\kappa_j\\ of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
model this: at equilibrium, the incoming flow of city \\j\\ is
\\\kappa_j Z_j\\. Let us assume that a unit of attractiveness needs
twice as many visits in Paris as in the suburbs.

``` r

kappa <- ifelse(cities$name == "Paris", 2, 1)
set.seed(10)
paris_kappa <- blvim(times, trips, 1.2, 1 / 5,
  Z = blvim_initialise(with_production, n = 49), kappa = kappa,
  bipartite = FALSE,
  origin_data = locations, destination_data = locations
)
set.seed(10)
same_kappa <- blvim(times, trips, 1.2, 1 / 5,
  Z = blvim_initialise(with_production, n = 49),
  bipartite = FALSE,
  origin_data = locations, destination_data = locations
)
sim_conversion(paris_kappa)[1:3]
#> [1] 2 1 1
```

With a cost scale of 5 minutes, the conversion factor reduces the share
of the trips of the region that go to Paris, and leaves room for more
centres in the suburbs. We compare the incoming flows, as the
attractivenesses of the two models are no longer in the same unit for
Paris.

``` r

compare <- function(model) {
  flow <- destination_flow(model)
  c(
    paris_share = flow[[1]] / sum(flow),
    active = sum(flow > 1e-6 * sum(flow)),
    diversity = diversity(model)
  )
}
round(rbind(
  same_kappa = compare(same_kappa),
  paris_kappa = compare(paris_kappa)
), 2)
#>             paris_share active diversity
#> same_kappa         0.65      3      2.44
#> paris_kappa        0.46      9      4.66
```

The two models share their costs and locations, so they can be gathered
in a
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)
and compared on the same map with
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md).

``` r

kappa_df <- sim_df(sim_list(list(same_kappa, paris_kappa)))
kappa_df$paris <- factor(
  c("same conversion factor", "conversion factor 2 for Paris"),
  levels = c("same conversion factor", "conversion factor 2 for Paris")
)
grid_autoplot(kappa_df, paris,
  with_positions = TRUE, show_destination = TRUE, cut_off = 1
) +
  coord_sf(crs = "epsg:4326") +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![Two maps of Île-de-France with the flows between the cities and the
incoming flows of the destinations, for a cost scale of 5 minutes. On
the left, with the same conversion factor everywhere, almost all the
flows go to Paris and to two other centres north of Paris. On the right,
with a conversion factor of 2 for Paris, Paris has a smaller disc and
several suburban centres around it receive the flows of their
neighbours.](tutorial_files/figure-html/idf_kappa-1.png)

[`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md)
maps any value attached to the destinations. The difference of the
incoming flows of the two models shows in a single map the visitors that
the suburban centres take from Paris: the total number of trips is the
same in both models, so the gains balance the loss of Paris. The default
title of the size legend is the expression of the value, too long here:
[`labs()`](https://ggplot2.tidyverse.org/reference/labs.html) replaces
it, and the legends go below the map.

``` r

location_autoplot(paris_kappa,
  destination_flow(paris_kappa) - destination_flow(same_kappa),
  with_positions = TRUE, with_names = TRUE, cut_off = 1
) +
  coord_sf(crs = "epsg:4326") +
  theme(
    axis.text = element_blank(), axis.ticks = element_blank(),
    legend.position = "bottom"
  ) +
  labs(size = "change in visits")
```

![Map of Île-de-France with one disc per destination whose incoming flow
changes by more than 1 between the two models. Paris has the largest
disc, coloured as a loss. Eight suburban centres around it, the largest
being Vitry-sur-Seine and Boulogne-Billancourt, have smaller discs
coloured as gains. The legends of the sign and of the size of the change
in visits are below the
map.](tutorial_files/figure-html/idf_kappa_difference-1.png)

Note that the generator of starting points takes the conversion factors
into account: the default generator samples attractivenesses that
satisfy \\\sum_j \kappa_j Z_j = \sum_i X_i\\, and `with_production()`
divides the productions by the conversion factors.

## Where to go next

- [`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
  explores the parameter space systematically, with summaries,
  clustering and graphical representations of collections of models.
- [`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)
  explains the potential function and the gradient algorithms of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  and shows how to monitor their iterations with
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md).
- [`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
  analyses the stability of the equilibria and their sensitivity to
  \\\alpha\\ and \\\beta\\.
- [`vignette("theory")`](https://fabrice-rossi.github.io/blvim/articles/theory.md)
  presents the model of Harris and Wilson and its variants.
