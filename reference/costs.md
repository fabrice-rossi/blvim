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
#>            1         2        3        4        5         6        7         8
#> 1  0.0000000 0.9481949 2.213935 2.892397 2.091172 1.1068254 1.871918 1.1262321
#> 2  0.9481949 0.0000000 3.161041 3.718875 1.304389 1.8721339 2.808416 0.8732873
#> 3  2.2139351 3.1610409 0.000000 1.489855 4.167406 1.7661489 0.439392 3.0380320
#> 4  2.8923971 3.7188750 1.489855 0.000000 4.345790 2.9595953 1.369012 3.2373281
#> 5  2.0911723 1.3043885 4.167406 4.345790 0.000000 3.1395577 3.760655 1.1437240
#> 6  1.1068254 1.8721339 1.766149 2.959595 3.139558 0.0000000 1.628525 2.2330576
#> 7  1.8719176 2.8084164 0.439392 1.369012 3.760655 1.6285246 0.000000 2.6240565
#> 8  1.1262321 0.8732873 3.038032 3.237328 1.143724 2.2330576 2.624056 0.0000000
#> 9  0.8010169 1.6043499 1.727931 2.121645 2.449059 1.4325743 1.312377 1.3118932
#> 10 0.5788457 1.4295799 1.857021 2.810603 2.650850 0.5354531 1.597215 1.7027017
#>            9        10
#> 1  0.8010169 0.5788457
#> 2  1.6043499 1.4295799
#> 3  1.7279309 1.8570210
#> 4  2.1216450 2.8106031
#> 5  2.4490588 2.6508496
#> 6  1.4325743 0.5354531
#> 7  1.3123766 1.5972152
#> 8  1.3118932 1.7027017
#> 9  0.0000000 0.9851833
#> 10 0.9851833 0.0000000
all.equal(costs(model), distances)
#> [1] TRUE
```
