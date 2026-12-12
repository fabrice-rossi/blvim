## Precomputes the relief drawn under the maps of the article "Settlements of
## the Khabur Triangle" (vignettes/articles/khabur.Rmd).
##
## The relief is a hillshade of the SRTM elevation model (NASA), downloaded
## from the Terrain Tiles of the AWS Open Data registry
## (https://registry.opendata.aws/terrain-tiles/, Terrarium encoding) with
## the maptiles package, and computed with the terra package. It covers the
## sites of both periods, with a margin. The script saves the shading as a
## matrix of integers from 0 (dark) to 255 (light), its extent in longitude
## and latitude and the settings of the calculation, in relief.rds, next to
## this script: the article only reads this file, and needs neither the
## network nor maptiles and terra.
##
## Run it from the package root (it needs the network, maptiles and terra):
##
##   Rscript vignettes/articles/khabur/relief.R

pkgload::load_all(".", quiet = TRUE)

out_file <- "vignettes/articles/khabur/relief.rds"

## extent: the sites of both periods, with a margin larger than the
## expansion of the limits of the maps
sites <- rbind(
  khabur_mba_sites[, c("longitude", "latitude")],
  khabur_ia_sites[, c("longitude", "latitude")]
)
margin <- c(longitude = 0.1, latitude = 0.05)
extent <- c(
  range(sites$longitude) + c(-1, 1) * margin[["longitude"]],
  range(sites$latitude) + c(-1, 1) * margin[["latitude"]]
)

## zoom 11 (pixels of about 60 m), aggregated by 3 for the figures
zoom <- 11L
aggregation <- 3L
## vertical exaggeration of the hillshade: the region is a plain, whose
## valleys are only a few metres deep
exaggeration <- 10
## the shading is stretched between these quantiles, for contrast
stretch <- c(0.01, 0.99)

terrarium <- maptiles::create_provider(
  name = "terrarium",
  url = paste0(
    "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/",
    "{z}/{x}/{y}.png"
  ),
  citation = "Terrain Tiles, AWS Open Data registry (SRTM, NASA)"
)
box <- terra::vect(terra::ext(extent), crs = "EPSG:4326")
tiles <- maptiles::get_tiles(box, provider = terrarium, zoom = zoom,
  crop = TRUE
)
## Terrarium encoding: elevation (m) = R * 256 + G + B / 256 - 32768
elevation <- tiles[[1]] * 256 + tiles[[2]] + tiles[[3]] / 256 - 32768
elevation <- terra::project(elevation, "EPSG:4326", method = "bilinear")
elevation <- terra::crop(elevation, terra::ext(extent))

## multidirectional hillshade (light from the west, the north-west, the
## north and the south-west), at the resolution of the tiles
z <- elevation * exaggeration
slope <- terra::terrain(z, "slope", unit = "radians")
aspect <- terra::terrain(z, "aspect", unit = "radians")
shades <- lapply(c(270, 315, 0, 225), function(direction) {
  terra::shade(slope, aspect, angle = 45, direction = direction)
})
hillshade <- Reduce(`+`, shades) / length(shades)
hillshade <- terra::aggregate(hillshade, aggregation, na.rm = TRUE)

values <- terra::as.matrix(hillshade, wide = TRUE)
limits <- stats::quantile(values, stretch, na.rm = TRUE)
values <- (values - limits[[1]]) / (limits[[2]] - limits[[1]])
values <- pmin(pmax(values, 0), 1)
## the border cells without slope: the lightest value
values[is.na(values)] <- 1
shading <- matrix(as.integer(round(255 * values)), nrow = nrow(values))

relief <- list(
  shading = shading,
  extent = stats::setNames(
    as.vector(terra::ext(hillshade)), c("xmin", "xmax", "ymin", "ymax")
  ),
  elevation_range = as.vector(
    terra::global(elevation, range, na.rm = TRUE)[1, ], mode = "numeric"
  ),
  settings = list(
    source = "SRTM (NASA), Terrain Tiles of the AWS Open Data registry",
    url = terrarium$src,
    zoom = zoom, aggregation = aggregation, exaggeration = exaggeration,
    stretch = stretch, light = "multidirectional (270, 315, 0, 225), 45 deg"
  ),
  date = Sys.Date(),
  versions = list(
    maptiles = as.character(utils::packageVersion("maptiles")),
    terra = as.character(utils::packageVersion("terra"))
  )
)
saveRDS(relief, out_file, compress = "xz")
message(
  "Saved ", out_file, ": ", nrow(shading), " x ", ncol(shading),
  " cells, ", file.size(out_file), " bytes"
)
