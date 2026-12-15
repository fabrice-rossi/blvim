# Specify how initial attractivenesses are generated

`blvim_initialise()` creates a reusable specification for generating
initial attractivenesses in
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
The generator is evaluated only after the dimensions, production values,
and conversion factors of the model are known.

## Usage

``` r
blvim_initialise(generator = blvim_simplex_initialise, ...)
```

## Arguments

- generator:

  A function used to generate initial attractivenesses. Its first
  argument must be `context`. The default,
  [`blvim_simplex_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_simplex_initialise.md),
  samples starting points on the weighted simplex with
  [`sample_weighted_simplex()`](https://fabrice-rossi.github.io/blvim/reference/sample_weighted_simplex.md).

- ...:

  Arguments stored in the specification and passed to `generator`.

## Value

an object of class `blvim_initialise`, to be used as the `Z` argument of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) or
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)

## Details

A generator must be a function whose first argument is `context`. It
must return either:

- a numeric vector representing one initial configuration;

- a numeric matrix whose rows represent initial configurations; or

- a list containing one of these objects in a component named `Z`.

The `context` argument is a named list containing:

- `costs`: the cost matrix;

- `X`: the production vector;

- `alpha` and `beta`: the interaction-model parameters (all the values
  of the grid when the generator is shared by the models computed by
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  with `shared_start = TRUE`);

- `kappa`: the conversion factors expanded to one value per destination;

- `X_tot`: the total production, equal to `sum(X)` (denoted \\X\_{\rm
  tot}\\ in the vignettes);

- `bipartite`: whether the model is bipartite;

- `n_origins`: number of origins;

- `n_destinations`: number of destinations.

Some of the parameters can easily be deduced from others (`X_tot`,
`n_origins` and `n_destinations`) but are included to simplify the
design of initialisers.

Additional arguments supplied through `...` are stored in the
specification and passed to `generator` when starting points are
generated.

## See also

[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
for the use of this function,
[`blvim_simplex_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_simplex_initialise.md)
for the default initialiser, and
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
and
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
for the results of the multiple runs.

## Examples

``` r
# Ten starting points from the default simplex generator
initialise <- blvim_initialise(n = 10)

# The generator is evaluated by blvim() with the context of the model
distances <- french_cities_distances[1:10, 1:10] / 1000
production <- rep(1, 10)
set.seed(1)
model <- blvim(distances, production, 1.5, 1 / 100, Z = initialise)
summary(sim_logs(model))
#> 
#> ── Summary of 10 runs of blvim ──
#> 
#> • 10 of 10 runs converged.
#> • Status: converged (10).
#> • Iterations: median 35.5, range [26, 54].
#> • Evaluations: median 45, range [33, 68].
#> • Largest duality gap of the converged runs: 9.641e-06.
#> 
#> ── Final configurations 
#> 5 distinct configurations. The best one (potential -8.43168, 8 active
#> destinations) was reached by 5 of 10 runs.
#> The second best potential is -8.561907 (difference 0.1302).
#>  configuration potential gap_to_best n_active runs share converged
#>              1  -8.43168   0.0000000        8    5   0.5         5
#>              2  -8.56191   0.0130227        8    2   0.2         2
#>              3  -8.59612   0.0164435        6    1   0.1         1
#>              4  -8.60727   0.0175590        7    1   0.1         1
#>              5  -9.13332   0.0701640        7    1   0.1         1

# Emphasise proper faces of the simplex
boundary_initialise <- blvim_initialise(
  n = 100,
  face_fraction = 0.8,
  points_per_face = 5
)

# A custom generator
concentrated_initialise <- function(context, n = 20, concentration = 100) {
  centre <- rep(1 / context$n_destinations, context$n_destinations)
  U <- matrix(
    stats::rgamma(n * context$n_destinations,
      shape = concentration * centre
    ),
    nrow = n, byrow = TRUE
  )
  U <- U / rowSums(U)
  sweep(U * context$X_tot, 2, context$kappa, "/")
}

initialise <- blvim_initialise(
  generator = concentrated_initialise,
  n = 50,
  concentration = 20
)
model <- blvim(distances, production, 1.5, 1 / 100, Z = initialise)
```
