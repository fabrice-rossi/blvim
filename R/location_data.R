## Generic implementation of the location data accessors (names, positions
## and variables of the origin and destination locations, see sim_names.R,
## sim_positions.R and sim_variables.R)

#' Get the location data store of an object
#'
#' The location data of a spatial interaction model are stored in its
#' `origin` and `destination` components. A collection of models stores them
#' in its `common` attribute, and a SIM data frame in its `sim_list` column.
#'
#' @param x a `sim`, `sim_list` or `sim_df` object
#' @returns a list with components `origin` and `destination` (the lists of
#'   location data) and `bipartite` (the bipartite status of the models)
#' @noRd
location_store <- function(x) {
  UseMethod("location_store")
}

#' @export
location_store.sim <- function(x) {
  list(
    origin = x$origin, destination = x$destination,
    bipartite = sim_is_bipartite(x)
  )
}

#' @export
location_store.sim_list <- function(x) {
  common <- sim_list_common(x)
  list(
    origin = common$origin, destination = common$destination,
    bipartite = common$bipartite
  )
}

#' @export
location_store.sim_df <- function(x) {
  location_store(sim_column(x))
}

#' Set the location data store of an object
#'
#' @param x a `sim`, `sim_list` or `sim_df` object
#' @param value a list with components `origin` and `destination`, the new
#'   lists of location data (see `location_store()`)
#' @returns `x` with its location data replaced by the ones of `value`
#' @noRd
`location_store<-` <- function(x, value) {
  UseMethod("location_store<-")
}

#' @export
`location_store<-.sim` <- function(x, value) {
  x$origin <- value$origin
  x$destination <- value$destination
  x
}

#' @export
`location_store<-.sim_list` <- function(x, value) {
  common <- sim_list_common(x)
  common$origin <- value$origin
  common$destination <- value$destination
  attr(x, "common") <- common
  x
}

## the location data affect none of the core columns of a sim_df: its
## sim_list column is modified in place, bypassing the replacement functions
## of sim_df objects (which would recompute the core columns)
#' @export
`location_store<-.sim_df` <- function(x, value) {
  sim_column <- attr(x, "sim_column")
  sims <- .subset2(x, sim_column)
  location_store(sims) <- value
  x_class <- class(x)
  x <- unclass(x)
  x[[sim_column]] <- sims
  class(x) <- x_class
  x
}

#' Get the numbers of origin and destination locations of an object
#'
#' @param x a `sim`, `sim_list` or `sim_df` object
#' @param call caller environment for proper error reporting
#' @returns a vector with the number of origin locations and the number of
#'   destination locations
#' @noRd
location_dim <- function(x, call = rlang::caller_env()) {
  UseMethod("location_dim")
}

#' @export
location_dim.sim <- function(x, call = rlang::caller_env()) {
  dim(x$Y)
}

#' @export
location_dim.sim_list <- function(x, call = rlang::caller_env()) {
  sim_list_dim(x, call = call)
}

#' @export
location_dim.sim_df <- function(x, call = rlang::caller_env()) {
  sim_list_dim(sim_column(x), call = call)
}

#' Validation function of a location data field
#'
#' @param field the location data field, `"names"`, `"positions"` or
#'   `"variables"`
#' @returns the validation function of the field, `check_names()`,
#'   `check_positions()` or `check_variables()`: they share the signature
#'   `(value, location_number, arg, call)` and return the validated (and
#'   possibly converted) value
#' @noRd
location_field_check <- function(field) {
  switch(field,
    names = check_names,
    positions = check_positions,
    variables = check_variables
  )
}

#' Validate a location data field for the origin and destination locations
#'
#' Checks the value given to `location_names<-()`,
#' `location_positions<-()` or `location_variables<-()`: `NULL` or a list
#' (not a data frame) with exactly two components, `origin` and
#' `destination`, each validated by the check of the field (see
#' `location_field_check()`). For a non bipartite model, the two validated
#' components must be identical.
#'
#' @param value the value to validate
#' @param field the location data field, `"names"`, `"positions"` or
#'   `"variables"`
#' @param dims the numbers of origin and destination locations
#' @param bipartite whether the model is bipartite
#' @param call caller environment for proper error reporting
#' @returns `value` with its components validated (and possibly converted),
#'   `NULL` for `NULL`
#' @noRd
check_location_pair <- function(value, field, dims, bipartite,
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
    check <- location_field_check(field)
    value <- list(
      origin = check(value$origin, dims[1], "value$origin", call = call),
      destination = check(value$destination, dims[2], "value$destination",
        call = call
      )
    )
  }
  if (!bipartite && !identical(value$origin, value$destination)) {
    cli::cli_abort("{.arg sim} is not bipartite but origin and destination
location {field} differ.",
      call = call
    )
  }
  value
}

#' Get a location data field
#'
#' @param x a `sim`, `sim_list` or `sim_df` object
#' @param field the location data field, `"names"`, `"positions"` or
#'   `"variables"`
#' @param side `"both"` for the origin and destination locations,
#'   `"origin"` or `"destination"` for one of them
#' @returns for `"both"`, a list with components `origin` and `destination`,
#'   the values of the field for the origin and destination locations (`NULL`
#'   when missing); for one side, the value of the field for this side
#' @noRd
get_location_field <- function(x, field,
                               side = c("both", "origin", "destination")) {
  side <- match.arg(side)
  store <- location_store(x)
  if (side == "both") {
    list(
      origin = store$origin[[field]],
      destination = store$destination[[field]]
    )
  } else {
    store[[side]][[field]]
  }
}

#' Set a location data field
#'
#' The value is validated by `check_location_pair()` for `"both"` and by the
#' check of the field (see `location_field_check()`) for one side. Setting
#' the value of one side of a non bipartite model sets the value of the other
#' side. `NULL` values remove the field.
#'
#' @param x a `sim`, `sim_list` or `sim_df` object
#' @param field the location data field, `"names"`, `"positions"` or
#'   `"variables"`
#' @param side `"both"` for the origin and destination locations,
#'   `"origin"` or `"destination"` for one of them
#' @param value the new value of the field, see `get_location_field()`
#' @param call caller environment for proper error reporting
#' @returns `x` with the field set to `value`
#' @noRd
set_location_field <- function(x, field,
                               side = c("both", "origin", "destination"),
                               value, call = rlang::caller_env()) {
  side <- match.arg(side)
  store <- location_store(x)
  dims <- location_dim(x, call = call)
  if (side == "both") {
    value <- check_location_pair(value, field, dims, store$bipartite,
      call = call
    )
    store$origin[[field]] <- value$origin
    store$destination[[field]] <- value$destination
  } else {
    sides <- c("origin", "destination")
    value <- location_field_check(field)(value, dims[match(side, sides)],
      "value",
      call = call
    )
    store[[side]][[field]] <- value
    if (!store$bipartite) {
      store[[setdiff(sides, side)]][[field]] <- value
    }
  }
  location_store(x) <- store
  x
}
