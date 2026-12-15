# Co-activation of the destinations of a collection of spatial interaction models

The function measures how the activity of the destinations of the models
of a collection (see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md))
varies jointly: whether two destinations tend to be active in the same
models, or in alternation. This reveals competitions between centres
that the share of the models in which each destination is active (see
[`grid_sim_active()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_active.md))
cannot show: for instance, a central destination that is active alone in
some models and a pair of destinations that are active together in the
other ones.

## Usage

``` r
grid_sim_coactivation(
  sim,
  measure = c("correlation", "conditional"),
  min_variation = 0.05,
  ...
)
```

## Arguments

- sim:

  a collection of spatial interaction models computed by
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  an object of class `sim_list`

- measure:

  the co-activation measure, `"correlation"` (default) or
  `"conditional"`, see details

- min_variation:

  the smallest share of the models in which a kept destination is
  active, and in which it is inactive, a number in \\\[0, 0.5\]\\ (0.05
  by default), see details

- ...:

  additional parameters for the
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
  function (e.g. `active_tolerance`)

## Value

a square numeric matrix with one row and one column per kept
destination, in the order of the destinations, whose row and column
names are the names of the destinations (their indexes when the
destinations have no names). Its diagonal is 1. The `activity` attribute
gives the share of the models in which each destination (kept or not) is
active, as a named numeric vector.

## Details

Two measures are available:

- `"correlation"` (default): the correlation over the models of the
  activity indicators of the destinations (1 when the destination is
  active, 0 otherwise), also known as the phi coefficient. It is close
  to -1 for destinations active in alternation (one or the other), close
  to 1 for destinations active in the same models, and close to 0 when
  the activity of a destination says nothing about the activity of the
  other.

- `"conditional"`: the share of the models in which the destination of
  the column is active, among the models in which the destination of the
  row is active. This measure is not symmetric: it shows the nesting of
  the centres. A value of 1 means that the destination of the column is
  always active when the destination of the row is (for instance when a
  small centre exists only with a larger one), and a value of 0 that the
  two destinations are never active together.

Both measures are only defined for the destinations whose activity
varies in the collection. A destination active in almost all the models
(or in almost none) gives measures based on very few models: the
function keeps only the destinations that are active in at least
`min_variation` of the models and inactive in at least `min_variation`
of the models (and that are active in some models and inactive in
others, even when `min_variation` is 0).

The activity of the destinations is only defined for models computed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
(or
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)):
the function aborts otherwise.

## See also

[`grid_sim_active()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_active.md),
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md),
the `"coactivation"` representation of
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
and
[`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
attractiveness <- rep(1, 15)
all_flows <- grid_blvim(
  distances, production, c(1.1, 1.25, 1.5),
  c(1, 2, 3, 4) / 500, attractiveness,
  bipartite = FALSE
)
destination_names(all_flows) <- french_cities$name[1:15]
## share of the models in which each destination is active
attr(grid_sim_coactivation(all_flows), "activity")
#>         Paris     Marseille          Lyon      Toulouse          Nice 
#>    0.83333333    0.75000000    0.41666667    0.25000000    0.00000000 
#>        Nantes   Montpellier    Strasbourg      Bordeaux         Lille 
#>    0.08333333    0.00000000    0.25000000    0.33333333    0.08333333 
#>        Rennes        Toulon         Reims Saint-Étienne      Le Havre 
#>    0.16666667    0.00000000    0.00000000    0.00000000    0.00000000 
## correlations of the activity of the destinations that vary enough
round(grid_sim_coactivation(all_flows), 2)
#>            Paris Marseille  Lyon Toulouse Nantes Strasbourg Bordeaux Lille
#> Paris       1.00      0.77 -0.53     0.26   0.13       0.26     0.32  0.13
#> Marseille   0.77      1.00 -0.29     0.33   0.17       0.33     0.41  0.17
#> Lyon       -0.53     -0.29  1.00     0.68   0.36       0.68     0.48  0.36
#> Toulouse    0.26      0.33  0.68     1.00   0.52       1.00     0.82  0.52
#> Nantes      0.13      0.17  0.36     0.52   1.00       0.52     0.43 -0.09
#> Strasbourg  0.26      0.33  0.68     1.00   0.52       1.00     0.82  0.52
#> Bordeaux    0.32      0.41  0.48     0.82   0.43       0.82     1.00  0.43
#> Lille       0.13      0.17  0.36     0.52  -0.09       0.52     0.43  1.00
#> Rennes      0.20      0.26  0.53     0.77  -0.13       0.77     0.63  0.67
#>            Rennes
#> Paris        0.20
#> Marseille    0.26
#> Lyon         0.53
#> Toulouse     0.77
#> Nantes      -0.13
#> Strasbourg   0.77
#> Bordeaux     0.63
#> Lille        0.67
#> Rennes       1.00
#> attr(,"activity")
#>         Paris     Marseille          Lyon      Toulouse          Nice 
#>    0.83333333    0.75000000    0.41666667    0.25000000    0.00000000 
#>        Nantes   Montpellier    Strasbourg      Bordeaux         Lille 
#>    0.08333333    0.00000000    0.25000000    0.33333333    0.08333333 
#>        Rennes        Toulon         Reims Saint-Étienne      Le Havre 
#>    0.16666667    0.00000000    0.00000000    0.00000000    0.00000000 
## share of the models in which the destination of the column is active,
## among those in which the destination of the row is active
round(grid_sim_coactivation(all_flows, measure = "conditional"), 2)
#>            Paris Marseille Lyon Toulouse Nantes Strasbourg Bordeaux Lille
#> Paris        1.0       0.9 0.30     0.30   0.10       0.30     0.40  0.10
#> Marseille    1.0       1.0 0.33     0.33   0.11       0.33     0.44  0.11
#> Lyon         0.6       0.6 1.00     0.60   0.20       0.60     0.60  0.20
#> Toulouse     1.0       1.0 1.00     1.00   0.33       1.00     1.00  0.33
#> Nantes       1.0       1.0 1.00     1.00   1.00       1.00     1.00  0.00
#> Strasbourg   1.0       1.0 1.00     1.00   0.33       1.00     1.00  0.33
#> Bordeaux     1.0       1.0 0.75     0.75   0.25       0.75     1.00  0.25
#> Lille        1.0       1.0 1.00     1.00   0.00       1.00     1.00  1.00
#> Rennes       1.0       1.0 1.00     1.00   0.00       1.00     1.00  0.50
#>            Rennes
#> Paris        0.20
#> Marseille    0.22
#> Lyon         0.40
#> Toulouse     0.67
#> Nantes       0.00
#> Strasbourg   0.67
#> Bordeaux     0.50
#> Lille        1.00
#> Rennes       1.00
#> attr(,"activity")
#>         Paris     Marseille          Lyon      Toulouse          Nice 
#>    0.83333333    0.75000000    0.41666667    0.25000000    0.00000000 
#>        Nantes   Montpellier    Strasbourg      Bordeaux         Lille 
#>    0.08333333    0.00000000    0.25000000    0.33333333    0.08333333 
#>        Rennes        Toulon         Reims Saint-Étienne      Le Havre 
#>    0.16666667    0.00000000    0.00000000    0.00000000    0.00000000 
```
