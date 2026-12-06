#' @export
location_variables.sim_list <- function(sim) {
  list(
    origin = attr(sim, "common")$origin[["variables"]],
    destination = attr(sim, "common")$destination[["variables"]]
  )
}

#' @export
`location_variables<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  check_location_variables(value, sim_list_dim(sim), common$bipartite)
  common$origin[["variables"]] <- value$origin
  common$destination[["variables"]] <- value$destination
  attr(sim, "common") <- common
  sim
}

#' @export
origin_variables.sim_list <- function(sim) {
  attr(sim, "common")$origin[["variables"]]
}


#' @export
`origin_variables<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  dims <- sim_list_dim(sim)
  check_variables(value, dims[1])
  common$origin[["variables"]] <- value
  if (!common$bipartite) {
    common$destination[["variables"]] <- common$origin[["variables"]]
  }
  attr(sim, "common") <- common
  sim
}

#' @export
destination_variables.sim_list <- function(sim) {
  attr(sim, "common")$destination[["variables"]]
}

#' @export
`destination_variables<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  dims <- sim_list_dim(sim)
  check_variables(value, dims[2])
  common$destination[["variables"]] <- value
  if (!common$bipartite) {
    common$origin[["variables"]] <- common$destination[["variables"]]
  }
  attr(sim, "common") <- common
  sim
}
