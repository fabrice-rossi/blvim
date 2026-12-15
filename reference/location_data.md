# Build the location data of a spatial interaction model

This function builds the location data of the origins or of the
destinations of a spatial interaction model, the list given as
`origin_data` or `destination_data` to
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) or
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
from a data frame with one row per location or from a simple feature
collection of points (an `sf` object).

## Usage

``` r
location_data(x, ...)

# S3 method for class 'data.frame'
location_data(x, names = NULL, positions = NULL, variables = NULL, ...)

# S3 method for class 'sf'
location_data(x, names = NULL, variables = NULL, ...)
```

## Arguments

- x:

  a data frame with one row per location, or an `sf` object whose
  geometries are points

- ...:

  additional parameters (not used)

- names:

  \<[`tidy-select`](https://tidyselect.r-lib.org/reference/language.html)\>
  the column of the names of the locations, or `NULL`

- positions:

  \<[`tidy-select`](https://tidyselect.r-lib.org/reference/language.html)\>
  the two or three numeric columns of the positions of the locations, or
  `NULL`

- variables:

  \<[`tidy-select`](https://tidyselect.r-lib.org/reference/language.html)\>
  the columns of the variables of the locations, or `NULL`. Use
  `everything()` to keep all the columns.

## Value

a list with the components `names`, `positions` and `variables`
described above, those that are selected

## Details

The columns of `x` are chosen with the tidy selection of the tidyverse
(see
[`vignette("syntax", package = "tidyselect")`](https://tidyselect.r-lib.org/articles/syntax.html)):
bare column names, character vectors, helpers such as
[`tidyselect::starts_with()`](https://tidyselect.r-lib.org/reference/starts_with.html)
and renaming with `c(new_name = old_name)`.

The location data list has the following components:

- `names`: the names of the locations, from the column selected by
  `names` (converted to a character vector), see
  [`location_names()`](https://fabrice-rossi.github.io/blvim/reference/location_names.md);

- `positions`: the positions of the locations, a numeric matrix with the
  two or three columns selected by `positions`, in that order, see
  [`location_positions()`](https://fabrice-rossi.github.io/blvim/reference/location_positions.md).
  The names of the columns, which can be changed by the selection, are
  used as the axis titles of the maps;

- `variables`: a data frame with the columns selected by `variables`,
  see
  [`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md).

A component whose selection is `NULL` (the default) is not included. The
same column can be used in several components, for instance as names and
as a variable.

For an `sf` object, the positions are the coordinates of its geometries,
which must be points (use for instance
[`sf::st_point_on_surface()`](https://r-spatial.github.io/sf/reference/geos_unary.html)
to represent polygons by points). Their columns are named `longitude`
and `latitude` for geographic coordinates, and `x` and `y` otherwise
(with `z` for three dimensional points). The geometry column cannot be
selected as a variable.

## See also

[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md),
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
[`location_names()`](https://fabrice-rossi.github.io/blvim/reference/location_names.md),
[`location_positions()`](https://fabrice-rossi.github.io/blvim/reference/location_positions.md),
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)

## Examples

``` r
idf <- french_cities$region == 11
cities <- french_cities[idf, ]
locations <- location_data(cities,
  names = name,
  positions = c(longitude = th_longitude, latitude = th_latitude),
  variables = c(department, population)
)
str(locations)
#> List of 3
#>  $ names    : chr [1:45] "Paris" "Saint-Denis" "Boulogne-Billancourt" "Montreuil" ...
#>  $ positions: num [1:45, 1:2] 2.35 2.36 2.24 2.44 2.25 ...
#>   ..- attr(*, "dimnames")=List of 2
#>   .. ..$ : NULL
#>   .. ..$ : chr [1:2] "longitude" "latitude"
#>  $ variables:'data.frame':   45 obs. of  2 variables:
#>   ..$ department: chr [1:45] "75" "93" "92" "93" ...
#>   ..$ population: int [1:45] 2113705 148907 120205 110758 107135 98119 95282 92859 91457 90692 ...
times <- french_cities_times[idf, idf] / 60
model <- blvim(times, cities$population / 1000, 1.2, 1 / 5,
  bipartite = FALSE, origin_data = locations, destination_data = locations
)
head(destination_variables(model))
#>   department population
#> 1         75    2113705
#> 2         93     148907
#> 3         92     120205
#> 4         93     110758
#> 5         95     107135
#> 6         92      98119
## from an sf object
cities_sf <- sf::st_as_sf(cities,
  coords = c("th_longitude", "th_latitude"), crs = 4326
)
str(location_data(cities_sf, names = name, variables = population))
#> List of 3
#>  $ names    : chr [1:45] "Paris" "Saint-Denis" "Boulogne-Billancourt" "Montreuil" ...
#>  $ positions: num [1:45, 1:2] 2.35 2.36 2.24 2.44 2.25 ...
#>   ..- attr(*, "dimnames")=List of 2
#>   .. ..$ : NULL
#>   .. ..$ : chr [1:2] "longitude" "latitude"
#>  $ variables:'data.frame':   45 obs. of  1 variable:
#>   ..$ population: int [1:45] 2113705 148907 120205 110758 107135 98119 95282 92859 91457 90692 ...
```
