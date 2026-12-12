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
sim_sensitivity(sim, active_tolerance = NULL, ...)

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

## Value

an object of class `sim_sensitivity`: a \\p\times 2\\ matrix, where
\\p\\ is the number of destinations, with columns `alpha` and `beta`
containing the derivatives of the attractivenesses with respect to the
corresponding parameter, or `NA` when the equilibrium is not defined.
The positions and the variables of the destinations (see
[`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)
and
[`destination_variables()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md))
are kept in the `positions` and `variables` attributes for
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md)
and
[`fortify.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md).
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
#> 75056  1.349305e-03  -1.51548488
#> 13055  2.777844e-01 -29.25271114
#> 69123  0.000000e+00   0.00000000
#> 31555  3.530414e-03  -0.33332218
#> 06088 -1.196484e-01   7.58368788
#> 44109  1.903734e-03  -0.17844931
#> 34172 -1.671359e-01  21.25073120
#> 67482 -8.300914e-05   0.02645888
#> 33063 -1.248406e-04   0.07793389
#> 59350 -1.255935e-04   0.54316657
#> 35238 -1.930443e-03   0.02484328
#> 83137  0.000000e+00   0.00000000
#> 51454 -1.124958e-03   0.36669523
#> 42218  5.906819e-03   0.74578917
#> 76351 -3.015227e-04   0.66066140
```
