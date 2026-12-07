## Khabur Triangle data sets (Middle Bronze Age and Iron Age sites)
##
## Source: the data of the Khabur model of
##
##   Davies, T., Fry, H., Wilson, A., Palmisano, A., Altaweel, M. and
##   Radner, K. (2014). Application of an entropy maximizing and dynamics
##   model for understanding settlement structure: the Khabur Triangle in the
##   Middle Bronze and Iron Ages. Journal of Archaeological Science 43,
##   141-154. doi:10.1016/j.jas.2013.12.014
##
## distributed under the CC-BY licence as the archive `KhaburModeling.zip` at
## <https://discovery.ucl.ac.uk/id/eprint/1414597/>. Authors of the data set,
## as listed there (the attribution must name all of them): Toby Davies,
## Hannah Fry, Alan Wilson, Alessio Palmisano, Mark Altaweel and Karen Radner.
## See section 2.2 and section 3.1 of the paper for the production of the data:
## the sites come from the archaeological surveys of the Khabur Triangle
## listed there, with rough estimates of their size in hectares, and the
## travel costs between the sites come from a cost surface analysis that
## accounts for the terrain (Fontenari et al., 2005).
##
## The site does not allow automated downloads: download the archive by hand
## and save it as `data-raw/download/KhaburModeling.zip`. Run this script
## from the root of the project.
##
## The shapefiles are read inside the archive (GDAL's /vsizip/ file system):
## the archive is never extracted. It also contains Python code, a Mac
## application and a pickle, which are not used.
##
## Changes made to the original data:
##
## - Middle Bronze Age: the original file has 260 sites (as in the paper),
##   but Tell Arbid appears twice, as "Tell Aarbid" (7 ha) and "Tell Arbid"
##   (19 ha), at the same location and with identical costs. As agreed with
##   Mark Altaweel, a single site is kept, named "Tell Arbid", with a size of
##   7 ha as in the paper (Section 2.2 and Table 2). The data set has 259
##   sites.
## - Iron Age: the original cost matrix has 276 rows (the 276 sites of the
##   paper) but 282 columns: 6 sites were removed from the rows only (one of
##   them is the duplicate of Tell Arbid). As agreed with Mark Altaweel, the
##   columns of these sites are dropped.
## - Line breaks in site names are replaced by spaces.
##
## The costs are kept as in the source (zero diagonal, slightly asymmetric).
## The model of the paper also uses the number of river crossings of the
## straight segment between two sites; the waterways used for that are
## provided as `khabur_rivers`.

library(sf)

archive_file <- file.path("data-raw", "download", "KhaburModeling.zip")
archive_md5 <- "06c262dc3a8b175fcfeb315614cd93a3"
if (!file.exists(archive_file)) {
  cli::cli_abort(c(
    "I need the archive {.file {archive_file}}.",
    "i" = "Download it from
           {.url https://discovery.ucl.ac.uk/id/eprint/1414597/}."
  ))
}
if (unname(tools::md5sum(archive_file)) != archive_md5) {
  cli::cli_abort(
    "{.file {archive_file}} is not the expected archive (md5 mismatch)."
  )
}

#' Read a shapefile inside the archive
#'
#' @param path path of the shapefile in the `data` directory of the archive
#' @returns an sf object
#' @noRd
read_archive_shp <- function(path) {
  st_read(
    file.path("/vsizip", archive_file, "KhaburModeling-1", "data", path),
    quiet = TRUE
  )
}

#' Read the sites and the cost matrix of a period
#'
#' Removes the cost columns of the sites that are absent from the rows, so
#' that the cost matrix is square with rows and columns in the same order.
#'
#' @param path path of the shapefile in the `data` directory of the archive
#' @param height_col name of the column of the height of the site
#' @returns a list with `sites` (data frame) and `costs` (square matrix)
#' @noRd
read_period <- function(path, height_col) {
  s <- read_archive_shp(path)
  df <- st_drop_geometry(s)
  ## the row of each site is "cat", which is also the index of its column
  ## (the diagonal costs are 0)
  costs <- as.matrix(df[, paste0("point", df$cat)])
  stopifnot(all(diag(costs) == 0))
  xy <- st_coordinates(s)
  lonlat <- st_coordinates(st_transform(s, 4326))
  sites <- data.frame(
    id = as.integer(df$cat),
    name = gsub("\\s*[\r\n]+\\s*", " ", df$Site_name),
    size = df$Size__ha_,
    height = df[[height_col]],
    x = xy[, 1],
    y = xy[, 2],
    longitude = lonlat[, 1],
    latitude = lonlat[, 2]
  )
  Encoding(sites$name) <- "UTF-8"
  dimnames(costs) <- list(sites$id, sites$id)
  list(
    sites = sites, costs = costs,
    n_cost_cols = sum(grepl("^point[0-9]+$", names(df)))
  )
}

## Middle Bronze Age
mba <- read_period("MB-sites_Jazira/MB_costmatrix.shp", "height")
stopifnot(nrow(mba$sites) == 260, mba$n_cost_cols == 260)
arbid <- which(mba$sites$name %in% c("Tell Aarbid", "Tell Arbid"))
stopifnot(
  length(arbid) == 2,
  mba$costs[arbid[1], arbid[2]] == 0,
  mba$costs[arbid[2], arbid[1]] == 0,
  all(mba$costs[arbid[1], -arbid] == mba$costs[arbid[2], -arbid]),
  all(mba$costs[-arbid, arbid[1]] == mba$costs[-arbid, arbid[2]])
)
## keep the row of "Tell Arbid" (it has the height of the tell), with the size
## of "Tell Aarbid"
keep <- arbid[mba$sites$name[arbid] == "Tell Arbid"]
drop <- setdiff(arbid, keep)
mba$sites$size[keep] <- 7
mba$sites <- mba$sites[-drop, ]
rownames(mba$sites) <- NULL
mba$costs <- mba$costs[-drop, -drop]
khabur_mba_sites <- mba$sites
khabur_mba_costs <- mba$costs

## Iron Age
ia <- read_period("IA-sites_Jazira/IA_costmatrix.shp", "height_m")
stopifnot(nrow(ia$sites) == 276, ia$n_cost_cols == 282)
khabur_ia_sites <- ia$sites
khabur_ia_costs <- ia$costs

## Waterways: one row per vertex, `part` identifies the polyline
rivers <- st_cast(
  read_archive_shp("Waterway_Data/rivers.shp"), "LINESTRING", warn = FALSE
)
rivers_xy <- st_coordinates(rivers)
rivers_lonlat <- st_coordinates(st_transform(rivers, 4326))
khabur_rivers <- data.frame(
  part = as.integer(rivers_xy[, "L1"]),
  x = rivers_xy[, "X"],
  y = rivers_xy[, "Y"],
  longitude = rivers_lonlat[, "X"],
  latitude = rivers_lonlat[, "Y"]
)

usethis::use_data(
  khabur_mba_sites, khabur_mba_costs,
  khabur_ia_sites, khabur_ia_costs,
  khabur_rivers,
  overwrite = TRUE
)
