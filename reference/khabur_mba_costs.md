# Travel costs between the sites of the Khabur Triangle

Travel costs between the archaeological sites of the Khabur Triangle
during the Middle Bronze Age (`khabur_mba_costs`, between the 259 sites
of
[khabur_mba_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md))
and the Iron Age (`khabur_ia_costs`, between the 276 sites of
[khabur_ia_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md)),
as used by Davies et al. (2014).

## Usage

``` r
khabur_mba_costs

khabur_ia_costs
```

## Format

Numeric matrices with 259 rows and 259 columns (`khabur_mba_costs`) and
276 rows and 276 columns (`khabur_ia_costs`)

An object of class `matrix` (inherits from `array`) with 276 rows and
276 columns.

## Source

Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and Radner,
K. Khabur Triangle model data, UCL Discovery,
<https://discovery.ucl.ac.uk/id/eprint/1414597/>

## Details

If `C` is one of the matrices, `C[i, j]` is the cost of travel from the
site with id `rownames(C)[i]` to the site with id `colnames(C)[j]`
(column `id` of the sites). Rows and columns are in the order of the
sites. The diagonal is zero.

The costs were calculated by Davies et al. (2014) with a cost surface
analysis that accounts for the terrain (see section 3.1 of the paper).
Their unit is not documented: the costs are about 0.75 times the
Euclidean distance in metres between the sites, which is consistent with
walking times in seconds. The matrices are not exactly symmetric (the
mean relative difference between `C[i, j]` and `C[j, i]` is about 1%).

These data are distributed under the Creative Commons Attribution
licence ([CC-BY](https://creativecommons.org/licenses/by/4.0/)) by Toby
Davies, Hannah Fry, Alan Wilson, Alessio Palmisano, Mark Altaweel and
Karen Radner. See
[khabur_mba_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md)
for the corrections made to the original data.

## References

Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and Radner,
K. (2014). Application of an entropy maximizing and dynamics model for
understanding settlement structure: the Khabur Triangle in the Middle
Bronze and Iron Ages. *Journal of Archaeological Science* 43, 141-154.
[doi:10.1016/j.jas.2013.12.014](https://doi.org/10.1016/j.jas.2013.12.014)

## See also

[khabur_mba_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md),
[khabur_ia_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md)

## Examples

``` r
# trips between the Middle Bronze Age sites (costs in hours, assuming
# seconds): one unit of trips from each site, the observed sizes as
# attractivenesses
trips <- static_blvim(khabur_mba_costs / 3600,
  X = rep(1, nrow(khabur_mba_sites)), alpha = 1, beta = 1,
  Z = khabur_mba_sites$size, bipartite = FALSE
)
# the most visited sites
visits <- destination_flow(trips)
head(khabur_mba_sites$name[order(visits, decreasing = TRUE)])
#> [1] "Tell Leilan"         "Tell Farfara"        "Tell Brak"          
#> [4] "Tell Muhammed Diyab" "Tell Hamidiyah"      "Tell al 'ID"        
```
