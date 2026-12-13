# Changelog

## blvim (development version)

### Breaking changes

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
  `alpha >= 1` and a Newton method for `alpha < 1` (see below). It is
  much faster than the historical Boltzmann–Lotka–Volterra updates,
  which remain available with `algorithm = "linear"` (the previous
  default) and `algorithm = "quadratic"`. These now warn when `alpha` is
  so close to 1 (from below, or from both sides for `"linear"`) that
  they may not converge within `iter_max` iterations. As the potential
  has in general several local maxima for `alpha > 1`, the new default
  can reach a different equilibrium from the same starting point.
- the convergence of the `"linear"` and `"quadratic"` algorithms is now
  assessed with the duality gap used by the gradient algorithms,
  evaluated at each iteration on the normalised attractivenesses (and,
  for `"quadratic"`, with the relative residual of the constraint
  `sum(kappa * Z) = sum(X)`). The previous test, based on the norm of
  the update, depended on the scale of the attractivenesses and on
  `epsilon`, and could be fooled by slow phases of the iterations.
  `precision` now has the same meaning for all algorithms. The returned
  flows and attractivenesses now correspond to the same iterate. The
  iterations stop early, with the status `"slow convergence"`, when the
  estimated convergence rate shows that the precision cannot be reached
  within `iter_max` iterations. For `alpha < 1`, a destination with a
  zero attractiveness keeps it with both update rules, while the
  equilibrium has positive attractivenesses only: started on a face of
  the simplex, the algorithms now stop immediately with the status
  `"stuck on a face"`. The `conv_check` argument of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  is deprecated and ignored.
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
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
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

### New features

#### Potential and gradient algorithms

Most of the new features are based on the potential introduced by Osawa,
Akamatsu, and Kogure in a recent paper
(<https://arxiv.org/abs/2011.06778v2>).

- [`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)
  computes the potential of a spatial interaction model using the
  definition proposed by Osawa, Akamatsu, and Kogure. The potential is
  also included in the data frames produced by
  [`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md).
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  now support new algorithms to find an equilibrium. The new default,
  `"automatic"`, uses a projected gradient ascent on the potential for
  `alpha >= 1`, in the geometry of rescaled attractivenesses that sum to
  one. For `alpha < 1`, where the potential is strictly concave, it uses
  a Newton method in the logarithms of the attractivenesses, which
  reaches the unique equilibrium in a few iterations, even when some
  attractivenesses are astronomically small (the projected gradient
  ascent cannot be used in this case). `"gradient_z"` is a projected
  gradient ascent in the geometry of the attractivenesses (for
  `alpha >= 1` only).
- [`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
  gives details about the behaviour of the iterative algorithms for
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  (stopping status, final duality gap, number of evaluations and, for
  `"linear"` and `"quadratic"`, estimated convergence rate) while
  [`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
  can be used to set the parameters of the line search used in the
  projected gradient ascent methods.
- [`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
  also accepts an arbitrary diagonal `preconditioner` for the gradient
  algorithms, given as one strictly positive value per destination
  location. It changes the path followed by the algorithms (and
  therefore possibly the local maximum they reach), while the initial
  step `rho_init` keeps the same meaning.
- [`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
  gains a `first_step` parameter, the maximal length of the first trial
  step of the gradient algorithms: a short first step keeps the ascent
  close to its starting point, after which the step grows as usual up to
  `rho_init`.
- all the algorithms of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  can record the history of their iterations (duality gap, potential,
  line search steps, etc.) using
  `blvim_gradient_control(history = TRUE)`. The new function
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
  returns this history for the models kept by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md).
  When applied to a `sim_list` (or with
  [`grid_sim_history()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_history.md)),
  it returns the histories of all the models in a single data frame.
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  now support multiple ways to specify the initial values of the
  attractivenesses of the destination locations. In particular, an
  automatically balanced vector of values is used when the initial
  attractivenesses are not provided. When multiple initial
  configurations are provided, the functions select the best solution,
  that is the one with the largest potential. For `alpha < 1`, where the
  equilibrium does not depend on the starting point, the default
  algorithm uses only the first one and says so in a message (a single
  message for the whole grid in
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  which also gives the warning about the slow algorithms once).
  Summaries of the individual runs are available with
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
  the corresponding models with
  [`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
  (when they are kept) and the initial attractivenesses with
  [`initial_attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/initial_attractiveness.md).
- Initial values for
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  can now be generated by arbitrary generators, using the new function
  [`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
  to specify the generator and its parameters. The default
  [`blvim_simplex_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_simplex_initialise.md)
  uses the new function
  [`sample_weighted_simplex()`](https://fabrice-rossi.github.io/blvim/reference/sample_weighted_simplex.md)
  to sample, in a structured way, the simplex associated with the
  spatial interaction model. Its `support_size` argument prescribes the
  number of positive coordinates of each point, on faces drawn at random
  among those of this size.
- [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  gains a `shared_start` argument: when `TRUE`, a generator of initial
  values is evaluated only once and the same starting points are used
  for all the pairs of parameters, avoiding spurious variations between
  the models of the grid.
- [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  gains a `keep_runs` argument, passed to
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  to keep the complete fitted models of all the runs (see
  [`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)).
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
  so that its results do not depend on the plan either. With
  `progress = TRUE`, the progress of a parallel calculation of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  is reported by the workers with the progressr package, when it is
  installed (with the handlers of
  [`progressr::handlers()`](https://progressr.futureverse.org/reference/handlers.html),
  or a cli progress bar by default). With `search = "greedy"`, the
  progress bar of the models (phase 1/2) is followed by a cli progress
  bar of the neighbour restarts (phase 2/2), computed by the main
  process, started again at each pass.
- the logs of the runs of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  (see
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md))
  identify the final configuration of each run (number of active
  destinations and identifier shared by the runs that reach the same
  configuration) and the selected run. Final configurations are compared
  with a tolerance that defaults to the square root of the convergence
  `precision` and can be changed afterwards in
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
  together with the activity threshold of the destinations.
  `sim_runs(unique = TRUE)` returns one model per distinct final
  configuration, the best run of each.
  [`sim_df_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_df_runs.md)
  combines these models with their summaries in a `sim_df`. The models
  returned by
  [`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
  use the location data (names, positions and variables) of the main
  model. As distinct but similar maxima generally have different active
  destinations, which no tolerance can group,
  [`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
  and
  [`sim_df_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_df_runs.md)
  also select the best runs (or configurations) by their potential:
  `top` keeps the `top` best ones and `potential_gap` those whose
  potential is within this relative gap of the best one.
  [`summary()`](https://rdrr.io/r/base/summary.html) methods for the
  results of
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  and
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
  describe the runs (distinct configurations found, share of the runs
  that reach the best one, convergence) and the iterations (convergence
  rate of the duality gap, line search, changes of the number of active
  destinations, now recorded in the history).
- [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  gains a greedy search of the global maximum of the potential, with
  `search = "greedy"`: for each `alpha`, the models are computed in
  decreasing order of `beta`, from the large `beta` configuration and
  then each one from the maximum of the previous `beta`, and a local
  search kills, reactivates or swaps destinations as long as the
  potential increases, accepting the first improving move or, with
  `improvement = "best"`, the best move of each round. Optional random
  restarts (`random_restarts`), from random faces of the simplex with
  about as many active destinations as the best maximum, follow the
  local search. A reactivated destination starts by default as the
  smallest active one (`activation_weight = "min"`), and the ascent that
  follows a reactivation starts with a short step
  (`activation_first_step`), so that the destination is not projected
  back to zero by a long first step. Each model is then restarted from
  the maxima of its neighbours on the grid. On the grids of
  [`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md),
  it finds better maxima than 100 random starts in less than half the
  time. Its options are set with the new function
  [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md).
  By default, each round of the local search tries all the kills and all
  the reactivations of destinations for up to 100 destinations
  (`max_trials` is the number of destinations, between 20 and 100).
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  gains a `search` argument: with `search = "local"`, the best run of
  the starting points is improved by the local search of the greedy
  search of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  (kills, reactivations and swaps of destinations, optional random
  restarts), with the options given by the new `greedy_control` argument
  (see
  [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)).
  Its ascents are recorded as runs in the logs of the model (see
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)).
- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  now support conversion factors between attractivenesses and incoming
  flows, together with the new function
  [`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md).
- [`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md)
  computes the Jacobian of the residual map with respect to the
  attractivenesses.
- [`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md)
  gains an `active_only` argument to compute the Jacobian of the model
  restricted to its active destinations.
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
  return the stability margin of one or several models.
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  computes the derivatives of the attractivenesses at equilibrium with
  respect to `alpha` and `beta`
  ([\#29](https://github.com/fabrice-rossi/blvim/issues/29)).

#### Location data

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

#### Graphical representations

- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  represent the nodal structure of non bipartite models with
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
  mm by default) keeps the segments away from the locations, with or
  without disks, so that the arrowheads that converge on a location do
  not overlap.
- the new `flow_transform` parameter of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  transforms the scale that represents the individual flows (width of
  the lines on the maps, colour of the cells of the matrices), e.g.
  `flow_transform = "sqrt"` to reveal the smaller flows when the flows
  are concentrated on a few destinations.
- the new `flow_linewidth` parameter of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  sets the range of the widths of the lines that represent the
  individual flows on the maps (`c(0, 1.5)` by default, `c(0.25, 1.5)`
  for the nodal flows). It replaces the addition of a linewidth scale to
  the plot, which now replaces the default scale of the flows with a
  message.
- the new `flow_alpha` parameter of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  sets the transparency of the segments of the maps, for instance to
  keep the names readable where they cross the arrows. It is 1 by
  default: the segments drawn with disks are no longer semi-transparent.
  It replaces the `alpha` parameter in `...`, which is deprecated.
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
- with ggrepel, the names of the locations on all the maps are kept away
  from the disks, whatever their size, including the nested disks of the
  collections
  ([`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for a `sim_list` and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)).
- the variability plots of the collections of models
  ([`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  for a `sim_list` and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md))
  have been revised:
  - the quantiles are encoded by nested squares (flow matrices) or disks
    (maps): a light blue square or disk for the upper quantile, a dark
    blue one for the lower quantile and the black outline of the median,
    instead of three outlines, with a legend that explains the encoding;
  - the flows can be drawn on a map (`flows = "full"` with
    `with_positions = TRUE`), which previously fell back to the matrix
    with a warning: arrows whose width is proportional to the median of
    the flows, over light blue lines whose width is proportional to
    their upper quantile. The arrows have the parameters of the maps of
    [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
    (`flow_transform`, `flow_linewidth`, `flow_alpha` and the layer
    parameters in `...`);
  - the new `flows = "activity"` shows the share of the models in which
    each destination is active (see
    [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)),
    with a bar plot or a map, often the main variation of the
    destinations in a collection of models;
  - the new `flows = "nodal"` (non bipartite models) and
    `flows = "main"` (with `main_tolerance`) show the share of the
    models in which each flow is a nodal or a main flow, with a matrix
    or, with `with_positions = TRUE`, arrows whose width gives the share
    on a fixed scale from 0 to 1.
    [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
    for a `sim_list` extracts the nodal and main flows of each model.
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
  and
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  methods for the results of
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  show the spectrum of the linear dynamics around an equilibrium
  (eigenvalues and transverse rates) or one of its eigenvectors (the
  slowest direction by default), with a bar plot or, with
  `with_positions = TRUE`, on a map of the destinations. Similar methods
  for the results of
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  (now objects of class `sim_sensitivity`) show the derivatives of the
  attractivenesses with respect to `alpha` and `beta` in two panels (or
  one, selected with `parameter`), with bar plots or maps.
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods for the results of
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  and
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
  show the final potentials of the runs (by decreasing value, or as a
  function of their number of evaluations) and the iterations (duality
  gap, distance to the final potential, steps of the line search, number
  of active destinations).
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

### Documentation

- the new
  [`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md)
  walks through a complete analysis of the retail centres of
  Île-de-France: choice of the cost scale, starting points (including a
  custom generator), checks of convergence, interpretation of an
  equilibrium, effect of the parameters and conversion factors.
- the theoretical vignette has been split.
  [`vignette("theory")`](https://fabrice-rossi.github.io/blvim/articles/theory.md)
  now focuses on the Harris and Wilson model, while the new
  [`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)
  presents the potential introduced by Osawa et al.
  <https://arxiv.org/abs/2011.06778v2> and the projected gradient ascent
  algorithms of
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
- the French cities example of
  [`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
  is now a case study on the package website, “Case study: bipartite
  flows between French cities”, which reduces the size and the build
  time of the package.
- the new section “Computing large grids” of
  [`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
  explains how to compute the models of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  in parallel with a future plan, with a progress bar and reproducible
  results.
- the documentation has been proofread, with more cross-references
  between related functions and corrections of several inaccuracies.

### Minor improvements and bug fixes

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

- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  and
  [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
  reject costs with missing values or `-Inf`, as well as origins whose
  costs are all infinite. Infinite costs remain allowed.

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

- new logo, also used for the favicons of the website.

- the position-based representations of the flows of
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  use thinner lines by default, from 0 for the smallest flow to 1.5 for
  the largest one (from 0.25 for nodal flows).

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

- the documentation of `french_cities_times` now gives the correct unit
  of the travel times (seconds, not minutes).

- improved test compatibility between different platforms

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

- Armadillo no longer parallelises the element-wise operations of the
  C++ code with OpenMP. It brought no gain for the sizes of the models,
  and its threads competed with those of a multi-threaded BLAS: with
  both running as many threads as available cores, the gradient ascent
  could be dozens of times slower.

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

## blvim 0.1.1

CRAN release: 2026-01-14

- Simplify examples in
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  to have them run in less than 5 seconds.

## blvim 0.1.0

- Initial CRAN submission.
