# Return the iteration history of the algorithm used to build a spatial interaction model

Some spatial interaction models are the result of an iterative
calculation, see for instance
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
This function returns the history of the iterations of this calculation
when it has been recorded, and `NULL` when this is not the case, in
particular when the spatial interaction model is not the result of an
iterative calculation. The function applies also to a collection of
spatial interaction models as represented by a `sim_list`.

## Usage

``` r
sim_history(sim, ...)
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`) or a
  collection of spatial interaction models (an object of class
  `sim_list`)

- ...:

  additional parameters

## Value

a data frame of class `blvim_history` describing the iterations of the
algorithm, or `NULL` if no history was recorded, as described above. Use
[`summary.blvim_history()`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_history.md)
and
[`autoplot.blvim_history()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.blvim_history.md)
to describe and display it. In the case of a `sim_list` the function
returns a single data frame gathering the histories of all models (see
[`grid_sim_history()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_history.md)),
or `NULL` if no history was recorded for any of them.

## Details

Currently, only the algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
can record their iteration history, when asked to do so with the
`history` parameter of
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md).
For all other spatial interaction models, the function returns `NULL`.

The history is a data frame with one row per iteration, including the
initial point (iteration 0) and the final one, and the following
columns:

- `iteration`: iteration number;

- `gap`: duality gap at the current point;

- `potential`: potential at the current point (see
  [`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md));

- `step`: accepted step in the line search, or `epsilon` for the
  `"linear"` and `"quadratic"` algorithms of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  (0 for the final point). For the Newton method (`"automatic"`
  algorithm with \\\alpha\<1\\), it is the accepted fraction of the
  Newton step, and for the sequential quadratic programming method
  (\\\alpha=1\\), the accepted fraction of the step towards the solution
  of the quadratic subproblem; it is 1 for a fixed-point step taken when
  the line search fails;

- `step_norm`: Euclidean norm of the accepted step in the rescaled
  attractivenesses (0 for the final point);

- `line_search_reductions`: number of step reductions in the line search
  (0 for the `"linear"` and `"quadratic"` algorithms, 10 for a
  fixed-point step of the Newton method, 50 for one of the sequential
  quadratic programming method);

- `n_active`: number of active destinations at the current point, those
  whose rescaled attractiveness is larger than the `active_tolerance` of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  (see
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)),
  which changes when the algorithm moves from one face of the simplex to
  another;

- `min_U`: smallest rescaled attractiveness at the current point.

When multiple starting points are used in
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
the history is available only for the retained models, that is the
selected one and, if `keep_runs = TRUE`, the ones returned by
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md).

Applied to a `sim_list`, the function returns the histories of all its
models in a single data frame; see
[`grid_sim_history()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_history.md).

## See also

[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md),
[`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md),
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
[`grid_sim_history()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_history.md)

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- log(french_cities$population[1:10])
attractiveness <- log(french_cities$area[1:10])
model <- static_blvim(distances, production, 1.5, 1 / 100, attractiveness)
sim_history(model) ## must be NULL
#> NULL
model <- blvim(distances, production, 1.5, 1 / 100, attractiveness,
  control = blvim_gradient_control(history = TRUE)
)
sim_diagnostic(model)
#> BLV model obtained with the "gradient" algorithm.
#> ℹ The algorithm converged after 31 iterations:
#> • Number of potential evaluations: 39.
#> • Duality gap: 0.0001260035.
#> • Return status: "converged".
#> • Iteration history (31 rows) available via `sim_history()`.
history <- sim_history(model)
head(history)
#>   iteration       gap potential      step  step_norm line_search_reductions
#> 1         0 13.153699  217.7540 0.2500000 0.04644619                      1
#> 2         1 13.097569  217.8290 0.2500000 0.05061225                      0
#> 3         2 23.408305  217.8409 0.1562500 0.04142296                      1
#> 4         3 10.758541  218.2362 0.1562500 0.02409123                      0
#> 5         4  6.357941  218.5072 0.1953125 0.02292731                      0
#> 6         5 11.779190  218.8727 0.2441406 0.04167564                      0
#>   n_active      min_U
#> 1       10 0.08228953
#> 2       10 0.07636852
#> 3       10 0.07103229
#> 4       10 0.06449707
#> 5       10 0.05881179
#> 6       10 0.04209111
summary(history)
#> 
#> ── Iteration history of a blvim run ──
#> 
#> • 31 iterations, potential from 217.754 to 225.1725.
#> • Final duality gap: 0.000126.
#> • Convergence rate of the duality gap: 0.5987 per iteration.
#> • Line search: 8 step reductions, smallest accepted step 0.1192.
#> • Active destinations: from 10 to 8, 2 face changes, the last one at iteration
#> 9.
#> • The final configuration is on a face of the simplex.
plot(history$iteration, history$gap, log = "y", type = "b")
```
