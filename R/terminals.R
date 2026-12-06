#' Compute terminals for a spatial interaction model
#'
#' This function identifies terminals among the locations underlying the given
#' spatial interaction model. Terminals are locally dominant locations that
#' essentially send less to other locations than they receive (see details for
#' formal definitions). As we compare incoming flows to outgoing flows, terminal
#' computation is restricted to interaction models in which origin and
#' destination locations are identical, i.e. models that are not bipartite.
#'
#' The notion of terminal used in this function is based on the seminal work of
#' J. D. Nystuen and M. F. Dacey (Nystuen & Dacey, 1961), as well as on the
#' follow-up variation by Rihll & Wilson (1987 and 1991). We are given a square
#' flow matrix \eqn{(Y_{ij})_{1\leq i\leq n, 1\leq j\leq n}}. The incoming flow
#' at location \eqn{j} is given by
#'
#' \deqn{D_j=\sum_{i=1}^{n}Y_{ij},}
#'
#' and is used as a measure of importance of this location. Then in Nystuen &
#' Dacey (1961), location \eqn{j} is a "terminal point" (or a "central city") if
#'
#' \deqn{D_j \geq D_{m(j)},}
#'
#' where \eqn{m(j)} is such that
#'
#' \deqn{\forall l,\quad Y_{jl}\leq Y_{jm(j)}.}
#'
#' In words, \eqn{j} is a terminal if the location \eqn{m(j)} to which it sends
#' its largest flow is less important than \eqn{j} itself, in terms of incoming
#' flows. This is the definition used by the function when `definition` is
#' `"ND"`.
#'
#' Rihll & Wilson (1987) use a modified version of this definition, described in
#' detail in Rihll and Wilson (1991). With this relaxed version, location
#' \eqn{j} is a terminal if
#'
#' \deqn{\forall l,\quad D_j \geq Y_{jl}.}
#'
#' In words, \eqn{j} is a terminal if its total incoming flow is at least as
#' large as the flow it sends to any other location. It is easy to see that each
#' Nystuen & Dacey terminal is a Rihll & Wilson terminal, but the converse does
#' not hold in general. The function uses the Rihll & Wilson definition when
#' `definition` is `"RW"`.
#'
#' On a map of the flows of the model, the terminals can be coloured with the
#' `disk_colour_by` argument of [autoplot.sim()] and the logical vector given
#' by [is_terminal()], e.g. `terminal <- is_terminal(model)` then
#' `autoplot(model, with_positions = TRUE, show_production = TRUE,
#' disk_colour_by = terminal)`. The disks of the productions mark all the
#' locations, while those of the attractivenesses (`show_attractiveness =
#' TRUE`) or of the destination flows are limited to the active destinations,
#' which are often all terminals. `disk_colour_by` is evaluated in the
#' variables of the locations: use `.env$terminal` when they include a
#' `terminal` variable. With `flows = "nodal"`, the map links each location
#' that is not a terminal to the destination of its largest flow.
#'
#' @param sim a non-bipartite spatial interaction model object
#' @param definition terminal definition, either `"ND"` (for Nystuen & Dacey,
#'   default) or `"RW"` (for Rihll & Wilson), see details.
#' @param ... additional parameters
#'
#' @returns a vector containing the indexes of the terminals identified from the
#'   flow matrix of the interaction model.
#' @export
#' @seealso [is_terminal()], [grid_is_terminal()], [nd_graph()], [diversity()],
#'   [sim_is_bipartite()]
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' model <- blvim(distances, production, 1.3, 1 / 250, attractiveness,
#'   bipartite = FALSE
#' )
#' destination_names(model) <- french_cities$name[1:10]
#' terminals(model)
#' dist_times <- french_cities_times[1:10, 1:10]
#' tmodel <- blvim(dist_times, production, 1.3, 1 / 5000, attractiveness,
#'   bipartite = FALSE
#' )
#' destination_names(tmodel) <- french_cities$name[1:10]
#' terminals(tmodel)
#' terminals(tmodel, definition = "RW")
#' @references Nystuen, J.D. and Dacey, M.F. (1961), "A graph theory
#'   interpretation of nodal regions", Papers and Proceedings of the Regional
#'   Science Association 7: 29-42. \doi{10.1007/bf01969070}
#'
#'   Rihll, T.E., and Wilson, A.G. (1987). "Spatial interaction and structural
#'   models in historical analysis: some possibilities and an example", Histoire
#'   & Mesure 2: 5-32. \doi{10.3406/hism.1987.1300}
#'
#'   Rihll, T., and Wilson, A. (1991), "Modelling settlement structures in
#'   ancient Greece: new approaches to the polis", In City and Country in the
#'   Ancient World, Vol. 3, Edited by J. Rich and A. Wallace-Hadrill, 58-95.
#'   London: Routledge.
terminals <- function(sim, definition = c("ND", "RW"), ...) {
  UseMethod("terminals")
}

#' @export
terminals.sim <- function(sim, definition = c("ND", "RW"), ...) {
  definition <- rlang::arg_match(definition, c("ND", "RW"))
  check_not_bipartite(sim, "The extraction of terminals")
  which(sim_is_terminal(sim, definition))
}

#' Report whether locations are terminals
#'
#' This function returns a logical vector whose length equals the number of
#' locations. The value in position `i` is `TRUE` if location number `i` is
#' a terminal and `FALSE` if it is not. For the definition of terminals,
#' see [terminals()].
#'
#' @inheritParams terminals
#' @seealso [terminals()], [grid_is_terminal()], [nd_graph()]
#' @returns a logical vector with `TRUE` at the positions of locations that are
#' terminals and `FALSE` for other locations.
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' model <- blvim(distances, production, 1.3, 1 / 500, attractiveness,
#'   bipartite = FALSE
#' )
#' destination_names(model) <- french_cities$name[1:10]
#' is_terminal(model)
#' dist_times <- french_cities_times[1:10, 1:10]
#' tmodel <- blvim(dist_times, production, 1.3, 1 / 10000, attractiveness,
#'   bipartite = FALSE
#' )
#' destination_names(tmodel) <- french_cities$name[1:10]
#' is_terminal(tmodel)
is_terminal <- function(sim, definition = c("ND", "RW"), ...) {
  UseMethod("is_terminal")
}

#' @export
is_terminal.sim <- function(sim, definition = c("ND", "RW"), ...) {
  definition <- rlang::arg_match(definition, c("ND", "RW"))
  check_not_bipartite(sim, "The extraction of terminals")
  sim_is_terminal(sim, definition)
}

#' Compute the terminal statuses of the locations of a model
#'
#' Implementation of [is_terminal()] without the validation of its arguments.
#'
#' @param sim a non bipartite spatial interaction model, an object of class
#'   `sim`
#' @param definition the definition of the terminals, `"ND"` or `"RW"`
#' @returns a logical vector with one value per location, `TRUE` for the
#'   terminals, named by the destination names (if any)
#' @noRd
sim_is_terminal <- function(sim, definition) {
  Y <- sim$Y
  if (definition == "ND") {
    # Nystuen and Dacey definition
    # maximum output
    to_max_flow <- apply(Y, 1, which.max)
    # inputs
    inputs <- destination_flow(sim)
    # subordination is when the max flow from A to B is such that B has a
    # larger total inflow that A
    is_terminal <- inputs >= inputs[to_max_flow]
  } else {
    # Rihll and Wilson definition
    # maximum output
    max_flow <- apply(Y, 1, max)
    # inputs
    inputs <- destination_flow(sim)
    # subordination is when the max flow from A to B is larger than the
    # inflow of A
    is_terminal <- inputs >= max_flow
  }
  if (!is.null(destination_names(sim))) {
    names(is_terminal) <- destination_names(sim)
  }
  is_terminal
}

#' Check that a spatial interaction model is not bipartite
#'
#' @param sim a spatial interaction model, an object of class `sim`
#' @param what a description of the operation that needs a non bipartite
#'   model, the subject of the error message (with cli markup)
#' @param info additional bullets for the error message
#' @param call caller environment for proper error reporting
#' @returns nothing, aborts if `sim` is bipartite
#' @noRd
check_not_bipartite <- function(sim, what, info = NULL,
                                call = rlang::caller_env()) {
  if (sim_is_bipartite(sim)) {
    cli::cli_abort(
      c(paste(what, "is only available for non bipartite models"), info),
      call = call
    )
  }
}
