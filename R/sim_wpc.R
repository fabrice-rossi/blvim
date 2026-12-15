#' Insert location names in location data
#'
#' @param data `NULL` or a list of location data (see `new_sim()`)
#' @param names `NULL` or a vector of location names (e.g. the row or column
#'   names of the cost matrix)
#' @returns `data` with a `names` component set to `names` when `names` is
#'   not `NULL` and `data` has no `names` component (a list with only the
#'   names when `data` is `NULL`)
#' @noRd
insert_names <- function(data, names) {
  if (!is.null(names)) {
    if (is.null(data)) {
      data <- list(names = names)
    } else if (!rlang::has_name(data, "names")) {
      data$names <- names
    }
  }
  data
}

#' Location data of a model
#'
#' Completes and validates the location data given to a model function
#' (`static_blvim()`, `blvim()`, `grid_blvim()`), which call it before any
#' calculation so that invalid data fail fast. For a non bipartite model, the
#' data of one side are used for both when the other side has none (see
#' `share_location_data()`); this is done before the names of the rows and
#' columns of `costs` are used as location names when the data have no names,
#' as these default names would otherwise make the two sides differ. The data
#' are then checked with `check_location_data()`.
#'
#' @param costs the cost matrix
#' @param bipartite whether the origin and destination locations are distinct
#' @param origin_data,destination_data `NULL` or lists of data about the
#'   origin and destination locations (see `new_sim()`)
#' @param call caller environment for proper error reporting
#' @returns a list with two components, `origin` and `destination`, the
#'   completed and validated location data (empty lists when there are none)
#' @noRd
model_location_data <- function(costs, bipartite, origin_data,
                                destination_data,
                                call = rlang::caller_env()) {
  shared <- share_location_data(bipartite, origin_data, destination_data)
  check_location_data(bipartite,
    insert_names(shared$origin, rownames(costs)),
    insert_names(shared$destination, colnames(costs)),
    nrow(costs), ncol(costs),
    call = call
  )
}

#' Create a production constrained spatial interaction model object
#'
#' Low level constructor of the `sim_wpc` class (Wilson's production
#' constrained model). The location data are completed and validated by
#' `model_location_data()`: the names of the rows and columns of `costs` are
#' used as location names when the location data have no names.
#'
#' @param Y the flow matrix, with one row per origin and one column per
#'   destination
#' @param Z the vector of destination attractivenesses
#' @param costs the cost matrix
#' @param alpha the return to scale parameter
#' @param beta the inverse cost scale parameter
#' @param bipartite whether the origin and destination locations are distinct
#' @param origin_data,destination_data `NULL` or lists of data about the
#'   origin and destination locations (see `new_sim()`)
#' @param ... additional named components of the object
#' @param class the subclasses of the object, placed before `"sim_wpc"`
#' @returns an object of class `c(class, "sim_wpc", "sim")`
#' @noRd
new_sim_wpc <- function(Y, Z, costs, alpha, beta, bipartite, origin_data,
                        destination_data, ..., class = character()) {
  location <- model_location_data(
    costs, bipartite, origin_data, destination_data
  )
  new_sim(Y,
    Z,
    bipartite,
    location$origin,
    location$destination,
    costs = costs,
    alpha = alpha,
    beta = beta,
    ...,
    class = c(class, "sim_wpc")
  )
}

#' @export
sim_cli_rep.sim_wpc <- function(sim, ...) {
  c(
    NextMethod(),
    cli::cli_ul(c(
      "Model: Wilson's production constrained",
      "Parameters: return to scale (alpha) = {.val {signif(sim$alpha, 4)}} and
inverse cost scale (beta) = {.val {signif(sim$beta, 4)}}"
    ))
  )
}

#' Extract the return to scale parameter used to compute a model
#'
#' @param sim a spatial interaction model with a return to scale parameter
#' @param ... additional parameters
#'
#' @returns the return to scale parameter
#' @seealso [inverse_cost()], [costs()], [static_blvim()], [blvim()]
#' @export
#'
#' @examples
#' positions <- matrix(rnorm(10 * 2), ncol = 2)
#' distances <- as.matrix(dist(positions))
#' production <- rep(1, 10)
#' attractiveness <- c(2, rep(1, 9))
#' model <- static_blvim(distances, production, 1.5, 1, attractiveness)
#' return_to_scale(model) ## should be 1.5
return_to_scale <- function(sim, ...) {
  UseMethod("return_to_scale")
}

#' @export
return_to_scale.sim_wpc <- function(sim, ...) {
  sim$alpha
}

#' Extract the inverse cost scale parameter used to compute a model
#'
#' @param sim a spatial interaction model with an inverse cost scale parameter
#' @param ... additional parameters
#'
#' @returns the inverse cost scale parameter
#' @seealso [return_to_scale()], [costs()], [static_blvim()], [blvim()]
#' @export
#'
#' @examples
#' positions <- matrix(rnorm(10 * 2), ncol = 2)
#' distances <- as.matrix(dist(positions))
#' production <- rep(1, 10)
#' attractiveness <- c(2, rep(1, 9))
#' model <- static_blvim(distances, production, 1.5, 1, attractiveness)
#' inverse_cost(model) ## should be 1
inverse_cost <- function(sim, ...) {
  UseMethod("inverse_cost")
}

#' @export
inverse_cost.sim_wpc <- function(sim, ...) {
  sim$beta
}

#' Extract the cost matrix used to compute a model
#'
#' @param sim a spatial interaction model with a cost matrix
#' @param ... additional parameters
#'
#' @returns the cost matrix
#' @seealso [return_to_scale()], [inverse_cost()], [static_blvim()],
#'   [costs.sim_list()]
#' @export
#'
#' @examples
#' positions <- matrix(rnorm(10 * 2), ncol = 2)
#' distances <- as.matrix(dist(positions))
#' production <- rep(1, 10)
#' attractiveness <- c(2, rep(1, 9))
#' model <- static_blvim(distances, production, 1.5, 1, attractiveness)
#' costs(model) ## should be equal to distances above
#' all.equal(costs(model), distances)
costs <- function(sim, ...) {
  UseMethod("costs")
}

#' @export
costs.sim_wpc <- function(sim, ...) {
  sim$costs
}
