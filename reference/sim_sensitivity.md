# Sensitivity of an equilibrium of the Harris and Wilson model to its parameters

The function computes the derivatives of the attractivenesses at the
equilibrium computed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
with respect to the parameters \\\alpha\\
([`return_to_scale()`](https://fabrice-rossi.github.io/blvim/reference/return_to_scale.md))
and \\\beta\\
([`inverse_cost()`](https://fabrice-rossi.github.io/blvim/reference/inverse_cost.md)).
It returns `NA` when applied to spatial interaction models for which the
equilibrium is not defined.

## Usage

``` r
sim_sensitivity(sim, ...)

# S3 method for class 'sim'
sim_sensitivity(sim, ...)

# S3 method for class 'sim_blvim'
sim_sensitivity(
  sim,
  active_tolerance = NULL,
  cost_parameter = c("beta", "cost_scale", "beta/alpha"),
  elasticity = FALSE,
  ...
)

# S3 method for class 'sim_list'
sim_sensitivity(sim, ...)
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`) or a
  collection of spatial interaction models (an object of class
  `sim_list`)

- ...:

  additional parameters

- active_tolerance:

  `NULL` (default) or a positive number: threshold on the rescaled
  attractivenesses above which a destination is considered active.
  `NULL` uses the tolerance of the model (see the Tolerance of the
  active destinations section of
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md))

- cost_parameter:

  the second parameter of the derivatives: `"beta"` (default),
  `"cost_scale"` (\\1/\beta\\) or `"beta/alpha"` (see the Other
  parameters and elasticities section)

- elasticity:

  if `TRUE`, the function returns the elasticities of the
  attractivenesses instead of their derivatives (see the Other
  parameters and elasticities section). Defaults to `FALSE`

## Value

an object of class `sim_sensitivity`: a \\p\times 2\\ matrix, where
\\p\\ is the number of destinations, with columns `alpha` and `beta` (or
the column named by `cost_parameter`) containing the derivatives (or the
elasticities) of the attractivenesses with respect to the corresponding
parameter, or `NA` when the equilibrium is not defined. The positions
and the variables of the destinations (see
[`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)
and
[`destination_variables()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md))
are kept in the `positions` and `variables` attributes for
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md)
and
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md),
and the `elasticity` attribute says whether the values are elasticities.
For a `sim_list`, a list of such objects, one per model.

## Details

At a strict local maximum of the potential, the equilibrium
\\\mathbf{Z}^\*\\ is a smooth function of the parameters. Its derivative
with respect to \\\theta\\ (\\\alpha\\ or \\\beta\\) is given by the
implicit function theorem,

\$\$\frac{d\mathbf{Z}^\*}{d\theta}=-J_G^{-1}\frac{\partial
\mathbf{D}}{\partial\theta},\$\$

where \\J_G\\ is the Jacobian of the residual map
([`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md))
and the partial derivatives of the destination flows \\\mathbf{D}\\ are
taken at fixed attractivenesses. The computation is done on the model
restricted to the active destinations, as inactive destinations remain
inactive for small changes of the parameters (for \\\alpha\>1\\): their
derivatives are zero. For \\\alpha\<1\\, all the attractivenesses are
positive at the equilibrium, but the destinations below
`active_tolerance` (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md))
are also left out of the restricted model, with their negligible flows,
as in
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md):
their derivatives are set to zero. The derivatives satisfy
\\\sum_j\kappa_j dZ^\*\_j/d\theta=0\\, as \\\sum_j\kappa_j Z^\*\_j\\ is
equal to the total production whatever the parameters.

The derivatives become large close to a bifurcation, when the stability
margin
([`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md))
approaches zero. If \\J_G\\ is singular, the derivatives are `NA` with a
warning. The analysis is meaningful at an equilibrium only, i.e. for a
converged model (see
[`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md)).
See
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
for details.

## Other parameters and elasticities

The second parameter can be changed with `cost_parameter`:

- `"beta"` (default): the derivatives with respect to \\\alpha\\ (at
  fixed \\\beta\\) and to \\\beta\\ (at fixed \\\alpha\\);

- `"cost_scale"`: the derivative with respect to the cost scale
  \\1/\beta\\ (at fixed \\\alpha\\), in units of attractiveness per unit
  of cost, \\dZ^\*\_j/d(1/\beta)=-\beta^2dZ^\*\_j/d\beta\\. The
  derivative with respect to \\\alpha\\ does not change;

- `"beta/alpha"`: the derivatives in the parameters \\\alpha\\ and
  \\\gamma=\beta/\alpha\\. As the probability of a trip from \\i\\ to
  \\j\\ is proportional to \\(Z_j\exp(-\gamma c\_{ij}))^\alpha\\,
  \\\gamma\\ sets the weights \\Z_j\exp(-\gamma c\_{ij})\\ of the
  destinations and \\\alpha\\ how strongly the trips concentrate on the
  destinations of largest weight. A change of \\\alpha\\ at fixed
  \\\beta\\ changes both, which is why the derivatives with respect to
  \\\alpha\\ and \\\beta\\ are often strongly (negatively) correlated.
  Here, the derivative with respect to \\\alpha\\ is taken at fixed
  \\\gamma\\, \\dZ^\*\_j/d\alpha+\gamma dZ^\*\_j/d\beta\\, and the
  derivative with respect to \\\gamma\\ at fixed \\\alpha\\, \\\alpha
  dZ^\*\_j/d\beta\\.

With `elasticity = TRUE`, the function returns the elasticities
\\(dZ^\*\_j/d\theta)(\theta/Z^\*\_j)\\ instead of the derivatives: the
relative change of the attractiveness per relative change of the
parameter (e.g. in percents per percent). They do not depend on the
units of the costs and of the attractivenesses, and can be compared
between the parameters and between the destinations. They are defined
for the active destinations only: those of the inactive destinations are
set to zero, as their attractiveness remains zero. The elasticities with
respect to \\1/\beta\\ are the opposite of those with respect to
\\\beta\\, and those with respect to \\\beta/\alpha\\ are equal to them;
with `cost_parameter = "beta/alpha"`, the elasticity with respect to
\\\alpha\\ is the sum of the elasticities with respect to \\\alpha\\ and
\\\beta\\ of the default parameters: the relative change of the
attractiveness when both parameters increase by the same percentage.

## See also

[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md),
[`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)
and
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md)
for graphical representations

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
attractiveness <- rep(1, 15)
model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
  bipartite = FALSE
)
sim_sensitivity(model)
#>               alpha         beta
#> 75056  1.349302e-03  -1.51548359
#> 13055  2.777854e-01 -29.25286915
#> 69123  0.000000e+00   0.00000000
#> 31555  3.530426e-03  -0.33332259
#> 06088 -1.196487e-01   7.58374327
#> 44109  1.903769e-03  -0.17845632
#> 34172 -1.671366e-01  21.25082715
#> 67482 -8.300993e-05   0.02645931
#> 33063 -1.248521e-04   0.07793884
#> 59350 -1.255942e-04   0.54316685
#> 35238 -1.930470e-03   0.02484607
#> 83137  0.000000e+00   0.00000000
#> 51454 -1.124958e-03   0.36669479
#> 42218  5.906807e-03   0.74579398
#> 76351 -3.015216e-04   0.66066139
## in percents per percent, the return to scale at a fixed beta / alpha
sim_sensitivity(model, cost_parameter = "beta/alpha", elasticity = TRUE)
#>               alpha    beta/alpha
#> 75056 -0.0281555725 -0.0301702127
#> 13055 -0.0806065746 -0.2800789253
#> 69123  0.0000000000  0.0000000000
#> 31555 -0.0013700681 -0.0066628340
#> 06088 -0.0274839421  0.1499603130
#> 44109 -0.0007117515 -0.0035605158
#> 34172  0.1929490198  0.4704594349
#> 67482  0.0004046856  0.0005292049
#> 33063  0.0013716219  0.0015589169
#> 59350  0.0106898824  0.0108785373
#> 35238 -0.0024036654  0.0004979327
#> 83137  0.0000000000  0.0000000000
#> 51454  0.0056560774  0.0073463888
#> 42218  0.0119142506  0.0074743799
#> 76351  0.0127823304  0.0132353707
```
