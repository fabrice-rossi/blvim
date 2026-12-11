# Compute the incoming flow at each destination location

The incoming flow of a destination is the sum of the flows it receives
from all the origins (the column sums of
[`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md)).
At an equilibrium of the dynamic model
([`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)),
it is the attractiveness of the destination
([`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md))
multiplied by its conversion factor
([`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)).

## Usage

``` r
destination_flow(sim, ...)
```

## Arguments

- sim:

  a spatial interaction model object

- ...:

  additional parameters

## Value

a vector of incoming flows, one per destination location

## See also

[`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md),
[`production()`](https://fabrice-rossi.github.io/blvim/reference/production.md),
[`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md),
[`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- log(french_cities$population[1:10])
attractiveness <- log(french_cities$area[1:10])
model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
destination_flow(model)
#>     75056     13055     69123     31555     06088     44109     34172     67482 
#> 16.732020 19.146917 11.465220 14.885136 11.003105 11.776545 12.625408 11.752380 
#>     33063     59350 
#> 10.985307  9.743067 
## should be different from the attractiveness as the model is static
attractiveness(model)
#>    75056    13055    69123    31555    06088    44109    34172    67482 
#> 4.657386 5.471989 3.870665 4.771153 4.301425 4.185492 4.044746 4.359355 
#>    33063    59350 
#> 3.907493 3.548148 
```
