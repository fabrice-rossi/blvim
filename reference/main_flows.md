# Compute the main flows of a spatial interaction model

This function extracts the *main flows* of a spatial interaction model:
for each origin location, the flows to its main destinations, i.e. the
destinations to which it sends its largest flow or almost as much. A
flow \\Y\_{ij}\\ from origin \\i\\ to destination \\j\\ is a main flow
if it is positive and if

## Usage

``` r
main_flows(sim, tolerance = 0.1, ...)

# S3 method for class 'sim'
main_flows(sim, tolerance = 0.1, ...)
```

## Arguments

- sim:

  a spatial interaction model object

- tolerance:

  the relative tolerance with respect to the largest flow of each
  origin, a single number in \\\[0, 1)\\ (0.1 by default), see details

- ...:

  additional parameters

## Value

a data frame describing the main flows of the spatial interaction model

## Details

\$\$Y\_{ij} \geq (1 - \tau) \max\_{k} Y\_{ik},\$\$

where \\\tau\\ is the `tolerance`. The comparison is relative to the
largest flow of each origin: with the default tolerance of 0.1, the main
flows of an origin are the flows that are at least 90% of its largest
flow. With `tolerance = 0`, only the largest flows are kept, all of them
when an origin sends exactly the same largest flow to several
destinations. Ties and near ties therefore give several main flows from
the same origin, and each origin with a positive production has at least
one main flow.

Contrarily to the nodal flows of
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md),
the main flows are defined for all the models, bipartite or not, and
every origin has main flows, whether it is a terminal or not. In a non
bipartite model, the flow of a location to itself competes as any other
flow: the main destination of a location can be the location itself,
when its residents mainly stay there. In a non bipartite model where a
location is not a terminal (see
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)),
its nodal flow is its largest flow: it is one of its main flows.

The result is a data frame with three columns, in the format of
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md),
with one row per main flow, ordered by origin and then by destination:

- `from`: the index of the origin location

- `to`: the index of the destination location of the main flow

- `flow`: the value of the main flow

## See also

[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
for the nodal flows,
[`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md),
and
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)
with `flows = "main"` for a graphical representation

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- rep(1, 10)
model <- blvim(distances, production, 1.3, 1 / 250, attractiveness,
  bipartite = FALSE
)
destination_names(model) <- french_cities$name[1:10]
main_flows(model)
#>    from to      flow
#> 1     1  1 0.9247299
#> 2     2  7 0.9488847
#> 3     3  7 0.7594050
#> 4     4  7 0.9046314
#> 5     5  7 0.9488847
#> 6     6  1 0.7793685
#> 7     7  7 0.9704881
#> 8     8  1 0.6655172
#> 9     9  7 0.7106028
#> 10   10  1 0.9291841
## only the largest flow of each origin
main_flows(model, tolerance = 0)
#>    from to      flow
#> 1     1  1 0.9247299
#> 2     2  7 0.9488847
#> 3     3  7 0.7594050
#> 4     4  7 0.9046314
#> 5     5  7 0.9488847
#> 6     6  1 0.7793685
#> 7     7  7 0.9704881
#> 8     8  1 0.6655172
#> 9     9  7 0.7106028
#> 10   10  1 0.9291841
## the nodal flows are main flows of the non terminal locations
nd_graph(model)
#>            from to      flow
#> Marseille     2  7 0.9488847
#> Lyon          3  7 0.7594050
#> Toulouse      4  7 0.9046314
#> Nice          5  7 0.9488847
#> Nantes        6  1 0.7793685
#> Strasbourg    8  1 0.6655172
#> Bordeaux      9  7 0.7106028
#> Lille        10  1 0.9291841
```
