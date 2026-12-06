#' Check the compatibility of spatial interaction models
#'
#' Two spatial interaction models are compatible when they share the same
#' costs, bipartite status and origin and destination location data, their
#' common part (see `sim_common()`).
#'
#' @param common the common part of reference, for instance the `common`
#'   attribute of a `sim_list`
#' @param other the common part to check
#' @param arg the name of the object whose common part is `other`, used in
#'   the error message
#' @param call caller environment for proper error reporting
#' @returns nothing, aborts if the common parts differ
#' @noRd
check_compatible <- function(common, other, arg, call = rlang::caller_env()) {
  if (identical(common, other)) {
    return(invisible(NULL))
  }
  difference <- if (!isTRUE(all.equal(other$costs, common$costs))) {
    "costs"
  } else if (!identical(other$bipartite, common$bipartite)) {
    "bipartite status"
  } else if (!isTRUE(all.equal(other$origin, common$origin))) {
    "origin data"
  } else if (!isTRUE(all.equal(other$destination, common$destination))) {
    "destination data"
  }
  if (!is.null(difference)) {
    cli::cli_abort(
      c("{.arg {arg}} is not compatible with the other spatial interaction
models",
        x = "{.arg {arg}} has different {difference}"
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Check the compatibility of a list of sims with a common part
#'
#' @param sims a list of `sim` objects or a `sim_list`
#' @param common the common part of reference (see `sim_common()`)
#' @param first_index the index of the first element of `sims` to check
#' @param arg the name of `sims`, used in the error messages
#' @param call caller environment for proper error reporting
#' @returns nothing, aborts if an element of `sims` is not compatible with
#'   `common`
#' @noRd
compatible_sim_list <- function(sims, common, first_index = 2, arg = "sims",
                                call = rlang::caller_env()) {
  for (k in seq_along(sims)[seq_along(sims) >= first_index]) {
    check_compatible(common, sim_common(sims[[k]]),
      arg = paste0(arg, "[[", k, "]]"),
      call = call
    )
  }
}


#' Validate a collection of sims
#'
#' This function validates its inputs and abort in case of problems. To be
#' valid, sims has to verify the following properties:
#'
#' 1) it must be a non empty list of sim objects 2) if it contains more than
#' one object, they need to share a) the same cost matrix b) the same
#' bipartite status c) the same origin data (if any) d) the same destination
#' data (if any)
#'
#' @param sims a list of sim objects
#' @param call caller environment for proper error reporting
#'
#' @returns nothing
#' @noRd
validate_sim_list <- function(sims, call = rlang::caller_env()) {
  if (!is.list(sims) || !all(vapply(sims, inherits, logical(1), "sim"))) {
    cli::cli_abort("{.arg sims} must be a list of {.class sim} objects",
      call = call
    )
  }
  if (length(sims) == 0) {
    cli::cli_abort("{.arg sims} must contain at least one {.cls sim} object",
      call = call
    )
  }
  compatible_sim_list(sims, sim_common(sims[[1]]), first_index = 2, call = call)
}

#' Extract the common part of a spatial interaction model
#'
#' @param sim a `sim` object
#' @returns a list with the elements of `sim` shared by all the models of a
#'   `sim_list`: `costs`, `origin`, `destination` and `bipartite`
#' @noRd
sim_common <- function(sim) {
  list(
    costs = sim$costs, origin = sim$origin,
    destination = sim$destination, bipartite = sim$bipartite
  )
}

#' Remove the common part of a spatial interaction model
#'
#' @param sim a `sim` object
#' @returns `sim` without the elements of its common part (see `sim_common()`)
#' @noRd
sim_strip_common <- function(sim) {
  sim$costs <- NULL
  sim$origin <- NULL
  sim$destination <- NULL
  sim$bipartite <- NULL
  sim
}

#' Remove the common content from a list of sims
#'
#' Removes from the sims their common content: the cost matrix, the bipartite
#' status and the origin and destination location data. The first sim is
#' assumed to contain the common content.
#'
#' @param sims a non empty list of `sim` objects sharing the same costs,
#'   bipartite status and location data
#' @returns a list with two elements: `sims`, the list of the sims without
#'   their common content, and `common`, the common content of the first sim
#'   (see `sim_common()`)
#' @noRd
sims_compress <- function(sims) {
  list(sims = lapply(sims, sim_strip_common), common = sim_common(sims[[1]]))
}

#' Restore the common content of a sim
#'
#' Reverse of the compression done by `sims_compress()`, for one sim.
#'
#' @param sim a `sim` object without its common content, such as an element of
#'   a `sim_list`
#' @param common a list with the common content, `costs`, `origin`,
#'   `destination` and `bipartite` (the `common` attribute of a `sim_list`)
#' @returns the `sim` object with its common elements taken from `common`
#' @noRd
sim_restore <- function(sim, common) {
  sim$costs <- common$costs
  sim$origin <- common$origin
  sim$destination <- common$destination
  ## the sim_list objects created by blvim 0.1.1 keep the bipartite status
  ## in their elements
  if (!is.null(common$bipartite)) {
    sim$bipartite <- common$bipartite
  }
  sim
}

#' Get the common part of a sim_list
#'
#' @param sim_list a `sim_list` object
#' @returns the `common` attribute of `sim_list` (see `sim_common()`),
#'   completed with the bipartite status of the first model for the objects
#'   created by blvim 0.1.1, in which it is not part of the common attribute
#' @noRd
sim_list_common <- function(sim_list) {
  common <- attr(sim_list, "common")
  if (is.null(common$bipartite) && length(sim_list) > 0) {
    common$bipartite <- unclass(sim_list)[[1]]$bipartite
  }
  common
}

#' Get the numbers of origin and destination locations of a sim_list
#'
#' @param sim_list a `sim_list` object
#' @returns a vector with the number of origin locations and the number of
#'   destination locations of the models of `sim_list`
#' @noRd
sim_list_dim <- function(sim_list, call = rlang::caller_env()) {
  costs <- attr(sim_list, "common")$costs
  if (!is.null(costs)) {
    dim(costs)
  } else if (length(sim_list) > 0) {
    dim(unclass(sim_list)[[1]]$Y)
  } else {
    cli::cli_abort("The number of locations of an empty {.cls sim_list}
without costs is unknown",
      call = call
    )
  }
}

#' Apply a function to each model of a sim_list
#'
#' @param sim_list a `sim_list` object
#' @param fun the function to apply to each model
#' @param ... additional parameters for `fun`
#' @param empty the result for an empty `sim_list`
#' @returns the result of `sapply()`, or `empty` if `sim_list` is empty
#' @noRd
sim_list_sapply <- function(sim_list, fun, ..., empty) {
  if (length(sim_list) == 0) {
    return(empty)
  }
  sapply(sim_list, fun, ...)
}

#' Collect values at the destinations of the models of a sim_list
#'
#' @param sim_list a `sim_list` object
#' @param fun a function returning one value per destination for a model
#' @param ... additional parameters for `fun`
#' @param empty an empty vector of the type of the values
#' @returns a matrix with one row per model and one column per destination
#' @noRd
grid_destination_values <- function(sim_list, fun, ..., empty = numeric()) {
  if (length(sim_list) == 0) {
    return(matrix(empty,
      nrow = 0, ncol = sim_list_dim(sim_list)[2],
      dimnames = list(NULL, destination_names(sim_list))
    ))
  }
  t(sapply(sim_list, fun, ...))
}

#' Check that a sim_list is not empty
#'
#' @param sim_list a `sim_list` object
#' @param arg the name of `sim_list`, used in the error message
#' @param call caller environment for proper error reporting
#' @returns nothing, aborts if `sim_list` is empty
#' @noRd
check_not_empty <- function(sim_list, arg = rlang::caller_arg(sim_list),
                            call = rlang::caller_env()) {
  if (length(sim_list) == 0) {
    cli::cli_abort("{.arg {arg}} must contain at least one spatial
interaction model",
      call = call
    )
  }
}

#' Create a sim_list object without validation
#'
#' All the sims in a sim list must have a collection of common elements:
#'
#' - the cost matrix;
#' - the location data.
#'
#' This is not verified for efficiency reasons.
#'
#' @param sims a list of `sim` objects (without their common elements when
#'   `common` is not `NULL`)
#' @param common `NULL` (default) or a list of the common elements, `costs`,
#'   `origin` and `destination`. When `common` is `NULL`, the common elements
#'   are extracted from the first sim and removed from all the sims (see
#'   `sims_compress()`). Otherwise, the common elements are assumed to have
#'   been removed from the sims.
#' @param ... additional attributes of the `sim_list` object
#' @param class additional classes, placed before `"sim_list"`
#' @returns an object of class `sim_list` and `list`, preceded by `class`: the
#'   list of the sims without their common elements, which are stored in its
#'   `common` attribute
#' @noRd
new_sim_list <- function(sims, common = NULL, ..., class = character()) {
  ## if common is NULL, we extract the common parameters from the first
  ## sim and the sims are "compressed"
  if (is.null(common)) {
    cp_sims <- sims_compress(sims)
    common <- cp_sims$common
    sims <- cp_sims$sims
  }
  ## when common is specified, we assume the common elements were removed
  ## from the sim objects
  structure(
    sims,
    common = common,
    class = c(class, "sim_list", "list"),
    ...
  )
}

#' Create a sim_list object from a list of spatial interaction models
#'
#' The collection of `sim` objects represented by a `sim_list` object is assumed
#' to be homogeneous, that is to correspond to a fixed set of origin and
#' destination locations, associated with a fixed cost matrix.
#'
#' @param sims a list of homogeneous spatial interaction models
#' @param validate should the function validate the homogeneity of the list of
#'   spatial interaction models (defaults to `TRUE`)
#'
#' @returns a `sim_list` object
#' @seealso [grid_blvim()], [c.sim_list()], [sim_df()], [summary.sim_list()]
#' @export
#'
#' @examples
#' positions <- matrix(rnorm(10 * 2), ncol = 2)
#' distances <- as.matrix(dist(positions))
#' production <- rep(1, 10)
#' attractiveness <- c(2, rep(1, 9))
#' flows_1 <- blvim(distances, production, 1.5, 1, attractiveness)
#' flows_2 <- blvim(distances, production, 1.25, 2, attractiveness)
#' all_flows <- sim_list(list(flows_1, flows_2))
sim_list <- function(sims, validate = TRUE) {
  if (validate) {
    validate_sim_list(sims)
  }
  new_sim_list(sims)
}


#' @export
`[.sim_list` <- function(x, i, ...) {
  ## validate the indexes
  out_of_range <- i > length(x)
  if (any(out_of_range)) {
    cli::cli_abort(c("{.arg i} contains out of range indexes for {.arg x}
with length {.val {length(x)}}",
      x = "out of range value(s): {.val {i[out_of_range]}}"
    ))
  }
  new_sim_list(NextMethod(), common = attr(x, "common"))
}

#' @export
`[[.sim_list` <- function(x, i, ...) {
  if (length(i) > 1) {
    cli::cli_abort(c("{.arg i} contains more than one index",
      x = "{.val {i}}"
    ))
  }
  out_of_range <- i > length(x)
  if (any(out_of_range)) {
    cli::cli_abort(c("{.arg i} contains out of range indexes for {.arg x} with
length {.val {length(x)}}",
      x = "out of range value(s): {.val {i[out_of_range]}}"
    ))
  }
  sim_restore(NextMethod(), attr(x, "common"))
}

#' @export
`[<-.sim_list` <- function(x, i, ..., value) {
  out_of_range <- i > length(x)
  if (any(out_of_range)) {
    cli::cli_abort(c("{.arg i} contains out of range indexes for {.arg x}
with length {.val {length(x)}}",
      x = "out of range value(s): {.val {i[out_of_range]}}"
    ))
  }
  if (!inherits(value, "sim_list")) {
    cli::cli_abort("{.arg value} must be of class {.class sim_list}")
  }
  common <- sim_list_common(x)
  ## all the models of value share its common part
  check_compatible(common, sim_list_common(value), "value")
  ## NextMethod() would make a deep copy of the models
  sims <- unclass(x)
  sims[i] <- unclass(value)
  new_sim_list(sims, common)
}

#' @export
`[[<-.sim_list` <- function(x, i, ..., value) {
  if (length(i) > 1) {
    cli::cli_abort(c("{.arg i} contains more than one index",
      x = "{.val {i}}"
    ))
  }
  if (!inherits(value, "sim")) {
    cli::cli_abort("{.arg value} must be of class {.class sim}")
  }
  common <- sim_list_common(x)
  check_compatible(common, sim_common(value), "value")
  value <- sim_strip_common(value)
  out_of_range <- i > length(x)
  if (any(out_of_range)) {
    cli::cli_abort(c("{.arg i} contains out of range indexes for {.arg x}
with length {.val {length(x)}}",
      x = "out of range value(s): {.val {i[out_of_range]}}"
    ))
  }
  ## NextMethod() would make a deep copy of the models
  sims <- unclass(x)
  sims[[i]] <- value
  new_sim_list(sims, common = common)
}


#' @export
format.sim_list <- function(x, ...) {
  dims <- sim_list_dim(x) # nolint
  cli::cli_format_method({
    if (length(x) == 0) {
      cli::cli_text(
        "Empty collection of spatial interaction models with ",
        "{.val {dims[1]}} origin locations and ",
        "{.val {dims[2]}} destination locations"
      )
    } else {
      cli::cli_text(
        "Collection of {.val {length(x)}} spatial interaction models with ",
        "{.val {dims[1]}} origin locations and ",
        "{.val {dims[2]}} destination locations ",
        "computed on the following grid: "
      )
      sl <- cli::cli_ul()
      cli::cli_li("alpha: {.val {unique(sapply(unclass(x), return_to_scale))}}")
      cli::cli_li("beta: {.val {unique(sapply(unclass(x), inverse_cost))}}")
      cli::cli_end(sl)
    }
  })
}

#' @export
print.sim_list <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}

#' @export
as.list.sim_list <- function(x, ...) {
  lapply(unclass(x), sim_restore, attr(x, "common"))
}

#' Extract all the attractivenesses from a collection of spatial interaction
#' models
#'
#' The function extracts attractivenesses from all the spatial interaction models
#' of the collection and returns them in a matrix in which each row corresponds
#' to a model and each column to a destination location.
#'
#' @param sim_list a collection of spatial interaction models, an object of
#'   class `sim_list`
#' @param ... additional parameters for the [attractiveness()] function
#'
#' @returns a matrix of attractivenesses at the destination locations, with
#'   one row per model
#' @seealso [attractiveness()], [grid_destination_flow()] and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1
#' )
#' g_Z <- grid_attractiveness(all_flows)
#' ## should be 12 rows (3 times 4 parameter pairs) and 15 columns (15
#' ## destination locations)
#' dim(g_Z)
grid_attractiveness <- function(sim_list, ...) {
  if (!inherits(sim_list, "sim_list")) {
    cli::cli_abort("{.arg sim_list} must be an object of class {.cls sim_list}")
  }
  grid_destination_values(sim_list, attractiveness, ...)
}

#' Extract all the destination flows from a collection of spatial interaction
#' models
#'
#' The function extracts destination flows from all the spatial interaction
#' models of the collection and returns them in a matrix in which each row
#' corresponds to a model and each column to a destination location.
#'
#' @param sim_list a collection of spatial interaction models, an object of
#'   class `sim_list`
#' @param ... additional parameters for the [destination_flow()] function
#'
#' @returns a matrix of destination flows at the destination locations, with
#'   one row per model
#' @seealso [destination_flow()], [grid_attractiveness()] and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1
#' )
#' g_df <- grid_destination_flow(all_flows)
#' ## should be 12 rows (3 times 4 parameter pairs) and 10 columns (10
#' ## destination locations)
#' dim(g_df)
grid_destination_flow <- function(sim_list, ...) {
  if (!inherits(sim_list, "sim_list")) {
    cli::cli_abort("{.arg sim_list} must be an object of class {.cls sim_list}")
  }
  grid_destination_values(sim_list, destination_flow, ...)
}

#' Extract all terminal statuses from a collection of spatial interaction models
#'
#' The function extracts terminal statuses from all the spatial interaction models
#' of the collection and returns them in a matrix in which each row corresponds
#' to a model and each column to a destination location. The value at row `i`
#' and column `j` is `TRUE` if destination `j` is a terminal in model `i`. This
#' function applies only to non-bipartite models.
#'
#' See [terminals()] for the definition of terminal locations.
#'
#' @param sim_list a collection of non-bipartite spatial interaction models, an
#'   object of class `sim_list`
#' @inheritParams is_terminal
#' @param ... additional parameters for the [is_terminal()] function
#'
#' @returns a logical matrix of terminal statuses at the destination locations,
#'   with one row per model
#' @seealso [is_terminal()], [terminals()], [grid_diversity()] and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1,
#'   bipartite = FALSE
#' )
#' g_df <- grid_is_terminal(all_flows)
#' ## should be 12 rows (3 times 4 parameter pairs) and 15 columns (15
#' ## destination locations)
#' dim(g_df)
grid_is_terminal <- function(sim_list, definition = c("ND", "RW"), ...) {
  if (!inherits(sim_list, "sim_list")) {
    cli::cli_abort("{.arg sim_list} must be an object of class {.cls sim_list}")
  }
  grid_destination_values(sim_list, is_terminal, definition, ...,
    empty = logical()
  )
}

#' Compute diversities for a collection of spatial interaction models
#'
#' The function computes for each spatial interaction model of its `sim_list`
#' parameter the [diversity()] of the corresponding destination activities
#' (destination flows or attractivenesses) and returns the values as a vector.
#' The type of diversity and the associated parameters are identical for all
#' models.
#'
#' See [diversity()] for the definition of the diversities. Note that
#' [diversity()] is generic and can be applied directly to `sim_list` objects.
#' The current function is provided to be explicit in R code about what is a
#' single model and what is a collection of models (using function names that
#' start with `"grid_"`).
#'
#' @param sim a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @inheritParams diversity
#'
#' @returns a vector of diversities, one per spatial interaction model
#' @seealso [diversity()], [grid_is_terminal()] and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1,
#'   bipartite = FALSE
#' )
#' diversities <- grid_diversity(all_flows)
#' diversities ## should be a length 12 vector
#' grid_diversity(all_flows, "renyi", 3)
grid_diversity <- function(sim, definition = c("shannon", "renyi", "ND", "RW"),
                           order = 1L,
                           activity = c("destination", "attractiveness"), ...) {
  diversity(sim, definition, order, activity, ...)
}

#' @export
sim_converged.sim_list <- function(sim, ...) {
  sim_list_sapply(sim, sim_converged, empty = logical())
}

#' Report the convergence statuses of a collection of spatial interaction
#' models
#'
#' The function reports for each spatial interaction model of its `sim_list`
#' parameter its convergence status, as defined in [sim_converged()].
#'
#' Note that [sim_converged()] is generic and can be applied directly to
#' `sim_list` objects. The current function is provided to be explicit in R code
#' about what is a single model and what is a collection of models (using
#' function names that start with `"grid_"`).
#'
#' @inheritParams sim_converged
#' @param sim a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @returns a logical vector of convergence statuses, one per spatial
#'   interaction model
#' @seealso [sim_converged()], [grid_sim_iterations()] and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1,
#'   bipartite = FALSE,
#'   iter_max = 750
#' )
#' grid_sim_converged(all_flows)
grid_sim_converged <- function(sim, ...) {
  sim_converged(sim, ...)
}

#' @export
sim_iterations.sim_list <- function(sim, ...) {
  sim_list_sapply(sim, sim_iterations, empty = integer())
}

#' Return the numbers of iterations used to produce a collection of spatial
#' interaction models
#'
#' The function reports for each spatial interaction model of its `sim_list`
#' parameter the number of iterations used to produce it (see
#' [sim_iterations()]).
#'
#' Note that [sim_iterations()] is generic and can be applied directly to
#' `sim_list` objects. The current function is provided to be explicit in R code
#' about what is a single model and what is a collection of models (using
#' function names that start with `"grid_"`).
#'
#' @inheritParams sim_iterations
#' @param sim a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @returns a vector of numbers of iterations, one per spatial interaction
#'   model
#' @seealso [sim_iterations()], [grid_sim_converged()] and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1,
#'   bipartite = FALSE,
#'   iter_max = 750
#' )
#' grid_sim_iterations(all_flows)
grid_sim_iterations <- function(sim, ...) {
  sim_iterations(sim, ...)
}

#' @export
sim_history.sim_list <- function(sim, ...) {
  histories <- lapply(seq_along(sim), function(k) {
    sim_history(sim[[k]], ...)
  })
  with_history <- !sapply(histories, is.null)
  if (!any(with_history)) {
    return(NULL)
  }
  ## the tolerance of the models, when they share it
  tolerances <- lapply(histories[with_history], attr, "active_tolerance")
  tolerances <- unique(unlist(tolerances))
  histories <- lapply(which(with_history), function(k) {
    history <- histories[[k]]
    cbind(sim = rep(k, nrow(history)), as.data.frame(history))
  })
  result <- do.call(rbind, histories)
  rownames(result) <- NULL
  new_blvim_history(result,
    active_tolerance = if (length(tolerances) == 1) tolerances else NULL
  )
}

#' Return the iteration histories of a collection of spatial interaction
#' models
#'
#' The function gathers the iteration histories (see [sim_history()]) of the
#' spatial interaction models of its `sim_list` parameter in a single data
#' frame. The first column, `sim`, gives the index of the model in the
#' `sim_list`, while the other columns are those described in [sim_history()].
#' Models without history do not contribute any row.
#'
#' Note that [sim_history()] is generic and can be applied directly to
#' `sim_list` objects. The current function is provided to be explicit in R code
#' about what is a single model and what is a collection of models (using
#' function names that start with `"grid_"`).
#'
#' @inheritParams sim_history
#' @param sim a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @returns a data frame describing the iterations of the algorithms, or `NULL`
#'   if no model has a recorded history.
#' @seealso [sim_history()], [blvim_gradient_control()], [grid_sim_converged()]
#'   and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   bipartite = FALSE,
#'   control = blvim_gradient_control(history = TRUE)
#' )
#' histories <- grid_sim_history(all_flows)
#' head(histories)
#' table(histories$sim) ## number of iterations per model
grid_sim_history <- function(sim, ...) {
  sim_history(sim, ...)
}

#' Combine multiple sim_list objects into a single one
#'
#' This function combines the `sim_list` and `sim` objects used as arguments
#' into a single `sim_list`, provided they are compatible. Compatibility is
#' defined as in [sim_list()]: all spatial interaction models must share
#' the same costs as well as the same origin and destination data.
#'
#' @param ... `sim_list` and `sim` objects to be concatenated.
#' @returns a combined object of class `sim_list`
#' @seealso [sim_list()], [grid_blvim()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows_log <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1,
#'   bipartite = FALSE,
#'   iter_max = 750
#' )
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' all_flows_unit <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1,
#'   bipartite = FALSE,
#'   iter_max = 750
#' )
#' all_flows <- c(all_flows_log, all_flows_unit)
c.sim_list <- function(...) {
  args <- list(...)
  base_sl <- args[[1]]
  common <- sim_list_common(base_sl)
  for (k in seq_len(length(args) - 1)) {
    current_sl <- args[[k + 1]]
    if (inherits(current_sl, "sim_list")) {
      ## all the models of current_sl share its common part
      check_compatible(common, sim_list_common(current_sl), paste0("..", k + 1))
    } else if (inherits(current_sl, "sim")) {
      check_compatible(common, sim_common(current_sl), paste0("..", k + 1))
      args[[k + 1]] <- new_sim_list(list(current_sl))
    } else {
      cli::cli_abort("All arguments passed to {.fn c} must be of class
{.cls sim_list} or {.cls sim}.")
    }
  }
  c_args <- unlist(args, recursive = FALSE)
  ## we need to restore the shared content
  new_sim_list(c_args, common = common)
}

#' Coerce a collection of spatial interaction models to a data frame
#'
#' This function creates a data frame with a single column storing its
#' collection of spatial interaction models. The default name of the column
#' is `"sim"` (it can be modified using the `sim_column` parameter). A more
#' flexible alternative is provided by the [sim_df()] function.
#'
#' @param x a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @param ... additional parameters (not used currently)
#' @param sim_column the name of the `sim_list` column (default `"sim"`)
#' @seealso [sim_df()]
#' @returns a data frame with a single column containing the `sim_list`
#' @export
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows_log <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1,
#'   bipartite = FALSE,
#'   iter_max = 750
#' )
#' as.data.frame(all_flows_log, sim_column = "log flows")
as.data.frame.sim_list <- function(x, ..., sim_column = "sim") {
  sc <- as.character(sim_column)
  if (length(sc) > 1) {
    cli::cli_abort(c("{.arg sim_column} must be a singe column name",
      "x" = "{.arg sim_column} is {.val {sim_column}}"
    ))
  }
  pre_res <- data.frame(sim = I(x))
  if (sc != "sim") {
    names(pre_res) <- sim_column
  }
  pre_res
}

#' Compute the potentials of a collection of spatial interaction models
#'
#' The function reports the potential of each spatial interaction model of its
#' `sim_list` parameter (see [sim_potential()]).
#'
#' Note that [sim_potential()] is generic and can be applied directly to
#' `sim_list` objects. The current function is provided to be explicit in R code
#' about what is a single model and what is a collection of models (using
#' function names that start with `"grid_"`).
#'
#' @inheritParams sim_potential
#' @param sim a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @returns a numeric vector of potentials, one per spatial interaction model
#'   (`NA` for models without a potential)
#' @seealso [sim_potential()], [grid_sim_converged()] and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   epsilon = 0.1,
#'   bipartite = FALSE,
#'   iter_max = 750
#' )
#' grid_sim_potential(all_flows)
grid_sim_potential <- function(sim, ...) {
  sim_potential(sim, ...)
}


#' @export
sim_potential.sim_list <- function(sim, ...) {
  sim_list_sapply(sim, sim_potential, ..., empty = numeric())
}
