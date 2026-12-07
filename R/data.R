#' French cities
#'
#' French cities with 50,000 inhabitants or more.
#'
#' This data set describes all cities of Metropolitan France with 50,000 or more
#' inhabitants in 2022, excluding Corsican cities. It contains 121 cities
#' described by 10 variables. The data frame is sorted in decreasing order of
#' population, making it straightforward to select the most populous cities.
#' The same order is used for the rows and columns of the distance matrices
#' [french_cities_distances] and [french_cities_times].
#'
#' The population and administrative information was collected from the INSEE
#' open data in November 2025. These data are distributed under the
#' [French "Open Licence"](https://www.data.gouv.fr/pages/legal/licences/etalab-2-0).
#' Geographical coordinates and areas were obtained from the
#' [Geo API](https://geo.api.gouv.fr/) in November 2025 and are also
#' available under the French "Open Licence".
#'
#' @format A `data.frame` with 121 rows and 10 columns
#' \describe{
#' \item{id}{The INSEE code of the city according to the official geographical
#' code of 2025 (OGC)}
#' \item{name}{The name of the city}
#' \item{department}{The code of the department of the city in the OGC (see [french_departments])}
#' \item{region}{The code of the region of the city in the OGC (see [french_regions])}
#' \item{population}{The population of the city in 2022}
#' \item{area}{The area of the city in square kilometres}
#' \item{th_longitude}{The longitude of the town hall of the city (epsg:4326)}
#' \item{th_latitude}{The latitude of the town hall of the city (epsg:4326)}
#' \item{centre_longitude}{The longitude of the centre of the city (epsg:4326)}
#' \item{centre_latitude}{The latitude of the centre of the city (epsg:4326)}
#' }
#' @seealso [french_departments], [french_regions], [french_cities_distances] and
#'   [french_cities_times]
#' @source INSEE Population census - Main extraction (2022)
#'   <https://catalogue-donnees.insee.fr/en/catalogue/recherche/DS_RP_POPULATION_PRINC>
#'
#'   INSEE Official Geographical Code (2025)
#'   <https://www.data.gouv.fr/datasets/code-officiel-geographique-cog/>
#'   <https://www.data.gouv.fr/api/1/datasets/r/91a95bee-c7c8-45f9-a8aa-f14cc4697545>
#'
#'   Geo API (2025) <https://geo.api.gouv.fr/>
#'
"french_cities"

#' French departments
#'
#' This data set contains the list of all French departments. It can be joined
#' with the [french_regions] or the [french_cities] data set. The data set was
#' extracted from the INSEE open data in November 2025. These data are
#' distributed under the [French "Open
#' Licence"](https://www.data.gouv.fr/pages/legal/licences/etalab-2-0).
#'
#' @format A `data.frame` with 101 rows and 3 columns
#' \describe{
#' \item{department}{The code of the department in the official geographical
#' code of 2025 (OGC)}
#' \item{region}{The code of the region of the department in the OGC (see
#' [french_regions])}
#' \item{name}{The name of the department}
#' }
#' @seealso [french_cities] and [french_regions]
#' @source INSEE Official Geographical Code (2025)
#'   <https://www.data.gouv.fr/datasets/code-officiel-geographique-cog/>
#'   <https://www.data.gouv.fr/api/1/datasets/r/91a95bee-c7c8-45f9-a8aa-f14cc4697545>
#'
"french_departments"

#' French regions
#'
#' This data set contains the list of all French regions. It can be joined with
#' the [french_departments] or the [french_cities] data set. The data set was
#' extracted from the INSEE open data in November 2025. These data are
#' distributed under the [French "Open
#' Licence"](https://www.data.gouv.fr/pages/legal/licences/etalab-2-0).
#'
#' @format A `data.frame` with 18 rows and 2 columns
#' \describe{
#' \item{region}{The code of the region in the official geographical
#' code of 2025 (OGC)}
#' \item{name}{The name of the region}
#' }
#' @seealso [french_departments] and [french_cities]
#' @source INSEE Official Geographical Code (2025)
#'   <https://www.data.gouv.fr/datasets/code-officiel-geographique-cog/>
#'   <https://www.data.gouv.fr/api/1/datasets/r/91a95bee-c7c8-45f9-a8aa-f14cc4697545>
#'
"french_regions"

#' Distances and travel times between French cities
#'
#' Distances in metres and travel times in seconds between the French cities
#' with at least 50,000 inhabitants ([french_cities]).
#'
#' Both data sets are square matrices of dimension (121, 121). If `D` is one of
#' the matrices, `D[i,j]` is the distance from the city with id `rownames(D)[i]`
#' to the city with id `colnames(D)[j]` expressed in metres
#' (`french_cities_distances`) or in seconds (`french_cities_times`). The
#' distance is measured along the fastest path from `i` to `j` on the French road
#' network as computed by the [OSRM](https://project-osrm.org/) engine (see
#' details below). Ids in
#' column and row names can be used to get information on the cities in the
#' [french_cities] data set (column `id`). Rows and columns are sorted in
#' decreasing order of population, as in [french_cities]. Note that the matrices
#' are not symmetric.
#'
#' @section Distance calculation:
#'
#'   The distances and durations have been computed using the
#'   [OSRM](https://project-osrm.org/) engine in version
#'   [6.0.0](https://github.com/Project-OSRM/osrm-backend/releases/tag/v6.0.0).
#'
#'   Calculations are based on the `car` profile included in the OSRM sources
#'   of version 6.0.0.
#'
#'   French roads are provided by
#'   [OpenStreetMap](https://www.openstreetmap.org) under the
#'   [Open Data Commons Open Database License (ODbL)](https://opendatacommons.org/licenses/odbl/).
#'   The [GeoFabrik](https://download.geofabrik.de/europe/france/index.html)
#'   export dated 2025-11-07T21:20:50Z was used.
#'
#' @format Numeric matrices with 121 rows and 121 columns
#' @seealso [french_cities]
#' @source Geo API (2025) <https://geo.api.gouv.fr/>
#'
#'   OpenStreetMap <https://www.openstreetmap.org>
#'
#'   GeoFabrik <https://download.geofabrik.de/europe/france/index.html>
#'
#'   OSRM <https://project-osrm.org/>
"french_cities_distances"

#' French cities travel times
#' @rdname french_cities_distances
"french_cities_times"

#' Sites of the Khabur Triangle
#'
#' Archaeological sites of the Khabur Triangle (north-eastern Syria) occupied
#' during the Middle Bronze Age (2000-1600 BC, `khabur_mba_sites`, 259 sites)
#' and during the Iron Age (1200-600 BC, `khabur_ia_sites`, 276 sites), with
#' rough estimates of their size, as used by Davies et al. (2014) to model the
#' settlement structure of the region.
#'
#' The sites and their sizes come from the archaeological surveys of the region
#' listed in section 2.2 of Davies et al. (2014). The sizes are rough estimates
#' in hectares, a relative proxy of the population of the sites. The travel
#' costs between the sites are given by [khabur_mba_costs] and
#' [khabur_ia_costs], whose rows and columns are in the order of the sites, and
#' the waterways of the region by [khabur_rivers].
#'
#' The data sets were built from the data distributed by the authors of the
#' paper (see the source), with two corrections agreed with Mark Altaweel. The
#' original Middle Bronze Age data contain Tell Arbid twice, as "Tell Aarbid"
#' (7 ha) and "Tell Arbid" (19 ha), at the same location: a single site is kept,
#' named "Tell Arbid", with the size of 7 ha given in the paper. The original
#' Iron Age travel costs contain six sites that are absent from the list of
#' sites; they are removed.
#'
#' These data are distributed under the Creative Commons Attribution licence
#' ([CC-BY](https://creativecommons.org/licenses/by/4.0/)) by Toby Davies,
#' Hannah Fry, Alan Wilson, Alessio Palmisano, Mark Altaweel and Karen Radner.
#'
#' @format Data frames with 259 rows (`khabur_mba_sites`) and 276 rows
#'   (`khabur_ia_sites`), and 8 columns
#' \describe{
#' \item{id}{The identifier of the site in the original data. The ids of the
#'   Middle Bronze Age sites range from 1 to 260, without 37 (the removed
#'   duplicate of Tell Arbid); the ids of the Iron Age sites range from 1 to
#'   282, without the six sites removed from the costs. They are the row and
#'   column names of the cost matrices}
#' \item{name}{The name of the site, `NA` for unnamed sites (4 Middle Bronze
#'   Age sites and 127 Iron Age sites). Some names are shared by distinct
#'   sites}
#' \item{size}{The estimated size of the site in hectares}
#' \item{height}{The height of the site (tell) in metres, `NA` when unknown}
#' \item{x}{The easting of the site in metres (WGS 84 / UTM zone 37N,
#'   epsg:32637)}
#' \item{y}{The northing of the site in metres (WGS 84 / UTM zone 37N,
#'   epsg:32637)}
#' \item{longitude}{The longitude of the site (epsg:4326)}
#' \item{latitude}{The latitude of the site (epsg:4326)}
#' }
#' @seealso [khabur_mba_costs], [khabur_ia_costs] and [khabur_rivers]
#' @references Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M.
#'   and Radner, K. (2014). Application of an entropy maximizing and dynamics
#'   model for understanding settlement structure: the Khabur Triangle in the
#'   Middle Bronze and Iron Ages. *Journal of Archaeological Science* 43,
#'   141-154. \doi{10.1016/j.jas.2013.12.014}
#' @source Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and
#'   Radner, K. Khabur Triangle model data, UCL Discovery,
#'   <https://discovery.ucl.ac.uk/id/eprint/1414597/>
#' @examples
#' # the largest sites of each period
#' head(khabur_mba_sites[order(khabur_mba_sites$size, decreasing = TRUE), ])
#' head(khabur_ia_sites[order(khabur_ia_sites$size, decreasing = TRUE), ])
"khabur_mba_sites"

#' Iron Age sites of the Khabur Triangle
#' @rdname khabur_mba_sites
"khabur_ia_sites"

#' Travel costs between the sites of the Khabur Triangle
#'
#' Travel costs between the archaeological sites of the Khabur Triangle during
#' the Middle Bronze Age (`khabur_mba_costs`, between the 259 sites of
#' [khabur_mba_sites]) and the Iron Age (`khabur_ia_costs`, between the 276
#' sites of [khabur_ia_sites]), as used by Davies et al. (2014).
#'
#' If `C` is one of the matrices, `C[i, j]` is the cost of travel from the site
#' with id `rownames(C)[i]` to the site with id `colnames(C)[j]` (column `id`
#' of the sites). Rows and columns are in the order of the sites. The diagonal
#' is zero.
#'
#' The costs were calculated by Davies et al. (2014) with a cost surface
#' analysis that accounts for the terrain (see section 3.1 of the paper).
#' Their unit is not documented: the costs are about 0.75 times the Euclidean
#' distance in metres between the sites, which is consistent with walking
#' times in seconds. The matrices are not exactly symmetric (the mean relative
#' difference between `C[i, j]` and `C[j, i]` is about 1%).
#'
#' These data are distributed under the Creative Commons Attribution licence
#' ([CC-BY](https://creativecommons.org/licenses/by/4.0/)) by Toby Davies,
#' Hannah Fry, Alan Wilson, Alessio Palmisano, Mark Altaweel and Karen Radner.
#' See [khabur_mba_sites] for the corrections made to the original data.
#'
#' @format Numeric matrices with 259 rows and 259 columns (`khabur_mba_costs`)
#'   and 276 rows and 276 columns (`khabur_ia_costs`)
#' @seealso [khabur_mba_sites], [khabur_ia_sites]
#' @references Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M.
#'   and Radner, K. (2014). Application of an entropy maximizing and dynamics
#'   model for understanding settlement structure: the Khabur Triangle in the
#'   Middle Bronze and Iron Ages. *Journal of Archaeological Science* 43,
#'   141-154. \doi{10.1016/j.jas.2013.12.014}
#' @source Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and
#'   Radner, K. Khabur Triangle model data, UCL Discovery,
#'   <https://discovery.ucl.ac.uk/id/eprint/1414597/>
#' @examples
#' # trips between the Middle Bronze Age sites (costs in hours, assuming
#' # seconds): one unit of trips from each site, the observed sizes as
#' # attractivenesses
#' trips <- static_blvim(khabur_mba_costs / 3600,
#'   X = rep(1, nrow(khabur_mba_sites)), alpha = 1, beta = 1,
#'   Z = khabur_mba_sites$size, bipartite = FALSE
#' )
#' # the most visited sites
#' visits <- destination_flow(trips)
#' head(khabur_mba_sites$name[order(visits, decreasing = TRUE)])
"khabur_mba_costs"

#' Iron Age travel costs of the Khabur Triangle
#' @rdname khabur_mba_costs
"khabur_ia_costs"

#' Waterways of the Khabur Triangle
#'
#' The waterways of the Khabur Triangle used by Davies et al. (2014) to count
#' the rivers crossed by the straight path between two sites of
#' [khabur_mba_sites] or [khabur_ia_sites].
#'
#' The waterways are 94 polylines, given by their vertices: each row of the
#' data frame is a vertex, and the vertices of a polyline are consecutive rows
#' with the same `part`. The polylines are pieces of digitised waterways rather
#' than whole rivers.
#'
#' These data are distributed under the Creative Commons Attribution licence
#' ([CC-BY](https://creativecommons.org/licenses/by/4.0/)) by Toby Davies,
#' Hannah Fry, Alan Wilson, Alessio Palmisano, Mark Altaweel and Karen Radner.
#'
#' @format A `data.frame` with 1440 rows and 5 columns
#' \describe{
#' \item{part}{The identifier of the polyline of the vertex (from 1 to 94)}
#' \item{x}{The easting of the vertex in metres (WGS 84 / UTM zone 37N,
#'   epsg:32637)}
#' \item{y}{The northing of the vertex in metres (WGS 84 / UTM zone 37N,
#'   epsg:32637)}
#' \item{longitude}{The longitude of the vertex (epsg:4326)}
#' \item{latitude}{The latitude of the vertex (epsg:4326)}
#' }
#' @seealso [khabur_mba_sites], [khabur_ia_sites]
#' @references Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M.
#'   and Radner, K. (2014). Application of an entropy maximizing and dynamics
#'   model for understanding settlement structure: the Khabur Triangle in the
#'   Middle Bronze and Iron Ages. *Journal of Archaeological Science* 43,
#'   141-154. \doi{10.1016/j.jas.2013.12.014}
#' @source Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and
#'   Radner, K. Khabur Triangle model data, UCL Discovery,
#'   <https://discovery.ucl.ac.uk/id/eprint/1414597/>
"khabur_rivers"
