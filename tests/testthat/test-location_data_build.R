## Tests of the construction of location data from data frames and sf objects

test_that("location_data builds location data from a data frame", {
  cities <- french_cities[1:10, ]
  locations <- location_data(cities,
    names = name,
    positions = c(longitude = th_longitude, latitude = th_latitude),
    variables = c(department, pop = population)
  )
  expect_named(locations, c("names", "positions", "variables"))
  expect_identical(locations$names, cities$name)
  expect_identical(
    locations$positions,
    matrix(c(cities$th_longitude, cities$th_latitude), ncol = 2,
      dimnames = list(NULL, c("longitude", "latitude"))
    )
  )
  expect_identical(
    locations$variables,
    data.frame(department = cities$department, pop = cities$population)
  )
  ## character selections, helpers and partial data
  locations <- location_data(cities,
    positions = tidyselect::starts_with("centre_")
  )
  expect_named(locations, "positions")
  expect_identical(
    colnames(locations$positions),
    c("centre_longitude", "centre_latitude")
  )
  expect_identical(location_data(cities), list())
  locations <- location_data(cities, names = "id", variables = everything())
  expect_identical(locations$names, as.character(cities$id))
  expect_identical(names(locations$variables), names(cities))
  expect_null(rownames(locations$positions))
})

test_that("location_data gives valid location data for the models", {
  idf <- french_cities$region == 11
  cities <- french_cities[idf, ]
  times <- french_cities_times[idf, idf] / 60
  locations <- location_data(cities,
    names = name,
    positions = c(th_longitude, th_latitude),
    variables = c(department, population)
  )
  model <- static_blvim(times, cities$population, 1.2, 1 / 5,
    rep(1, nrow(cities)),
    bipartite = FALSE,
    origin_data = locations, destination_data = locations
  )
  expect_identical(destination_names(model), cities$name)
  expect_equal(
    destination_positions(model),
    locations$positions
  )
  expect_identical(destination_variables(model), locations$variables)
})

test_that("location_data checks its selections", {
  cities <- french_cities[1:10, ]
  expect_snapshot(error = TRUE, {
    location_data(cities, names = c(name, id))
    location_data(cities, positions = th_longitude)
    location_data(cities, positions = c(name, th_longitude))
    location_data(cities, positions = c(id, area, population, th_latitude))
    location_data(cities, names = unknown)
    location_data(cities, label = name)
  })
})

test_that("location_data builds location data from sf points", {
  skip_if_not_installed("sf")
  cities <- french_cities[1:10, ]
  cities_sf <- sf::st_as_sf(cities,
    coords = c("th_longitude", "th_latitude"), crs = 4326
  )
  locations <- location_data(cities_sf,
    names = name, variables = c(population, area)
  )
  expect_named(locations, c("names", "positions", "variables"))
  expect_identical(locations$names, cities$name)
  expect_equal(
    locations$positions,
    matrix(c(cities$th_longitude, cities$th_latitude), ncol = 2,
      dimnames = list(NULL, c("longitude", "latitude"))
    )
  )
  expect_identical(
    locations$variables,
    data.frame(population = cities$population, area = cities$area)
  )
  ## the positions only
  expect_named(location_data(cities_sf), "positions")
  ## projected coordinates
  projected <- sf::st_transform(cities_sf, 2154)
  locations <- location_data(projected)
  expect_identical(colnames(locations$positions), c("x", "y"))
  expect_equal(
    unname(locations$positions),
    unname(sf::st_coordinates(projected))
  )
  ## three dimensional points
  points <- sf::st_sf(
    id = 1:3,
    geometry = sf::st_sfc(lapply(1:3, function(k) sf::st_point(c(k, 2 * k, 3))))
  )
  locations <- location_data(points, names = id)
  expect_identical(colnames(locations$positions), c("x", "y", "z"))
  expect_equal(locations$positions[, "z"], rep(3, 3))
  ## the geometry is not a variable
  locations <- location_data(cities_sf, variables = everything())
  expect_false("geometry" %in% names(locations$variables))
})

test_that("location_data rejects sf objects that are not points", {
  skip_if_not_installed("sf")
  square <- sf::st_polygon(list(rbind(c(0, 0), c(1, 0), c(1, 1), c(0, 0))))
  polygons <- sf::st_sf(id = 1:2, geometry = sf::st_sfc(square, square + 2))
  expect_snapshot(error = TRUE, location_data(polygons, names = id))
  expect_error(location_data(polygons, positions = id))
})
