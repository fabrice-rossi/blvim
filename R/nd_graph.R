#' Compute the Nystuen and Dacey graph for a spatial interaction model
#'
#' This function computes the most important flows in a spatial interaction
#' model according to the approach outlined by J. D. Nystuen and M. F. Dacey
#' (Nystuen & Dacey, 1961). In this work, a *nodal flow* is the largest flow sent
#' from a non-terminal location (based on the definition of terminals recalled
#' in [terminals()]). The *nodal structure* is the collection of those flows.
#' They form a directed graph that has interesting properties. In particular,
#' each weakly connected component contains a single terminal location which can
#' be seen as the dominant location of the component. Note that because nodal
#' flows are based on terminals, this function applies only to the non-bipartite
#' setting.
#'
#' In practice, the function first computes the terminals and non-terminals
#' according to either Nystuen & Dacey (1961) or Rihll and Wilson (1991). Then
#' it extracts the nodal flows. The result of the analysis is returned as a data
#' frame with three columns:
#' -  `from`: the index of the non-terminal origin location
#' -  `to`: the index of the destination location of the nodal flow of `from`
#' -  `flow`: the value of the nodal flow
#'
#' An important aspect of the nodal structure is that it does not contain
#' isolated terminals. If a location is a terminal but never receives a nodal
#' flow, it does not appear in the collection of nodal flows. It constitutes a
#' trivial connected component in itself.
#'
#' @inheritParams terminals
#'
#' @returns a data frame describing the Nystuen and Dacey graph a.k.a. the nodal
#'   structure of a spatial interaction model
#' @references Nystuen, J.D. and Dacey, M.F. (1961), "A graph theory
#'   interpretation of nodal regions", Papers and Proceedings of the Regional
#'   Science Association 7: 29-42. \doi{10.1007/bf01969070}
#'
#'   Rihll, T., and Wilson, A. (1991), "Modelling settlement structures in
#'   ancient Greece: new approaches to the polis", In City and Country in the
#'   Ancient World, Vol. 3, Edited by J. Rich and A. Wallace-Hadrill, 58-95.
#'   London: Routledge.
#' @export
#'
#' @seealso [terminals()], [is_terminal()], [diversity()], [sim_is_bipartite()],
#'   and [autoplot.sim()] with `flows = "nodal"` for a graphical representation
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' model <- blvim(distances, production, 1.3, 1 / 250, attractiveness,
#'   bipartite = FALSE
#' )
#' destination_names(model) <- french_cities$name[1:10]
#' nd_graph(model)
#' dist_times <- french_cities_times[1:15, 1:15]
#' tmodel <- blvim(dist_times, rep(1, 15), 1.3, 1 / 5000, rep(1, 15),
#'   bipartite = FALSE
#' )
#' destination_names(tmodel) <- french_cities$name[1:15]
#' terminals(tmodel, definition = "RW")
#' nd_graph(tmodel, "RW")
nd_graph <- function(sim, definition = c("ND", "RW"), ...) {
  UseMethod("nd_graph")
}

#' @export
#' @rdname nd_graph
nd_graph.sim <- function(sim, definition = c("ND", "RW"), ...) {
  definition <- rlang::arg_match(definition, c("ND", "RW"))
  if (sim_is_bipartite(sim)) {
    cli::cli_abort("Nystuen & Dacey graph can only be extracted when the spatial interactive model is not bipartite")
  }
  Y <- flows(sim)
  to_max_flow <- apply(Y, 1, which.max)
  max_flow <- apply(Y, 1, max)
  inputs <- destination_flow(sim)
  if (definition == "ND") {
    is_dominated <- inputs < inputs[to_max_flow]
  } else {
    is_dominated <- inputs < max_flow
  }
  links <- data.frame(from = seq_len(nrow(Y))[is_dominated], to = to_max_flow[is_dominated])
  links$flow <- Y[as.matrix(links)]
  links
}

#' Flow matrix restricted to the nodal flows
#'
#' Computes the flow matrix restricted to the nodal flows of a non bipartite
#' model (all the other flows are set to zero), used by the `"nodal"`
#' graphical representations. The nodal flows are those of `nd_graph()` with
#' its default definition of the terminals (`"ND"`). The function aborts
#' (via `check_nodal()`) when `sim` is bipartite.
#'
#' @param sim a non bipartite spatial interaction model (an object of class
#'   `sim`)
#' @param call caller environment for proper error reporting
#' @returns a matrix with the dimensions and the dimension names of
#'   `flows(sim)`, whose only non zero entries are the nodal flows
#' @noRd
nodal_flows <- function(sim, call = rlang::caller_env()) {
  check_nodal(sim, call)
  Y <- flows(sim)
  links <- nd_graph(sim)
  nodal <- matrix(0, nrow = nrow(Y), ncol = ncol(Y), dimnames = dimnames(Y))
  nodal[cbind(links$from, links$to)] <- links$flow
  nodal
}

check_nodal <- function(sim, call = rlang::caller_env()) {
  if (sim_is_bipartite(sim)) {
    cli::cli_abort(
      c("{.code flows = \"nodal\"} is only available for non bipartite models",
        "i" = "The nodal structure is based on terminals, see {.fn terminals}."
      ),
      call = call
    )
  }
}
