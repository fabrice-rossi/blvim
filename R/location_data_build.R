#' Build the location data of a spatial interaction model
#'
#' This function builds the location data of the origins or of the
#' destinations of a spatial interaction model, the list given as
#' `origin_data` or `destination_data` to [static_blvim()], [blvim()] or
#' [grid_blvim()], from a data frame with one row per location or from a
#' simple feature collection of points (an `sf` object).
#'
#' The columns of `x` are chosen with the tidy selection of the tidyverse
#' (see `vignette("syntax", package = "tidyselect")`): bare column names,
#' character vectors, helpers such as [tidyselect::starts_with()] and
#' renaming with `c(new_name = old_name)`.
#'
#' The location data list has the following components:
#'
#' - `names`: the names of the locations, from the column selected by
#'   `names` (converted to a character vector), see [location_names()];
#' - `positions`: the positions of the locations, a numeric matrix with the
#'   two or three columns selected by `positions`, in that order, see
#'   [location_positions()]. The names of the columns, which can be changed
#'   by the selection, are used as the axis titles of the maps;
#' - `variables`: a data frame with the columns selected by `variables`, see
#'   [location_variables()].
#'
#' A component whose selection is `NULL` (the default) is not included. The
#' same column can be used in several components, for instance as names and
#' as a variable.
#'
#' For an `sf` object, the positions are the coordinates of its geometries,
#' which must be points (use for instance [sf::st_point_on_surface()] to
#' represent polygons by points). Their columns are named `longitude` and
#' `latitude` for geographic coordinates, and `x` and `y` otherwise (with
#' `z` for three dimensional points). The geometry column cannot be
#' selected as a variable.
#'
#' @param x a data frame with one row per location, or an `sf` object whose
#'   geometries are points
#' @param names <[`tidy-select`][tidyselect::language]> the column of the
#'   names of the locations, or `NULL`
#' @param positions <[`tidy-select`][tidyselect::language]> the two or three
#'   numeric columns of the positions of the locations, or `NULL`
#' @param variables <[`tidy-select`][tidyselect::language]> the columns of
#'   the variables of the locations, or `NULL`. Use `everything()` to keep
#'   all the columns.
#' @param ... additional parameters (not used)
#' @returns a list with the components `names`, `positions` and `variables`
#'   described above, those that are selected
#' @seealso [static_blvim()], [blvim()], [grid_blvim()],
#'   [location_names()], [location_positions()], [location_variables()]
#' @export
#'
#' @examples
#' idf <- french_cities$region == 11
#' cities <- french_cities[idf, ]
#' locations <- location_data(cities,
#'   names = name,
#'   positions = c(longitude = th_longitude, latitude = th_latitude),
#'   variables = c(department, population)
#' )
#' str(locations)
#' times <- french_cities_times[idf, idf] / 60
#' model <- blvim(times, cities$population / 1000, 1.2, 1 / 5,
#'   bipartite = FALSE, origin_data = locations, destination_data = locations
#' )
#' head(destination_variables(model))
#' @examplesIf requireNamespace("sf", quietly = TRUE)
#' ## from an sf object
#' cities_sf <- sf::st_as_sf(cities,
#'   coords = c("th_longitude", "th_latitude"), crs = 4326
#' )
#' str(location_data(cities_sf, names = name, variables = population))
location_data <- function(x, ...) {
  UseMethod("location_data")
}

#' @export
#' @rdname location_data
location_data.data.frame <- function(x, names = NULL, positions = NULL,
                                     variables = NULL, ...) {
  rlang::check_dots_empty()
  result <- list()
  name_column <- select_location_columns(x, rlang::enquo(names))
  if (length(name_column) > 0) {
    if (length(name_column) != 1L) {
      cli::cli_abort(c(
        "{.arg names} must select a single column.",
        "x" = "{.arg names} selects {length(name_column)} columns."
      ))
    }
    result$names <- as.character(x[[name_column]])
  }
  position_columns <- select_location_columns(x, rlang::enquo(positions))
  if (length(position_columns) > 0) {
    if (length(position_columns) < 2L || length(position_columns) > 3L) {
      cli::cli_abort(c(
        "{.arg positions} must select two or three columns.",
        "x" = "{.arg positions} selects {length(position_columns)}
        column{?s}."
      ))
    }
    numeric_columns <- vapply(x[position_columns], is.numeric, logical(1))
    if (!all(numeric_columns)) {
      cli::cli_abort(c(
        "{.arg positions} must select numeric columns.",
        "x" = "{.val {base::names(position_columns)[!numeric_columns]}}
        {cli::qty(sum(!numeric_columns))}{?is/are} not numeric."
      ))
    }
    result$positions <- as.matrix(as.data.frame(x)[position_columns])
    dimnames(result$positions) <- list(NULL, base::names(position_columns))
  }
  variable_columns <- select_location_columns(x, rlang::enquo(variables))
  if (length(variable_columns) > 0) {
    variables <- as.data.frame(x)[variable_columns]
    base::names(variables) <- base::names(variable_columns)
    rownames(variables) <- NULL
    result$variables <- variables
  }
  result
}

#' @export
#' @rdname location_data
location_data.sf <- function(x, names = NULL, variables = NULL, ...) {
  rlang::check_installed("sf", "to build location data from an sf object")
  rlang::check_dots_empty()
  types <- as.character(sf::st_geometry_type(x))
  if (!all(types == "POINT")) {
    cli::cli_abort(c(
      "The geometries of {.arg x} must be points.",
      "x" = "{.arg x} has geometries of type {.val {unique(types)}}.",
      "i" = "Use for instance {.fn sf::st_point_on_surface} to represent
      polygons by points."
    ))
  }
  coordinates <- sf::st_coordinates(x)
  coordinates <- coordinates[, colnames(coordinates) %in% c("X", "Y", "Z"),
    drop = FALSE
  ]
  colnames(coordinates) <- if (isTRUE(sf::st_is_longlat(x))) {
    c("longitude", "latitude", "z")[seq_len(ncol(coordinates))]
  } else {
    c("x", "y", "z")[seq_len(ncol(coordinates))]
  }
  rownames(coordinates) <- NULL
  plain <- sf::st_drop_geometry(x)
  result <- location_data.data.frame(plain,
    names = {{ names }},
    variables = {{ variables }}
  )
  result$positions <- coordinates
  ## components in the order of the data frame method
  result[intersect(c("names", "positions", "variables"), base::names(result))]
}

#' Select the columns of a component of location data
#'
#' @param x a data frame
#' @param selection a quosure, the tidy selection of the columns
#' @param call caller environment for proper error reporting
#' @returns a named integer vector, the positions of the selected columns in
#'   `x` named by their new names (empty for a `NULL` selection)
#' @noRd
select_location_columns <- function(x, selection,
                                    call = rlang::caller_env()) {
  tidyselect::eval_select(selection, x, allow_rename = TRUE, error_call = call)
}
