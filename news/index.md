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
  spatial interaction model.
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
  use the location data (names and positions) of the main model.
  [`summary()`](https://rdrr.io/r/base/summary.html) methods for the
  results of
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  and
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
  describe the runs (distinct configurations found, share of the runs
  that reach the best one, convergence) and the iterations (convergence
  rate of the duality gap, line search, changes of the number of active
  destinations, now recorded in the history).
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
  models, those whose rescaled attractiveness is larger than a threshold
  (`1e-5` by default). This is the definition used by
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md),
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  and
  [`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md).
  It is needed for `alpha < 1`, where all the attractivenesses are
  positive but some are astronomically small.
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
  the names of the destinations are displayed vertically when they would
  overlap otherwise.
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
  values, leading to huge gradients. Starting points on a face of the
  simplex now stay on that face, and the simplex projections avoid
  catastrophic cancellations for huge values.
- [`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)
  with `definition = "renyi"` and `order = 0` returned the number of
  destinations, including those with a zero activity. It now returns the
  number of destinations with a positive activity, the limit of the
  Rényi diversity when the order tends to 0.
- [`grid_diversity()`](https://fabrice-rossi.github.io/blvim/reference/grid_diversity.md)
  ignored its `activity` argument and always used the destination flows.
- [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  did not normalise the flows by origin by default, as documented
  (`normalisation = "origin"`), but only when `normalisation` was given:
  with unequal productions, the squares of its flow matrices could
  exceed their cells. It now checks `qmin`, `qmax` and the common
  parameters of the plots as
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  does for a `sim_list`.

## blvim 0.1.1

CRAN release: 2026-01-14

- Simplify examples in
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  to have them run in less than 5 seconds.

## blvim 0.1.0

- Initial CRAN submission.
