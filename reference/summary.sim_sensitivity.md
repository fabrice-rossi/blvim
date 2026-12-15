# Summary of the sensitivity of an equilibrium to its parameters

This function summarises the derivatives (or the elasticities) of the
attractivenesses computed by
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md):
the destinations whose attractiveness is the most sensitive to each
parameter, and the correlation between the two parameters.

## Usage

``` r
# S3 method for class 'sim_sensitivity'
summary(object, top = 5, ...)

# S3 method for class 'summary_sim_sensitivity'
print(x, ...)
```

## Arguments

- object:

  an object of class `sim_sensitivity` produced by
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)

- top:

  the number of most sensitive destinations given for each parameter
  (defaults to 5)

- ...:

  additional parameters (not used currently)

- x:

  an object of class `summary_sim_sensitivity` produced by
  `summary.sim_sensitivity()`

## Value

an object of class `summary_sim_sensitivity` and `list` with the
following elements:

- `parameters`: the names of the two parameters (`alpha` and `beta`, or
  the cost parameter of
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md));

- `elasticity`: whether the values are elasticities;

- `n_destinations`: the number of destinations;

- `n_nonzero`: the number of destinations with a nonzero value (`NA`
  when the derivatives are `NA`, for a singular Jacobian);

- `correlation`: the correlation between the two parameters (see
  details), `NA` with less than three destinations with a nonzero value;

- `most_sensitive`: a list with one data frame per parameter (named by
  the parameters), with the columns `destination` (name, or index when
  the destinations have no names) and `value`, for the `top`
  destinations of largest absolute value, by decreasing absolute value
  (`NULL` when the derivatives are `NA`).

## Details

The most sensitive destinations to a parameter are those of largest
absolute derivative (or elasticity); their values keep their sign: as
\\\sum_j\kappa_j Z^\*\_j\\ does not depend on the parameters, some
attractivenesses increase when others decrease. The correlation is the
Pearson correlation of the two columns over the destinations with a
nonzero value (the inactive destinations have zero derivatives),
computed with at least three such destinations. A strong negative
correlation between the derivatives with respect to \\\alpha\\ and
\\\beta\\ means that the two parameters act mostly in opposite
directions on the same destinations: `cost_parameter = "beta/alpha"` in
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
separates their effects (see its Other parameters and elasticities
section).

## See also

[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md),
[`autoplot.sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
attractiveness <- rep(1, 15)
model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
  bipartite = FALSE,
  destination_data = list(names = french_cities$name[1:15])
)
summary(sim_sensitivity(model))
#> 
#> ── Sensitivity of the equilibrium to its parameters ──
#> 
#> • Derivatives of the attractivenesses with respect to alpha and beta.
#> • Destinations with a nonzero value: 13 out of 15.
#> • Correlation between alpha and beta: -0.984.
#> 
#> ── Most sensitive destinations to alpha 
#>    destination     alpha
#>      Marseille  0.277800
#>    Montpellier -0.167100
#>           Nice -0.119600
#>  Saint-Étienne  0.005907
#>       Toulouse  0.003530
#> 
#> ── Most sensitive destinations to beta 
#>    destination     beta
#>      Marseille -29.2500
#>    Montpellier  21.2500
#>           Nice   7.5840
#>          Paris  -1.5150
#>  Saint-Étienne   0.7458
summary(sim_sensitivity(model, cost_parameter = "beta/alpha",
  elasticity = TRUE
), top = 3)
#> 
#> ── Sensitivity of the equilibrium to its parameters ──
#> 
#> • Elasticities of the attractivenesses with respect to alpha and beta/alpha.
#> • Destinations with a nonzero value: 13 out of 15.
#> • Correlation between alpha and beta/alpha: 0.907.
#> 
#> ── Most sensitive destinations to alpha 
#>  destination    alpha
#>  Montpellier  0.19290
#>    Marseille -0.08061
#>        Paris -0.02816
#> 
#> ── Most sensitive destinations to beta/alpha 
#>  destination beta/alpha
#>  Montpellier     0.4705
#>    Marseille    -0.2801
#>         Nice     0.1500
```
