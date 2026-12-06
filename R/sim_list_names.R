#' @export
location_names.sim_list <- function(sim) {
  list(
    origin = attr(sim, "common")$origin[["names"]],
    destination = attr(sim, "common")$destination[["names"]]
  )
}

#' @export
`location_names<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  value <- check_location_names(value, sim_list_dim(sim), common$bipartite)
  common$origin[["names"]] <- value$origin
  common$destination[["names"]] <- value$destination
  attr(sim, "common") <- common
  sim
}

#' @export
origin_names.sim_list <- function(sim) {
  attr(sim, "common")$origin[["names"]]
}


#' @export
`origin_names<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  dims <- sim_list_dim(sim)
  common$origin[["names"]] <- check_names(value, dims[1])
  if (!common$bipartite) {
    common$destination[["names"]] <- common$origin[["names"]]
  }
  attr(sim, "common") <- common
  sim
}

#' @export
destination_names.sim_list <- function(sim) {
  attr(sim, "common")$destination[["names"]]
}

#' @export
`destination_names<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  dims <- sim_list_dim(sim)
  common$destination[["names"]] <- check_names(value, dims[2])
  if (!common$bipartite) {
    common$origin[["names"]] <- common$destination[["names"]]
  }
  attr(sim, "common") <- common
  sim
}
