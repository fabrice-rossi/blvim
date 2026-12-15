# Control parameters for the blvim algorithms

This function returns a list of parameters used to tune the projected
gradient ascent of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
used by the `"automatic"` algorithm for \\\alpha \> 1\\ and by the
`"gradient_z"` algorithm. Most of these parameters control the line
search algorithm, which is a standard backtracking method with the
Armijo stopping criterion. The `preconditioner` parameter changes the
geometry used for the gradient steps. The other algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
including the methods used by `"automatic"` for \\\alpha\leq 1\\
(sequential quadratic programming for \\\alpha=1\\, Newton method for
\\\alpha\<1\\), use only the `history` parameter.

## Usage

``` r
blvim_gradient_control(
  rho_init = 0.5,
  shrink = 0.5,
  sufficient_increase = 1e-05,
  ls_iter_max = 50,
  preconditioner = NULL,
  history = FALSE,
  first_step = NULL
)
```

## Arguments

- rho_init:

  Initial value of the gradient step in the line search, a positive
  number. The step is applied to the rescaled attractivenesses \\U_j\\,
  which sum to one, along the gradient of the potential per unit of
  production, so that it does not depend on the scale of the
  productions. It has the same meaning for the gradient ascent of
  `"automatic"` and for `"gradient_z"`; see
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).

- shrink:

  Shrink factor for the gradient step in the line search, a number in
  \\(0, 1)\\.

- sufficient_increase:

  Relative sufficient increase in the line search, a number in \\(0,
  1)\\.

- ls_iter_max:

  Maximum number of iterations of the line search, a positive integer.

- preconditioner:

  `NULL` (default) or a vector of strictly positive values with one
  value per destination location. The gradient of the potential with
  respect to the variables of the algorithm (the rescaled
  attractivenesses \\U_j\\ for `"automatic"` and the attractivenesses
  \\Z_j\\ for `"gradient_z"`) is multiplied component-wise by this
  vector, and trial points are projected onto the simplex using the
  corresponding weighted Euclidean norm. The resulting preconditioner is
  rescaled to a unit mean in the \\U_j\\ variables, so that `rho_init`
  keeps its meaning. Only the relative values of the `preconditioner`
  matter. The preconditioner does not change the solutions of the
  problem, but it changes the path followed by the algorithm, and
  therefore possibly the local maximum it converges to.

- history:

  A logical scalar. If `TRUE`, all the algorithms (including `"linear"`
  and `"quadratic"`) record the history of their iterations, which can
  be retrieved with
  [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md).
  When multiple starting points are used in
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  the history is kept only for the retained models (the selected one, or
  all of them when `keep_runs = TRUE`).

- first_step:

  `NULL` (default) or a positive number: the maximal Euclidean length of
  the first step of the gradient ascent, in the rescaled
  attractivenesses \\U_j\\, which sum to one (the limit applies to the
  trial step before its projection onto the simplex: with a
  `preconditioner` or the `"gradient_z"` algorithm, the projected step
  can be slightly longer). The step then grows by a factor 1.25 after
  each step accepted without shrinking, up to the steps allowed by
  `rho_init`. A short first step keeps the ascent close to its starting
  point: with \\\alpha\>1\\, a long first step can set small
  attractivenesses to zero, from where they cannot grow again. With
  `NULL`, the first trial step is given by `rho_init` only, whose effect
  depends on the size of the gradient.

## Value

a list containing the values of the parameters, to be used as the
`control` argument of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) or
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)

## References

Armijo, Larry (1966), "Minimization of functions having Lipschitz
continuous first partial derivatives", Pacific J. Math. 16 (1): 1–3
[doi:10.2140/pjm.1966.16.1](https://doi.org/10.2140/pjm.1966.16.1)

## See also

[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
[`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)

## Examples

``` r
blvim_gradient_control(0.5, 0.7, 1e-4, 25)
#> $rho_init
#> [1] 0.5
#> 
#> $shrink
#> [1] 0.7
#> 
#> $sufficient_increase
#> [1] 1e-04
#> 
#> $ls_iter_max
#> [1] 25
#> 
#> $preconditioner
#> NULL
#> 
#> $history
#> [1] FALSE
#> 
#> $first_step
#> NULL
#> 
## favour moves of the first destination
blvim_gradient_control(preconditioner = c(10, rep(1, 9)))
#> $rho_init
#> [1] 0.5
#> 
#> $shrink
#> [1] 0.5
#> 
#> $sufficient_increase
#> [1] 1e-05
#> 
#> $ls_iter_max
#> [1] 50
#> 
#> $preconditioner
#>  [1] 10  1  1  1  1  1  1  1  1  1
#> 
#> $history
#> [1] FALSE
#> 
#> $first_step
#> NULL
#> 
## a first step of length at most 0.001
blvim_gradient_control(first_step = 1e-3)
#> $rho_init
#> [1] 0.5
#> 
#> $shrink
#> [1] 0.5
#> 
#> $sufficient_increase
#> [1] 1e-05
#> 
#> $ls_iter_max
#> [1] 50
#> 
#> $preconditioner
#> NULL
#> 
#> $history
#> [1] FALSE
#> 
#> $first_step
#> [1] 0.001
#> 
```
