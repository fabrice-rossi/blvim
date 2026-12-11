# Extract the cost matrix used to compute a model

Extract the cost matrix used to compute a model

## Usage

``` r
costs(sim, ...)
```

## Arguments

- sim:

  a spatial interaction model with a cost matrix

- ...:

  additional parameters

## Value

the cost matrix

## See also

[`return_to_scale()`](https://fabrice-rossi.github.io/blvim/reference/return_to_scale.md),
[`inverse_cost()`](https://fabrice-rossi.github.io/blvim/reference/inverse_cost.md),
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
[`costs.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/costs.sim_list.md)

## Examples

``` r
positions <- matrix(rnorm(10 * 2), ncol = 2)
distances <- as.matrix(dist(positions))
production <- rep(1, 10)
attractiveness <- c(2, rep(1, 9))
model <- static_blvim(distances, production, 1.5, 1, attractiveness)
costs(model) ## should be equal to distances above
#>            1         2         3          4          5         6         7
#> 1  0.0000000 2.5300400 2.7861733 1.57479063 1.56223236 1.6503943 1.8393369
#> 2  2.5300400 0.0000000 0.9150559 1.67229628 1.74532042 1.4934466 1.3985894
#> 3  2.7861733 0.9150559 0.0000000 1.43525991 1.49618821 1.2713218 1.0899838
#> 4  1.5747906 1.6722963 1.4352599 0.00000000 0.07303741 0.1815329 0.3453053
#> 5  1.5622324 1.7453204 1.4961882 0.07303741 0.00000000 0.2537081 0.4073491
#> 6  1.6503943 1.4934466 1.2713218 0.18153291 0.25370807 0.0000000 0.1951698
#> 7  1.8393369 1.3985894 1.0899838 0.34530528 0.40734914 0.1951698 0.0000000
#> 8  0.9815811 1.8252033 2.3599817 1.64063885 1.67197662 1.6069409 1.7379071
#> 9  1.5925613 1.1958676 1.8806662 1.62036765 1.67581707 1.5150295 1.5750476
#> 10 1.5328438 1.1136738 1.2641652 0.69381923 0.75937006 0.5617550 0.6152100
#>            8         9        10
#> 1  0.9815811 1.5925613 1.5328438
#> 2  1.8252033 1.1958676 1.1136738
#> 3  2.3599817 1.8806662 1.2641652
#> 4  1.6406389 1.6203676 0.6938192
#> 5  1.6719766 1.6758171 0.7593701
#> 6  1.6069409 1.5150295 0.5617550
#> 7  1.7379071 1.5750476 0.6152100
#> 8  0.0000000 0.6865803 1.1771537
#> 9  0.6865803 0.0000000 0.9617737
#> 10 1.1771537 0.9617737 0.0000000
all.equal(costs(model), distances)
#> [1] TRUE
```
