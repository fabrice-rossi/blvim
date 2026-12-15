# Stability of an equilibrium of the Harris and Wilson model

The function analyses the linear stability of the equilibrium computed
by [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
under the linear Boltzmann-Lotka-Volterra dynamics. It returns `NA` when
applied to spatial interaction models for which the dynamics is not
defined.

## Usage

``` r
sim_stability(sim, ...)

# S3 method for class 'sim'
sim_stability(sim, ...)

# S3 method for class 'sim_blvim'
sim_stability(sim, tolerance = 1e-06, active_tolerance = NULL, ...)

# S3 method for class 'sim_list'
sim_stability(sim, ...)

# S3 method for class 'sim_stability'
summary(object, ...)
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`) or a
  collection of spatial interaction models (an object of class
  `sim_list`)

- ...:

  additional parameters

- tolerance:

  rates whose absolute value is smaller than `tolerance` are considered
  as zero (default `1e-6`)

- active_tolerance:

  `NULL` (default) or a positive number: threshold on the rescaled
  attractivenesses above which a destination is considered active.
  `NULL` uses the tolerance of the model (see the Tolerance of the
  active destinations section of
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md))

- object:

  an object of class `sim_stability` produced by `sim_stability()`

## Value

an object of class `sim_stability`, a list with the following
components, or `NA` when the stability cannot be analysed. For a
`sim_list`, a list of such objects, one per model.

- `eigenvalues`: the eigenvalues of the Jacobian of the linear dynamics
  restricted to the active destinations and to the perturbations that
  leave \\\sum_j \kappa_j Z_j\\ unchanged, in decreasing order

- `eigenvectors`: a matrix whose columns are the corresponding
  eigenvectors, normalised to a unit Euclidean norm, with one row per
  destination (zero for the inactive ones)

- `transverse`: the transverse rates of the inactive destinations

- `margin`: the stability margin, the largest eigenvalue or transverse
  rate

- `slowest_direction`: the eigenvector of the largest eigenvalue, i.e.
  the first column of `eigenvectors` (`NA` with less than two active
  destinations)

- `index`: the number of rates larger than `tolerance`

- `stable`: `TRUE` if the margin is smaller than `-tolerance`, `FALSE`
  if it is larger than `tolerance` and `NA` otherwise (degenerate case)

- `active`: a logical vector identifying the active destinations

- `positions`: the positions of the destinations (see
  [`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)),
  used by
  [`autoplot.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md)

- `variables`: the variables of the destinations (see
  [`destination_variables()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md)),
  used by
  [`fortify.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_stability.md)

## Details

The stability of an equilibrium is analysed with respect to the
continuous version of the `"linear"` dynamics of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),

\$\$\frac{dZ_j}{dt}=\frac{D_j}{\kappa_j}-Z_j,\$\$

with a time unit of \\1/\epsilon\\ iterations. The equilibria that are
linearly stable for this dynamics are exactly the strict local maxima of
the potential
([`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)).
This also holds for other dynamics, such as the `"quadratic"` one, but
the speed at which an equilibrium attracts the perturbed configurations
depends on the dynamics (see
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)).

For the linear dynamics, the weighted sum \\\sum_j \kappa_j Z_j\\
relaxes towards the total production at rate 1, whatever the
configuration. The function therefore reports the eigenvalues of the
Jacobian of the dynamics restricted to the active destinations (see
[`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md))
and to the perturbations that leave this sum unchanged,
\\\\\mathbf{v}:\sum_j \kappa_j v_j=0\\\\. They are real and larger than
or equal to \\-1\\. In addition, each inactive destination has a
transverse rate: \\-1\\ for \\\alpha\>1\\ and the KKT margin of the
destination for \\\alpha=1\\. For \\\alpha\<1\\, the attractivenesses
are all positive at an equilibrium, but some can be astronomically
small: the destinations below `active_tolerance` (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md))
are analysed separately, with the rate \\\alpha D_j/(\kappa_j Z_j)-1\\,
close to \\\alpha-1\\ at an equilibrium. This rate is `Inf` (unstable)
for a zero attractiveness, except in a converged model, where a zero is
a positive value too small to be represented (for \\\alpha\\ very close
to one) and has the rate \\\alpha-1\\. The analysis is thus restricted
to the destinations above `active_tolerance` for \\\alpha\<1\\ too,
although the maximum of the potential is then unique and interior: the
tiny destinations only contribute their transverse rates, and their
negligible flows are left out of the restricted model, whose eigenvalues
neglect their coupling with the other destinations.

The stability margin is the largest of all these rates. When it is
negative, the equilibrium is stable and \\-1/\text{margin}\\ is its
slowest relaxation time. After a small perturbation, the deviation from
the equilibrium is a combination of the eigenvectors, each one decaying
at the rate given by its eigenvalue, so that the deviation ends up along
the eigenvector of the largest eigenvalue: the slowest direction of
return to the equilibrium. When the equilibrium loses its stability,
this eigenvector gives the direction in which the attractivenesses start
to reorganise. See
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
for an interpretation of the eigenvectors.

The analysis is meaningful at an equilibrium only, i.e. for a converged
model (see
[`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md)).

The printed representation of the result is a summary of the analysis
(status, number of active destinations, stability margin, slowest
relaxation time and largest eigenvalues).
[`summary()`](https://rdrr.io/r/base/summary.html) returns the result
itself, so that it prints the same summary.

## See also

[`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md),
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md),
[`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md),
[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)
and
[`autoplot.sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md)
for graphical representations

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
attractiveness <- rep(1, 15)
model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
  bipartite = FALSE
)
stability <- sim_stability(model)
stability
#> 
#> ── Stability under the linear dynamics ──
#> 
#> • Status: stable (strict local maximum of the potential).
#> • Active destinations: 13 out of 15.
#> • Stability margin: -0.4347.
#> • Slowest relaxation time: 2.3.
#> • Largest eigenvalues: -0.4347, -0.63, -0.6396, -0.7985, -0.848 (and 7 more).
stability$eigenvalues
#>  [1] -0.4346903 -0.6300409 -0.6395746 -0.7984520 -0.8480085 -0.9202801
#>  [7] -0.9399667 -0.9767000 -0.9864179 -0.9890369 -0.9966107 -0.9991713
stability$slowest_direction
#>         75056         13055         69123         31555         06088 
#> -4.911536e-04 -1.725908e-06  0.000000e+00 -8.034789e-05  2.936012e-07 
#>         44109         34172         67482         33063         59350 
#> -7.024686e-01  3.985607e-06 -4.332974e-07  2.818679e-03  1.127957e-04 
#>         35238         83137         51454         42218         76351 
#>  7.116138e-01  0.000000e+00  1.240603e-04  5.090269e-06 -1.163651e-02 
```
