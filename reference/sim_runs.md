# Extract spatial interaction models produced by individual runs

Extracts the spatial interaction model objects produced by the
individual algorithm runs performed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).

## Usage

``` r
sim_runs(
  sim,
  unique = FALSE,
  configuration_tolerance = NULL,
  active_tolerance = NULL,
  top = NULL,
  potential_gap = NULL,
  gap_type = c("production", "relative")
)
```

## Arguments

- sim:

  A spatial interaction model object produced by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  i.e. an object of class `sim` and `sim_blvim`

- unique:

  A logical scalar. If `TRUE`, only one model is returned for each
  distinct final configuration, the one with the largest potential (see
  details).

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

- top:

  `NULL` (default) or a positive integer: the number of best runs to
  keep (the number of best distinct final configurations when `unique`
  is `TRUE`), see the Selection of the best runs section.

- potential_gap:

  `NULL` (default) or a non-negative number: the largest gap between the
  potential of a kept run and the best potential, per unit of production
  by default (see `gap_type` and the Selection of the best runs
  section).

- gap_type:

  the measure of the gap used by `potential_gap`: `"production"`
  (default), the gap per unit of production, or `"relative"`, the gap
  relative to the best potential (see the Selection of the best runs
  section).

## Value

A `sim_list` containing the available spatial interaction models
produced by the algorithm runs.

For a single run, a one-element `sim_list` containing `sim` is returned.
For multiple runs retained with `keep_runs = TRUE`, the models are
returned in the order of the runs given by
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
(the order of the starting points supplied to
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
without local or greedy search) when `unique` is `FALSE`, and in the
order of the final configurations when `unique` is `TRUE`. When `top` or
`potential_gap` is given, the models are returned by decreasing
potential.

When multiple runs were performed with `keep_runs = FALSE`, only the
model associated with the largest final potential was retained: the
function returns `NULL` when `unique` is `FALSE` and throws an error
when `unique` is `TRUE`.

## Details

See
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
for details on how the `Z` and `keep_runs` arguments determine the
number of runs and whether the resulting spatial interaction models are
retained.

With `unique = TRUE`, the runs are grouped by final configuration as in
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
using `configuration_tolerance` and `active_tolerance`. The `k`-th
element of the result is the best run of configuration `k`: the first
element is the model returned by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
and the potentials are decreasing. The tolerances are not used when
`unique` is `FALSE`.

The location data of the returned models (names, positions and variables
of the origin and destination locations) are those of `sim`, including
modifications made after the call to
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
for instance with
[`destination_positions<-()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)
or
[`location_names<-()`](https://fabrice-rossi.github.io/blvim/reference/location_names.md).

Use
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
to extract the summary information recorded for multiple runs.

## Selection of the best runs

Distinct local maxima of the potential can be very similar: they often
differ only by the activity of a few small destinations. As two runs
reach the same final configuration only when they have the same active
destinations (see
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)),
no value of `configuration_tolerance` can group such maxima. `top` and
`potential_gap` select instead the runs (or the final configurations
when `unique` is `TRUE`) by their potential, which
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
maximises.

When `top` or `potential_gap` is given, the runs are sorted by
decreasing potential, the runs with the same potential being kept in
their original order. Let \\P^\*\\ be the largest potential of the runs.
By default (`gap_type = "production"`), `potential_gap` keeps the runs
whose potential \\P\\ satisfies \$\$\frac{P^\* - P}{\sum_i X_i} \leq
\textrm{potential\\gap},\$\$ where \\\sum_i X_i\\ is the total
production of the model: the gap per unit of production, as in
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md).
It does not depend on the scale of the productions nor on a shift of the
costs, which both change the potentials of all the runs by the same
amount. Multiplied by \\\alpha/\beta\\, it is in units of cost: the
difference between the mean accessibilities of the origins in the two
configurations (see
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)
for details). For instance, with travel times in minutes, `alpha = 1.5`
and `beta = 0.25`, `potential_gap = 0.1` keeps the runs whose mean
accessibility is within 0.6 minutes of the best one.

With `gap_type = "relative"`, `potential_gap` keeps instead the runs
whose potential satisfies \$\$\frac{P^\* - P}{\|P^\*\|} \leq
\textrm{potential\\gap},\$\$ a relative gap that does not depend on the
sign of the potential (which is often negative). When \\P^\* = 0\\, the
absolute gap \\P^\* - P\\ is used instead. For instance,
`potential_gap = 1e-3` keeps the runs whose potential is within 0.1% of
the best one. As the potential itself depends on the scale of the
productions and on a shift of the costs, so does the relative gap.

As all the runs of a model share its parameters and its data, both gaps
are proportional to \\P^\* - P\\: they order the runs in the same way
and differ only by the meaning of `potential_gap`. In both cases,
`potential_gap = 0` keeps the runs that reach exactly the best
potential. `top` then keeps (at most) the `top` first runs.

## See also

[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
for computing equilibrium spatial interaction models,
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
for summaries of the individual runs,
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)
to compare the final configurations with the best one, and
[`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)
for collections of spatial interaction models.

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])
attractiveness <- attractiveness / sum(attractiveness) * sum(production)

# A single run produces a one-element sim_list
single <- blvim(
  distances,
  production,
  1.5,
  1 / 250,
  attractiveness
)
length(sim_runs(single))
#> [1] 1

# Multiple runs, with all spatial interaction models retained
starts <- rbind(
  attractiveness,
  rev(attractiveness)
)

multiple <- blvim(
  distances,
  production,
  1.5,
  1 / 250,
  starts,
  keep_runs = TRUE
)

runs <- sim_runs(multiple)
length(runs)
#> [1] 2

# One model per distinct final configuration
set.seed(1)
many <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 10),
  bipartite = FALSE, keep_runs = TRUE
)
distinct <- sim_runs(many, unique = TRUE)
length(distinct)
#> [1] 5
grid_sim_potential(distinct)
#> [1]  -9.882603 -11.436721 -11.446650 -12.269134 -13.780108

# The three best runs, and the configurations within 0.2 per unit of
# production of the best one
grid_sim_potential(sim_runs(many, top = 3))
#> [1] -9.882603 -9.882603 -9.882603
grid_sim_potential(sim_runs(many, unique = TRUE, potential_gap = 0.2))
#> [1]  -9.882603 -11.436721 -11.446650
# the configurations within 20% of the best potential
grid_sim_potential(sim_runs(many,
  unique = TRUE, potential_gap = 0.2,
  gap_type = "relative"
))
#> [1]  -9.882603 -11.436721 -11.446650
```
