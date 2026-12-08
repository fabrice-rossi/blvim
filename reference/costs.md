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
#>           1         2         3         4        5         6         7
#> 1  0.000000 1.6113008 2.1879186 1.3312759 1.186654 1.6108088 2.7168595
#> 2  1.611301 0.0000000 2.3890855 1.5828397 1.319444 1.8399616 1.4630690
#> 3  2.187919 2.3890855 0.0000000 0.9278973 3.087092 0.6163319 2.1191837
#> 4  1.331276 1.5828397 0.9278973 0.0000000 2.159203 0.3115721 1.8537719
#> 5  1.186654 1.3194440 3.0870917 2.1592033 0.000000 2.4707754 2.7731341
#> 6  1.610809 1.8399616 0.6163319 0.3115721 2.470775 0.0000000 1.8953530
#> 7  2.716860 1.4630690 2.1191837 1.8537719 2.773134 1.8953530 0.0000000
#> 8  0.961231 0.8389434 1.7609992 0.8519740 1.367456 1.1535076 1.7564233
#> 9  1.485383 2.7635031 1.6793010 1.4576747 2.672037 1.4734548 3.3114362
#> 10 2.212419 0.6738478 2.4288578 1.8135806 1.978831 1.9920780 0.8909042
#>            8        9        10
#> 1  0.9612310 1.485383 2.2124190
#> 2  0.8389434 2.763503 0.6738478
#> 3  1.7609992 1.679301 2.4288578
#> 4  0.8519740 1.457675 1.8135806
#> 5  1.3674561 2.672037 1.9788307
#> 6  1.1535076 1.473455 1.9920780
#> 7  1.7564233 3.311436 0.8909042
#> 8  0.0000000 1.926022 1.3104405
#> 9  1.9260216 0.000000 3.1765960
#> 10 1.3104405 3.176596 0.0000000
all.equal(costs(model), distances)
#> [1] TRUE
```
