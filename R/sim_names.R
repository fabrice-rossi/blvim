#' Validate location names
#'
#' Checks that location names are `NULL` or an atomic vector with one value
#' per location, and converts them to a character vector.
#'
#' @param value the location names, `NULL` or an atomic vector
#' @param location_number the number of locations
#' @param arg the name of the argument, for the error messages
#' @param call caller environment for proper error reporting
#' @returns `value` converted to a character vector (`NULL` for `NULL`)
#' @noRd
check_names <- function(value, location_number, arg = "value",
                        call = rlang::caller_env()) {
  if (is.null(value)) {
    return(NULL)
  }
  if (!is.atomic(value)) {
    cli::cli_abort(
      c("{.arg {arg}} must be a character vector",
        "x" = "{.arg {arg}} is {.obj_type_friendly {value}}"
      ),
      call = call
    )
  }
  if (length(value) != location_number) {
    cli::cli_abort(
      c("{.arg {arg}} must be of length {.val {location_number}}",
        "x" = "{.arg {arg}} is of length {.val {length(value)}}"
      ),
      call = call
    )
  }
  as.character(value)
}

#' Names of origin and destination locations in a spatial interaction model
#'
#' These functions provide low-level access to origin and destination location
#' names. It is recommended to use [origin_names()] and [destination_names()]
#' instead of `location_names` and `location_names<-`.
#'
#' @param sim a spatial interaction model object (an object of class `sim`), a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'   or a data frame of spatial interaction models (an object of class
#'   `sim_df`)
#' @returns for `location_names` `NULL` or a list with two components: `origin`
#'   for the origin location names and `destination` for the destination
#'   location names. For `location_names<-()` the modified `sim`, `sim_list` or
#'   `sim_df` object.
#'
#' @export
#' @seealso [origin_names()], [destination_names()]
#' @examples
#' distances <- french_cities_distances[1:10, 1:10]
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' ## the row/column names of the cost matrix are used for the location names
#' model <- static_blvim(distances, production, 1.5, 1 / 250000, attractiveness)
#' location_names(model)
#' location_names(model) <- NULL
#' location_names(model)
#' location_names(model) <- list(
#'   origin = french_cities$name[1:10],
#'   destination = LETTERS[1:10]
#' )
#' destination_names(model)
#' origin_names(model)
location_names <- function(sim) {
  UseMethod("location_names")
}

#' @export
location_names.sim <- function(sim) {
  get_location_field(sim, "names", "both")
}

#' @export
location_names.sim_list <- location_names.sim

#' @export
location_names.sim_df <- location_names.sim

#' @rdname location_names
#' @param value a list with two components (see the returned value) or `NULL`
#'   (vectors of the appropriate length are converted to character vectors)
#' @export
`location_names<-` <- function(sim, value) {
  UseMethod("location_names<-")
}

#' @export
`location_names<-.sim` <- function(sim, value) {
  set_location_field(sim, "names", "both", value)
}

#' @export
`location_names<-.sim_list` <- `location_names<-.sim`

#' @export
`location_names<-.sim_df` <- `location_names<-.sim`

#' Names of origin locations in a spatial interaction model
#'
#' Functions to get or set the names of the origin locations in a spatial
#' interaction model (or in a collection of spatial interaction models, possibly
#' in a data frame).
#'
#' @param sim a spatial interaction model object (an object of class `sim`), a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'   or a data frame of spatial interaction models (an object of class
#'   `sim_df`)
#'
#' @returns for `origin_names`, `NULL` or a character vector with one name per
#'   origin location in the model. For `origin_names<-`, the modified `sim`,
#'   `sim_list` or `sim_df` object.
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10]
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' ## the row/column names of the cost matrix are used for the location names
#' model <- static_blvim(distances, production, 1.5, 1 / 250000, attractiveness)
#' origin_names(model)
#' origin_names(model) <- french_cities$name[1:10]
#' origin_names(model)
#' @seealso [location_names()], [destination_names()], [origin_positions()]
origin_names <- function(sim) {
  UseMethod("origin_names")
}

#' @export
origin_names.sim <- function(sim) {
  get_location_field(sim, "names", "origin")
}

#' @export
origin_names.sim_list <- origin_names.sim

#' @export
origin_names.sim_df <- origin_names.sim


#' @export
#' @rdname origin_names
#' @param value a character vector of length equal to the number of origin
#'  locations, or `NULL` (vectors of the appropriate length are converted to
#'  character vectors)
`origin_names<-` <- function(sim, value) {
  UseMethod("origin_names<-")
}

#' @export
`origin_names<-.sim` <- function(sim, value) {
  set_location_field(sim, "names", "origin", value)
}

#' @export
`origin_names<-.sim_list` <- `origin_names<-.sim`

#' @export
`origin_names<-.sim_df` <- `origin_names<-.sim`

#' Names of destination locations in a spatial interaction model
#'
#' Functions to get or set the names of the destination locations in a spatial
#' interaction model (or in a collection of spatial interaction models, possibly
#' in a data frame).
#'
#' @param sim a spatial interaction model object (an object of class `sim`), a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'   or a data frame of spatial interaction models (an object of class
#'   `sim_df`)
#'
#' @returns for `destination_names`, `NULL` or a character vector with one name
#'   per destination location in the model. For `destination_names<-`, the
#'   modified `sim` object or `sim_list` object.
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10]
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' ## the row/column names of the cost matrix are used for the location names
#' model <- static_blvim(distances, production, 1.5, 1 / 250000, attractiveness)
#' destination_names(model)
#' destination_names(model) <- french_cities$name[1:10]
#' destination_names(model)
#' @seealso [location_names()], [origin_names()], [destination_positions()]
destination_names <- function(sim) {
  UseMethod("destination_names")
}

#' @export
destination_names.sim <- function(sim) {
  get_location_field(sim, "names", "destination")
}

#' @export
destination_names.sim_list <- destination_names.sim

#' @export
destination_names.sim_df <- destination_names.sim

#' @export
#' @rdname destination_names
#' @param value a character vector of length equal to the number of destination
#'  locations, or `NULL` (vectors of the appropriate length are converted to
#'  character vectors)
`destination_names<-` <- function(sim, value) {
  UseMethod("destination_names<-")
}

#' @export
`destination_names<-.sim` <- function(sim, value) {
  set_location_field(sim, "names", "destination", value)
}

#' @export
`destination_names<-.sim_list` <- `destination_names<-.sim`

#' @export
`destination_names<-.sim_df` <- `destination_names<-.sim`
