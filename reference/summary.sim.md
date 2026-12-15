# Summary of a spatial interaction model

This function computes summary statistics of a spatial interaction
model: the size of the model, the total flow, the concentration of the
incoming flows on the destinations, the terminals and the main
destinations, and, depending on the class of the model, its parameters
and the mean cost of the trips (models of
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
and
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)),
and its equilibrium (models of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)):
convergence, active destinations, potential and lead over the other
final configurations reached by its runs.

## Usage

``` r
# S3 method for class 'sim'
summary(object, top = 5, ...)

# S3 method for class 'sim_wpc'
summary(object, top = 5, ...)

# S3 method for class 'sim_blvim'
summary(object, top = 5, ...)

# S3 method for class 'summary_sim'
print(x, ...)
```

## Arguments

- object:

  a spatial interaction model, an object of class `sim`

- top:

  the number of main destinations, by decreasing incoming flow (defaults
  to 5)

- ...:

  additional parameters (not used currently)

- x:

  an object of class `summary_sim` produced by `summary.sim()`

## Value

an object of class `summary_sim` and `list` with the following elements:

- `n_origins`, `n_destinations`: numbers of origin and destination
  locations;

- `bipartite`: whether the model is bipartite (see
  [`sim_is_bipartite()`](https://fabrice-rossi.github.io/blvim/reference/sim_is_bipartite.md));

- `total_flow`: the sum of the flows;

- `diversity`: the Shannon diversity of the destination flows;

- `terminals`: `NULL` for a bipartite model, otherwise the numbers of
  terminals in the Nystuen and Dacey (`ND`) and the Rihll and Wilson
  (`RW`) definitions;

- `main_destinations`: a data frame of the `top` destinations of largest
  incoming flow, by decreasing flow, with columns `destination` (name,
  or index when the model has no destination names), `flow` (incoming
  flow, see
  [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md)),
  `share` (of the total flow) and `attractiveness`.

For models of
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
and
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
it has also the elements `alpha` and `beta` (see
[`return_to_scale()`](https://fabrice-rossi.github.io/blvim/reference/return_to_scale.md)
and
[`inverse_cost()`](https://fabrice-rossi.github.io/blvim/reference/inverse_cost.md))
and `mean_cost` (see
[`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md)).
For models of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
it has also the elements:

- `converged`, `iterations` and `algorithm`: see
  [`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md),
  [`sim_iterations()`](https://fabrice-rossi.github.io/blvim/reference/sim_iterations.md)
  and
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md);

- `n_active`: the number of active destinations (see
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md));

- `potential`: the potential of the equilibrium (see
  [`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md));

- `n_runs`, `n_configurations`: the number of runs and of distinct final
  configurations, `NULL` for a model computed from a single starting
  point;

- `competitor`: `NULL` when all the runs reach the same final
  configuration (or for a single starting point), otherwise a one-row
  data frame describing the second best configuration, with the columns
  `loss`, `n_active`, `runs` and `moved` of
  [`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md).

## Details

The diversity is the Shannon diversity of the destination flows (see
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)):
the effective number of destinations, between 1 (all the flows go to a
single destination) and the number of destinations (equal incoming
flows). The terminals (see
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md))
are given for non-bipartite models only.

For a model computed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
from several starting points or with a local search, the summary
compares the selected configuration, the best one, with the second best
final configuration of the runs (see
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)):
the potential lost by the second one per unit of production and the
share of the attractiveness at other destinations. A small loss means
that the selected model has a close competitor.

## See also

[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md),
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md),
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md),
[`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md),
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md),
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
for the stability of the equilibrium,
[`summary.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_list.md)
for collections of models

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
city_names <- list(names = french_cities$name[1:15])
static <- static_blvim(distances, production, 1.5, 1 / 50, rep(1, 15),
  bipartite = FALSE, origin_data = city_names, destination_data = city_names
)
summary(static)
#> 
#> ── Summary of a spatial interaction model ──
#> 
#> • 15 origin locations and 15 destination locations (non-bipartite model).
#> • Return to scale (alpha): 1.5, inverse cost scale (beta): 0.02.
#> • Total flow: 15.
#> • Mean cost of the trips: 10.91.
#> • Diversity of the destination flows: 15 (effective number of destinations).
#> • Terminals: 15 (Nystuen and Dacey), 15 (Rihll and Wilson).
#> 
#> ── Main destinations 
#>    destination  flow  share attractiveness
#>      Marseille 1.013 0.0675              1
#>         Toulon 1.011 0.0674              1
#>          Paris 1.003 0.0669              1
#>  Saint-Étienne 1.002 0.0668              1
#>         Nantes 1.001 0.0667              1
set.seed(1)
model <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 10),
  bipartite = FALSE, origin_data = city_names, destination_data = city_names
)
summary(model)
#> 
#> ── Summary of a spatial interaction model ──
#> 
#> • 15 origin locations and 15 destination locations (non-bipartite model).
#> • Return to scale (alpha): 1.5, inverse cost scale (beta): 0.02.
#> • Total flow: 15.
#> • Mean cost of the trips: 16.22.
#> • Diversity of the destination flows: 12.41 (effective number of destinations).
#> • Terminals: 13 (Nystuen and Dacey), 13 (Rihll and Wilson).
#> 
#> ── Equilibrium 
#> • The "gradient" algorithm converged after 40 iterations.
#> • Active destinations: 13 out of 15.
#> • Potential: -13.42567.
#> • Best of 10 runs, with 9 distinct final configurations. The second best is
#> 0.000117 below the selected one in potential per unit of production, with 13
#> active destinations and 14.9% of the attractiveness at other destinations (see
#> `sim_configurations()`).
#> 
#> ── Main destinations 
#>    destination  flow  share attractiveness
#>      Marseille 2.089 0.1390          2.089
#>  Saint-Étienne 1.996 0.1330          1.996
#>           Nice 1.011 0.0674          1.011
#>          Paris 1.005 0.0670          1.005
#>         Nantes 1.002 0.0668          1.002
```
