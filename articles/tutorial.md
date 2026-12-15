# Getting started with blvim: retail centres in Île-de-France

``` r

library(blvim)
## we use ggplot2 for graphical representations
library(ggplot2)
## the minimal theme of ggplot2 for all the figures
theme_set(theme_minimal())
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
For a non-bipartite model, both arguments must be identical.
[`location_data()`](https://fabrice-rossi.github.io/blvim/reference/location_data.md)
builds them from the columns of a data frame with one row per location
(or from an `sf` object of points). The positions are the longitudes and
latitudes of the town halls, whose columns are renamed `longitude` and
`latitude` in the selection: the axis titles of the maps come from these
names.

``` r

locations <- location_data(cities,
  names = name,
  positions = c(longitude = th_longitude, latitude = th_latitude)
)
```

## The cost scale

The parameter \\\beta\\ multiplies the costs in the model: \\1/\beta\\
is a cost scale, here a duration in minutes. A change of the unit of the
costs must therefore be compensated by a change of \\\beta\\, and a
range of \\\beta\\ that works for one data set has no reason to work for
another. A simple way to calibrate it is to compute the mean travel time
of the static model with uniform attractivenesses,
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
for several cost scales, with
[`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md),
the mean cost of the trips of a model.

``` r

scales <- c(1, 2, 3, 4, 5, 6, 8, 10, 15)
static_times <- sapply(scales, function(scale) {
  mean_cost(static_blvim(times, trips, 1.2, 1 / scale,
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

[`calibrate_beta()`](https://fabrice-rossi.github.io/blvim/reference/calibrate_beta.md)
inverts these relations: it gives the values of \\\beta\\ at which the
static model with uniform attractivenesses reaches a target mean cost,
or a target share of *local trips*, the trips that stay in their city
(more generally, the trips to the cheapest destination of their origin).

``` r

local_shares <- c(0.95, 0.75, 0.5, 0.25)
data.frame(
  local_share = local_shares,
  scale = 1 / calibrate_beta(times, trips, local_share = local_shares)
)
#>   local_share    scale
#> 1        0.95 2.062491
#> 2        0.75 3.819760
#> 3        0.50 5.590266
#> 4        0.25 8.692214
1 / calibrate_beta(times, trips, mean_cost = 10)
#> [1] 6.435929
```

Below a scale of about two minutes, almost all the trips stay in their
city and the model has nearly no exchange to work with. Between 3 and 6
minutes, from 86% to 45% of the trips stay local while the others reach
the neighbouring cities: this is the range used below. A mean trip of 10
minutes, a plausible duration for a shopping trip, corresponds to a
scale of about 6 minutes, but keep in mind that the equilibria of the
model make the trips longer than with uniform attractivenesses, as we
will see.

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
#> ℹ The BLV model converged after 197 iterations.
#> ℹ For alpha > 1, the potential can have several local maxima: the model is the
#> one reached from its starting point. Several starting points or
#> `search = "local"` can find better ones (see `blvim()`).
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
#> ℹ The algorithm converged after 197 iterations:
#> • Number of potential evaluations: 249.
#> • Duality gap: 0.004745284.
#> • Return status: "converged".
```

The duality gap measures how far the attractivenesses are from an
equilibrium (see
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)).

## Several starting points

The stable equilibria of the BLV model are the local maxima of a
potential function (its other equilibria are unstable critical points),
and there are in general many of them: the result depends on the
starting point of the algorithm.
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
#> • Iterations: median 2, range [2, 252].
#> • Evaluations: median 2, range [2, 317].
#> • Largest duality gap of the converged runs: 0.005168.
#> 
#> ── Final configurations 
#> 4 distinct configurations. The best one (potential 26228.87, 17 active
#> destinations) was reached by 1 of 50 runs.
#> The second best potential is 26159.44 (difference 69.43).
#>  configuration potential      loss n_active runs share converged
#>              1   26228.9 0.0000000       17    1  0.02         1
#>              2   26159.4 0.0130964       15    1  0.02         1
#>              3   23202.9 0.5708082        2    1  0.02         1
#>              4   22939.2 0.6205654        1   47  0.94        47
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
value. The first three runs reach three distinct configurations, two
with potentials of about 26200 and one with a potential of about 23200,
and all the other runs reach the same configuration, with a potential of
about 22900.](tutorial_files/figure-html/random_runs-1.png)

Most of the random starting points end in the configuration where Paris
attracts all the trips of the region (a single active destination). The
best random run reaches a potential of 26228.9, lower than the one
obtained from the productions of the cities (26644.5). A good starting
point based on the data can therefore be more useful than many random
ones.

The default generator,
[`blvim_simplex_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_simplex_initialise.md),
draws the centre of the simplex and random points, about half of them on
faces of the simplex (`face_fraction`), where some cities start with a
zero attractiveness.
[`initial_attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/initial_attractiveness.md)
gives the starting point of the selected run: here, a point on a face,
where one city starts at zero.

``` r

start <- initial_attractiveness(random_model)
names(start)[start == 0]
#> [1] "Sarcelles"
```

A custom generator, a function of the `context` of the model (see
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)),
can sample the starting points differently. For instance, the
`support_size` argument of
[`sample_weighted_simplex()`](https://fabrice-rossi.github.io/blvim/reference/sample_weighted_simplex.md),
the sampler of the default generator, prescribes the number of positive
attractivenesses of each point, here 20 of the 45 cities, on faces of
the simplex drawn at random.

``` r

on_faces <- function(context, n, size) {
  sample_weighted_simplex(context$kappa, context$X_tot, n,
    support_size = size
  )$Z
}
set.seed(10)
face_model <- blvim(times, trips, 1.2, 1 / 4,
  Z = blvim_initialise(on_faces, n = 50, size = 20),
  bipartite = FALSE,
  origin_data = locations, destination_data = locations
)
sim_potential(face_model)
#> [1] 25839.79
```

These starting points do not do better here than those of the default
generator. A custom generator can also combine random points with a good
starting point based on the data. The following one adds the productions
of the cities to the points sampled by the default generator (the centre
of the simplex and `n - 1` random points).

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
#>  [1] 1 5 5 5 5 5 5 5 5 4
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
#> 1             1  26644.48       24      1
#> 2             2  26159.44       15      1
#> 3             3  25257.30        8      1
#> 4             4  23202.94        2      1
#> 5             5  22939.17        1     46
```

[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)
compares these configurations with the selected one. It gives the
potential they lose per unit of production (`loss`), here per trip,
which multiplied by \\\alpha/\beta\\ is a difference between the mean
accessibilities of the cities, in minutes (see
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)),
the share of the visits that go to other destinations (`moved`), and the
cities that they deactivate (`lost`) and activate (`gained`).

``` r

competitors <- sim_configurations(model)
in_minutes <- competitors$loss * return_to_scale(model) /
  inverse_cost(model)
cbind(competitors[c("configuration", "n_active", "moved")], in_minutes)
#>   configuration n_active     moved in_minutes
#> 1             1       24 0.0000000   0.000000
#> 2             2       15 0.1222549   0.439190
#> 3             3        8 0.3115301   1.256045
#> 4             4        2 0.5138457   3.116207
#> 5             5        1 0.5266728   3.355042
```

The best competitor of the selected configuration is 0.44 minutes of
mean accessibility below it. It moves 12% of the visits: 10 of the 24
active cities lose their centre and Sartrouville gains one.

## Reading the equilibrium

The attractivenesses at equilibrium show which cities host retail
centres.
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
identifies the *active* destinations, whose attractiveness is not
negligible (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
for the precise definition: the other attractivenesses are zero or
vanishingly small).

``` r

Z <- attractiveness(model)
active <- sim_active(model)
round(sort(Z[active], decreasing = TRUE))
#>                 Paris                Drancy    Asnières-sur-Seine 
#>                  2509                   625                   600 
#>           Saint-Denis  Boulogne-Billancourt       Vitry-sur-Seine 
#>                   149                   139                   135 
#>              Nanterre            Versailles             Montreuil 
#>                   118                    83                    81 
#>               Créteil            Argenteuil    Évry-Courcouronnes 
#>                    79                    79                    72 
#>                Antony                 Cergy   Champigny-sur-Marne 
#>                    68                    68                    62 
#> Saint-Maur-des-Fossés        Noisy-le-Grand                 Meaux 
#>                    61                    60                    56 
#>               Clamart      Corbeil-Essonnes               Chelles 
#>                    49                    48                    47 
#>       Rueil-Malmaison                 Massy             Sarcelles 
#>                    46                    39                    28
```

Only 24 of the 45 cities are active. As the conversion factors are all
equal to one (see below), the attractiveness of a city equals its
incoming flow at equilibrium: Paris attracts 47% of the trips of the
region, more than its share of the residents of the region (40%). The
other centres are spread across the suburbs. The map below shows the
flows between the cities (lines, flows smaller than 1 are not shown) and
the incoming flows of the destinations (discs), with the names of the
active destinations.

The maps are drawn over the borders of the departments of Île-de-France,
installed with the package (simplified from ADMIN EXPRESS COG CARTO,
IGN, downloaded in December 2026, under the [Etalab Open Licence
2.0](https://www.data.gouv.fr/pages/legal/licences/etalab-2-0)). The
`background` argument draws them below the flows and the discs, without
changing the limits of the maps, those of the cities.

``` r

departments <- readRDS(
  system.file("extdata", "idf_departments.rds", package = "blvim")
)
department_borders <- geom_sf(
  data = departments, fill = NA, colour = "grey60", linewidth = 0.3,
  inherit.aes = FALSE
)
```

``` r

autoplot(model,
  with_positions = TRUE, show_destination = TRUE, with_names = TRUE,
  cut_off = 1, background = department_borders
) +
  coord_sf(crs = "epsg:4326")
```

![A map of the cities of Île-de-France, with discs proportional to the
incoming flows of the active destinations, labelled by their names, and
lines showing the flows between the cities. Paris, in the centre, has by
far the largest disc. Drancy and Asnières-sur-Seine, north-east and
north-west of Paris, have the next largest discs and receive the largest
flows from their neighbours. Smaller centres are spread around Paris, up
to Cergy, Meaux and Évry-Courcouronnes on the outskirts of the region.
The department borders are drawn in light grey under the
map.](tutorial_files/figure-html/idf_map-1.png)

Paris receives visitors from most cities: 39 of the 44 other cities send
it more than 1% of their trips. But where do the residents of each city
shop *mainly*? Central place theory answers with the nodal structure of
Nystuen and Dacey.
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)
finds the dominant cities, i.e. the cities that receive more than the
city to which they send their largest flow. In this model, they are
exactly the active cities.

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
#> Asnières-sur-Seine             Drancy              Paris 
#>                  9                  8                  4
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
  flow_colour_by = destination_name, background = department_borders
) +
  coord_sf(crs = "epsg:4326") +
  labs(colour = "centre")
```

![A map of the retail centres of Île-de-France, shown as discs whose
size grows with their attractiveness and labelled by their names, with
lines linking each other city to the centre where its residents mainly
shop, the line width growing with the flow and its colour giving the
centre, with a legend of the three centres. Drancy and
Asnières-sur-Seine, north-east and north-west of Paris, are linked to
about ten cities each, Paris to four of its neighbours, and the other
centres to no other city. The department borders are drawn in light grey
under the map.](tutorial_files/figure-html/idf_nodal-1.png)

Paris is the main destination of only a few of its neighbours: the
residents of most cities shop mainly in a closer suburban centre, and
partly in Paris. The other 21 centres are the main destination of no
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
  flow_colour_by = origin_department == destination_department,
  background = department_borders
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
arrows to Drancy and Asnières-sur-Seine are mostly grey, but the one
from Fontenay-sous-Bois to Drancy, those from Épinay-sur-Seine,
Saint-Ouen-sur-Seine and Sartrouville to Asnières-sur-Seine and all the
arrows to Paris are dark red. The department borders are drawn in light
grey under the map.](tutorial_files/figure-html/idf_departments-1.png)

8 of the 21 nodal flows cross a department border: the catchment areas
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
#> [1] 8.057376
mean_cost(model)
#> [1] 4.424641
```

The concentration of the retail activity in a few centres makes the
trips longer than in the static model with uniform attractivenesses (3.5
minutes).

[`summary()`](https://rdrr.io/r/base/summary.html) gathers these
characteristics of an equilibrium in a single overview: size of the
model, total flow, mean cost of the trips, diversity, terminals,
convergence, active destinations, potential, lead of the selected
configuration over the second best one of the runs (see
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md))
and main destinations.

``` r

summary(model)
#> 
#> ── Summary of a spatial interaction model ──
#> 
#> • 45 origin locations and 45 destination locations (non-bipartite model).
#> • Return to scale (alpha): 1.2, inverse cost scale (beta): 0.25.
#> • Total flow: 5301.
#> • Mean cost of the trips: 4.425.
#> • Diversity of the destination flows: 8.057 (effective number of destinations).
#> • Terminals: 24 (Nystuen and Dacey), 24 (Rihll and Wilson).
#> 
#> ── Equilibrium 
#> • The "gradient" algorithm converged after 197 iterations.
#> • Active destinations: 24 out of 45.
#> • Potential: 26644.48.
#> • Best of 50 runs, with 5 distinct final configurations. The second best is
#> 0.0915 below the selected one in potential per unit of production, with 15
#> active destinations and 12.2% of the attractiveness at other destinations (see
#> `sim_configurations()`).
#> 
#> ── Main destinations 
#>           destination   flow  share attractiveness
#>                 Paris 2509.0 0.4730         2509.0
#>                Drancy  624.9 0.1180          624.9
#>    Asnières-sur-Seine  599.5 0.1130          599.5
#>           Saint-Denis  149.3 0.0282          149.3
#>  Boulogne-Billancourt  138.6 0.0261          138.6
```

## Changing the parameters

[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
computes the equilibria for all the combinations of a set of values of
\\\alpha\\ and \\\beta\\. With `shared_start = TRUE`, the starting
points are generated once and shared by all the models.
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
turns the result into a data frame with one row per model, with columns
that summarise the models (among which `diversity` and `mean_cost`), to
which we add our own statistics.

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
models_df$active <- rowSums(grid_sim_active(models))
models_df$paris_share <- sapply(models, function(m) {
  attractiveness(m)[1] / sum(attractiveness(m))
})
format(models_df[c(
  "alpha", "scale", "active", "diversity", "paris_share", "mean_cost"
)], digits = 2)
#>    alpha scale active diversity paris_share mean_cost
#> 1    1.1     3     38      14.9        0.41       1.6
#> 2    1.2     3     34      13.0        0.42       1.8
#> 3    1.3     3     31      11.9        0.43       2.1
#> 4    1.1     4     27      10.2        0.45       3.7
#> 5    1.2     4     24       8.1        0.47       4.4
#> 6    1.3     4      9       3.8        0.57       7.4
#> 7    1.1     5     12       4.3        0.57       7.6
#> 8    1.2     5      5       2.8        0.62       9.6
#> 9    1.3     5      3       2.4        0.67      10.8
#> 10   1.1     6      3       2.4        0.66      11.2
#> 11   1.2     6      3       2.3        0.69      11.4
#> 12   1.3     6      3       2.1        0.74      11.8
```

[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
shows the models side by side, one panel per row of the data frame, here
with the incoming flows of the destinations on the map.

``` r

grid_autoplot(models_df,
  paste0("alpha = ", alpha, ", scale = ", scale),
  flows = "destination", with_positions = TRUE,
  background = department_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(
    axis.text = element_blank(), axis.ticks = element_blank(),
    panel.grid = element_blank()
  )
```

![Twelve small maps of Île-de-France, one per pair of parameters, with
alpha equal to 1.1, 1.2 and 1.3 in rows and the cost scale equal to 3,
4, 5 and 6 minutes in columns. Each map shows the incoming flows of the
destinations as discs. With a cost scale of 3 minutes, many small
centres surround a large disc for Paris. The number of centres decreases
to the right and to the bottom, and the last maps show only three discs,
Paris, Drancy and Asnières-sur-Seine, from a cost scale of 5 minutes
with alpha equal to 1.3 and of 6 minutes with any alpha. The department
borders are drawn in light grey under the
maps.](tutorial_files/figure-html/idf_grid-1.png)

Larger values of \\\alpha\\ and of the cost scale \\1/\beta\\
concentrate the retail activity: fewer centres, a larger share for Paris
and longer trips. From a cost scale of about 5 minutes, the retail
structure reduces to three centres, Paris, Drancy and
Asnières-sur-Seine, all the sooner as \\\alpha\\ is large. Small changes
of the parameters can therefore lead to completely different equilibria;
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
shows how to explore these changes on larger grids, and
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
how to measure the stability of an equilibrium and its sensitivity to
the parameters.

## Trips inside the cities

So far, the trips that stay in their city are free: the diagonal of
`times` is zero. This favours the local trips, all the more as the cost
scale is small, while a trip inside a large city can take longer than a
trip to a small neighbouring one. A simple estimate of the travel time
inside a city treats it as a disc of the same area: the mean distance
between two random points of a disc of radius \\R\\ is \\128R/(45\pi)\\,
about \\0.9R\\, which we convert into minutes at an average speed of 30
km/h.

``` r

radius <- sqrt(cities$area / pi)
inside <- 128 * radius / (45 * pi) / 30 * 60
times_inside <- times
diag(times_inside) <- inside
summary(inside)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   1.588   2.388   2.973   3.186   3.572  10.487
```

These times range from 1.6 to 10.5 minutes (Paris), always below the
time to the nearest other city: the cheapest destination of the
residents is still their own city. The calibration of the cost scale
changes nonetheless, as staying is no longer free.

``` r

inside_calibration <- 1 / calibrate_beta(times_inside, trips,
  local_share = c(0.75, 0.5)
)
inside_calibration
#> [1] 2.093249 3.314654
```

The same shares of local trips now need much smaller cost scales (2.1
and 3.3 minutes instead of 3.8 and 5.6). We compare the equilibrium of
the previous sections (zero diagonal, scale of 4 minutes) to two
equilibria with the times inside the cities: at the same scale, and at
the scale that gives the same share of local trips in the static model
with uniform attractivenesses.

``` r

local_share <- function(model) sum(diag(flows(model))) / sum(trips)
inside_scales <- c(
  4,
  1 / calibrate_beta(times_inside, trips,
    local_share = local_share(static_blvim(times, trips, 1.2, 1 / 4,
      Z = rep(1, nrow(cities)), bipartite = FALSE
    ))
  )
)
inside_models <- lapply(inside_scales, function(scale) {
  set.seed(10)
  blvim(times_inside, trips, 1.2, 1 / scale,
    Z = blvim_initialise(with_production, n = 49),
    bipartite = FALSE,
    origin_data = locations, destination_data = locations
  )
})
compared <- c(list(model), inside_models)
comparison <- data.frame(
  diagonal = c("zero", "inside", "inside"),
  scale = c(4, inside_scales),
  active = sapply(compared, function(m) sum(sim_active(m))),
  paris_share = sapply(compared, function(m) {
    attractiveness(m)[1] / sum(attractiveness(m))
  }),
  local_share = sapply(compared, local_share),
  mean_cost = sapply(compared, mean_cost)
)
format(comparison, digits = 2)
#>   diagonal scale active paris_share local_share mean_cost
#> 1     zero   4.0     24        0.47        0.65       4.4
#> 2   inside   4.0      7        0.50        0.46      12.2
#> 3   inside   2.2     32        0.40        0.77       7.2
```

At the same cost scale, the times inside the cities reduce the share of
the local trips and concentrate the retail activity: the number of
active centres drops from 24 to 7, and the mean trip is more than twice
as long. At the scale that keeps the same share of local trips with
uniform attractivenesses, the effect is reversed: the costs between the
cities matter more relative to staying, and the activity spreads over 32
centres, with a smaller share for Paris (40% instead of 47%). The
diagonal of the costs is thus a modelling choice in its own right, as
important as the cost scale, and the calibration of the scale must be
done with the costs actually used.

## Conversion factors

So far, one unit of attractiveness was sustained by one visit in all the
cities. In practice, the number of visits needed to sustain the same
attractiveness varies between places: when the attractiveness is
interpreted as a shopping floor space, for instance, the large stores of
a city centre can need more visitors per unit of floor space than the
smaller shops of the suburbs to remain attractive. The conversion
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
    active = sum(sim_active(model)),
    diversity = diversity(model)
  )
}
round(rbind(
  same_kappa = compare(same_kappa),
  paris_kappa = compare(paris_kappa)
), 2)
#>             paris_share active diversity
#> same_kappa         0.62      5      2.81
#> paris_kappa        0.45      9      4.64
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
  with_positions = TRUE, show_destination = TRUE, cut_off = 1,
  background = department_borders
) +
  coord_sf(crs = "epsg:4326") +
  theme(
    axis.text = element_blank(), axis.ticks = element_blank(),
    panel.grid = element_blank()
  )
```

![Two maps of Île-de-France with the flows between the cities and the
incoming flows of the destinations, for a cost scale of 5 minutes. On
the left, with the same conversion factor everywhere, almost all the
flows go to Paris and to two other centres north of Paris, the small
remainder to two centres on the outskirts of the region. On the right,
with a conversion factor of 2 for Paris, Paris has a smaller disc and
several suburban centres around it receive the flows of their
neighbours. The department borders are drawn in light grey under the
maps.](tutorial_files/figure-html/idf_kappa-1.png)

[`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md)
maps any value attached to the destinations. The difference of the
incoming flows of the two models shows in a single map the visitors that
the suburban centres take from Paris: the total number of trips is the
same in both models, so the gains balance the losses, mostly the loss of
Paris. The default title of the size legend is the expression of the
value, too long here:
[`labs()`](https://ggplot2.tidyverse.org/reference/labs.html) replaces
it, and the legends go below the map.

``` r

location_autoplot(paris_kappa,
  destination_flow(paris_kappa) - destination_flow(same_kappa),
  with_positions = TRUE, with_names = TRUE, cut_off = 1,
  background = department_borders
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
disc, coloured as a loss, as are two small discs on the outskirts of the
region, Cergy and Évry-Courcouronnes. Seven suburban centres around
Paris, the largest being Vitry-sur-Seine, Drancy and
Boulogne-Billancourt, have smaller discs coloured as gains. The legends
of the sign and of the size of the change in visits are below the map.
The department borders are drawn in light grey under the
map.](tutorial_files/figure-html/idf_kappa_difference-1.png)

Note that the generator of starting points takes the conversion factors
into account: the default generator samples attractivenesses that
satisfy \\\sum_j \kappa_j Z_j = \sum_i X_i\\, and `with_production()`
divides the productions by the conversion factors.

## Where to go next

- [`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
  presents all the graphical representations of the models used above
  (flow matrices, maps, nodal structures, colours and names) and their
  options.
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
- The [case study of the French
  cities](https://fabrice-rossi.github.io/blvim/articles/french-cities.html)
  on the package website applies the tools of
  [`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
  to a bipartite model.
- The [case study of the Khabur
  Triangle](https://fabrice-rossi.github.io/blvim/articles/khabur.html)
  on the package website explores archaeological settlement data, with
  the greedy search and parallel computation on hundreds of sites.
