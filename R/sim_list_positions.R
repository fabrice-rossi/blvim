#' @export
location_positions.sim_list <- function(sim) {
  list(
    origin = attr(sim, "common")$origin[["positions"]],
    destination = attr(sim, "common")$destination[["positions"]]
  )
}

#' @export
`location_positions<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  check_location_positions(value, sim_list_dim(sim), common$bipartite)
  common$origin[["positions"]] <- value$origin
  common$destination[["positions"]] <- value$destination
  attr(sim, "common") <- common
  sim
}

#' @export
origin_positions.sim_list <- function(sim) {
  attr(sim, "common")$origin[["positions"]]
}


#' @export
`origin_positions<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  dims <- sim_list_dim(sim)
  check_positions(value, dims[1])
  common$origin[["positions"]] <- value
  if (!common$bipartite) {
    common$destination[["positions"]] <- common$origin[["positions"]]
  }
  attr(sim, "common") <- common
  sim
}

#' @export
destination_positions.sim_list <- function(sim) {
  attr(sim, "common")$destination[["positions"]]
}

#' @export
`destination_positions<-.sim_list` <- function(sim, value) {
  common <- sim_list_common(sim)
  dims <- sim_list_dim(sim)
  check_positions(value, dims[2])
  common$destination[["positions"]] <- value
  if (!common$bipartite) {
    common$origin[["positions"]] <- common$destination[["positions"]]
  }
  attr(sim, "common") <- common
  sim
}
