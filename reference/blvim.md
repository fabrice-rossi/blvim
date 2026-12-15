# Compute an equilibrium solution of the Harris and Wilson model

`blvim()` computes equilibrium flows between origin and destination
locations in the Harris and Wilson spatial interaction model. At
equilibrium, destination attractivenesses satisfy \$\$ \forall j,\quad
\kappa_j Z_j = \sum\_{i=1}^{n} Y\_{ij}, \$\$ where \\Y\_{ij}\\ is the
flow from origin \\i\\ to destination \\j\\, \\Z_j\\ is the
attractiveness of destination \\j\\, and \\\kappa_j\\ converts
attractiveness into incoming flow. Flows are computed using the
production-constrained entropy-maximising model implemented by
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md).

## Usage

``` r
blvim(
  costs,
  X,
  alpha,
  beta,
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
  keep_runs = FALSE,
  search = c("independent", "local"),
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

- alpha:

  A positive number, the return to scale parameter.

- beta:

  A positive number, the inverse cost scale parameter.

- Z:

  Initial destination attractivenesses. This can be `NULL` for automatic
  single-point initialisation, a numeric vector with one value per
  destination, a numeric matrix with one starting point per row, or an
  object created by
  [`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md).
  The number of columns of a matrix must equal `ncol(costs)`. The values
  must be finite and non-negative, and not all zero in a starting point.
  For \\\alpha\<1\\, the default algorithm uses only the first starting
  point (see the Default algorithm section of `blvim()`).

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
  can be used. In `blvim()` and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  it also changes the default starting point (see the Initialisation and
  multiple runs section of `blvim()`).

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
  all the algorithms; see the Convergence section of `blvim()`.

- algorithm:

  A character string selecting the equilibrium algorithm. It must be one
  of `"automatic"` (default), `"gradient_z"` (for \\\alpha\geq 1\\),
  `"linear"`, or `"quadratic"`; see the Default algorithm section of
  `blvim()` and the following ones.

- control:

  A list of parameters for the algorithms, normally produced by
  [`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md).
  Only its `history` parameter is used by `"linear"`, `"quadratic"` and
  the methods of `"automatic"` for \\\alpha\leq 1\\.

- keep_runs:

  A logical scalar controlling whether complete fitted models are
  retained when multiple starting points are used. If `FALSE`, only the
  selected model and the run summaries are retained. If `TRUE`, all
  fitted models are stored in a `sim_list`. This argument has no effect
  for a single starting point (unless `search = "local"`).

- search:

  A character string: `"independent"` (default) to keep the best of the
  runs of the starting points, or `"local"` to improve it with a local
  search over the active destinations, for \\\alpha\>1\\ (see the Local
  search section).

- greedy_control:

  The options of the local search, created by
  [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)
  (only used with `search = "local"`).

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

An object inheriting from `sim` and `sim_blvim`. It contains the
equilibrium flow matrix, final destination attractivenesses, initial
attractivenesses of the selected run, and convergence information.

When multiple starting points are used (or with `search = "local"`), the
returned object represents the run with the largest final potential.
Summaries of all the runs (potential, convergence, number of active
destinations, final configuration and, with `search = "local"`, the
moves of the local search) are available through
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md).

If `keep_runs = TRUE`, the complete fitted models are additionally
available through
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md),
in the same order as the runs.

When the `history` parameter of
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
is `TRUE`, the iteration history of the algorithm is available through
[`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
for the returned model and, if `keep_runs = TRUE`, for each model
returned by
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md).
It is not kept for the other runs.

## Details

Several iterative algorithms are available. The default, `"automatic"`,
uses a projected gradient ascent of the potential for \\\alpha\>1\\, a
sequential quadratic programming method for \\\alpha=1\\ and a Newton
method for \\\alpha\<1\\. The model can be run from a single initial
attractiveness vector or from several starting points. In the latter
case, the solution with the largest final potential is returned (see
[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)).

### Initialisation and multiple runs

Initial destination attractivenesses are specified through `Z`:

- If `Z` is `NULL`, one starting point is constructed automatically.

- If `Z` is a numeric vector, the algorithm is run once from that
  vector.

- If `Z` is a numeric matrix, each row is used as an independent
  starting point (only the first row for \\\alpha\<1\\ with the default
  algorithm, see below).

- If `Z` is an object created by
  [`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md),
  its initialiser is evaluated using the model context. The resulting
  vector or matrix is then handled in the same way as an explicitly
  supplied `Z`.

In the bipartite case, automatic initialisation uses the centre of mass
of the weighted simplex:

\$\$ Z_j^0 = \frac{\sum_i X_i}{p\kappa_j}, \$\$

where \\p\\ is the number of destinations. In the non-bipartite case, it
uses

\$\$ Z_j^0 = \frac{X_j}{\kappa_j}. \$\$

Automatic initialisation therefore produces a single run. Use a matrix
or
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
to perform multiple runs.

For multiple runs, all starting points use the same model parameters,
algorithm, convergence settings, and algorithm-specific controls. The
final potential is evaluated for each run, and the run with the strictly
largest potential is selected (see
[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)).
If several runs have the same largest potential, the first is selected.

Summaries of all runs are stored in the returned model and can be
obtained with
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md).
If `keep_runs = TRUE`, the complete fitted models are retained and can
be obtained with
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md).

### Local search

For \\\alpha\>1\\, the potential has in general many local maxima, most
often with different sets of active destinations (see
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)),
and many starting points can be needed to reach the global maximum. With
`search = "local"`, the best run of the starting points is improved by
the local search of the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md):
the ascent is restarted from the current maximum modified by killing an
active destination or by reactivating an inactive one, and the first
move that increases the potential is accepted (or the best one, with the
`improvement` option of
[`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)).
When no kill or reactivation improves the potential, swaps of an active
and an inactive destination are tried. The search stops when no move
improves the potential. Optionally (`random_restarts` option), it is
followed by ascents from random starting points with about as many
active destinations as the best maximum, and (`perturbation_restarts`
option) by ascents from the best maximum with a few active destinations
removed and a few inactive ones added at random, each improvement being
followed by a new local search.

The options of the search are set by `greedy_control` (see
[`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md),
which describes the moves and the order in which they are tried; its
`neighbours` option is not used). The active and inactive destinations
of the moves are defined by `active_tolerance`. When the possible moves
of a kind are more numerous than the `max_trials` option, a part of them
is drawn at random, as are the starting points of the random restarts
and of the restarts around the maximum: the result can then depend on
the state of the random number generator. The local search is also used
with a single starting point. For \\\alpha\leq 1\\, the potential is
concave and all its local maxima are global: the local search is
skipped, with a message of class `blvim_local_search_skipped`, and
`search = "local"` gives the same result as `search = "independent"`.

The ascents of the local search are recorded as runs of the model:
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
gives the runs of the starting points (in their order) followed by those
of the local search, with the kind of `move` (`"start"`, `"kill"`,
`"activate"`, `"swap"`, `"random"` or `"perturbation"`), the
`destinations` concerned (the number of active destinations of the
starting point for `"random"`, the removed and added destinations for
`"perturbation"`) and whether the move was `accepted`, and
`keep_runs = TRUE` keeps the corresponding models.

### Default algorithm

The equilibria are the critical points of the potential function on the
simplex (see
[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)),
and the stable equilibria are its local maxima (see
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)):
the algorithms search for a local maximum. The default `"automatic"`
algorithm selects its method according to \\\alpha\\:

- for \\\alpha\>1\\, it maximises the potential with a projected
  gradient ascent, reported as `"gradient"` by
  [`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
  (see below);

- for \\\alpha=1\\, the potential is concave: all its local maxima are
  global, and the maximum is unique unless the columns of the matrix of
  the \\\exp(-\beta c\_{ij})\\ are linearly dependent (for instance when
  two destinations have the same costs). Some attractivenesses are often
  zero at the maximum. The algorithm maximises the potential with a
  sequential quadratic programming method, reported as `"sqp"` by
  [`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
  (see below);

- for \\\alpha\<1\\, the potential is strictly concave: it has a unique
  maximum, at which all the attractivenesses are positive (but some can
  be astronomically small). The algorithm solves the equilibrium
  equations with a Newton method, reported as `"newton"` by
  [`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
  (see below).

For \\\alpha\leq 1\\, as the maximum of the potential does not depend on
the starting point, only the first of multiple starting points is used,
with a message of class `blvim_single_start`:
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
reports a single run. When `Z` is created by
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md),
all its starting points are still generated, so that the random numbers
drawn do not depend on \\\alpha\\.

These methods work with rescaled variables \\U_j = \kappa_j Z_j /
\sum\_{i=1}^{n} X_i\\ satisfying

\$\$ \sum\_{j=1}^{p} U_j = 1. \$\$

As the flows depend only on the ratios of the attractivenesses, a
starting point can be given at any scale: it is multiplied by a constant
to satisfy this constraint, its zero attractivenesses staying zero (a
starting point with negative values or with only zeros is instead
projected onto the simplex).

### Gradient algorithms

The projected gradient ascent of `"automatic"` (for \\\alpha\>1\\) and
the `"gradient_z"` algorithm differ only by the geometry used for the
gradient steps. The former uses the Euclidean geometry of the \\U_j\\.
The `"gradient_z"` algorithm uses the Euclidean geometry of the
attractivenesses \\Z_j\\, which amounts to preconditioning the gradient
in \\U_j\\ by \\\kappa_j^2\\. The preconditioner is rescaled to a unit
mean so that `rho_init` (see
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md))
has a similar meaning for both algorithms. When all the \\\kappa_j\\ are
equal, the two algorithms are identical (up to rounding errors).
Otherwise, as the potential is not concave in general, they can converge
to different local maxima from the same starting point. They can also
converge to solutions different from those obtained with the `"linear"`
and `"quadratic"` algorithms. The `"gradient_z"` algorithm requires
\\\alpha\geq 1\\: for \\\alpha\<1\\, the gradient of the potential is
infinite when an attractiveness vanishes.

An arbitrary diagonal preconditioner can be specified with the
`preconditioner` parameter of
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md).
It multiplies the gradient with respect to the variables of the
algorithm, \\U_j\\ for `"automatic"` and \\Z_j\\ for `"gradient_z"`. For
instance, `"automatic"` with a preconditioner equal to \\\kappa_j^2\\ is
equivalent to `"gradient_z"` without preconditioner (for \\\alpha\geq
1\\).

Both gradient algorithms use projected ascent with a backtracking line
search and an Armijo sufficient-increase condition. They stop at
convergence (see below), after `iter_max` iterations, when the steps
become negligible (status `"stalled"`) or when the line search fails.
The `epsilon` argument is not used. Line-search and other internal
parameters can be modified through `control`; see
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md).

### Sequential quadratic programming method

For \\\alpha=1\\, the potential is, up to a constant,

\$\$ \sum\_{i=1}^{n} X_i \log \sum\_{j=1}^{p} W\_{ij} U_j -
\sum\_{i=1}^{n} X_i \sum\_{j=1}^{p} U_j, \qquad W\_{ij} =
\frac{\exp(-\beta c\_{ij})}{\kappa_j}, \$\$

a concave function whose maximum over the \\U_j\geq 0\\ is on the
simplex: maximising it is the estimation of the proportions of a mixture
with known components, for which the `"linear"` update with
\\\epsilon=1\\ is the EM algorithm. The convergence of the latter, as of
the gradient ascent, is slow when some attractivenesses vanish at the
maximum and when the maximum is ill-conditioned (destinations whose rows
of \\W\\ are nearly proportional, or inactive destinations close to
their activation). The `"automatic"` algorithm uses instead a sequential
quadratic programming method, as in Kim et al. (2020): each iteration
maximises the quadratic approximation of the potential subject to
\\U_j\geq 0\\ with an active set method, then performs a backtracking
line search towards the solution and rescales the \\U_j\\ onto the
simplex. When the line search fails, the algorithm takes instead the
fixed-point step \\U_j \leftarrow D_j / \sum_i X_i\\. The method
converges in a few iterations, each one costing \\O(np^2 + p^3)\\
operations. Unlike the gradient ascent and the BLV algorithms, it can
activate a destination whose starting attractiveness is zero. A
destination that no origin can reach (infinite costs) receives no flow:
its attractiveness is zero at the maximum. The iterations stop at
convergence, after `iter_max` iterations or when the steps become
negligible (status `"stalled"`). The `epsilon` argument and the
line-search parameters of
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
are not used.

### Newton method

For \\\alpha\<1\\, the `"automatic"` algorithm solves the equilibrium
equations \\\kappa_j Z_j = D_j\\ (see below for \\D_j\\) in the
logarithms of the rescaled attractivenesses, \\v_j=\log U_j\\, which
represent accurately the astronomically small values:

\$\$ F_j(v) = \log\frac{U_j\sum\_{i=1}^{n} X_i}{D_j} = 0. \$\$

The eigenvalues of the Jacobian matrix of \\F\\ are between \\1-\alpha\\
and 1. The Newton steps are combined with a backtracking line search on
the norm of \\F\\. When the line search fails, the algorithm takes
instead the fixed-point step \\U_j \leftarrow D_j / \sum_i X_i\\, i.e.
the `"linear"` update with \\\epsilon=1\\, which increases the
potential. The method converges in a few iterations, more when
\\\alpha\\ is very close to one. A starting point with zero
attractivenesses is first moved slightly into the interior of the
simplex. A destination that no origin can reach (infinite costs)
receives no flow: its attractiveness is zero at the equilibrium and the
method solves the equations of the other destinations. The iterations
stop at convergence, after `iter_max` iterations or when the steps
become negligible (status `"stalled"`). The `epsilon` argument and the
line-search parameters of
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
are not used.

### Boltzmann-Lotka-Volterra algorithms

The `"linear"` and `"quadratic"` algorithms are the historical
Boltzmann-Lotka-Volterra (BLV) dynamics. At each iteration, flows are
computed with
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md).
The total flow received by destination \\j\\ is

\$\$ D_j = \sum\_{i=1}^{n} Y\_{ij}. \$\$

Attractivenesses are then updated to bring \\\kappa_j Z_j\\ closer to
\\D_j\\:

1.  `"linear"` uses the original update rule proposed by Harris and
    Wilson (1978):

    \$\$ Z_j^{t+1} = Z_j^t + \epsilon \left( \frac{D_j^t}{\kappa_j} -
    Z_j^t \right). \$\$

2.  `"quadratic"` uses the update rule proposed by Wilson (2008):

    \$\$ Z_j^{t+1} = Z_j^t + \epsilon \left( \frac{D_j^t}{\kappa_j} -
    Z_j^t \right) Z_j^t. \$\$

For both algorithms, \\\epsilon\\ is specified by `epsilon` and should
generally be smaller than one. These updates are gradient steps on the
potential with a fixed step and no line search. They converge linearly
at best, and slowly when a destination vanishes (especially with the
quadratic rule), when \\\alpha\\ is close to one or when the parameters
are close to a bifurcation. They are kept for historical reasons: the
`"automatic"` algorithm is much faster and more reliable.

For \\\alpha\<1\\, near the equilibrium, the `"linear"` update
multiplies the distance to the equilibrium by about \\1+\epsilon m\\ at
each iteration, where \\m\leq\alpha-1\\ is the stability margin of the
equilibrium (see
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)):
it needs up to about \\\log\delta/\log(1-\epsilon(1-\alpha))\\
iterations (where \\\delta\\ is `precision`), more than 100,000 for
\\\alpha=0.99\\ with the default values of `epsilon` and `precision`,
and fewer with a short range of interaction. The `"quadratic"` update is
much slower when some attractivenesses are small, as is common for
\\\alpha\\ close to one. For \\\alpha=1\\, the convergence of both
algorithms can be arbitrarily slow, and the `"linear"` algorithm is also
slow for \\\alpha\\ slightly above one, where the destinations that
vanish at the equilibrium first decay very slowly (the same estimate
with \\\|1-\alpha\|\\ is then a heuristic, not a bound; see
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)
for the details). When \\\|1-\alpha\|\<0.1\\, `blvim()` warns if the
estimated number of iterations is larger than `iter_max`, and always for
\\\alpha=1\\: with the `"linear"` update for \\\alpha\\ on both sides of
one, with the `"quadratic"` update only for \\\alpha\leq 1\\.

For \\\alpha\<1\\, a destination whose attractiveness is zero keeps a
zero attractiveness with both update rules, while the equilibrium has
positive attractivenesses only. Started on a face of the simplex, the
algorithms stop immediately with the status `"stuck on a face"`.

The convergence rate of the BLV algorithms is estimated from the
evolution of the convergence criterion over windows of 100 iterations.
When it shows that the precision cannot be reached within the remaining
iterations, the algorithm stops early with the status
`"slow convergence"`. The estimated rate is reported by
[`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md):
a value close to one denotes a slow convergence.

### Convergence

All the algorithms use the same convergence criterion, the duality gap
of the maximisation of the potential, evaluated at the rescaled
attractivenesses \\U_j = \kappa_j Z_j / \sum_k \kappa_k Z_k\\:

\$\$ \gamma = \max_j g_j - \sum\_{j=1}^{p} g_j U_j, \qquad g_j =
\frac{D_j}{U_j}. \$\$

As \\\sum_j g_j U_j = \sum_i X_i\\, \\\gamma / \sum_i X_i\\ is the
largest relative excess \\D_j / (\kappa_j Z_j) - 1\\ of the flow
received by a destination over its attractiveness, up to a normalisation
of the attractivenesses. It vanishes exactly at the equilibria,
including those with vanishing destinations (for \\\alpha\<1\\, \\g_j\\
is infinite when \\U_j=0\\, and so is \\\gamma\\). An algorithm has
converged when

\$\$ \gamma \leq \delta\\s, \qquad s = \max\left(\sum_i X_i, \max_j
\|g_j\|\right), \$\$

where \\\delta\\ is specified by `precision`. As \\\gamma\\ and \\s\\
are proportional to \\\sum_i X_i\\, the test does not depend on the
scale of the productions: near an equilibrium, it requires the largest
relative excess to be smaller than about \\\delta\\. For \\\alpha=1\\,
as the potential is concave, \\\gamma\\ bounds the distance between the
potential of the result and the maximum potential: a converged result is
a certified global maximum. The gap bounds the potential, not the
attractivenesses: when the potential is almost flat between the maximum
and a point where a destination that vanishes at the maximum keeps a
small attractiveness, this point can reach the precision. The sequential
quadratic programming method used by `"automatic"` for \\\alpha=1\\
therefore also requires the solution of its next quadratic subproblem to
keep the active destinations of the current point (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)),
and takes its step otherwise. As the iterates of the `"quadratic"`
algorithm do not satisfy the constraint \\\sum_j \kappa_j Z_j = \sum_i
X_i\\, this algorithm also requires its relative residual, \\\|\sum_j
\kappa_j Z_j - \sum_i X_i\|/\sum_i X_i\\, to be smaller than \\\delta\\.
See
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)
for details. The stopping status, the final gap and the number of
evaluations are reported by
[`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
and, for multiple runs, by
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md).

The gradient algorithms reach the default `precision` in usual cases,
but values below about `1e-8` are often out of reach in double
precision: the runs then stop with the status `"stalled"` and are
reported as not converged, after a number of iterations that depends on
the rounding errors, and thus on the platform.

## Threads

For the models with less than 500 destinations, the linear algebra
library uses a single thread during the calculation, which is faster
with a multi-threaded BLAS. This is set by the `blvim.threads` option
(see the package options in
[blvim-package](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md)).

## Parallel computation

With several starting points, the runs are spread over the workers of
the plan set with
[`future::plan()`](https://future.futureverse.org/reference/plan.html),
when the future.apply package is installed and the plan has several
workers, for instance:

    future::plan(future::multisession, workers = 4)
    model <- blvim(costs, X, alpha, beta, blvim_initialise(n = 100))
    future::plan(future::sequential)

The starting points generated by
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
(or by a function) are drawn in the main process, before the runs, so
that the result does not depend on the plan. With `search = "local"`,
the runs of the starting points are computed in parallel, then the local
search from the best of them, in the main process: its random numbers
(some of the candidate moves and the restarts) come from its own random
stream, created before the runs, so that the result does not depend on
the plan either.

The section "Parallel computation" of
[blvim-package](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md)
describes what holds for all the parallel calculations of the package:
the threads of the workers, the calls of `blvim()` by the workers of
another parallel calculation and the workers on other machines.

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

## References

Harris, B., & Wilson, A. G. (1978). "Equilibrium Values and Dynamics of
Attractiveness Terms in Production-Constrained Spatial-Interaction
Models", Environment and Planning A: Economy and Space, 10(4), 371-388.
[doi:10.1068/a100371](https://doi.org/10.1068/a100371)

Wilson, A. (2008). "Boltzmann, Lotka and Volterra and spatial structural
evolution: an integrated methodology for some dynamical systems",
Journal of the Royal Society Interface, 5, 865-871.
[doi:10.1098/rsif.2007.1288](https://doi.org/10.1098/rsif.2007.1288)

Osawa, M., Akamatsu, T., & Kogure, Y. (2025). "Most likely retail
agglomeration patterns: Potential maximization and stochastic stability
of spatial equilibria". <https://arxiv.org/abs/2011.06778v2>

Kim, Y., Carbonetto, P., Stephens, M., & Anitescu, M. (2020). "A Fast
Algorithm for Maximum Likelihood Estimation of Mixture Proportions Using
Sequential Quadratic Programming", Journal of Computational and
Graphical Statistics, 29(2), 261-273.
[doi:10.1080/10618600.2019.1689985](https://doi.org/10.1080/10618600.2019.1689985)

## See also

[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
for the underlying production-constrained interaction model,
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
for generated starting points,
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
for gradient and line-search parameters,
[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)
for the potential function, and
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
for systematic exploration of parameter values. Multiple-run summaries
and fitted models can be obtained with
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
and
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md).

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000
production <- rep(1, 10)
attractiveness <- log(french_cities$area[1:10])

# Rescale attractivenesses to total production
attractiveness <- attractiveness / sum(attractiveness) * sum(production)

# Default algorithm: gradient ascent on the potential for alpha > 1
gradient_flows <- blvim(
  distances, production, 1.5, 1 / 250, attractiveness
)
gradient_flows
#> Spatial interaction model with 10 origin locations and 10 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.5 and inverse cost scale (beta) =
#> 0.004
#> ℹ The BLV model converged after 34 iterations.
#> ℹ For alpha > 1, the potential can have several local maxima: the model is the
#> one reached from its starting point. Several starting points or
#> `search = "local"` can find better ones (see `blvim()`).

# sequential quadratic programming for alpha = 1
sqp_flows <- blvim(
  distances, production, 1, 1 / 250, attractiveness
)
sim_diagnostic(sqp_flows)
#> BLV model obtained with the "sqp" algorithm.
#> ℹ The algorithm converged after 5 iterations:
#> • Number of potential evaluations: 5.
#> • Duality gap: 4.961827e-10.
#> • Return status: "converged".

# and Newton method for alpha < 1
newton_flows <- blvim(
  distances, production, 0.8, 1 / 250, attractiveness
)
sim_diagnostic(newton_flows)
#> BLV model obtained with the "newton" algorithm.
#> ℹ The algorithm converged after 4 iterations:
#> • Number of flow evaluations: 4.
#> • Duality gap: 4.819478e-12.
#> • Return status: "converged".

# Gradient ascent using the geometry of the attractivenesses
z_gradient_flows <- blvim(
  distances, production, 1.5, 1 / 250, attractiveness,
  algorithm = "gradient_z"
)

# Original Harris-Wilson update rule
linear_flows <- blvim(
  distances, production, 1.5, 1 / 250, attractiveness,
  algorithm = "linear"
)
sim_diagnostic(linear_flows)
#> BLV model obtained with the "linear" algorithm.
#> ℹ The algorithm converged after 3428 iterations:
#> • Number of flow evaluations: 3428.
#> • Duality gap: 9.980856e-06.
#> • Estimated convergence rate: 0.9969679.
#> • Return status: "converged".

# Wilson's quadratic update rule
quadratic_flows <- blvim(
  distances, production, 1.5, 1 / 250, attractiveness,
  algorithm = "quadratic"
)

# Automatic single-point initialisation
automatic_flows <- blvim(
  distances, production, 1.5, 1 / 250
)

# Multiple explicitly supplied starting points
starts <- rbind(
  attractiveness,
  c(rep(0, 5), rep(sum(production) / 5, 5))
)
multistart_flows <- blvim(
  distances, production, 1.5, 1 / 250,
  Z = starts,
  keep_runs = TRUE
)

# Generate starting points when the model context is known
generated_flows <- blvim(
  distances, production, 1.5, 1 / 250,
  Z = blvim_initialise(n = 20, face_fraction = 0.5)
)

# Local search from the maximum reached from attractiveness (some
# candidate moves can be drawn at random)
set.seed(1)
local_flows <- blvim(
  distances, production, 1.5, 1 / 250, attractiveness,
  search = "local"
)
c(sim_potential(gradient_flows), sim_potential(local_flows))
#> [1] 0.01523465 0.99604133
logs <- sim_logs(local_flows)
table(logs$move)
#> 
#> activate     kill    start     swap 
#>       22        4        1       13 
logs[logs$accepted, c("potential", "move", "destinations")]
#>    potential     move destinations
#> 8  0.4422980 activate            7
#> 22 0.9960413     swap       7 -> 3
```
