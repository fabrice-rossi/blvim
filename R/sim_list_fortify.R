#' Turn a collection of spatial interaction models into a data frame
#'
#' This function extracts from a collection of spatial interaction models
#' (represented by a `sim_list`) a data frame in a long format, with one flow
#' per row. This can be seen as a collection-oriented version of [fortify.sim()].
#' The resulting data frame is used by [autoplot.sim_list()] to produce summary
#' graphics.
#'
#' The data frame produced by the method depends on the values of `flows` and to
#' a lesser extent on the value of `with_names`. In all cases, the data frame
#' has a `configuration` column that identifies from which spatial interaction
#' model the other values have been extracted: this is the index of the model in
#' the original `sim_list`. Depending on `flows` we have the following
#' representations:
#'
#' -  if `flows="full"`: this is the default case for which the full flow matrix
#' of each spatial interaction model is extracted. The data frame contains 4
#' columns:
#'    - `origin_idx`: identifies the origin location by its index from 1 to the number
#' of origin locations
#'    - `destination_idx`: identifies the destination location by its index from 1
#' to the number of destination locations
#'    - `flow`: the flow between the corresponding locations. By default
#'    (`normalisation="none"`), flows are not normalised. If
#'    `normalisation="origin"`, flows are normalised by origin location: the
#'    total flow originating from each origin location is normalised to 1. If
#'    `normalisation="full"`, this normalisation is global: the sum of all flows
#'    in each model is normalised to 1.
#'    - `configuration`: the spatial interaction model index
#' -  if `flows="nodal"`, `flows="main"` or `flows="presence"`: the data
#' frame has the same structure as for `flows="full"`, but only the nodal
#' flows (see [nd_graph()], non bipartite models only), the main flows (see
#' [main_flows()], with the tolerance `main_tolerance`) or the present flows
#' (the flows that carry at least `presence_threshold` of the trips of their
#' origin) of each model are kept, the other flows being set to zero, as in
#' [fortify.sim()] for the first two. The flows are not normalised. The share
#' of the models in which each flow is nodal, main or present, represented by
#' [autoplot.sim_list()], is the mean of `flow > 0` over the configurations
#' (for models with positive productions), e.g. with
#' `stats::aggregate(flow > 0 ~ origin_idx + destination_idx, data, mean)`.
#' - if `flows="destination"` or `flows="attractiveness"`, the data frame contains
#' 3 or 4 columns:
#'    - `destination_idx`: identifies the destination location by its index
#' from 1 to the number of destination locations
#'    - `destination` or `attractiveness` depending on the value of `flows`:
#' this contains either the incoming flow ([destination_flow()]) or the
#' [attractiveness()] of the destination location, as in [fortify.sim()]
#'    - `configuration`: the spatial interaction model index
#'    - `name`: the destination location names if `with_names=TRUE` (their
#'    indexes when the locations have no names; the column is not present if
#'    `with_names=FALSE`)
#'
#' The normalisation applied when `flows="full"` can improve the readability
#' of the graphical representation proposed in [autoplot.sim_list()] when the
#' production constraints differ significantly from one origin location to another.
#'
#' When `with_variables` is `TRUE`, the variables of the locations (see
#' [location_variables()]) are added as the last columns of the data frame,
#' as in [fortify.sim()]: the variables of the origin and of the destination of
#' each flow, prefixed by `origin_` and `destination_`, for `flows="full"`,
#' `flows="nodal"`, `flows="main"` and `flows="presence"`, the
#' variables of the destination, prefixed by `destination_`, for
#' `flows="destination"` and `flows="attractiveness"`.
#'
#' @param model a collection of spatial interaction models, a `sim_list`
#' @param data not used
#' @param flows `"full"` (default), `"destination"`, `"attractiveness"`,
#'   `"nodal"` (non bipartite models only), `"main"` or `"presence"`, see
#'   details.
#' @param with_names specifies whether the extracted data frame includes
#'   location names (`FALSE` by default), see details.
#' @param normalisation when `flows="full"`, the flows can be reported without
#'   normalisation (`normalisation="none"`, the default value) or they can be
#'   normalised, either to sum to one for each origin location
#'   (`normalisation="origin"`) or to sum to one globally
#'   (`normalisation="full"`).
#' @param with_variables specifies whether the extracted data frame includes
#'   the variables of the locations (`FALSE` by default), see details.
#' @param main_tolerance the relative tolerance of the main flows
#'   (`flows = "main"`), a single number in \eqn{[0, 1)} (0.1 by default), see
#'   [main_flows()]. A warning is issued when it is given for another value
#'   of `flows`.
#' @param presence_threshold the threshold of the present flows
#'   (`flows = "presence"`), a single number in \eqn{(0, 1]} (0.05 by
#'   default): a flow is present when it carries at least this share of the
#'   trips of its origin. A warning is issued when it is given for another
#'   value of `flows`.
#' @param ... not used, must be empty (an error is raised otherwise, e.g.
#'   for a misspelled argument name)
#' @exportS3Method ggplot2::fortify
#' @returns a data frame, see details
#' @seealso [autoplot.sim_list()], [quantile.sim_list()], [fortify.sim()],
#'   [nd_graph()], [main_flows()], and
#'   `vignette("graphics")` for an overview of the graphical
#'   representations of the package and of the data behind them
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' positions <- matrix(rnorm(10 * 2), ncol = 2)
#' distances <- as.matrix(dist(positions))
#' production <- rep(1, 10)
#' attractiveness <- c(2, rep(1, 9))
#' flows_1 <- blvim(distances, production, 1.5, 1, attractiveness)
#' flows_2 <- blvim(distances, production, 1.25, 2, attractiveness)
#' all_flows <- sim_list(list(flows_1, flows_2))
#' ggplot2::fortify(all_flows) ## somewhat similar to row-binding flows_df() results
#' ggplot2::fortify(all_flows, flows = "destination")
#' destination_names(all_flows) <- letters[1:10]
#' ggplot2::fortify(all_flows, flows = "attractiveness", with_names = TRUE)
#' destination_variables(all_flows) <- data.frame(group = rep(1:2, each = 5))
#' ggplot2::fortify(all_flows, flows = "destination", with_variables = TRUE)
#' ## main flows of each model
#' main <- ggplot2::fortify(all_flows, flows = "main")
#' main[main$flow > 0, ]
fortify.sim_list <- function(model, data,
                             flows = c(
                               "full", "destination", "attractiveness",
                               "nodal", "main", "presence"
                             ),
                             with_names = FALSE,
                             normalisation = c("none", "origin", "full"),
                             with_variables = FALSE,
                             main_tolerance = 0.1,
                             presence_threshold = 0.05,
                             ...) {
  rlang::check_dots_empty()
  flows <- rlang::arg_match(flows)
  check_main_tolerance(main_tolerance, !missing(main_tolerance), flows)
  check_presence_threshold(presence_threshold, !missing(presence_threshold),
    flows
  )
  if (flows == "nodal") {
    check_nodal(model[[1]])
  }
  with_normalisation <- !missing(normalisation)
  normalisation <- rlang::arg_match(normalisation)
  check_with_variables(with_variables)
  warn_unused_sim_list_args(
    c(normalisation = with_normalisation), flows, with_names, FALSE
  )
  if (flows %in% individual_flow_types()) {
    fl_1 <- flows(model[[1]])
    indexes <- expand.grid(
      origin_idx = seq_len(nrow(fl_1)),
      destination_idx = seq_len(ncol(fl_1))
    )
    sim_data <- data.frame(
      origin_idx = rep(indexes$origin_idx, length(model)),
      destination_idx = rep(indexes$destination_idx, length(model)),
      flow = rep(NA, nrow(indexes) * length(model)),
      configuration = rep(seq_along(model), each = nrow(indexes))
    )
    pos <- 0
    prods <- production(model[[1]])
    total_prod <- sum(prods)
    if (flows != "full") {
      ## the normalisation is only used for the full flows (a warning is
      ## issued when it is given)
      normalisation <- "none"
    }
    for (k in seq_along(model)) {
      the_flow <- individual_flow_matrix(model[[k]], flows, main_tolerance,
        presence_threshold = presence_threshold
      )
      if (normalisation == "full") {
        the_flow <- the_flow / total_prod
      } else if (normalisation == "origin") {
        the_flow <- sweep(the_flow, 1, prods, "/")
      }
      sim_data$flow[(pos + 1):(pos + nrow(indexes))] <- as.vector(the_flow)
      pos <- pos + nrow(indexes)
    }
    if (with_variables) {
      sim_data <- add_flow_variables(sim_data, location_variables(model))
    }
    sim_data
  } else {
    variables <- requested_variables(
      destination_variables(model), with_variables
    )
    if (flows == "destination") {
      sim_data <- grid_destination_flow(model)
    } else {
      sim_data <- grid_attractiveness(model)
    }
    colnames(sim_data) <- as.character(seq_len(ncol(sim_data)))
    ## the values are in a column named after the quantity, "destination"
    ## for the incoming flows
    sim_data_long <- stats::reshape(as.data.frame(sim_data),
      direction = "long",
      varying = list(colnames(sim_data)),
      times = colnames(sim_data),
      timevar = "destination_idx",
      v.names = flows,
      idvar = "configuration"
    )
    rownames(sim_data_long) <- NULL
    attr(sim_data_long, "reshapeLong") <- NULL
    sim_data_long$destination_idx <- as.integer(sim_data_long$destination_idx)
    if (with_names) {
      sim_data_long$name <- location_labels(
        destination_names(model), ncol(sim_data)
      )[sim_data_long$destination_idx]
    }
    add_location_variables(
      sim_data_long, variables, sim_data_long$destination_idx, "destination"
    )
  }
}
