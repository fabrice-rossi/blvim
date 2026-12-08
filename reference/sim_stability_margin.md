# Stability margin of an equilibrium of the Harris and Wilson model

The function returns the stability margin of the equilibrium computed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
as defined by
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md):
a negative value means that the equilibrium is stable, and the closer to
zero, the slower the return to the equilibrium after a small
perturbation. The margin reaches zero when the equilibrium loses its
stability. The function returns `NA` when applied to spatial interaction
models for which the stability cannot be analysed.

## Usage

``` r
sim_stability_margin(sim, ...)
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`) or a
  collection of spatial interaction models (an object of class
  `sim_list`)

- ...:

  additional parameters passed to
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)

## Value

the stability margin of the model, or a numeric vector with one value
per model for a `sim_list`

## See also

[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`grid_sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_stability_margin.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
attractiveness <- rep(1, 15)
model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
  bipartite = FALSE
)
sim_stability_margin(model)
#> [1] -0.4346899
```
