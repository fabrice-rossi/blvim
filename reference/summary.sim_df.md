# Summary of a SIM data frame

This function summarises a SIM data frame (see
[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md))
in two parts: the columns of the data frame other than its `sim_list`
column (the parameters `alpha` and `beta`, the variables computed from
the models and any column added to the data frame), as
[`summary.data.frame()`](https://rdrr.io/r/base/summary.html) does, and
the collection of spatial interaction models of its `sim_list` column
(see
[`sim_column()`](https://fabrice-rossi.github.io/blvim/reference/sim_column.md)),
as
[`summary.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_list.md)
does.

## Usage

``` r
# S3 method for class 'sim_df'
summary(object, ...)

# S3 method for class 'summary_sim_df'
print(x, ...)
```

## Arguments

- object:

  a SIM data frame, an object of class `sim_df`

- ...:

  additional parameters passed to
  [`summary.data.frame()`](https://rdrr.io/r/base/summary.html) for the
  columns, such as `digits` or `maxsum`

- x:

  an object of class `summary_sim_df` produced by `summary.sim_df()`

## Value

an object of class `summary_sim_df` and `list` with the following
elements:

- `n_models`: the number of models (rows) of the data frame;

- `sim_column`: the name of its `sim_list` column;

- `columns`: the summary of the other columns, a `table` computed by
  [`summary.data.frame()`](https://rdrr.io/r/base/summary.html);

- `sims`: the summary of the collection of models, computed by
  [`summary.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_list.md),
  or `NULL` when the data frame has no row.

## See also

[`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md),
[`summary.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_list.md),
[`summary.sim()`](https://fabrice-rossi.github.io/blvim/reference/summary.sim.md)

## Examples

``` r
distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
production <- rep(1, 10)
attractiveness <- rep(1, 10)
all_flows <- grid_blvim(distances, production, c(1.1, 1.25, 1.5),
  c(1, 2, 3) / 500, attractiveness,
  bipartite = FALSE
)
summary(sim_df(all_flows))
#> 
#> ── Summary of a SIM data frame of 9 models ─────────────────────────────────────
#> 
#> ── Columns other than sim ──
#> 
#>      alpha            beta         diversity       mean_cost    
#>  Min.   :1.100   Min.   :0.002   Min.   :1.000   Min.   :136.9  
#>  1st Qu.:1.100   1st Qu.:0.002   1st Qu.:1.928   1st Qu.:284.7  
#>  Median :1.250   Median :0.004   Median :1.968   Median :311.0  
#>  Mean   :1.283   Mean   :0.004   Mean   :2.454   Mean   :315.0  
#>  3rd Qu.:1.500   3rd Qu.:0.006   3rd Qu.:1.977   3rd Qu.:379.5  
#>  Max.   :1.500   Max.   :0.006   Max.   :6.744   Max.   :451.1  
#>    potential         iterations    converged     
#>  Min.   :-5.7952   Min.   :12.00   Mode:logical  
#>  1st Qu.:-3.5132   1st Qu.:23.00   TRUE:9        
#>  Median :-0.7325   Median :31.00                 
#>  Mean   : 0.0921   Mean   :42.22                 
#>  3rd Qu.: 4.4878   3rd Qu.:60.00                 
#>  Max.   : 7.0109   Max.   :85.00                 
#> 
#> ── Summary of a collection of 9 spatial interaction models ──
#> 
#> All models have 10 origin locations and 10 destination locations.
#> 
#> ── Median representation ──
#> 
#> ── Median spatial interaction model 
#> Spatial interaction model with 10 origin locations and 10 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.25 and inverse cost scale (beta) =
#> 0.004
#> ℹ The BLV model converged after 28 iterations.
#> 
#> ── Homogeneity 
#> distortion: 1.6
#> within variance: 89.396
#> 
#> ── Terminals ──
#> 
#> The list has 4 different terminal configurations
```
