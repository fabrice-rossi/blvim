#' Compute the main flows of a spatial interaction model
#'
#' This function extracts the *main flows* of a spatial interaction model: for
#' each origin location, the flows to its main destinations, i.e. the
#' destinations to which it sends its largest flow or almost as much. A flow
#' \eqn{Y_{ij}} from origin \eqn{i} to destination \eqn{j} is a main flow if it
#' is positive and if
#'
#' \deqn{Y_{ij} \geq (1 - \tau) \max_{k} Y_{ik},}
#'
#' where \eqn{\tau} is the `tolerance`. The comparison is relative to the
#' largest flow of each origin: with the default tolerance of 0.1, the main
#' flows of an origin are the flows that are at least 90% of its largest flow.
#' With `tolerance = 0`, only the largest flows are kept, all of them when an
#' origin sends exactly the same largest flow to several destinations. Ties
#' and near ties therefore give several main flows from the same origin, and
#' each origin with a positive production has at least one main flow.
#'
#' Contrarily to the nodal flows of [nd_graph()], the main flows are defined
#' for all the models, bipartite or not, and every origin has main flows,
#' whether it is a terminal or not. In a non bipartite model, the flow of a
#' location to itself competes as any other flow: the main destination of a
#' location can be the location itself, when its residents mainly stay there.
#' In a non bipartite model where a location is not a terminal (see
#' [terminals()]), its nodal flow is its largest flow: it is one of its main
#' flows.
#'
#' The result is a data frame with three columns, in the format of
#' [nd_graph()], with one row per main flow, ordered by origin and then by
#' destination:
#' -  `from`: the index of the origin location
#' -  `to`: the index of the destination location of the main flow
#' -  `flow`: the value of the main flow
#'
#' @param sim a spatial interaction model object
#' @param tolerance the relative tolerance with respect to the largest flow of
#'   each origin, a single number in \eqn{[0, 1)} (0.1 by default), see
#'   details
#' @param ... additional parameters
#'
#' @returns a data frame describing the main flows of the spatial interaction
#'   model
#' @export
#'
#' @seealso [nd_graph()] for the nodal flows, [flows()], and [autoplot.sim()]
#'   with `flows = "main"` for a graphical representation
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' model <- blvim(distances, production, 1.3, 1 / 250, attractiveness,
#'   bipartite = FALSE
#' )
#' destination_names(model) <- french_cities$name[1:10]
#' main_flows(model)
#' ## only the largest flow of each origin
#' main_flows(model, tolerance = 0)
#' ## the nodal flows are main flows of the non terminal locations
#' nd_graph(model)
main_flows <- function(sim, tolerance = 0.1, ...) {
  UseMethod("main_flows")
}

#' @export
#' @rdname main_flows
main_flows.sim <- function(sim, tolerance = 0.1, ...) {
  check_main_tolerance(tolerance, arg = "tolerance")
  Y <- flows(sim)
  ## Y is compared column by column with the largest flows of the origins
  is_main <- Y > 0 & Y >= (1 - tolerance) * apply(Y, 1, max)
  links <- unname(which(is_main, arr.ind = TRUE))
  links <- links[order(links[, 1], links[, 2]), , drop = FALSE]
  data.frame(from = links[, 1], to = links[, 2], flow = Y[links])
}

#' Links of the nodal flows or of the main flows of a model
#'
#' Returns the nodal flows of `nd_graph()` (with its default definition of
#' the terminals, `"ND"`) or the main flows of `main_flows()`, as a data
#' frame with the columns `from`, `to` and `flow`. The function aborts (via
#' `check_nodal()`) for the nodal flows of a bipartite model.
#'
#' @param sim a spatial interaction model
#' @param flows `"nodal"` or `"main"`
#' @param main_tolerance the tolerance of the main flows (see `main_flows()`)
#' @param call caller environment for proper error reporting
#' @returns a data frame with the columns `from`, `to` and `flow`
#' @noRd
flow_links <- function(sim, flows, main_tolerance = 0.1,
                       call = rlang::caller_env()) {
  if (flows == "nodal") {
    check_nodal(sim, call)
    nd_graph(sim)
  } else {
    main_flows(sim, main_tolerance)
  }
}

#' Individual flows of a model, possibly restricted to the nodal or main flows
#'
#' Returns the flow matrix of `sim` for `flows = "full"`, and for `"nodal"`
#' or `"main"` the flow matrix restricted to the nodal or main flows (all the
#' other flows are set to zero), used by the corresponding graphical
#' representations. The function aborts for the nodal flows of a bipartite
#' model.
#'
#' @param sim a spatial interaction model
#' @param flows `"full"`, `"nodal"` or `"main"`
#' @param main_tolerance the tolerance of the main flows (see `main_flows()`)
#' @param call caller environment for proper error reporting
#' @returns a matrix with the dimensions and the dimension names of
#'   `flows(sim)`
#' @noRd
individual_flow_matrix <- function(sim, flows, main_tolerance = 0.1,
                                   call = rlang::caller_env()) {
  Y <- flows(sim)
  if (flows == "full") {
    return(Y)
  }
  links <- flow_links(sim, flows, main_tolerance, call)
  selected <- matrix(0, nrow = nrow(Y), ncol = ncol(Y), dimnames = dimnames(Y))
  selected[cbind(links$from, links$to)] <- links$flow
  selected
}

#' Share of the models of a collection in which each flow is nodal or main
#'
#' For each pair of an origin and a destination, computes the share of the
#' models of `sim_list` in which the flow from the origin to the destination
#' is a nodal flow (`flows = "nodal"`, see `nd_graph()`) or a main flow
#' (`flows = "main"`, see `main_flows()`).
#'
#' @param sim_list a collection of spatial interaction models
#' @param flows `"nodal"` or `"main"`
#' @param main_tolerance the tolerance of the main flows
#' @param call caller environment for proper error reporting
#' @returns a data frame with one row per pair of locations, in the order of
#'   the flow matrix (origins varying first), and the columns `origin_idx`,
#'   `destination_idx` and `share`
#' @noRd
flow_link_shares <- function(sim_list, flows, main_tolerance = 0.1,
                             call = rlang::caller_env()) {
  dims <- dim(costs(sim_list))
  counts <- matrix(0, nrow = dims[1], ncol = dims[2])
  for (k in seq_along(sim_list)) {
    links <- flow_links(sim_list[[k]], flows, main_tolerance, call)
    idx <- cbind(links$from, links$to)
    counts[idx] <- counts[idx] + 1
  }
  data.frame(
    origin_idx = as.vector(row(counts)),
    destination_idx = as.vector(col(counts)),
    share = as.vector(counts) / length(sim_list)
  )
}

#' Representations of the individual flows
#'
#' @returns the values of `flows` that represent individual flows, drawn as
#'   arrows on the maps: `"full"`, `"nodal"` and `"main"`
#' @noRd
individual_flow_types <- function() {
  c("full", "nodal", "main")
}
