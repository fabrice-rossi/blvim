# Variables of destination locations in a spatial interaction model

Functions to get or set the variables of the destination locations in a
spatial interaction model (or in a collection of spatial interaction
models, possibly in a data frame).

## Usage

``` r
destination_variables(sim)

destination_variables(sim) <- value
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`), a
  collection of spatial interaction models (an object of class
  `sim_list`) or a data frame of spatial interaction models (an object
  of class `sim_df`)

- value:

  a data frame with one row per destination location, or `NULL`

## Value

for `destination_variables`, `NULL` or the data frame of the variables
of the destination locations. For `destination_variables<-`, the
modified `sim`, `sim_list` or `sim_df` object.

## Variables

Location variables are given by data frames with one row per location,
in the order of the locations in the model (the rows of the cost matrix
for the origin locations, its columns for the destination locations),
and columns with unique non empty names. They can contain any kind of
data about the locations (e.g. their population or their region). The
models do not use them, but they are kept in collections of models
([`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md),
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md))
and they can be included in the data frames used to build graphical
representations (see the `with_variables` parameter of
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)).

## See also

[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md),
[`origin_variables()`](https://fabrice-rossi.github.io/blvim/reference/origin_variables.md),
[`destination_names()`](https://fabrice-rossi.github.io/blvim/reference/destination_names.md),
[`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- rep(1, 10)
model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
destination_variables(model) <- french_cities[1:10, c("department", "area")]
destination_variables(model)
#>    department     area
#> 1          75 105.3603
#> 2          13 237.9329
#> 3          69  47.9743
#> 4          31 118.0553
#> 5          06  73.8049
#> 6          44  65.7258
#> 7          34  57.0967
#> 8          67  78.2067
#> 9          33  49.7740
#> 10         59  34.7489
```
