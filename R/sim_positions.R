#' Validate location positions
#'
#' Checks that location positions are `NULL` or a numeric matrix with one row
#' per location and 2 or 3 columns.
#'
#' @param value the location positions, `NULL` or a numeric matrix
#' @param location_number the number of locations
#' @param arg the name of the argument, for the error messages
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when `value` is valid
#' @noRd
check_positions <- function(value, location_number, arg = "value",
                            call = rlang::caller_env()) {
  if (is.null(value)) {
    return(invisible(NULL))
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
  invisible(NULL)
}

#' Validate the positions of the origin and destination locations
#'
#' Checks the value given to `location_positions<-()`: `NULL` or a list with
#' exactly two components, `origin` and `destination`, each `NULL` or a
#' matrix of positions with one row per location (see `check_positions()`).
#' For a non bipartite model, the two components must be identical.
#'
#' @param value the location positions to validate
#' @param dims the numbers of origin and destination locations
#' @param bipartite whether the model is bipartite
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when `value` is valid
#' @noRd
check_location_positions <- function(value, dims, bipartite,
                                     call = rlang::caller_env()) {
  if (!is.null(value)) {
    if (!is.list(value)) {
      cli::cli_abort("{.arg value} must be a {.cls list}",
        call = call
      )
    }
    if (!identical(names(value), c("origin", "destination"))) {
      cli::cli_abort("{.arg value} must have exactly two elements:
{.field origin} and {.field destination}",
        call = call
      )
    }
    check_positions(value$origin, dims[1], "value$origin", call = call)
    check_positions(value$destination, dims[2], "value$destination",
      call = call
    )
  }
  if (!bipartite) {
    if (!identical(value$origin, value$destination)) {
      cli::cli_abort("{.arg sim} is not bipartite but origin and destination
location positions differ.",
        call = call
      )
    }
  }
  invisible(NULL)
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
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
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
  list(
    origin = sim$origin[["positions"]],
    destination = sim$destination[["positions"]]
  )
}

#' @rdname location_positions
#' @param value a list with two components (see the returned value) or `NULL`
#' @export
`location_positions<-` <- function(sim, value) {
  UseMethod("location_positions<-")
}

#' @export
`location_positions<-.sim` <- function(sim, value) {
  check_location_positions(value, dim(sim$Y), sim_is_bipartite(sim))
  sim$origin[["positions"]] <- value$origin
  sim$destination[["positions"]] <- value$destination
  sim
}

#' Positions of origin locations in a spatial interaction model
#'
#' Functions to get or set the positions of the origin locations in a spatial
#' interaction model (or in a collection of spatial interaction models).
#'
#' @inheritSection location_positions Positions
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'
#' @returns for `origin_positions`, `NULL` or the coordinate matrix for the
#'   origin locations. For `origin_positions<-`, the modified `sim` object or
#'   `sim_list` object.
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
  sim$origin[["positions"]]
}


#' @export
#' @rdname origin_positions
#' @param value a numeric matrix with as many rows as the number of origin
#'   locations and 2 or 3 columns, or `NULL`
`origin_positions<-` <- function(sim, value) {
  UseMethod("origin_positions<-")
}

#' @export
`origin_positions<-.sim` <- function(sim, value) {
  check_positions(value, nrow(sim$Y))
  sim$origin[["positions"]] <- value
  if (!sim_is_bipartite(sim)) {
    sim$destination[["positions"]] <- value
  }
  sim
}

#' Positions of destination locations in a spatial interaction model
#'
#' Functions to get or set the positions of the destination locations in a
#' spatial interaction model (or in a collection of spatial interaction models).
#'
#' @inheritSection location_positions Positions
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'
#' @returns for `destination_positions`, `NULL` or the coordinate matrix for the
#'   destination locations. For `destination_positions<-`, the modified `sim`
#'   object or `sim_list` object.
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
  sim$destination[["positions"]]
}

#' @export
#' @rdname destination_positions
#' @param value a numeric matrix with as many rows as the number of
#'   destination locations and 2 or 3 columns, or `NULL`
`destination_positions<-` <- function(sim, value) {
  UseMethod("destination_positions<-")
}

#' @export
`destination_positions<-.sim` <- function(sim, value) {
  check_positions(value, ncol(sim$Y))
  sim$destination[["positions"]] <- value
  if (!sim_is_bipartite(sim)) {
    sim$origin[["positions"]] <- value
  }
  sim
}
