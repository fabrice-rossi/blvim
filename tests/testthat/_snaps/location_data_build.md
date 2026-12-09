# location_data checks its selections

    Code
      location_data(cities, names = c(name, id))
    Condition
      Error in `location_data()`:
      ! `names` must select a single column.
      x `names` selects 2 columns.
    Code
      location_data(cities, positions = th_longitude)
    Condition
      Error in `location_data()`:
      ! `positions` must select two or three columns.
      x `positions` selects 1 column.
    Code
      location_data(cities, positions = c(name, th_longitude))
    Condition
      Error in `location_data()`:
      ! `positions` must select numeric columns.
      x "name" is not numeric.
    Code
      location_data(cities, positions = c(id, area, population, th_latitude))
    Condition
      Error in `location_data()`:
      ! `positions` must select two or three columns.
      x `positions` selects 4 columns.
    Code
      location_data(cities, names = unknown)
    Condition
      Error in `location_data()`:
      ! Can't select columns that don't exist.
      x Column `unknown` doesn't exist.
    Code
      location_data(cities, label = name)
    Condition
      Error in `location_data()`:
      ! `...` must be empty.
      x Problematic argument:
      * label = name

# location_data rejects sf objects that are not points

    Code
      location_data(polygons, names = id)
    Condition
      Error in `location_data()`:
      ! The geometries of `x` must be points.
      x `x` has geometries of type "POLYGON".
      i Use for instance `sf::st_point_on_surface()` to represent polygons by points.

