# Options of the greedy search of `grid_blvim()`

This function collects the parameters of the greedy search of the global
maximum of the potential used by
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
with `search = "greedy"` (see the Greedy search section of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)),
and of its local search used alone by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
with `search = "local"` (see the Local search section of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)),
which uses all the options but `neighbours`.

## Usage

``` r
blvim_greedy_control(
  max_trials = NULL,
  activation_weight = "min",
  swaps = TRUE,
  max_moves = 100L,
  neighbours = TRUE,
  tolerance = NULL,
  improvement = c("first", "best"),
  random_restarts = 0L,
  random_spread = 2L,
  activation_first_step = 0.01,
  perturbation_restarts = 0L,
  perturbation_size = 2L
)
```

## Arguments

- max_trials:

  `NULL` (default) or a positive integer: the maximum number of moves of
  each kind (kill, reactivation, swap) tried from a given maximum (width
  of the local search, see details). `NULL` uses the number of
  destinations, but at least 20 and at most 100.

- activation_weight:

  weight \\w\\ of a reactivated destination in the modified
  configuration: `"min"` (default) for the smallest value of \\U\\ among
  the active destinations (at most 1/2), or a number in \\(0, 1)\\

- swaps:

  whether to try swaps when no kill or reactivation improves the
  potential

- max_moves:

  maximum number of accepted moves for each local search (depth of the
  local search, see details); `0` disables the local search

- neighbours:

  whether to restart, once the greedy search of all the values of
  `alpha` is done, each model from the maxima of its neighbours on the
  grid (the previous and next values of `alpha` and of `beta`), followed
  by a local search when the potential increases. The restarts are
  repeated until no model improves.

- tolerance:

  minimal increase of the potential for a move to be accepted, relative
  to \\\max(1, \sum_i X_i, \|f\|)\\ where \\f\\ is the current
  potential. The default `NULL` uses ten times the `precision` of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  (or
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)).

- improvement:

  `"first"` (default) to accept the first move that increases the
  potential, or `"best"` to try all the moves of a round and accept the
  best one (see details)

- random_restarts:

  number of random restarts after the local search of each model (see
  details); `0` (default) disables them

- random_spread:

  maximal difference between the number of active destinations of a
  random restart and the one of the current maximum (a non negative
  integer, see details)

- activation_first_step:

  a positive number (default `0.01`) or `NULL`: the maximal length of
  the first step of the gradient ascents that follow a reactivation, as
  the `first_step` parameter of
  [`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md),
  which it replaces for these ascents (see details). `NULL` uses the
  `control` of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  (or
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md))
  unchanged.

- perturbation_restarts:

  number of restarts around the current maximum after the local search
  and the random restarts of each model (see details); `0` (default)
  disables them

- perturbation_size:

  maximal number of destinations removed from (and of destinations added
  to) the active destinations of the current maximum by a restart around
  it (a positive integer, see details)

## Value

a list of class `blvim_greedy_control` with the parameters

## Details

The moves of the search are tried from the current maximum by restarting
the ascent from a modified configuration of the rescaled
attractivenesses \\U_j = \kappa_j Z_j / \sum_k \kappa_k Z_k\\:

- kill an active destination \\j\\: \\U_j\\ is set to 0 (and the other
  values are rescaled to sum to 1). The active destinations with the
  smallest \\U_j\\ are tried first;

- reactivate an inactive destination \\j\\: \\U\\ is replaced by
  \\(1 - w) U + w e_j\\, where \\w\\ is `activation_weight`. By default
  (`"min"`), \\w\\ is the smallest value of \\U\\ among the active
  destinations (at most 1/2): the reactivated destination starts as the
  smallest active one. The inactive destinations with the largest score
  \\g_j / \kappa_j\\ are tried first (see below);

- swap an active destination \\i\\ and an inactive destination \\j\\:
  the value of \\U_i\\ is moved to \\U_j\\. Swaps are only tried when no
  kill or reactivation improves the potential. The destinations \\i\\
  and \\j\\ that are close in terms of costs (mean absolute difference
  of their costs from the origins) are tried first: a swap moves an
  active destination to a nearby inactive one.

The score of the reactivation of destination \\j\\ is based on

\$\$g_j = \sum\_{i=1}^{n} \frac{X_i \exp(-\beta c\_{ij})}{S_i}, \qquad
S_i = \sum\_{k=1}^{p} Z_k^{\alpha} \exp(-\beta c\_{ik}),\$\$

computed at the current maximum: \\g_j\\ is the flow that destination
\\j\\ would receive per unit of \\Z_j^{\alpha}\\ (the flow it receives
is \\D_j = Z_j^{\alpha} g_j\\). The partial derivative of the potential
\\f\\ (see
[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)
and
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md))
is

\$\$\frac{\partial f}{\partial Z_j} = Z_j^{\alpha - 1} g_j -
\kappa_j.\$\$

For \\\alpha \> 1\\, the factor \\Z_j^{\alpha - 1}\\ vanishes for an
inactive destination, whose derivative is therefore \\-\kappa_j\\
whatever its location: the score \\g_j / \kappa_j\\ is this derivative
without the vanishing factor, divided by \\\kappa_j\\. To first order,
giving the attractiveness \\Z_j\\ to an inactive destination, the other
attractivenesses being fixed, changes the potential by \\Z_j^{\alpha}
g_j / \alpha - \kappa_j Z_j\\, which is positive when \\Z_j^{\alpha - 1}
\> \alpha \kappa_j / g_j\\: the larger the score, the smaller the
attractiveness from which the reactivation increases the potential.

With `improvement = "first"`, the first move that increases the
potential is accepted: the kills and the reactivations are tried in this
order (in the direction of the last accepted move first), then the swaps
when neither improves the potential. With `improvement = "best"`, all
the kills and reactivations of a round are tried and the one that gives
the largest potential is accepted, if it increases the potential;
otherwise, all the swaps are tried and the best one is accepted in the
same way. The best improvement uses more ascents per accepted move, but
can need fewer moves and find better maxima.

When there are more candidates than `max_trials`, the first half of the
trials uses the most promising candidates (in the order given above) and
the second half a random sample of the other ones: the results of the
search then depend on the state of the random number generator.

The local search has two limits. `max_trials` sets its width: at each
round, at most `max_trials` moves of each kind are tried from the
current maximum (all of them with `improvement = "best"`), each trial
being a complete ascent. By default (`max_trials = NULL`), `max_trials`
is the number of destinations \\p\\, but at least 20 and at most 100:
all the kills and all the reactivations are tried for up to 100
destinations, and at least 20 swaps. More trials find better maxima: on
a grid of 2170 models of the 109 sites of Geometric Greece of Rihll and
Wilson (1987), also studied by Evans and Rivers (2017), with travel
costs that are not public data, the search with 109 trials of each kind
(all the kills and reactivations) misses the best known maximum for
about 80 models, against about 510 with 20 trials, in a comparable time.
The limit of 100 bounds the cost of the search for large problems.
`max_moves` sets its depth: the maximum number of accepted moves of one
local search (one model, after its warm start or after a neighbour
restart), each accepted move starting a new round from the new maximum.
As each accepted move increases the potential by more than `tolerance`,
the local search ends anyway: `max_moves` is a safeguard, and
`max_moves = 0` disables the local search. The ascent that follows a
reactivation starts with a short step, of length at most
`activation_first_step` (see the `first_step` parameter of
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)):
the long first step of the line search can project the reactivated
destination back to zero when its weight is above its value at the
nearby maximum, and for \\\alpha \> 1\\ an inactive destination cannot
recover. The kills and the swaps keep the line search of the `control`
of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
(or
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)):
they need long first steps to leave the basin of the current maximum.

One local search therefore uses at most
`3 * max_trials * (max_moves + 1)` ascents
(`2 * max_trials * (max_moves + 1)` without swaps), where `max_trials`
is the resolved value (\\\max(20, \min(p, 100))\\ by default), far fewer
in practice with `improvement = "first"`, as the first improving move
ends a round.

When `random_restarts` is positive, the local search of each model of
the sweep over `beta` (or the local search of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md))
is followed by `random_restarts` random restarts (an iterated local
search): each one is an ascent from a random point of the simplex with
\\k\\ active destinations, where \\k\\ is the number of active
destinations of the current maximum plus a random integer between
`-random_spread` and `random_spread` (limited to the possible numbers of
destinations). The active destinations are drawn uniformly at random, as
well as the starting point on the corresponding face of the simplex (see
the `support_size` argument of
[`sample_weighted_simplex()`](https://fabrice-rossi.github.io/blvim/reference/sample_weighted_simplex.md)).
A restart that increases the potential is accepted and followed by a new
local search. The random restarts escape from maxima that no single move
can improve, at the cost of `random_restarts` ascents per model (plus
the local searches of the accepted restarts). They are not used after
the neighbour restarts.

When `perturbation_restarts` is positive, the random restarts (if any)
are followed by `perturbation_restarts` restarts around the current
maximum, which explore the faces of the simplex close to its activation
pattern rather than all of them: each one removes \\r\\ active
destinations and adds \\a\\ inactive ones, drawn uniformly at random,
where the pair \\(r, a)\\ is drawn uniformly among the pairs of integers
between 0 and `perturbation_size` such that \\r + a \geq 2\\ (the single
changes are the moves of the local search), at least one destination
remaining active. The ascent starts from the current maximum, with the
removed destinations set to zero and the weight of a reactivation (see
`activation_weight`) on each added destination, rescaled to the simplex;
as after a reactivation, its first step is limited by
`activation_first_step` when destinations are added. A restart that
increases the potential is accepted and followed by a new local search.
These restarts cost `perturbation_restarts` ascents per model (plus the
local searches of the accepted restarts) and are not used after the
neighbour restarts either. No restart is possible when no pair \\(r,
a)\\ is (for instance with two destinations).

## References

Evans, T.S., and Rivers, R.J. (2017). "Was Thebes necessary? Contingency
in spatial modeling", Frontiers in Digital Humanities 4: 8.
[doi:10.3389/fdigh.2017.00008](https://doi.org/10.3389/fdigh.2017.00008)

Rihll, T.E., and Wilson, A.G. (1987). "Spatial interaction and
structural models in historical analysis: some possibilities and an
example", Histoire & Mesure 2: 5-32.
[doi:10.3406/hism.1987.1300](https://doi.org/10.3406/hism.1987.1300)

## See also

[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)

## Examples

``` r
blvim_greedy_control(max_trials = 10, swaps = FALSE)
#> $max_trials
#> [1] 10
#> 
#> $activation_weight
#> [1] "min"
#> 
#> $swaps
#> [1] FALSE
#> 
#> $max_moves
#> [1] 100
#> 
#> $neighbours
#> [1] TRUE
#> 
#> $tolerance
#> NULL
#> 
#> $improvement
#> [1] "first"
#> 
#> $random_restarts
#> [1] 0
#> 
#> $random_spread
#> [1] 2
#> 
#> $activation_first_step
#> [1] 0.01
#> 
#> $perturbation_restarts
#> [1] 0
#> 
#> $perturbation_size
#> [1] 2
#> 
#> attr(,"class")
#> [1] "blvim_greedy_control"
blvim_greedy_control(random_restarts = 5, random_spread = 1)
#> $max_trials
#> NULL
#> 
#> $activation_weight
#> [1] "min"
#> 
#> $swaps
#> [1] TRUE
#> 
#> $max_moves
#> [1] 100
#> 
#> $neighbours
#> [1] TRUE
#> 
#> $tolerance
#> NULL
#> 
#> $improvement
#> [1] "first"
#> 
#> $random_restarts
#> [1] 5
#> 
#> $random_spread
#> [1] 1
#> 
#> $activation_first_step
#> [1] 0.01
#> 
#> $perturbation_restarts
#> [1] 0
#> 
#> $perturbation_size
#> [1] 2
#> 
#> attr(,"class")
#> [1] "blvim_greedy_control"
blvim_greedy_control(perturbation_restarts = 5, perturbation_size = 3)
#> $max_trials
#> NULL
#> 
#> $activation_weight
#> [1] "min"
#> 
#> $swaps
#> [1] TRUE
#> 
#> $max_moves
#> [1] 100
#> 
#> $neighbours
#> [1] TRUE
#> 
#> $tolerance
#> NULL
#> 
#> $improvement
#> [1] "first"
#> 
#> $random_restarts
#> [1] 0
#> 
#> $random_spread
#> [1] 2
#> 
#> $activation_first_step
#> [1] 0.01
#> 
#> $perturbation_restarts
#> [1] 5
#> 
#> $perturbation_size
#> [1] 3
#> 
#> attr(,"class")
#> [1] "blvim_greedy_control"
```
