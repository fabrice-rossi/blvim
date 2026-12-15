# Compare the final configurations of the runs of a model with the selected one

Lists the distinct final configurations reached by the runs of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
(the starting points, and the moves of the local search with
`search = "local"` or of the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)),
as identified by
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
and compares each one with the configuration of the selected model, the
best one: how much potential it loses, how much of the attractiveness it
moves and which destinations it activates or deactivates. For
\\\alpha\>1\\, the potential has in general several local maxima: the
configurations close to the best one in potential are its competitors,
and the selected model is only as trustworthy as its lead over them.

## Usage

``` r
sim_configurations(
  sim,
  max_loss = NULL,
  top = NULL,
  configuration_tolerance = NULL,
  active_tolerance = NULL
)
```

## Arguments

- sim:

  a spatial interaction model produced by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  an object of class `sim_blvim`

- max_loss:

  `NULL` (default) or a non-negative number: the largest loss (potential
  lost relative to the best configuration, per unit of production, see
  details) of the configurations returned

- top:

  `NULL` (default) or a positive integer: the number of best
  configurations returned

- configuration_tolerance:

  `NULL` or a positive number: largest difference between the rescaled
  attractivenesses of two runs that reach the same final configuration
  (see details). The default `NULL` uses the value chosen by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  the square root of its `precision`.

- active_tolerance:

  `NULL` or a positive number: threshold on the rescaled
  attractivenesses above which a destination is active (see details).
  The default `NULL` uses the tolerance of the model (see the Tolerance
  of the active destinations section of
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).

## Value

a data frame with one row per final configuration, by decreasing
potential (the first row is the configuration of the selected model),
and the columns:

- `configuration`: the identifier of the configuration in
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md);

- `potential`: the potential of its best run;

- `loss`: the potential it loses relative to the best one, per unit of
  production (see details);

- `n_active`: its number of active destinations;

- `runs`: the number of runs that reach it;

- `moved`: the share of the attractiveness at other destinations than in
  the best configuration (see details);

- `lost`: the destinations active in the best configuration but not in
  this one;

- `gained`: the destinations active in this configuration but not in the
  best one.

`lost` and `gained` are list columns, with the names of the destinations
(see
[`destination_names()`](https://fabrice-rossi.github.io/blvim/reference/destination_names.md))
or their indexes when the model has no destination names.

## Details

The loss of a configuration is the potential (see
[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md))
that it loses relative to the best one, per unit of production,
\\(P^\*-P)/\sum_iX_i\\, where \\P^\*\\ is the potential of the selected
model. It does not depend on the scale of the productions, nor on a
shift of the costs. As \\\sum_j\kappa_jZ_j=\sum_iX_i\\ at every
equilibrium, it is the difference between the means of
\\\frac{1}{\alpha}\log S_i\\ over the origins, weighted by the
productions, where \\S_i=\sum_jZ_j^\alpha\exp(-\beta c\_{ij})\\.
Multiplied by \\\alpha/\beta\\, it is therefore in units of cost: the
difference between the mean accessibilities \\\frac{1}{\beta}\log S_i\\
of the origins (the expected maximum utility of a trip in a logit model
of the choice of the destination, in units of cost) in the two
configurations.

The attractiveness moved by a configuration is half the sum of the
absolute differences between its rescaled attractivenesses
\\U_j=\kappa_jZ_j/\sum_k\kappa_kZ_k\\ and those of the best one: the
share of the total attractiveness (equivalently, of the incoming flows)
that is not at the same destinations, between 0 and 1.

## See also

[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
[`summary.blvim_logs()`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_logs.md),
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md),
[`sim_distance()`](https://fabrice-rossi.github.io/blvim/reference/sim_distance.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000
production <- rep(1, 15)
set.seed(1)
model <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 20),
  bipartite = FALSE,
  destination_data = list(names = french_cities$name[1:15])
)
sim_configurations(model)
#>    configuration potential         loss n_active runs      moved
#> 1              1 -13.42567 0.0000000000       13    3 0.00000000
#> 2              2 -13.42744 0.0001174248       13    1 0.14889575
#> 3              3 -13.43283 0.0004769091       13    2 0.13344925
#> 4              4 -13.43340 0.0005147737       13    1 0.28194801
#> 5              5 -13.61832 0.0128428695       12    1 0.20010964
#> 6              6 -13.61889 0.0128807348       12    1 0.34860657
#> 7              7 -13.62047 0.0129862270       12    2 0.06735465
#> 8              8 -13.62223 0.0131036485       12    1 0.21625024
#> 9              9 -13.63243 0.0137834336       12    1 0.20673917
#> 10            10 -13.92199 0.0330878893       12    1 0.21596772
#> 11            11 -14.51830 0.0728416748       12    1 0.06674079
#> 12            12 -14.55942 0.0755829625       12    1 0.22781699
#> 13            13 -14.97317 0.1031663490       12    1 0.21512918
#> 14            14 -15.13754 0.1141243195       12    1 0.14007490
#> 15            15 -15.29029 0.1243075501       12    1 0.20278491
#> 16            16 -15.67719 0.1501011112       10    1 0.20437415
#>                                lost       gained
#> 1                                               
#> 2                         Marseille       Toulon
#> 3                     Saint-Étienne         Lyon
#> 4          Marseille, Saint-Étienne Lyon, Toulon
#> 5             Rennes, Saint-Étienne         Lyon
#> 6  Marseille, Rennes, Saint-Étienne Lyon, Toulon
#> 7                            Nantes             
#> 8                 Marseille, Nantes       Toulon
#> 9                   Marseille, Nice       Toulon
#> 10                 Paris, Marseille       Toulon
#> 11                            Lille             
#> 12              Marseille, Le Havre       Toulon
#> 13              Marseille, Toulouse       Toulon
#> 14                        Marseille             
#> 15          Bordeaux, Saint-Étienne         Lyon
#> 16          Paris, Toulouse, Rennes             
## the competitors within 0.01 per unit of production
sim_configurations(model, max_loss = 0.01)
#>   configuration potential         loss n_active runs     moved
#> 1             1 -13.42567 0.0000000000       13    3 0.0000000
#> 2             2 -13.42744 0.0001174248       13    1 0.1488958
#> 3             3 -13.43283 0.0004769091       13    2 0.1334492
#> 4             4 -13.43340 0.0005147737       13    1 0.2819480
#>                       lost       gained
#> 1                                      
#> 2                Marseille       Toulon
#> 3            Saint-Étienne         Lyon
#> 4 Marseille, Saint-Étienne Lyon, Toulon
```
