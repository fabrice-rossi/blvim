#' Validate location positions
#'
#' Checks that location positions are `NULL` or a numeric matrix with one row
#' per location and 2 or 3 columns.
#'
#' @param value the location positions, `NULL` or a numeric matrix
#' @param location_number the number of locations
#' @param arg the name of the argument, for the error messages
#' @param call caller environment for proper error reporting
#' @returns `value` (`NULL` for `NULL`), aborts when it is not valid
#' @noRd
check_positions <- function(value, location_number, arg = "value",
                            call = rlang::caller_env()) {
  if (is.null(value)) {
    return(NULL)
  }
  if (!is.matrix(value) || !is.numeric(value)) {
    cli::cli_abort(
      c("{.arg {arg}} must be a numeric matrix",
        "x" = "{.arg {arg}} is {.obj_type_friendly {value}}"
      ),
      call = call
    )
  }
  if (nrow(value) != location_number) {
    cli::cli_abort(
      c("{.arg {arg}} must have {.val {location_number}} rows",
        "x" = "{.arg {arg}} has {.val {nrow(value)}} row{?s}"
      ),
      call = call
    )
  }
  if (ncol(value) < 2 || ncol(value) > 3) {
    cli::cli_abort("{.arg {arg}} must have 2 or 3 columns", call = call)
  }
  value
}

#' Positions of origin and destination locations in a spatial interaction model
#'
#' These functions provide low-level access to origin and destination location
#' positions. It is recommended to use [origin_positions()] and
#' [destination_positions()] instead of `location_positions` and
#' `location_positions<-`.
#'
#' # Positions
#'
#' Location positions are given by numeric matrices with 2 or 3 columns. The
#' first two columns are assumed to be geographical coordinates while the third
#' column can be used, for instance, to store altitude. Coordinates are
#' interpreted as is in graphical representations (see [autoplot.sim()]). They
#' are not matched to the costs as those can be derived from complex movement
#' models and other not purely geographical considerations.
#'
#' @param sim a spatial interaction model object (an object of class `sim`), a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'   or a data frame of spatial interaction models (an object of class
#'   `sim_df`)
#' @returns for `location_positions`, `NULL` or a list with two components:
#'   `origin` for the origin location positions and `destination` for the
#'   destination location positions. For `location_positions<-()`, the modified
#'   `sim` object or `sim_list` object.
#'
#' @export
#' @seealso [origin_positions()], [destination_positions()]
#' @examples
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' ## no positions
#' location_positions(model)
#' location_positions(model) <- list(
#'   origin = positions,
#'   destination = positions
#' )
#' destination_positions(model)
#' origin_positions(model)
location_positions <- function(sim) {
  UseMethod("location_positions")
}

#' @export
location_positions.sim <- function(sim) {
  get_location_field(sim, "positions", "both")
}

#' @export
location_positions.sim_list <- location_positions.sim

#' @export
location_positions.sim_df <- location_positions.sim

#' @rdname location_positions
#' @param value a list with two components (see the returned value) or `NULL`
#' @export
`location_positions<-` <- function(sim, value) {
  UseMethod("location_positions<-")
}

#' @export
`location_positions<-.sim` <- function(sim, value) {
  set_location_field(sim, "positions", "both", value)
}

#' @export
`location_positions<-.sim_list` <- `location_positions<-.sim`

#' @export
`location_positions<-.sim_df` <- `location_positions<-.sim`

#' Positions of origin locations in a spatial interaction model
#'
#' Functions to get or set the positions of the origin locations in a spatial
#' interaction model (or in a collection of spatial interaction models, possibly
#' in a data frame).
#'
#' @inheritSection location_positions Positions
#'
#' @param sim a spatial interaction model object (an object of class `sim`), a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'   or a data frame of spatial interaction models (an object of class
#'   `sim_df`)
#'
#' @returns for `origin_positions`, `NULL` or the coordinate matrix for the
#'   origin locations. For `origin_positions<-`, the modified `sim`, `sim_list`
#'   or `sim_df` object.
#' @export
#'
#' @examples
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' origin_positions(model) <- positions
#' origin_positions(model)
#' @seealso [location_positions()], [destination_positions()], [origin_names()]
origin_positions <- function(sim) {
  UseMethod("origin_positions")
}

#' @export
origin_positions.sim <- function(sim) {
  get_location_field(sim, "positions", "origin")
}

#' @export
origin_positions.sim_list <- origin_positions.sim

#' @export
origin_positions.sim_df <- origin_positions.sim


#' @export
#' @rdname origin_positions
#' @param value a numeric matrix with as many rows as the number of origin
#'   locations and 2 or 3 columns, or `NULL`
`origin_positions<-` <- function(sim, value) {
  UseMethod("origin_positions<-")
}

#' @export
`origin_positions<-.sim` <- function(sim, value) {
  set_location_field(sim, "positions", "origin", value)
}

#' @export
`origin_positions<-.sim_list` <- `origin_positions<-.sim`

#' @export
`origin_positions<-.sim_df` <- `origin_positions<-.sim`

#' Positions of destination locations in a spatial interaction model
#'
#' Functions to get or set the positions of the destination locations in a
#' spatial interaction model (or in a collection of spatial interaction models,
#' possibly in a data frame).
#'
#' @inheritSection location_positions Positions
#'
#' @param sim a spatial interaction model object (an object of class `sim`), a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'   or a data frame of spatial interaction models (an object of class
#'   `sim_df`)
#'
#' @returns for `destination_positions`, `NULL` or the coordinate matrix for the
#'   destination locations. For `destination_positions<-`, the modified `sim`,
#'   `sim_list` or `sim_df` object.
#' @export
#'
#' @examples
#' positions <- as.matrix(french_cities[1:10, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' model <- static_blvim(distances, production, 1.5, 1, attractiveness)
#' destination_positions(model) <- positions
#' destination_positions(model)
#' @seealso [location_positions()], [origin_positions()], [destination_names()]
destination_positions <- function(sim) {
  UseMethod("destination_positions")
}

#' @export
destination_positions.sim <- function(sim) {
  get_location_field(sim, "positions", "destination")
}

#' @export
destination_positions.sim_list <- destination_positions.sim

#' @export
destination_positions.sim_df <- destination_positions.sim

#' @export
#' @rdname destination_positions
#' @param value a numeric matrix with as many rows as the number of
#'   destination locations and 2 or 3 columns, or `NULL`
`destination_positions<-` <- function(sim, value) {
  UseMethod("destination_positions<-")
}

#' @export
`destination_positions<-.sim` <- function(sim, value) {
  set_location_field(sim, "positions", "destination", value)
}

#' @export
`destination_positions<-.sim_list` <- `destination_positions<-.sim`

#' @export
`destination_positions<-.sim_df` <- `destination_positions<-.sim`
