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
#>            1        2         3         4         5         6         7
#> 1  0.0000000 2.934614 0.7967936 1.1631361 0.8728746 2.0540644 0.6914665
#> 2  2.9346141 0.000000 2.3893498 1.8026964 2.4638476 0.9733860 3.4670588
#> 3  0.7967936 2.389350 0.0000000 0.9092451 1.1889542 1.6653991 1.1028905
#> 4  1.1631361 1.802696 0.9092451 0.0000000 0.7399011 0.8911173 1.7815371
#> 5  0.8728746 2.463848 1.1889542 0.7399011 0.0000000 1.4968196 1.5621727
#> 6  2.0540644 0.973386 1.6653991 0.8911173 1.4968196 0.0000000 2.6551898
#> 7  0.6914665 3.467059 1.1028905 1.7815371 1.5621727 2.6551898 0.0000000
#> 8  1.3265071 1.619221 0.8186183 0.3799807 1.0977033 0.8484454 1.8532583
#> 9  1.7045383 1.295612 1.0943495 0.7428320 1.4806890 0.7415683 2.1822201
#> 10 1.7526888 1.547641 1.6074265 0.6985118 1.0234049 0.6011637 2.4188804
#>            8         9        10
#> 1  1.3265071 1.7045383 1.7526888
#> 2  1.6192213 1.2956117 1.5476413
#> 3  0.8186183 1.0943495 1.6074265
#> 4  0.3799807 0.7428320 0.6985118
#> 5  1.0977033 1.4806890 1.0234049
#> 6  0.8484454 0.7415683 0.6011637
#> 7  1.8532583 2.1822201 2.4188804
#> 8  0.0000000 0.3995890 0.9185801
#> 9  0.3995890 0.0000000 1.0660857
#> 10 0.9185801 1.0660857 0.0000000
all.equal(costs(model), distances)
#> [1] TRUE
```
