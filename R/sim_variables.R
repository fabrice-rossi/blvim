#' Validate location variables
#'
#' Checks that location variables are `NULL` or a data frame with one row per
#' location and columns with unique non empty names.
#'
#' @param value the location variables, `NULL` or a data frame
#' @param location_number the number of locations
#' @param arg the name of the argument, for the error messages
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when `value` is valid
#' @noRd
check_variables <- function(value, location_number, arg = "value",
                            call = rlang::caller_env()) {
  if (is.null(value)) {
    return(invisible(NULL))
  }
  if (!is.data.frame(value)) {
    cli::cli_abort(
      c("{.arg {arg}} must be a data frame",
        "x" = "{.arg {arg}} is {.obj_type_friendly {value}}"
      ),
      call = call
    )
  }
  if (nrow(value) != location_number) {
    cli::cli_abort(
      c("{.arg {arg}} must have one row per location
({.val {location_number}} row{?s})",
        "x" = "{.arg {arg}} has {.val {nrow(value)}} row{?s}"
      ),
      call = call
    )
  }
  var_names <- names(value)
  if (anyNA(var_names) || any(var_names == "") || anyDuplicated(var_names)) {
    cli::cli_abort(
      "The columns of {.arg {arg}} must have unique non empty names",
      call = call
    )
  }
  invisible(NULL)
}

#' Validate the variables of the origin and destination locations
#'
#' Checks the value given to `location_variables<-()`: `NULL` or a list with
#' exactly two components, `origin` and `destination`, each `NULL` or a data
#' frame with one row per location (see `check_variables()`). For a non
#' bipartite model, the two components must be identical.
#'
#' @param value the location variables to validate
#' @param dims the numbers of origin and destination locations
#' @param bipartite whether the model is bipartite
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when `value` is valid
#' @noRd
check_location_variables <- function(value, dims, bipartite,
                                     call = rlang::caller_env()) {
  if (!is.null(value)) {
    if (!is.list(value) || is.data.frame(value)) {
      cli::cli_abort("{.arg value} must be a {.cls list}", call = call)
    }
    if (!identical(names(value), c("origin", "destination"))) {
      cli::cli_abort("{.arg value} must have exactly two elements:
{.field origin} and {.field destination}",
        call = call
      )
    }
    check_variables(value$origin, dims[1], "value$origin", call = call)
    check_variables(value$destination, dims[2], "value$destination",
      call = call
    )
  }
  if (!bipartite) {
    if (!identical(value$origin, value$destination)) {
      cli::cli_abort("{.arg sim} is not bipartite but origin and destination
location variables differ.",
        call = call
      )
    }
  }
  invisible(NULL)
}

#' Variables of origin and destination locations in a spatial interaction model
#'
#' These functions provide low-level access to the variables of the origin and
#' destination locations. It is recommended to use [origin_variables()] and
#' [destination_variables()] instead of `location_variables` and
#' `location_variables<-`.
#'
#' # Variables
#'
#' Location variables are given by data frames with one row per location, in
#' the order of the locations in the model (the rows of the cost matrix for the
#' origin locations, its columns for the destination locations), and columns
#' with unique non empty names. They can contain any kind of data about the
#' locations (e.g. their population or their region). The models do not use
#' them, but they are kept in collections of models ([sim_list()],
#' [grid_blvim()]) and they can be included in the data frames used to build
#' graphical representations (see the `with_variables` parameter of
#' [fortify.sim()]).
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#' @returns for `location_variables`, a list with two components: `origin`
#'   for the variables of the origin locations and `destination` for the
#'   variables of the destination locations (each `NULL` when the locations
#'   have no variables). For `location_variables<-()`, the modified `sim`
#'   object or `sim_list` object.
#'
#' @export
#' @seealso [origin_variables()], [destination_variables()]
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- rep(1, 10)
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' ## no variables
#' location_variables(model)
#' location_variables(model) <- list(
#'   origin = french_cities[1:10, c("population", "area")],
#'   destination = french_cities[1:10, c("department", "area")]
#' )
#' destination_variables(model)
#' origin_variables(model)
location_variables <- function(sim) {
  UseMethod("location_variables")
}

#' @export
location_variables.sim <- function(sim) {
  list(
    origin = sim$origin[["variables"]],
    destination = sim$destination[["variables"]]
  )
}

#' @rdname location_variables
#' @param value a list with two components (see the returned value) or `NULL`
#' @export
`location_variables<-` <- function(sim, value) {
  UseMethod("location_variables<-")
}

#' @export
`location_variables<-.sim` <- function(sim, value) {
  check_location_variables(value, dim(sim$Y), sim_is_bipartite(sim))
  sim$origin[["variables"]] <- value$origin
  sim$destination[["variables"]] <- value$destination
  sim
}

#' Variables of origin locations in a spatial interaction model
#'
#' Functions to get or set the variables of the origin locations in a spatial
#' interaction model (or in a collection of spatial interaction models).
#'
#' @inheritSection location_variables Variables
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'
#' @returns for `origin_variables`, `NULL` or the data frame of the variables
#'   of the origin locations. For `origin_variables<-`, the modified `sim`
#'   object or `sim_list` object.
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- log(french_cities$population[1:10])
#' attractiveness <- rep(1, 10)
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' origin_variables(model) <- french_cities[1:10, c("population", "area")]
#' origin_variables(model)
#' @seealso [location_variables()], [destination_variables()],
#'   [origin_names()], [origin_positions()]
origin_variables <- function(sim) {
  UseMethod("origin_variables")
}

#' @export
origin_variables.sim <- function(sim) {
  sim$origin[["variables"]]
}

#' @export
#' @rdname origin_variables
#' @param value a data frame with one row per origin location, or `NULL`
`origin_variables<-` <- function(sim, value) {
  UseMethod("origin_variables<-")
}

#' @export
`origin_variables<-.sim` <- function(sim, value) {
  check_variables(value, nrow(sim$Y))
  sim$origin[["variables"]] <- value
  if (!sim_is_bipartite(sim)) {
    sim$destination[["variables"]] <- value
  }
  sim
}

#' Variables of destination locations in a spatial interaction model
#'
#' Functions to get or set the variables of the destination locations in a
#' spatial interaction model (or in a collection of spatial interaction models).
#'
#' @inheritSection location_variables Variables
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#'
#' @returns for `destination_variables`, `NULL` or the data frame of the
#'   variables of the destination locations. For `destination_variables<-`,
#'   the modified `sim` object or `sim_list` object.
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' model <- static_blvim(distances, production, 1.5, 1 / 250, attractiveness)
#' destination_variables(model) <- french_cities[1:10, c("department", "area")]
#' destination_variables(model)
#' @seealso [location_variables()], [origin_variables()],
#'   [destination_names()], [destination_positions()]
destination_variables <- function(sim) {
  UseMethod("destination_variables")
}

#' @export
destination_variables.sim <- function(sim) {
  sim$destination[["variables"]]
}

#' @export
#' @rdname destination_variables
#' @param value a data frame with one row per destination location, or `NULL`
`destination_variables<-` <- function(sim, value) {
  UseMethod("destination_variables<-")
}

#' @export
`destination_variables<-.sim` <- function(sim, value) {
  check_variables(value, ncol(sim$Y))
  sim$destination[["variables"]] <- value
  if (!sim_is_bipartite(sim)) {
    sim$origin[["variables"]] <- value
  }
  sim
}
