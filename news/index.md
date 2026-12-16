# Changelog

## blvim (development version)

## blvim 0.2.0

CRAN release: 2026-12-16

This version computes the equilibria of the Boltzmann–Lotka–Volterra
model much faster, helps to find the best of them, and adds tools to
analyse and represent the equilibria and the collections of models. The
main changes are:

- **new algorithms** based on the potential of Osawa, Akamatsu and
  Kogure (<https://arxiv.org/abs/2011.06778v2>): a projected gradient
  ascent, the new default for `alpha > 1`, a sequential quadratic
  programming method for `alpha = 1` and a Newton method for
  `alpha < 1`, all much faster than the historical
  Boltzmann–Lotka–Volterra updates, with convergence diagnostics;
- **search of the global maximum** of the potential, which has in
  general several local maxima for `alpha > 1`: multiple starting points
  and their generators, a local search in
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  a greedy search over the grids of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  and tools to compare the maxima found;
- **analyses of the equilibria**: active destinations, stability,
  sensitivity to the parameters,
  [`summary()`](https://rdrr.io/r/base/summary.html) methods, mean cost
  of the trips and calibration of the cost scale;
- **location data**: variables of the origins and destinations
  (population, region, etc.), shared by the models of a collection and
  used by the figures;
- **graphical representations**: nodal and main flows, maps of any value
  of the locations, background layers, colours mapped to values, new
  representations of the collections of models (activity, presence and
  co-activation of the destinations) and of the analyses, and options
  for the lines, disks, colours and names;
- **parallel computing** of the multiple starting points and of the
  grids with the future framework;
- **new data sets** on the archaeological sites of the Khabur Triangle
  and **four new vignettes**:
  [`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md),
  [`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md),
  [`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
  and
  [`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md).

Some of these changes break the previous interface or change the
results: they are listed first.

### Breaking changes

#### Algorithms

- the `quadratic` parameter of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  has been replaced by the more flexible `algorithm` parameter.
- the default algorithm of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  is now `"automatic"`: a projected gradient ascent on the potential for
  `alpha > 1`, a sequential quadratic programming method for `alpha = 1`
  and a Newton method for `alpha < 1` (see below). It is much faster
  than the historical Boltzmann–Lotka–Volterra updates, which remain
  available with `algorithm = "linear"` (the previous default) and
  `algorithm = "quadratic"`. As the potential has in general several
  local maxima for `alpha > 1`, the new default can reach a different
  equilibrium from the same starting point.
- the convergence of the `"linear"` and `"quadratic"` algorithms is now
  assessed with the duality gap used by the gradient algorithms,
  evaluated at each iteration on the normalised attractivenesses (and,
  for `"quadratic"`, with the relative residual of the constraint
  `sum(kappa * Z) = sum(X)`). The previous test, based on the norm of
  the update, depended on the scale of the attractivenesses and on
  `epsilon`, and could be fooled by slow phases of the iterations.
  `precision` now has the same meaning for all the algorithms, and the
  test is relative: it does not depend on the scale of the productions.
  The returned flows and attractivenesses now correspond to the same
  iterate. The `conv_check` argument of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  is deprecated and ignored.
- the `"linear"` and `"quadratic"` algorithms stop early, with the
  status `"slow convergence"`, when the estimated convergence rate shows
  that the precision cannot be reached within `iter_max` iterations, and
  they warn when `alpha` is so close to 1 (from below, or from both
  sides for `"linear"`) that they may not converge within `iter_max`
  iterations. For `alpha < 1`, a destination with a zero attractiveness
  keeps it with both update rules, while the equilibrium has positive
  attractivenesses only: started on a face of the simplex, the
  algorithms now stop immediately with the status `"stuck on a face"`.

#### Data frames of the `fortify()` methods

- the data frames of the individual flows produced by
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for a model (`flows = "full"` or `"nodal"`) identify the locations as
  [`flows_df()`](https://fabrice-rossi.github.io/blvim/reference/flows_df.md),
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  and [`quantile()`](https://rdrr.io/r/stats/quantile.html) for
  collections of models do: the `origin` and `destination` factors are
  replaced by the integer columns `origin_idx` and `destination_idx`,
  which are also included with `with_positions = TRUE`, after the
  coordinates, now in the order `x`, `y`, `xend`, `yend`. With
  `with_names = TRUE`, the names of the locations are included in the
  `origin_name` and `destination_name` columns (`with_names` was ignored
  for the individual flows).
- the data frames of the destination values produced by
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for a model (`flows = "destination"` or `"attractiveness"`) have the
  same layout with and without positions: the destinations are
  identified by the integer column `destination_idx` (instead of the
  `destination` factor), which is also included with
  `with_positions = TRUE`, after the coordinates. It is followed by the
  values, in the `destination` column for the incoming flows (previously
  `flow` without positions) and in the `attractiveness` column for the
  attractivenesses, and, with `with_names = TRUE`, by the `name` column
  (indexes for destinations without names). The names of the
  destinations are no longer used as row names.
- [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for a collection of models uses the same columns (`destination_idx`
  instead of the integer `destination` column, `destination` instead of
  `flow` for the incoming flows), and so does
  [`quantile()`](https://rdrr.io/r/stats/quantile.html) for a collection
  of models (`destination_idx` instead of `destination`). The data
  frames of the eigenvectors and of the derivatives produced by the new
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  methods for `sim_stability` and `sim_sensitivity` objects have the
  same layout.
- the data frames produced by the
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  methods always have the row names `1:nrow()`, including when small
  values are removed with positions (`cut_off`): the rows previously
  kept their numbers in the complete data frame.

#### Graphical representations

- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for a `sim_list` now normalises the flows by origin by default
  (`normalisation = "origin"`, previously `"none"`), as
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md):
  each row of the flow matrix shows the shares of the trips of an
  origin, so that the origins with large productions no longer hide the
  variability of the other ones. Use `normalisation = "none"` for the
  previous figures.
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  and [`quantile()`](https://rdrr.io/r/stats/quantile.html) for a
  `sim_list` still return the flows without normalisation by default.
- the disks of the maps are drawn with the shape 21 of
  [`ggplot2::geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)
  and their colour is now their fill: the colours of the productions and
  of the destinations of the flow maps (`show_production` with
  `show_destination` or `show_attractiveness`) and the colours of the
  signs of the maps of signed values are changed with the new
  `location_colours` and `sign_colours` parameters (or with a fill
  scale, such as
  [`ggplot2::scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)),
  instead of a colour scale, which no longer applies to the disks.
- the
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods of `sim_df`, `blvim_logs`, `blvim_history`, `sim_stability`
  and `sim_sensitivity` objects and the
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  methods of models, collections, stability analyses and sensitivities
  now reject unused arguments
  ([`rlang::check_dots_empty()`](https://rlang.r-lib.org/reference/check_dots_empty.html)),
  which were ignored (with a warning of the
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  generic of recent versions of ggplot2): a misspelled or misplaced
  argument is an error.

### Algorithms for the equilibria

- [`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)
  computes the potential of a spatial interaction model using the
  definition proposed by Osawa, Akamatsu and Kogure, and
  [`grid_sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_potential.md)
  the potentials of a collection of models. The potential is also
  included in the data frames produced by
  [`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md).
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  find the equilibria with new algorithms, chosen with the `algorithm`
  parameter. The default, `"automatic"`, depends on `alpha`:
  - for `alpha > 1`, a projected gradient ascent on the potential, in
    the geometry of the rescaled attractivenesses that sum to one;
  - for `alpha = 1`, where the potential is concave and its maximisation
    is the estimation of the proportions of a mixture, a sequential
    quadratic programming method (Kim et al., 2020) with an active set
    method for the subproblems. It reaches the maximum in a few
    iterations, where the gradient ascent and the
    Boltzmann–Lotka–Volterra updates are very slow; its duality gap
    certifies the global maximum, and a single starting point is used;
  - for `alpha < 1`, where the potential is strictly concave, a Newton
    method in the logarithms of the attractivenesses, which reaches the
    unique equilibrium in a few iterations, even when some
    attractivenesses are astronomically small (the projected gradient
    ascent cannot be used in this case).

  `"gradient_z"` is a projected gradient ascent in the geometry of the
  attractivenesses (for `alpha >= 1` only). The gradient ascents follow
  the gradient of the potential per unit of production, so that the path
  of the ascent, and the local maximum it reaches for `alpha > 1`, do
  not depend on the scale of the productions.
- [`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
  sets the parameters of the line search of the projected gradient
  ascents. It also accepts an arbitrary diagonal `preconditioner`, given
  as one strictly positive value per destination, which changes the path
  followed by the algorithms (and therefore possibly the local maximum
  they reach), while the initial step `rho_init` keeps the same meaning.
  Its `first_step` parameter is the maximal length of the first trial
  step: a short first step keeps the ascent close to its starting point,
  after which the step grows as usual up to `rho_init`.
- [`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
  gives details about the behaviour of the algorithms of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md):
  stopping status, final duality gap, number of evaluations and, for
  `"linear"` and `"quadratic"`, estimated convergence rate.
- all the algorithms of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  can record the history of their iterations (duality gap, potential,
  steps of the line search, number of active destinations, etc.) with
  `blvim_gradient_control(history = TRUE)`.
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
  returns this history for the models kept by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md);
  applied to a `sim_list` (or with
  [`grid_sim_history()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_history.md)),
  it returns the histories of all the models in a single data frame.
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  support conversion factors between attractivenesses and incoming flows
  (`kappa`), returned by the new function
  [`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md).

### Starting points and search of the global maximum

#### Starting points

- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  accept several ways to specify the initial attractivenesses. By
  default, an automatically balanced vector is used. When several
  starting points are given, the functions keep the solution with the
  largest potential. For `alpha <= 1`, where the maximum of the
  potential does not depend on the starting point, the default algorithm
  uses only the first one and says so in a message (a single message for
  the whole grid in
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  which also gives the warning about the slow algorithms once).
  [`initial_attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/initial_attractiveness.md)
  returns the starting points of a model.
- starting points can be drawn by arbitrary generators, specified with
  their parameters by the new function
  [`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md).
  The default generator,
  [`blvim_simplex_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_simplex_initialise.md),
  uses the new function
  [`sample_weighted_simplex()`](https://fabrice-rossi.github.io/blvim/reference/sample_weighted_simplex.md)
  to sample, in a structured way, the simplex associated with the
  spatial interaction model. Its `support_size` argument prescribes the
  number of positive coordinates of each point, on faces drawn at random
  among those of this size.
- [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  gains a `shared_start` argument: when `TRUE`, a generator of starting
  points is evaluated only once and the same starting points are used
  for all the pairs of parameters, avoiding spurious variations between
  the models of the grid.

#### Local and greedy searches

- [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  gains a greedy search of the global maximum of the potential, with
  `search = "greedy"`. For each `alpha`, the models are computed in
  decreasing order of `beta`, from the large `beta` configuration and
  then each one from the maximum of the previous `beta`, and a local
  search kills, reactivates or swaps destinations as long as the
  potential increases, accepting the first improving move or, with
  `improvement = "best"`, the best move of each round. Each model is
  then restarted from the maxima of its neighbours on the grid. On the
  grids of the European and French cities case studies of the package
  website, it finds better maxima than 100 random starts in less than
  half the time.
- the options of the greedy search are set with the new function
  [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md):
  - by default, each round of the local search tries all the kills and
    all the reactivations of destinations for up to 100 destinations
    (`max_trials` is the number of destinations, between 20 and 100);
  - a reactivated destination starts by default as the smallest active
    one (`activation_weight = "min"`), and the ascent that follows a
    reactivation starts with a short step (`activation_first_step`), so
    that the destination is not projected back to zero by a long first
    step;
  - optional random restarts (`random_restarts`), from random faces of
    the simplex with about as many active destinations as the best
    maximum, and optional restarts around the best maximum
    (`perturbation_restarts`), which remove a few of its active
    destinations and add a few inactive ones at random
    (`perturbation_size`), follow the local search.
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  gains a `search` argument: with `search = "local"`, the best run of
  the starting points is improved by the local search of the greedy
  search of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  with the options given by the new `greedy_control` argument (see
  [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)).
  Its ascents are recorded as runs in the logs of the model (see
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)).
- a printed model computed by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  says how it was selected (best of how many runs, from starting points
  or of a local search, how many distinct final configurations, how many
  runs reached the selected one) and what kind of maximum of the
  potential it is: the global maximum for `alpha <= 1`, a local maximum,
  not necessarily the global one, for `alpha > 1`, with a pointer to
  several starting points and to `search = "local"`.

#### Runs and their final configurations

- [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  summarises the runs of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  one row per starting point (or ascent of the local or greedy search):
  final potential, iterations, status and final configuration (number of
  active destinations and identifier shared by the runs that reach the
  same configuration), and identifies the selected run. Final
  configurations are compared with a tolerance that defaults to the
  square root of the convergence `precision` and can be changed
  afterwards in
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
  together with the activity threshold of the destinations.
- [`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
  returns the models of the individual runs, when they are kept
  (`keep_runs = TRUE` in
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  and in
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  with its new `keep_runs` argument), with the location data (names,
  positions and variables) of the main model. `sim_runs(unique = TRUE)`
  returns one model per distinct final configuration, the best run of
  each, and
  [`sim_df_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_df_runs.md)
  combines these models with their summaries in a `sim_df`.
- as distinct but similar maxima generally have different active
  destinations, which no tolerance can group,
  [`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
  and
  [`sim_df_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_df_runs.md)
  also select the best runs (or configurations) by their potential:
  `top` keeps the `top` best ones and `max_loss` those that lose at most
  this potential relative to the best one, per unit of production (which
  does not depend on the scale of the productions nor on a shift of the
  costs, see
  [`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)),
  or relative to the best potential with `loss_type = "relative"`.
- [`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)
  lists the distinct final configurations of the runs of a model
  (starting points, local or greedy search) by decreasing potential and
  compares each one with the best one: potential it loses per unit of
  production, share of the attractiveness at other destinations,
  destinations lost and gained. It measures the lead of the selected
  model over its competitors.
- [`summary()`](https://rdrr.io/r/base/summary.html) methods for the
  results of
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  and
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
  describe the runs (distinct configurations found and their losses,
  share of the runs that reach the best one, convergence) and the
  iterations (convergence rate of the duality gap, line search, changes
  of the number of active destinations).

### Analyses of the equilibria

- [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
  and
  [`grid_sim_active()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_active.md)
  identify the active destinations of a model or of a collection of
  models, those whose rescaled attractiveness is larger than a
  threshold. This is the definition used by
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md),
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  and
  [`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md).
  It is needed for `alpha < 1`, where all the attractivenesses are
  positive but some are astronomically small. The threshold is set by
  the new `active_tolerance` argument of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  whose default is given by the `blvim.active_tolerance` option (`1e-5`
  when it is not set), and stored in the models: the functions that
  analyse a model use it by default.
- [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  analyses the linear stability of an equilibrium under the linear
  Boltzmann–Lotka–Volterra dynamics: eigenvalues and eigenvectors for
  the perturbations that leave `sum(kappa * Z)` unchanged, transverse
  rates of the inactive destinations, stability margin and slowest
  direction of return to the equilibrium.
  [`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md)
  and
  [`grid_sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_stability_margin.md)
  return the stability margin of one or several models
  ([\#29](https://github.com/fabrice-rossi/blvim/issues/29)).
- [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  computes the derivatives of the attractivenesses at equilibrium with
  respect to `alpha` and `beta`
  ([\#29](https://github.com/fabrice-rossi/blvim/issues/29)):
  - with `elasticity = TRUE`, it gives instead their elasticities
    (relative change of the attractiveness per relative change of the
    parameter), which do not depend on the units and compare the
    parameters and the destinations;
  - with `cost_parameter = "cost_scale"`, the second parameter is the
    cost scale `1 / beta`;
  - with `cost_parameter = "beta/alpha"`, the parameters are `alpha` and
    `beta / alpha`, the derivative with respect to `alpha` being taken
    at fixed `beta / alpha`: the trips depend on the weights
    `Z_j exp(-(beta / alpha) c_ij)` of the destinations, and `alpha`
    alone sets how strongly they concentrate on the largest ones, while
    a change of `alpha` at fixed `beta` also changes these weights.
- [`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md)
  computes the Jacobian of the residual map with respect to the
  attractivenesses, or, with `active_only = TRUE`, of the model
  restricted to its active destinations.
- [`summary()`](https://rdrr.io/r/base/summary.html) methods for spatial
  interaction models, SIM data frames and sensitivity analyses:
  - the summary of a model gives its size, total flow, mean cost of the
    trips, diversity of the destination flows (an effective number of
    destinations), terminals and main destinations, and, for a model of
    [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
    its convergence, active destinations, potential and the lead of the
    selected configuration over the second best one of the runs (see
    [`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md));
  - the summary of a SIM data frame summarises its columns other than
    the models, then the collection of models as
    [`summary.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_list.md)
    does ([`summary()`](https://rdrr.io/r/base/summary.html) used to
    summarise the models as a column of the data frame, which garbled
    the output);
  - the summary of
    [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
    gives the most sensitive destinations to each parameter and the
    correlation between the two parameters;
  - [`summary()`](https://rdrr.io/r/base/summary.html) returns the
    objects of
    [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
    and
    [`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
    themselves, whose printed form is already a summary.
- [`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md)
  computes the mean cost of the trips of a model (for instance their
  mean duration with travel times as costs),
  [`grid_mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/grid_mean_cost.md)
  the mean costs of a collection of models, and the data frames produced
  by
  [`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
  include them in a new `mean_cost` column (after `diversity`).
- [`calibrate_beta()`](https://fabrice-rossi.github.io/blvim/reference/calibrate_beta.md)
  gives the values of `beta` at which the trips of the static model with
  equal attractivenesses reach a target mean cost or a target share of
  local trips (the trips to the cheapest destination of their origin),
  to choose a range of meaningful values of `beta` for a data set before
  computing the equilibria.

### Location data

- spatial interaction models can store variables of their origin and
  destination locations (e.g. their population or their region), as data
  frames with one row per location, given by the `variables` component
  of `origin_data` and `destination_data` or set afterwards with the new
  functions
  [`origin_variables()`](https://fabrice-rossi.github.io/blvim/reference/origin_variables.md),
  [`destination_variables()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md)
  and
  [`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)
  (and their replacement versions). Like the names and the positions,
  they are shared by the models of a `sim_list` (e.g. built by
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)).
  The
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  methods (for a model, a `sim_list`, a stability analysis and a
  sensitivity) include them as columns prefixed by `origin_` and
  `destination_` with the new `with_variables = TRUE` parameter, for
  instance to add custom layers to the plots.
- the location data accessors
  ([`origin_names()`](https://fabrice-rossi.github.io/blvim/reference/origin_names.md),
  [`destination_names()`](https://fabrice-rossi.github.io/blvim/reference/destination_names.md),
  [`location_names()`](https://fabrice-rossi.github.io/blvim/reference/location_names.md),
  the corresponding `*_positions()` and `*_variables()` functions and
  their replacement versions) support `sim_df` objects: they read and
  modify the location data of the `sim_list` column, without recomputing
  the other columns.
- [`location_data()`](https://fabrice-rossi.github.io/blvim/reference/location_data.md)
  builds the location data given to
  [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  (`origin_data` and `destination_data`) from the columns of a data
  frame, chosen with the tidy selection of the tidyverse (names,
  positions and variables), or from an `sf` object of points, whose
  coordinates give the positions.

### Graphical representations

#### Representations of a model

- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  represent the nodal structure of non-bipartite models with
  `flows = "nodal"`: only the nodal flows of Nystuen and Dacey (see
  [`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md))
  are drawn, which shows the catchment areas of the destinations, for
  instance combined with their attractivenesses
  (`show_attractiveness = TRUE`).
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  extracts the corresponding data.
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  represent the main flows of all the models, bipartite or not, with
  `flows = "main"`: the flows of each origin to its main destinations,
  those that receive at least `1 - main_tolerance` times its largest
  flow (new argument `main_tolerance`, 0.1 by default), so that ties and
  near ties give several flows from the same origin. The flow of a
  location to itself competes as any other flow, but is not drawn on the
  maps. The new function
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)
  extracts the main flows, in the format of
  [`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md),
  and
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  the corresponding data.
- [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md)
  represents any value attached to the destinations or to the origins of
  a model (`locations`), with a bar plot or a map, for instance the
  difference between the incoming flows of two models or the productions
  of a bipartite model: on the map, the area of the disks is
  proportional to the absolute values and their colour gives the sign.
  The value is evaluated with data masking in the variables of the
  locations (e.g. `location_autoplot(model, population / 1000)`).
  Categorical values (factors, character or logical vectors) are shown
  with a dot plot or with disks of constant size coloured by the value.
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for a model and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  gain the arguments `disk_colour_by` and `flow_colour_by`, which colour
  the disks and the arrows of the maps by a value while their sizes and
  widths keep showing the flows. `disk_colour_by` is evaluated with data
  masking in the variables of the locations of the disks
  (e.g. `disk_colour_by = region`), `flow_colour_by` in the columns of
  the individual flows, where the variables are prefixed by the end of
  the flow (e.g. `flow_colour_by = destination_region`, or
  `origin_region == destination_region`) and the indexes and the names
  of the locations are always available (e.g. the catchment areas of the
  nodal flows with `flow_colour_by = factor(destination_idx)`). See the
  section “Colours mapped to values” of
  [`?autoplot.sim`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
  [`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
  and
  [`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md).
- the maps of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for a model, a `sim_list`, a `sim_stability` and a `sim_sensitivity`,
  of
  [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md),
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  gain a `background` argument: a ggplot2 layer or a list of layers
  drawn below all the layers of the map, for instance the borders of
  regions with `geom_sf(data = borders)` or an image with
  [`annotation_raster()`](https://ggplot2.tidyverse.org/reference/annotation_raster.html).
  The layers do not inherit the aesthetics of the map and are repeated
  in all the panels; the limits of the map remain those of the locations
  (unless `adjust_limits = TRUE`), the background being clipped instead
  of removed.

#### Collections of models

The variability plots of the collections of models
([`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
for a `sim_list` and
[`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md))
have been revised:

- the quantiles are encoded by nested squares (flow matrices) or disks
  (maps): a light blue square or disk for the upper quantile, a dark
  blue one for the lower quantile and the black outline of the median,
  instead of three outlines, with a legend that explains the encoding.
- the flows can be drawn on a map (`flows = "full"` with
  `with_positions = TRUE`), which previously fell back to the matrix
  with a warning: arrows whose width is proportional to the median of
  the flows, over light blue lines whose width is proportional to their
  upper quantile. The arrows have the parameters of the maps of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  (`flow_transform`, `flow_linewidth`, `flow_alpha` and the layer
  parameters in `...`).
- the new `flows = "activity"` shows the share of the models in which
  each destination is active (see
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)),
  with a bar plot or a map, often the main variation of the destinations
  in a collection of models.
- the new `flows = "nodal"` (non-bipartite models) and `flows = "main"`
  (with `main_tolerance`) show the share of the models in which each
  flow is a nodal or a main flow, with a matrix or, with
  `with_positions = TRUE`, arrows whose width gives the share on a fixed
  scale from 0 to 1.
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for a `sim_list` extracts the nodal and main flows of each model.
- the new `flows = "presence"` shows in the same way the share of the
  models in which each flow is present, i.e. carries at least
  `presence_threshold` of the trips of its origin (5% by default): which
  flows are certain in the collection and which ones appear only in some
  models, whatever their size.
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for a `sim_list` extracts the present flows of each model.
- the new `flows = "coactivation"` shows with a heatmap how the activity
  of the destinations varies jointly: destinations active together or in
  alternation, which reveals competitions between centres that the
  shares of activity cannot show. The measure is the correlation of the
  activity of the destinations or, with
  `coactivation_measure = "conditional"`, the share of the models in
  which a destination is active among those in which another one is
  active, which shows the nesting of the centres. Only the destinations
  whose activity varies in at least `coactivation_min_variation` of the
  models are shown. The values are written in the cells for up to 20
  destinations (`coactivation_values`), the heatmap being read by its
  colours beyond. The new function
  [`grid_sim_coactivation()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_coactivation.md)
  computes these measures.

#### Analyses and diagnostics

- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  methods for the results of
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  show the spectrum of the linear dynamics around an equilibrium
  (eigenvalues and transverse rates) or one of its eigenvectors (the
  slowest direction by default), with a bar plot or, with
  `with_positions = TRUE`, on a map of the destinations.
- similar methods for the results of
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  (now objects of class `sim_sensitivity`) show the derivatives of the
  attractivenesses with respect to `alpha` and `beta` in two panels (or
  one, selected with `parameter`), with bar plots or maps. On the maps,
  the area of a disk is the absolute value of the derivative divided by
  the largest one of its panel (the derivatives have different units),
  or the absolute value of the elasticity, on the same scale in both
  panels.
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods for the results of
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  and
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
  show the final potentials of the runs (by decreasing value, or as a
  function of their number of evaluations) and the iterations (duality
  gap, distance to the final potential, steps of the line search, number
  of active destinations).

#### Lines and disks

- in the position-based representations of the flows of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md),
  the segments stop at the border of the disks drawn with
  `show_destination`, `show_attractiveness` or `show_production`,
  whatever the size scale: the flows keep their arrowheads when disks
  are shown. The two directions of a two-way flow are drawn side by
  side, and the arrowheads grow with the width of the lines. The new
  parameters `gap` and `separation` (in `...`) set the space left around
  the disks and between the two directions, and `exclusion_radius` (1.5
  mm by default, or a grid unit relative to the panel) keeps the
  segments away from the locations, with or without disks, so that the
  arrowheads that converge on a location do not overlap.
- the new `flow_linewidth` parameter of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  sets the range of the widths of the lines that represent the
  individual flows on the maps. The lines are thinner by default, from 0
  for the smallest flow to 1.5 for the largest one (from 0.25 for the
  nodal flows). It replaces the addition of a linewidth scale to the
  plot, which now replaces the default scale of the flows with a
  message.
- the new `flow_transform` parameter of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  transforms the scale that represents the individual flows (width of
  the lines on the maps, colour of the cells of the matrices), e.g.
  `flow_transform = "sqrt"` to reveal the smaller flows when the flows
  are concentrated on a few destinations.
- the new `flow_alpha` parameter of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  sets the transparency of the segments of the maps, for instance to
  keep the names readable where they cross the arrows. It is 1 by
  default: the segments drawn with disks are no longer semi-transparent.
  It replaces the `alpha` parameter in `...`, which is deprecated.
- the areas of the disks of the maps are proportional to the values they
  represent
  ([`ggplot2::scale_size_area()`](https://ggplot2.tidyverse.org/reference/scale_size.html)),
  as were those of the maps of signed values: a zero value no longer
  gets a small disk. This applies to all the maps of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html),
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md),
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  and
  [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md),
  including the nested circles of the collections, whose documentation
  wrongly said that their diameters were proportional to the values. All
  the functions that draw disks have two new parameters: `disk_size`,
  the size of the largest disk (6 by default), and `disk_alpha`, their
  transparency (1 by default: the disks of the flow maps are no longer
  grey and semi-transparent). Use `disk_size` rather than adding a size
  scale, which replaces the area scale with a message.

#### Colours

- new parameters set the colours of the figures, each as a single colour
  or as a vector of colours named after the categories it colours:
  - `flow_colour`: the arrows of the maps of
    [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
    and
    [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md).
    It replaces the `colour` parameter in `...`, which is deprecated;
  - `disk_colour`: the disks of a single kind, in the maps of
    [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html),
    [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
    and
    [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md)
    and in the activity maps of the collections;
  - `location_colours = c(origin = , destination = )`: the productions
    and the destination values when both are shown on the flow maps of
    bipartite models;
  - `sign_colours = c("+" = , "-" = )`: the maps of signed values of
    [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md)
    and of
    [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
    for the results of
    [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
    and
    [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md);
  - `kind_colours = c(eigenvalue = , "transverse rate" = )`: the
    spectrum of
    [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
    for the results of
    [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md);
  - `quantile_colours = c(upper = , median = , lower = )`: the quantiles
    of the variability plots of
    [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
    for a `sim_list` and of
    [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md).
    Its median replaces the `colour` parameter in `...` of the flow maps
    of the collections, which is deprecated.

  The defaults keep the figures unchanged: the arrows and the disks of a
  single kind have the default colour of the theme (black with the
  default theme), the categories the colours of the default scales of
  ggplot2, and the quantiles light and dark blue around a median of the
  colour of the theme. The colour parameters are checked, and a warning
  is issued when they are given to a representation that does not use
  them.

#### Names of the locations

- with ggrepel, the names of the locations on all the maps are kept away
  from the disks, whatever their size, including the nested disks of the
  collections
  ([`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for a `sim_list` and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)).
- with ggrepel, the names of the flow maps
  ([`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for a model and for a `sim_list`,
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md))
  are kept away from the largest arrows, those whose flow is at least
  the fraction `name_avoid_flows` of the largest drawn flow (0.25 by
  default, the medians for the collections), instead of sitting under
  them. The default value is given by the package option
  `blvim.name_avoid_flows` (`options(blvim.name_avoid_flows = NA)`
  disables the repulsion), and the width of the avoided zones by the
  option `blvim.name_avoid_size`, both described in `?blvim-package`.
  The argument has no effect without ggrepel.
- the new `name_locations` argument of the same functions chooses the
  locations named on the flow maps: `"values"` (default) keeps the
  previous rule (the locations whose value is above `cut_off`), while
  `"all"` also names the locations at an end of a drawn arrow, so that
  every arrow starts and ends at a named location.
- in the matrix representations of the flows of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md),
  and in the bar plots of the destinations
  ([`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html),
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md),
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md),
  [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md),
  and the results of
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  and
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)),
  the names of the destinations are displayed vertically when they would
  overlap otherwise. The bar plots are therefore vertical, with the
  destinations in the order of the columns of the flow matrix:
  [`coord_flip()`](https://ggplot2.tidyverse.org/reference/coord_flip.html)
  is no longer needed, and would reverse this order.

### Parallel computing and performance

- the runs of the multiple starting points of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and the models of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  with the independent search are computed in parallel with the future
  framework when the future.apply package is installed and the plan set
  by
  [`future::plan()`](https://future.futureverse.org/reference/plan.html)
  has several workers. The results do not depend on the plan, and each
  worker uses a single thread of the linear algebra library. The greedy
  search of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  follows the values of `beta` of the different values of `alpha` in
  parallel, with an independent random stream for each value of `alpha`,
  so that its results do not depend on the plan either.
- with `progress = TRUE`, the progress of a parallel calculation of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  is reported by the workers with the progressr package, when it is
  installed (with the handlers of
  [`progressr::handlers()`](https://progressr.futureverse.org/reference/handlers.html),
  or a cli progress bar by default). With `search = "greedy"`, the
  progress bar of the models (phase 1/2) is followed by a cli progress
  bar of the neighbour restarts (phase 2/2), computed by the main
  process, started again at each pass.
- the models with less than 500 destinations are computed with a single
  thread of the linear algebra library, which is several times faster
  with a multi-threaded BLAS such as OpenBLAS. The new `blvim.threads`
  option sets the number of threads of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  and
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md),
  and the package options are documented in `?blvim-package`. The
  threads of a BLAS built with OpenMP are always controlled, those of
  the other builds when the suggested package RhpcBLASctl is installed;
  otherwise, a message of class `blvim_thread_control` explains how to
  set them.
- Armadillo no longer parallelises the element-wise operations of the
  C++ code with OpenMP. It brought no gain for the sizes of the models,
  and its threads competed with those of a multi-threaded BLAS: with
  both running as many threads as available cores, the gradient ascent
  could be dozens of times slower.
- the quantiles of the flows of a collection
  ([`quantile()`](https://rdrr.io/r/stats/quantile.html) for a
  `sim_list`, variability plots of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md))
  are computed with a single sort instead of one call to
  [`stats::quantile()`](https://rdrr.io/r/stats/quantile.html) per flow,
  with identical results: the variability plots of
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  are built about four times faster (before the drawing by ggplot2).
- [`c()`](https://rdrr.io/r/base/c.html), `[<-` and `[[<-` for a
  `sim_list` check the compatibility of the models once per collection
  instead of once per model, and no longer copy all the models:
  combining two collections of 100 models with 300 locations takes less
  than a millisecond instead of about 100 ms.

### Data sets

- new data sets on the archaeological sites of the Khabur Triangle
  during the Middle Bronze Age and the Iron Age, from Davies et
  al. (2014, <https://doi.org/10.1016/j.jas.2013.12.014>): the sites
  with their estimated sizes (`khabur_mba_sites`, `khabur_ia_sites`),
  the travel costs between them (`khabur_mba_costs`, `khabur_ia_costs`)
  and the waterways of the region (`khabur_rivers`), distributed under
  CC-BY by the authors of the paper.
- the borders of the departments of Île-de-France used by
  [`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md)
  are installed with the package
  (`system.file("extdata", "idf_departments.rds", package = "blvim")`,
  an sf object simplified from ADMIN EXPRESS, IGN, Etalab Open Licence
  2.0).
- the documentation of `french_cities_times` now gives the correct unit
  of the travel times (seconds, not minutes).

### Documentation

- the new
  [`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md)
  walks through a complete analysis of the retail centres of
  Île-de-France: choice of the cost scale, starting points (including a
  custom generator), checks of convergence, interpretation of an
  equilibrium, effect of the parameters and conversion factors. Its maps
  are drawn over the borders of the departments of Île-de-France.
- the theoretical vignette has been split.
  [`vignette("theory")`](https://fabrice-rossi.github.io/blvim/articles/theory.md)
  now focuses on the Harris and Wilson model, while the new
  [`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)
  presents the potential introduced by Osawa et al.
  <https://arxiv.org/abs/2011.06778v2> and the algorithms of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
- the new
  [`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
  analyses the stability of the equilibria under the
  Boltzmann–Lotka–Volterra dynamics and their sensitivity to the
  parameters, and explains how to read the eigenvalues and the
  eigenvectors
  ([\#29](https://github.com/fabrice-rossi/blvim/issues/29)).
- the new
  [`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
  gives an overview of the graphical tools: representations of one model
  (flows, destinations, maps, names), of the diagnostics of the
  algorithms, of the stability analysis and of collections of models,
  the data behind the figures and how to customise them.
- [`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
  uses the greedy search, shows the co-activation of the destinations,
  and its new section “Computing large grids” explains how to compute
  the models of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  in parallel with a future plan, with a progress bar and reproducible
  results.
- the European cities and French cities examples of
  [`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
  are now case studies on the package website, “Case study: road
  distances between European cities” and “Case study: bipartite flows
  between French cities”, which reduces the size and the check time of
  the package. A third case study explores the archaeological sites of
  the Khabur Triangle.
- the “Get started” entry of the package website leads to
  [`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md),
  and its reference index gathers the functions of the stability and
  sensitivity analyses in a new section. The README lists the main
  features and ends with a guide to the vignettes, and `?blvim-package`
  gives an overview of the main functions.
- the documentation has been proofread, with more cross-references
  between related functions and corrections of several inaccuracies.
- new logo, also used for the favicons of the website.

### Minor improvements and bug fixes

#### Computations and inputs

- the potential
  ([`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)
  and the selection of the best run of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)),
  the Jacobian of
  [`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md)
  and the quantities of
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  and
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  are computed without underflow at large `beta`.
  [`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)
  returned `-Inf` and
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  failed with several starting points when all the terms
  `exp(-beta * c_ij)` of an origin underflowed to zero
  ([\#36](https://github.com/fabrice-rossi/blvim/issues/36)).
- [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
  returned non-finite flows when all the terms `exp(-beta * c_ij)` of an
  origin underflowed to zero (e.g. costs above 800 with `beta = 1`): the
  terms of each origin are now scaled by their maximum, as in
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  and
  [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
  reject costs with missing values or `-Inf`, as well as origins whose
  costs are all infinite. Infinite costs remain allowed.
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  and
  [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
  validate all their inputs before any calculation. The attractivenesses
  (or starting points) `Z` must be finite and non-negative, and not all
  zero: a missing value gave an error of the C++ code and a negative
  value missing flows. In
  [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
  each origin must reach a destination with a positive attractiveness,
  as its flows are not defined otherwise. The productions `X` must be
  positive, as documented, `iter_max` must be a positive integer and
  `precision` and `epsilon` positive numbers. The location data
  (`origin_data` and `destination_data`) are also checked first: invalid
  data failed only once all the models were computed.
- for a non-bipartite model,
  [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  use the location data given in only one of `origin_data` and
  `destination_data` for both sides, as documented, also when the cost
  matrix has row and column names: these names completed the other side,
  so that the two sides differed and the call failed.
- [`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md)
  and the `converged` column of
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  now report the status of the algorithm: a gradient ascent that stops
  because its steps become negligible (`"stalled"`) or because the line
  search fails is no longer considered as converged.
- the gradient algorithms of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  could fail with the error “Cannot project within the specified
  precision” when started from a point with zero attractivenesses (for
  instance a face point of
  [`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)),
  in particular in bipartite models with small cost scales. Rounding
  errors of the initial projection turned the zeros into tiny positive
  values, leading to huge gradients. The starting points are now
  rescaled onto the simplex rather than projected, which also preserves
  the ratios of their attractivenesses, on which the flows depend: their
  zero attractivenesses stay zero whatever their scale (a projection
  spread a missing mass over all the destinations). The simplex
  projections also avoid catastrophic cancellations for huge values.
- [`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)
  with `definition = "renyi"` and `order = 0` returned the number of
  destinations, including those with a zero activity. It now returns the
  number of destinations with a positive activity, the limit of the
  Rényi diversity when the order tends to 0.
- [`grid_diversity()`](https://fabrice-rossi.github.io/blvim/reference/grid_diversity.md)
  ignored its `activity` argument and always used the destination flows.

#### Graphical representations

- [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  failed when the data frame of a panel was empty, for instance for the
  nodal flows of a model without nodal flow (all its locations are
  terminals) or when no flow of a model was above `cut_off`. Such a
  panel was then dropped from the figure, and the figure failed when all
  its panels were empty (e.g. the map of the main flows of models whose
  main flows all stay at their origin).
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  now draw an empty panel instead.
- [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  failed for the position-based representations of the flows with
  `with_names = TRUE` when no disks were shown. It now shows the names
  of the destinations, as
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html).
- [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  did not normalise the flows by origin by default, as documented
  (`normalisation = "origin"`), but only when `normalisation` was given:
  with unequal productions, the squares of its flow matrices could
  exceed their cells. It now checks `qmin`, `qmax` and the common
  parameters of the plots as
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  does for a `sim_list`.
- [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  failed with “invalid ‘times’ argument” when `key` was a factor with an
  unused level. The unused levels are now ignored.
- the logical parameters of the plots (`with_names`, `with_positions`,
  `show_destination`, etc.) of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html),
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  must be `TRUE` or `FALSE`, and `cut_off` a single non-negative number:
  `NA` or several values gave a base R error or were partly ignored.
- the additional parameters (`...`) of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  (for a model or a collection),
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  must be parameters of the layer of the arrows of the flow maps
  (`arrow`, `separation`, etc.): any other name, for instance a misspelt
  parameter or a parameter of the plot of a single model given for a
  collection (such as `show_destination` or `flow_colour`), is an error
  instead of being silently ignored, and a warning is issued when they
  are given for a figure that is not a flow map.
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for a collection and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  warn when `cut_off` is given for the bar plots or the crossbars of the
  destinations (without positions), which do not use it, as
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  does for a single model.

#### Collections and data frames

- the replacement operators `[<-` and `[[<-` of a `sim_df` follow the
  documented rules. `df[, "extra"] <- value` (no row index, a column
  other than the `sim_list` column) was silently ignored,
  `df[] <- value` failed, a partial replacement of the `sim_list` column
  (`df[1:2, "sim"] <- models`) failed instead of updating the core
  columns, and `df[1, "alpha"] <- value` modified a core column instead
  of being rejected. `df[[k]] <- value` failed when `k` was a new column
  number.
- a `sim_list` can no longer mix bipartite and non-bipartite models
  ([`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md),
  [`c()`](https://rdrr.io/r/base/c.html), `[<-` and `[[<-` reject them).
  The setters of the location data of a mixed collection broke the
  identical origin and destination data of its non-bipartite models.
- empty `sim_list` objects (such as `models[integer()]`) can be printed,
  their location data can be set, and
  [`grid_attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/grid_attractiveness.md),
  [`grid_destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/grid_destination_flow.md)
  and
  [`grid_is_terminal()`](https://fabrice-rossi.github.io/blvim/reference/grid_is_terminal.md)
  return matrices with no row and one column per destination, the other
  `grid_*()` functions empty vectors and
  [`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
  an empty data frame.
  [`median()`](https://rdrr.io/r/stats/median.html),
  [`quantile()`](https://rdrr.io/r/stats/quantile.html) and
  [`summary()`](https://rdrr.io/r/base/summary.html) report clearly that
  they need at least one model.
  [`sim_distance()`](https://fabrice-rossi.github.io/blvim/reference/sim_distance.md)
  failed for collections of less than two models.
- `location_names<-()` converts the names to character vectors, as
  `origin_names<-()` and `destination_names<-()` do, instead of
  rejecting numeric names. The location positions must be numeric
  matrices. The error messages of the names and positions checks name
  the faulty argument (they referred to a non-existent `values`
  argument).

#### Other changes

- a printed model gives its parameters `alpha` and `beta` with four
  significant digits (e.g. `1.546` instead of `1.54583333333333` for a
  value of a grid).
- improved test compatibility between different platforms.

## blvim 0.1.1

CRAN release: 2026-01-14

- Simplify examples in
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  to have them run in less than 5 seconds.

## blvim 0.1.0

- Initial CRAN submission.
