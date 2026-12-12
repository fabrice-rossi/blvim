## Borders of the departments of Île-de-France, drawn under the maps of
## vignette("tutorial").
##
## Source: ADMIN EXPRESS COG CARTO (IGN), the cartographic version of the
## administrative boundaries of the official geographical code, distributed
## under the Etalab Open Licence 2.0, the licence of the INSEE data of the
## package. The departments are downloaded from the WFS service of the IGN
## Géoplateforme, simplified (tolerance of 100 m, much less than the width
## of a line on the maps) and saved with their code and name in
## inst/extdata/idf_departments.rds, installed with the package so that the
## code of the tutorial can be run.
##
## Run by hand from the root of the package (needs sf and an internet
## connection): Rscript data-raw/departments.R

wfs_url <- paste0(
  "https://data.geopf.fr/wfs/ows?SERVICE=WFS&VERSION=2.0.0",
  "&REQUEST=GetFeature",
  "&TYPENAMES=ADMINEXPRESS-COG-CARTO.LATEST:departement",
  "&OUTPUTFORMAT=application/json",
  ## Île-de-France is the region 11 of the official geographical code
  "&CQL_FILTER=code_insee_de_la_region=%2711%27"
)
departments <- sf::st_read(wfs_url, quiet = TRUE)
departments <- departments[order(departments$code_insee), ]
departments <- sf::st_sf(
  department = departments$code_insee,
  name = departments$nom_officiel,
  geometry = sf::st_geometry(departments)
)
## simplified in metres, in the Lambert 93 projection
departments <- sf::st_transform(departments, "EPSG:2154")
departments <- sf::st_simplify(departments,
  preserveTopology = TRUE,
  dTolerance = 100
)
departments <- sf::st_transform(departments, "EPSG:4326")
rownames(departments) <- NULL
attr(departments, "source") <- list(
  data = "ADMIN EXPRESS COG CARTO, IGN (Etalab Open Licence 2.0)",
  url = wfs_url,
  downloaded = format(Sys.Date()),
  simplification = "100 m (Lambert 93)"
)
dir.create(file.path("inst", "extdata"), showWarnings = FALSE, recursive = TRUE)
saveRDS(departments, file.path("inst", "extdata", "idf_departments.rds"))
