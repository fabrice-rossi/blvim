# Compute the Jacobian of the residual map G

The function computes the Jacobian matrix of the residual map with
respect to the attractivenesses. The function returns `NA` when applied
to spatial interaction models for which the map is not defined.

## Usage

``` r
# S3 method for class 'sim_blvim'
sim_residual_jacobian(sim, active_only = FALSE, active_tolerance = NULL, ...)

sim_residual_jacobian(sim, ...)
```

## Arguments

- sim:

  a spatial interaction model, an object of class `sim`

- active_only:

  if `TRUE`, the Jacobian is computed for the model restricted to the
  active destinations (default `FALSE`)

- active_tolerance:

  `NULL` (default) or a positive number: threshold on the rescaled
  attractivenesses above which a destination is considered active.
  `NULL` uses the tolerance of the model (see the Tolerance of the
  active destinations section of
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md))

- ...:

  additional parameters

## Value

a \\p\times p\\ matrix, where \\p\\ is the number of destination
locations (or the number of active destinations when
`active_only = TRUE`), with the destination names as dimnames, or `NA`
when the residual map is not defined

## Details

The residual map \\\mathbf{G}\\ is given by

\$\$G_j=D_j-\kappa_j Z_j,\$\$

where \\D_j\\ is the destination flow
([`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md)),
\\Z_j\\ the attractiveness
([`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md))
and \\\kappa_j\\ the conversion factor
([`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)),
all attached to destination \\j\\. The equilibria of the Harris and
Wilson model (see
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md))
are the zeros of \\\mathbf{G}\\.

The derivatives of \\\mathbf{G}\\ w.r.t. \\\mathbf{Z}\\ can be used to
analyse the stability of the solutions (see
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)),
among other applications.

When the solution has inactive destinations, the stability analysis must
be done on the model restricted to its active destinations. With
`active_only = TRUE`, the function returns the Jacobian of this
restricted model, computed directly on the active destinations (this
avoids non finite values for \\\alpha\<1\\). A destination \\j\\ is
active when its rescaled attractiveness \\\kappa_j Z_j/\sum_k \kappa_k
Z_k\\ is larger than `active_tolerance` (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).
The gradient algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
produce exact zeros for the inactive destinations, while the
Boltzmann-Lotka-Volterra algorithms make them only tend to zero. For
\\\alpha\<1\\, the attractivenesses are positive at the equilibrium, but
some can be smaller than `active_tolerance`.

## See also

[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md),
[`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md),
[`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md),
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- log(french_cities$population[1:10])
attractiveness <- log(french_cities$area[1:10])
model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
sim_residual_jacobian(model) ## must be NA
#> [1] NA
dyn_model <- blvim(distances, production, 1.5, 1 / 250, attractiveness)
sim_residual_jacobian(dyn_model)
#>            75056      13055 69123 31555 06088 44109 34172 67482 33063 59350
#> 75056 -0.6453758 -0.3354734     0     0     0     0     0     0     0     0
#> 13055 -0.3546242 -0.6645266     0     0     0     0     0     0     0     0
#> 69123  0.0000000  0.0000000    -1     0     0     0     0     0     0     0
#> 31555  0.0000000  0.0000000     0    -1     0     0     0     0     0     0
#> 06088  0.0000000  0.0000000     0     0    -1     0     0     0     0     0
#> 44109  0.0000000  0.0000000     0     0     0    -1     0     0     0     0
#> 34172  0.0000000  0.0000000     0     0     0     0    -1     0     0     0
#> 67482  0.0000000  0.0000000     0     0     0     0     0    -1     0     0
#> 33063  0.0000000  0.0000000     0     0     0     0     0     0    -1     0
#> 59350  0.0000000  0.0000000     0     0     0     0     0     0     0    -1
sim_residual_jacobian(dyn_model, active_only = TRUE)
#>            75056      13055
#> 75056 -0.6453758 -0.3354734
#> 13055 -0.3546242 -0.6645266
```
