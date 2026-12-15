# Compute a collection of Boltzmann-Lotka-Volterra model solutions

This function computes a collection of flows between origin locations
and destination locations using
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) on
a grid of parameters. The models share the costs, the production
constraints, the conversion factors and the specification of the
starting points `Z` (see the Initial attractivenesses section). One
model is computed for each combination of an alpha value from `alphas`
and a beta value from `betas`. The function returns an object of class
`sim_list` which contains the resulting models, in the order of the rows
of `expand.grid(alpha = alphas, beta = betas)` (the values of `alphas`
vary fastest).

## Usage

``` r
grid_blvim(
  costs,
  X,
  alphas,
  betas,
  Z = NULL,
  kappa = 1,
  bipartite = TRUE,
  origin_data = NULL,
  destination_data = NULL,
  epsilon = 0.01,
  iter_max = 50000,
  conv_check = lifecycle::deprecated(),
  precision = 1e-06,
  algorithm = c("automatic", "gradient_z", "linear", "quadratic"),
  control = blvim_gradient_control(),
  shared_start = FALSE,
  keep_runs = FALSE,
  progress = FALSE,
  search = c("independent", "greedy"),
  greedy_control = blvim_greedy_control(),
  active_tolerance = getOption("blvim.active_tolerance", 1e-05)
)
```

## Arguments

- costs:

  A numeric cost matrix, with one row per origin and one column per
  destination, without missing values. Infinite costs are allowed (an
  origin does not reach a destination) but each origin must reach at
  least one destination.

- X:

  A numeric vector of positive production constraints, with one value
  per origin.

- alphas:

  A numeric vector of return to scale parameters.

- betas:

  A numeric vector of inverse cost scale parameters.

- Z:

  Initial destination attractivenesses. This can be `NULL` for automatic
  single-point initialisation, a numeric vector with one value per
  destination, a numeric matrix with one starting point per row, or an
  object created by
  [`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md).
  The number of columns of a matrix must equal `ncol(costs)`. The values
  must be finite and non-negative, and not all zero in a starting point.
  For \\\alpha\<1\\, the default algorithm uses only the first starting
  point (see the Default algorithm section of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)).

- kappa:

  A strictly positive numeric vector of conversion factors between
  destination attractivenesses and incoming flows, with one value per
  destination, or a single value used for all destinations. The default
  `1` gives the standard balance equations without destination-specific
  conversion factors.

- bipartite:

  A logical scalar. When `TRUE` (default value), the origin and
  destination locations are considered to be distinct. When `FALSE`, a
  single set of locations plays both roles: the cost matrix must be
  square, the origin and destination location data are identical (when
  only one of `origin_data` and `destination_data` is given, it is used
  for both; when both are given, they must be identical) and the
  functions specific to this case, such as
  [`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md),
  can be used. In
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and `grid_blvim()`, it also changes the default starting point (see
  the Initialisation and multiple runs section of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)).

- origin_data:

  `NULL` or a list of additional data about the origin locations (see
  the Location data section).

- destination_data:

  `NULL` or a list of additional data about the destination locations
  (see the Location data section).

- epsilon:

  A positive numeric scalar giving the update intensity for the
  `"linear"` and `"quadratic"` algorithms. It is not used by the other
  algorithms.

- iter_max:

  A positive integer giving the maximum number of iterations for each
  run.

- conv_check:

  Deprecated. Convergence is now checked at each iteration and this
  argument is ignored.

- precision:

  A positive numeric scalar giving the convergence tolerance, used by
  all the algorithms; see the Convergence section of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).

- algorithm:

  A character string selecting the equilibrium algorithm. It must be one
  of `"automatic"` (default), `"gradient_z"` (for \\\alpha\geq 1\\),
  `"linear"`, or `"quadratic"`; see the Default algorithm section of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and the following ones.

- control:

  A list of parameters for the algorithms, normally produced by
  [`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md).
  Only its `history` parameter is used by `"linear"`, `"quadratic"` and
  the methods of `"automatic"` for \\\alpha\leq 1\\.

- shared_start:

  A logical scalar. If `TRUE` and `Z` is a generator, the generator is
  evaluated once and the same starting points are used for all the
  models (defaults to `FALSE`, see the Initial attractivenesses
  section).

- keep_runs:

  A logical scalar. If `TRUE` and multiple starting points are used, the
  complete fitted models of all the runs are kept in each model of the
  grid (see
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md),
  defaults to `FALSE`).

- progress:

  A logical scalar. If `TRUE`, a progress bar is shown during the
  calculation (defaults to `FALSE`). With `search = "greedy"`, the
  calculation of the models is the first of two phases: the progress bar
  of the neighbour restarts (see the Greedy search section) follows,
  started again at each pass, as their number is not known in advance.
  For a parallel calculation, see the section "Parallel computation".

- search:

  A character string: `"independent"` (default) to compute each model
  from the starting points given by `Z`, or `"greedy"` to follow the
  values of `beta` in decreasing order for each `alpha`, with warm
  starts and a local search over the active destinations (see the Greedy
  search section).

- greedy_control:

  The options of the greedy search, created by
  [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)
  (only used with `search = "greedy"`).

- active_tolerance:

  A positive number: a destination is active when its rescaled
  attractiveness is larger than `active_tolerance` (see
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).
  It is used for the number of active destinations of the iteration
  histories and of the runs and is stored in the model, as the default
  of the functions that analyse it. Defaults to the value of the
  `blvim.active_tolerance` option, or `1e-5` when the option is not set
  (see the Tolerance of the active destinations section of
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).

## Value

an object of class `sim_list` containing one spatial interaction model
per pair of parameters, in the order of the rows of
`expand.grid(alpha = alphas, beta = betas)`: the first model uses
`alphas[1]` and `betas[1]`, the second one `alphas[2]` and `betas[1]`,
and so on.

## Details

### Initial attractivenesses

The `Z` argument is handled as in
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
When `Z` is `NULL`, a numeric vector or a numeric matrix, all the models
of the grid use the same starting points. When `Z` is a generator (a
function or an object created by
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)),
it is by default evaluated anew for each pair of parameters, so that
each model uses its own (possibly random) starting points. This can
introduce spurious variations between neighbouring models of the grid,
for instance when several local maxima of the potential are reached from
different starting points. With `shared_start = TRUE`, the generator is
evaluated only once and the resulting starting points are used for all
the models. In this case, the `alpha` and `beta` components of the
context given to the generator contain all the values of `alphas` and
`betas` rather than a single pair of parameters. With
`search = "greedy"`, the starting points are only used for the largest
value of `beta` (see the Greedy search section): a generator is
evaluated once for each value of `alpha` (unless `shared_start = TRUE`),
with the largest value of `betas` in its context.

For \\\alpha \leq 1\\, the default algorithm uses only the first of
several starting points, as the maximum of the potential does not depend
on the starting point (see
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)).
Rather than one message per model, `grid_blvim()` gives a single message
(of class `blvim_single_start`) for the whole grid, after the
calculation. Similarly, the warning about the slow convergence of the
`"linear"` and `"quadratic"` algorithms for \\\alpha\\ close to 1 (of
class `blvim_slow_algorithm`) is given once, before the calculation.

### Greedy search

For \\\alpha \> 1\\, the potential maximised by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
has in general many local maxima, most often with different sets of
active destinations (see
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)),
and the starting points can miss the global maximum. With
`search = "greedy"`, the models of each value of `alpha` are computed in
decreasing order of `beta`, each one from the maximum found for the
previous value of `beta`:

- for the largest `beta`, where the exchanges are local, the ascents
  start from the large `beta` configuration, in which each origin sends
  its production to its cheapest destination (split equally between its
  cheapest destinations in case of ties), and from the starting points
  given by `Z` (for \\\alpha \leq 1\\, with the default algorithm, a
  single ascent starts from the first starting point);

- for each smaller `beta`, the ascent starts from the attractivenesses
  of the model of the previous `beta` (warm start);

- from the best maximum, a local search tries to kill an active
  destination or to reactivate an inactive one, with an ascent from the
  modified configuration, and accepts the first move that increases the
  potential (or the best move, with the `improvement` option of
  [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)).
  After an accepted move, the moves in the same direction are tried
  first. When neither kind of move improves the potential, swaps of an
  active and an inactive destination are tried, a destination being
  preferably moved to a nearby one. The search stops when no move
  improves the potential;

- optionally (`random_restarts` option of
  [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)),
  the local search is followed by ascents from random starting points
  with about as many active destinations as the best maximum, and
  (`perturbation_restarts` option) by ascents from the best maximum with
  a few active destinations removed and a few inactive ones added at
  random, each improvement being followed by a new local search;

- once all the values of `alpha` are done, each model is restarted from
  the maxima of its neighbours on the grid (previous and next values of
  `alpha` and of `beta`), with a local search after each improvement,
  until no restart improves a model.

This search finds better maxima than many random starts, at a lower
cost: in our runs on the grids of 900 models of the European cities of
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
and of the French cities article of the package website, 100 random
starting points per model gave a lower potential than the greedy search
for 12 % to 16 % of the models, and took about twice as long on the
European cities. The greedy search is not guaranteed to find the global
maximum either: the random starting points found a slightly better
maximum for about 1 % of the models.

The moves and their number are set by `greedy_control` (see
[`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md),
which also describes the order in which they are tried, based on the
derivatives of the potential for the reactivations): by default, all the
kills and all the reactivations are tried for up to 100 destinations,
but when the possible moves of a kind (often the swaps) are more
numerous than `max_trials`, only a part of them is tried, partly at
random. The local search alone is available in
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
(`search = "local"`). The active and inactive destinations of the moves
are defined by `active_tolerance` (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).
The local search is only used for \\\alpha \> 1\\: for \\\alpha \leq
1\\, the potential is concave and all its local maxima are global, so
that the warm start only speeds up the calculation. A single message (of
class `blvim_local_search_skipped`) then lists the values of `alpha` for
which the local search is skipped. Each ascent is recorded as a run of
the model:
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
gives them in order, with the kind of `move` (`"large beta"`, `"start"`,
`"warm start"`, `"kill"`, `"activate"`, `"swap"`, `"random"`,
`"perturbation"` or `"neighbour"`), the `destinations` concerned (the
number of active destinations of the starting point for `"random"`, the
removed and added destinations for `"perturbation"`) and whether the
move was `accepted`, and `keep_runs = TRUE` keeps the corresponding
models.

## Parallel computation

The calculations are spread over the workers of the plan set with
[`future::plan()`](https://future.futureverse.org/reference/plan.html),
when the future.apply package is installed and the plan has several
workers, for instance:

    future::plan(future::multisession, workers = 4)
    models <- grid_blvim(costs, X, alphas, betas, blvim_initialise(n = 20))
    future::plan(future::sequential)

With `search = "independent"`, each model is computed by one worker,
with all its starting points. A generator of starting points
([`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
or a function) is evaluated for each model in the main process, before
the parallel calculation, exactly as in a sequential calculation: with
`shared_start = FALSE`, the starting points of all the models are
therefore held in memory at once.

With `search = "greedy"`, the models of each value of `alpha` (its sweep
over `beta`) are computed by one worker: this phase uses at most as many
workers as there are values of `alpha`. The neighbour restarts are then
computed in the main process. The random numbers of the search (the
starting points, some of the candidate moves, the restarts) come from
independent random streams, one for each value of `alpha` and one for
the neighbour restarts, created from the seed of the session before the
parallel calculation.

In both cases, the results do not depend on the plan. With
`progress = TRUE`, the progress of the calculation of the models by the
workers is reported with the progressr package, if it is installed, with
the handlers set by
[`progressr::handlers()`](https://progressr.futureverse.org/reference/handlers.html),
or a cli progress bar when none is set (without progressr, a message
says that no progress is shown). In a non-interactive session (a script
run with `Rscript`, for instance), progressr shows the progress only
when `options(progressr.enable = TRUE)` is set. The neighbour restarts
of the greedy search, computed in the main process, are shown with a cli
progress bar, as in a sequential calculation.

The section "Parallel computation" of
[blvim-package](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md)
describes what holds for all the parallel calculations of the package:
the threads of the workers, the calls of `grid_blvim()` by the workers
of another parallel calculation and the workers on other machines.

## Threads

For the models with less than 500 destinations, the linear algebra
library uses a single thread during the calculation, which is faster
with a multi-threaded BLAS. This is set by the `blvim.threads` option
(see the package options in
[blvim-package](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md)).

## Location data

While models in this package do not use location data beyond `X` and
`Z`, additional data can be stored and used when analysing spatial
interaction models.

### Origin and destination location names

Spatial interaction models can store names for origin and destination
locations, using
[`origin_names<-()`](https://fabrice-rossi.github.io/blvim/reference/origin_names.md)
and
[`destination_names<-()`](https://fabrice-rossi.github.io/blvim/reference/destination_names.md).
Names are taken by default from the names of the cost matrix `costs`.
More precisely, `rownames(costs)` is used for origin location names and
`colnames(costs)` for destination location names.

### Origin and destination location positions

Spatial interaction models can store the positions of the origin and
destination locations, using
[`origin_positions<-()`](https://fabrice-rossi.github.io/blvim/reference/origin_positions.md)
and
[`destination_positions<-()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md).

### Origin and destination location variables

Spatial interaction models can store any other data about the origin and
destination locations (e.g. their population or their region) as data
frames with one row per location, using
[`origin_variables<-()`](https://fabrice-rossi.github.io/blvim/reference/origin_variables.md)
and
[`destination_variables<-()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md).

### Specifying location data

In addition to the functions mentioned above, location data can be
specified directly using the `origin_data` and `destination_data`
parameters. Data are given by a list whose components are not
interpreted except for the following ones:

- `names` is used to specify location names and its content has to
  follow the restrictions documented in
  [`origin_names<-()`](https://fabrice-rossi.github.io/blvim/reference/origin_names.md)
  and
  [`destination_names<-()`](https://fabrice-rossi.github.io/blvim/reference/destination_names.md)

- `positions` is used to specify location positions and its content has
  to follow the restrictions documented in
  [`origin_positions<-()`](https://fabrice-rossi.github.io/blvim/reference/origin_positions.md)
  and
  [`destination_positions<-()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)

- `variables` is used to specify location variables and its content has
  to follow the restrictions documented in
  [`origin_variables<-()`](https://fabrice-rossi.github.io/blvim/reference/origin_variables.md)
  and
  [`destination_variables<-()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md)

The location data are checked before any calculation. When `bipartite`
is `FALSE`, a single set of locations plays both roles: the data given
in one of `origin_data` and `destination_data` are used for both, the
other being left to `NULL`.

## See also

[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
for the underlying model,
[`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)
for the options of the greedy search,
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
to turn the result into a data frame,
[`grid_attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/grid_attractiveness.md),
[`grid_sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_converged.md)
or
[`grid_diversity()`](https://fabrice-rossi.github.io/blvim/reference/grid_diversity.md)
for extracting information from the collection,
[`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
to represent its models, and
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
for a systematic exploration of the parameter space.

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])
all_flows <- grid_blvim(
  distances, production, c(1.25, 1.5),
  c(1, 2, 3, 4) / 500, attractiveness
)
all_flows
#> Collection of 8 spatial interaction models with 10 origin locations and 10
#> destination locations computed on the following grid:
#> • alpha: 1.25 and 1.5
#> • beta: 0.002, 0.004, 0.006, and 0.008
length(all_flows)
#> [1] 8
all_flows[[2]]
#> Spatial interaction model with 10 origin locations and 10 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.5 and inverse cost scale (beta) =
#> 0.002
#> ℹ The BLV model converged after 34 iterations.
#> ℹ For alpha > 1, the potential can have several local maxima: the model is the
#> one reached from its starting point. Several starting points or
#> `search = "local"` can find better ones (see `blvim()`).

# Same random starting points for all the models
shared_flows <- grid_blvim(
  distances, production, c(1.25, 1.5),
  c(1, 2, 3, 4) / 500, blvim_initialise(n = 5),
  shared_start = TRUE
)

# Greedy search: warm starts along beta and local search (some candidate
# moves can be drawn at random)
set.seed(1)
greedy_flows <- grid_blvim(
  distances, production, c(1.25, 1.5),
  c(1, 2, 3, 4) / 500,
  bipartite = FALSE, search = "greedy"
)
grid_sim_potential(greedy_flows)
#> [1]  5.8079652  7.0109461 -0.7324890  0.9960413 -5.1826177 -3.5132466 -7.6118575
#> [8] -6.6670064
```
