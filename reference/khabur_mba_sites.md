# Sites of the Khabur Triangle

Archaeological sites of the Khabur Triangle (north-eastern Syria)
occupied during the Middle Bronze Age (2000-1600 BC, `khabur_mba_sites`,
259 sites) and during the Iron Age (1200-600 BC, `khabur_ia_sites`, 276
sites), with rough estimates of their size, as used by Davies et al.
(2014) to model the settlement structure of the region.

## Usage

``` r
khabur_mba_sites

khabur_ia_sites
```

## Format

Data frames with 259 rows (`khabur_mba_sites`) and 276 rows
(`khabur_ia_sites`), and 8 columns

- id:

  The identifier of the site in the original data. The ids of the Middle
  Bronze Age sites range from 1 to 260, without 37 (the removed
  duplicate of Tell Arbid); the ids of the Iron Age sites range from 1
  to 282, without the six sites removed from the costs. They are the row
  and column names of the cost matrices

- name:

  The name of the site, `NA` for unnamed sites (4 Middle Bronze Age
  sites and 127 Iron Age sites). Some names are shared by distinct sites

- size:

  The estimated size of the site in hectares

- height:

  The height of the site (tell) in metres, `NA` when unknown

- x:

  The easting of the site in metres (WGS 84 / UTM zone 37N, epsg:32637)

- y:

  The northing of the site in metres (WGS 84 / UTM zone 37N, epsg:32637)

- longitude:

  The longitude of the site (epsg:4326)

- latitude:

  The latitude of the site (epsg:4326)

An object of class `data.frame` with 276 rows and 8 columns.

## Source

Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and Radner,
K. Khabur Triangle model data, UCL Discovery,
<https://discovery.ucl.ac.uk/id/eprint/1414597/>

## Details

The sites and their sizes come from the archaeological surveys of the
region listed in section 2.2 of Davies et al. (2014). The sizes are
rough estimates in hectares, a relative proxy of the population of the
sites. The travel costs between the sites are given by
[khabur_mba_costs](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_costs.md)
and
[khabur_ia_costs](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_costs.md),
whose rows and columns are in the order of the sites, and the waterways
of the region by
[khabur_rivers](https://fabrice-rossi.github.io/blvim/reference/khabur_rivers.md).

The data sets were built from the data distributed by the authors of the
paper (see the source), with two corrections agreed with Mark Altaweel.
The original Middle Bronze Age data contain Tell Arbid twice, as "Tell
Aarbid" (7 ha) and "Tell Arbid" (19 ha), at the same location: a single
site is kept, named "Tell Arbid", with the size of 7 ha given in the
paper. The original Iron Age travel costs contain six sites that are
absent from the list of sites; they are removed.

These data are distributed under the Creative Commons Attribution
licence ([CC-BY](https://creativecommons.org/licenses/by/4.0/)) by Toby
Davies, Hannah Fry, Alan Wilson, Alessio Palmisano, Mark Altaweel and
Karen Radner.

## References

Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and Radner,
K. (2014). Application of an entropy maximizing and dynamics model for
understanding settlement structure: the Khabur Triangle in the Middle
Bronze and Iron Ages. *Journal of Archaeological Science* 43, 141-154.
[doi:10.1016/j.jas.2013.12.014](https://doi.org/10.1016/j.jas.2013.12.014)

## See also

[khabur_mba_costs](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_costs.md),
[khabur_ia_costs](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_costs.md)
and
[khabur_rivers](https://fabrice-rossi.github.io/blvim/reference/khabur_rivers.md)

## Examples

``` r
# the largest sites of each period
head(khabur_mba_sites[order(khabur_mba_sites$size, decreasing = TRUE), ])
#>      id                name size height        x       y longitude latitude
#> 59   60         Tell Leilan   90     20 723138.8 4093207  41.50627 36.95853
#> 60   61        Tell Farfara   80     27 708022.9 4077735  41.33238 36.82263
#> 61   62           Tell Brak   45     43 683912.9 4059942  41.05793 36.66733
#> 68   69 Tell Muhammed Diyab   35     23 728376.3 4089577  41.56395 36.92458
#> 240 241          Tell Muzan   35     25 677507.7 4103138  40.99640 37.05771
#> 198 199          al-Andalus   30     12 733811.3 4056273  41.61469 36.62334
head(khabur_ia_sites[order(khabur_ia_sites$size, decreasing = TRUE), ])
#>      id          name size height        x       y longitude latitude
#> 226 231 Tell Hamidiya 24.0     47 693198.9 4076639  41.16600 36.81590
#> 228 233   Tell al 'ID 19.0     18 707851.5 4091686  41.33428 36.94833
#> 28   28    Tell Badan 17.5     NA 697779.4 4104206  41.22453 37.06327
#> 65   68  Tell Effendi 17.0     NA 651419.7 4071377  40.69677 36.77610
#> 227 232    Tell Halaf 14.0     26 592657.8 4076074  40.03900 36.82600
#> 75   78   Tell Beydar 12.0     27 641736.1 4067118  40.58751 36.73922
```
