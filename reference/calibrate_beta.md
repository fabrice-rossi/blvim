# Calibrate the inverse cost scale of a spatial interaction model

The parameter \\\beta\\ multiplies the costs in the spatial interaction
models: \\1/\beta\\ is a cost scale, in the unit of the costs, and a
range of values of \\\beta\\ that suits a data set has no reason to suit
another one. This function computes the values of \\\beta\\ at which the
flows of the static model with equal attractivenesses reach a target,
either a mean cost of the trips (see
[`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md))
or a share of local trips. They give a range of meaningful values of
\\\beta\\ for a data set, before any calculation of equilibria.

## Usage

``` r
calibrate_beta(
  costs,
  X,
  mean_cost = NULL,
  local_share = NULL,
  tolerance = 1e-08
)
```

## Arguments

- costs:

  a cost matrix, with one row per origin and one column per destination

- X:

  a vector of positive productions, one per origin: the weights of the
  origins in the mean cost and in the share of local trips

- mean_cost:

  a numeric vector of target mean costs of the trips (in the unit of
  `costs`), or `NULL`

- local_share:

  a numeric vector of target shares of local trips, in \\(0, 1)\\, or
  `NULL`

- tolerance:

  the relative tolerance on \\\beta\\

## Value

a numeric vector of values of \\\beta\\, one per target value

## Details

With equal attractivenesses, the flows of the production constrained
model (see
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md))
do not depend on \\\alpha\\:

\$\$ Y\_{ij}=X_i\frac{\exp(-\beta c\_{ij})}{\sum\_{l=1}^{p}\exp(-\beta
c\_{il})}. \$\$

When \\\beta\\ increases, the trips concentrate on the cheapest
destinations of their origin: their mean cost decreases from the mean of
the costs (at \\\beta=0\\) to the mean of the smallest cost of each
origin (when \\\beta\\ tends to infinity), and their share of local
trips, the share of the trips that go to the cheapest destination (or
destinations) of their origin, increases to 1. A share of local trips
close to 1 gives the smallest value of \\\beta\\ at which there is
almost no exchange between the locations: in a non-bipartite model with
zero costs on the diagonal, the cheapest destination of an origin is the
origin itself, and the local trips stay in their location. The
definition holds for bipartite models, where it means that almost all
the trips go to the cheapest destination of their origin. A target mean
cost can come from observed data, for instance an average duration of
the shopping trips, keeping in mind that the mean cost of the equilibria
of [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
differs from the one of equal attractivenesses (their concentration in a
few destinations makes the trips longer in general).

Exactly one of `mean_cost` and `local_share` must be given. The values
of \\\beta\\ are found by root finding on \\\log\beta\\, both targets
being monotonic functions of \\\beta\\. A target that cannot be reached
(outside of the range described above) gives an error.

## See also

[`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md),
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)

## Examples

``` r
## travel times in minutes between the cities of Ile-de-France
idf <- french_cities$region == 11
times <- french_cities_times[idf, idf] / 60
trips <- french_cities$population[idf] / 1000
## cost scales (in minutes) at which 95% and 50% of the trips stay in
## their city
1 / calibrate_beta(times, trips, local_share = c(0.95, 0.5))
#> [1] 2.062491 5.590266
## cost scale at which the mean trip lasts 10 minutes
1 / calibrate_beta(times, trips, mean_cost = 10)
#> [1] 6.435929
```
