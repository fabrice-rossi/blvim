#' @export
location_variables.sim_list <- function(sim) {
  list(
    origin = attr(sim, "common")$origin[["variables"]],
    destination = attr(sim, "common")$destination[["variables"]]
  )
}

#' @export
`location_variables<-.sim_list` <- function(sim, value) {
  check_location_variables(sim[[1]], value)
  attr(sim, "common")$origin[["variables"]] <- value$origin
  attr(sim, "common")$destination[["variables"]] <- value$destination
  sim
}

#' @export
origin_variables.sim_list <- function(sim) {
  attr(sim, "common")$origin[["variables"]]
}

#' @export
`origin_variables<-.sim_list` <- function(sim, value) {
  check_variables(value, nrow(sim[[1]]$Y))
  attr(sim, "common")$origin[["variables"]] <- value
  if (!sim_is_bipartite(sim[[1]])) {
    attr(sim, "common")$destination[["variables"]] <- value
  }
  sim
}

#' @export
destination_variables.sim_list <- function(sim) {
  attr(sim, "common")$destination[["variables"]]
}

#' @export
`destination_variables<-.sim_list` <- function(sim, value) {
  check_variables(value, ncol(sim[[1]]$Y))
  attr(sim, "common")$destination[["variables"]] <- value
  if (!sim_is_bipartite(sim[[1]])) {
    attr(sim, "common")$origin[["variables"]] <- value
  }
  sim
}
