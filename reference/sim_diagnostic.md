# Return a full diagnostic of the algorithm used to build a spatial interaction model

Some spatial interaction models are the result of an iterative
calculation, see for instance
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).
This function returns a diagnostic object that gives details about the
behaviour of the iterative algorithm. For a spatial interaction model
that is not the result of an iterative calculation, the diagnostic
object is essentially empty.

## Usage

``` r
sim_diagnostic(sim, ...)

# S3 method for class 'sim_diagnostic'
summary(object, ...)
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`)

- ...:

  additional parameters

- object:

  a diagnostic object, of class `sim_diagnostic`, produced by
  `sim_diagnostic()`

## Value

a diagnostic object whose class inherits from `sim_diagnostic`

## Details

The printed representation of the diagnostic object summarises it.
[`summary()`](https://rdrr.io/r/base/summary.html) returns the object
itself, so that it prints the same summary.

## See also

[`sim_iterations()`](https://fabrice-rossi.github.io/blvim/reference/sim_iterations.md),
[`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md),
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md),
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- log(french_cities$population[1:10])
attractiveness <- log(french_cities$area[1:10])
model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
sim_diagnostic(model)
#> Static spatial interaction model
dyn_model <- blvim(distances, production, 1.5, 1 / 250, attractiveness)
sim_diagnostic(dyn_model)
#> BLV model obtained with the "gradient" algorithm.
#> ℹ The algorithm converged after 33 iterations:
#> • Number of potential evaluations: 33.
#> • Duality gap: 0.0001187352.
#> • Return status: "converged".
```
