# Identify the active destinations of a spatial interaction model

The function returns, for each destination location of a spatial
interaction model computed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
whether it is active. A destination \\j\\ is active when its rescaled
attractiveness

## Usage

``` r
sim_active(sim, ...)

# S3 method for class 'sim'
sim_active(sim, ...)

# S3 method for class 'sim_blvim'
sim_active(sim, active_tolerance = NULL, ...)

# S3 method for class 'sim_list'
sim_active(sim, active_tolerance = NULL, ...)
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`) or a
  collection of spatial interaction models (an object of class
  `sim_list`)

- ...:

  additional parameters (not used)

- active_tolerance:

  `NULL` (default) or a positive number: threshold on the rescaled
  attractivenesses above which a destination is considered active.
  `NULL` uses the tolerance of the model (see the Tolerance of the
  active destinations section)

## Value

a logical vector with one value per destination location, named by the
names of the destinations when they are available. In the case of a
`sim_list`, a logical matrix with one row per model and one column per
destination location.

## Details

\$\$U_j=\frac{\kappa_j Z_j}{\sum\_{k=1}^{p}\kappa_k Z_k}\$\$

is larger than `active_tolerance`, where \\Z_j\\ is the attractiveness
([`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md))
and \\\kappa_j\\ the conversion factor
([`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md))
of destination \\j\\. The rescaling makes the threshold independent of
the scale of the attractivenesses.

This is the definition used by
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
(number of active destinations and configurations of the runs),
[`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
(`n_active`),
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
and
[`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md)
with `active_only = TRUE`, which work on the model restricted to its
active destinations. For \\\alpha\geq 1\\, the gradient and sequential
quadratic programming algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
produce exact zeros for the inactive destinations, while the
Boltzmann-Lotka-Volterra algorithms make them only tend to zero. For
\\\alpha\<1\\, all the attractivenesses are positive at the equilibrium,
but some can be astronomically small: counting the positive
attractivenesses or destination flows does not identify the destinations
that matter.

The function returns `NA` values for spatial interaction models that are
not computed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
such as those of
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md).
Applied to a collection of spatial interaction models (an object of
class `sim_list`), it returns a logical matrix with one row per model
and one column per destination, as
[`grid_sim_active()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_active.md).

## Tolerance of the active destinations

The tolerance is set when the model is computed, by the
`active_tolerance` argument of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
and
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
whose default is the value of the `blvim.active_tolerance` option, or
`1e-5` when the option is not set (see
[`options()`](https://rdrr.io/r/base/options.html)). It is used during
the calculation (number of active destinations in the iteration
histories, configurations of the runs, moves of the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md))
and stored in the model. The functions that analyse a model use this
stored tolerance by default (`active_tolerance = NULL`), so that their
results are consistent with the calculation, whatever the current value
of the option. A different value can be given explicitly to each of
them. For a model without stored tolerance, the default is the current
value of the option. The options of the package are listed in
[blvim-package](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md).

## See also

[`grid_sim_active()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_active.md),
[`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md),
[`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md),
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
attractiveness <- rep(1, 15)
city_names <- list(names = french_cities$name[1:15])
model <- blvim(distances, production, 1.5, 1 / 100, attractiveness,
  bipartite = FALSE, origin_data = city_names, destination_data = city_names
)
sim_active(model)
#>         Paris     Marseille          Lyon      Toulouse          Nice 
#>          TRUE          TRUE          TRUE          TRUE         FALSE 
#>        Nantes   Montpellier    Strasbourg      Bordeaux         Lille 
#>         FALSE         FALSE          TRUE          TRUE         FALSE 
#>        Rennes        Toulon         Reims Saint-Étienne      Le Havre 
#>          TRUE         FALSE         FALSE         FALSE         FALSE 
## for alpha < 1, all the attractivenesses are positive, but some are tiny
model <- blvim(distances, production, 0.999, 1 / 500, attractiveness,
  bipartite = FALSE, origin_data = city_names, destination_data = city_names
)
signif(attractiveness(model), 2)
#>         Paris     Marseille          Lyon      Toulouse          Nice 
#>       6.4e+00       3.0e-01       6.5e+00       1.7e-28       2.1e-73 
#>        Nantes   Montpellier    Strasbourg      Bordeaux         Lille 
#>       1.3e-36       1.8e+00      2.1e-146       4.1e-35      4.6e-100 
#>        Rennes        Toulon         Reims Saint-Étienne      Le Havre 
#>       4.7e-46       4.0e-23       1.3e-34       1.7e-12       7.1e-62 
sim_active(model)
#>         Paris     Marseille          Lyon      Toulouse          Nice 
#>          TRUE          TRUE          TRUE         FALSE         FALSE 
#>        Nantes   Montpellier    Strasbourg      Bordeaux         Lille 
#>         FALSE          TRUE         FALSE         FALSE         FALSE 
#>        Rennes        Toulon         Reims Saint-Étienne      Le Havre 
#>         FALSE         FALSE         FALSE         FALSE         FALSE 
```
