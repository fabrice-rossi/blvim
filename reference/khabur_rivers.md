# Waterways of the Khabur Triangle

The waterways of the Khabur Triangle used by Davies et al. (2014) to
count the rivers crossed by the straight path between two sites of
[khabur_mba_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md)
or
[khabur_ia_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md).

## Usage

``` r
khabur_rivers
```

## Format

A `data.frame` with 1440 rows and 5 columns

- part:

  The identifier of the polyline of the vertex (from 1 to 94)

- x:

  The easting of the vertex in metres (WGS 84 / UTM zone 37N,
  epsg:32637)

- y:

  The northing of the vertex in metres (WGS 84 / UTM zone 37N,
  epsg:32637)

- longitude:

  The longitude of the vertex (epsg:4326)

- latitude:

  The latitude of the vertex (epsg:4326)

## Source

Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and Radner,
K. Khabur Triangle model data, UCL Discovery,
<https://discovery.ucl.ac.uk/id/eprint/1414597/>

## Details

The waterways are 94 polylines, given by their vertices: each row of the
data frame is a vertex, and the vertices of a polyline are consecutive
rows with the same `part`. The polylines are pieces of digitised
waterways rather than whole rivers.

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

[khabur_mba_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md),
[khabur_ia_sites](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md)
