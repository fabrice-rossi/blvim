#' Compute the "median" of a collection of spatial interaction models
#'
#' This function computes all pairwise distances between spatial interaction
#' models (SIMs) of its `x` parameter, using [sim_distance()] with the specified
#' distance parameters. Then it returns the "median" of the collection, defined
#' as the SIM that is on average the closest to all the other SIMs (also known
#' as the medoid). Ties are broken using the order of the SIMs in the
#' collection.
#'
#' As distance calculation can be slow in a large collection of SIMs, the
#' distance object can be returned as a `distances` attribute of the median SIM
#' by setting the `return_distances` parameter to `TRUE`. In addition, the
#' returned SIM always has two attributes:
#' -  `index` gives the index of the median in the original `sim_list`
#' -  `distortion` gives the mean of the distances from the median SIM to all
#' the SIMs of the collection (including the median itself, at distance 0)
#'
#' @param x a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @param na.rm not used
#' @param return_distances should the distances computed to find the median be
#'   returned as a `distances` attribute of the resulting object? (defaults to
#'   `FALSE`)
#' @param ... additional parameters (not used currently)
#'
#' @inheritParams sim_distance
#' @returns a spatial interaction model, an object of class `sim` with
#'   additional attributes
#' @seealso [sim_distance()], [summary.sim_list()], [quantile.sim_list()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.1),
#'   seq(1, 3, by = 0.5) / 400,
#'   attractiveness,
#'   bipartite = FALSE,
#'   epsilon = 0.1, iter_max = 1000
#' )
#' all_flows_median <- median(all_flows)
#' attr(all_flows_median, "index")
#' attr(all_flows_median, "distortion")
#' median(all_flows, flows = "destination")
#' median(all_flows, flows = "attractiveness")
median.sim_list <- function(x,
                            na.rm = FALSE, ## nolintr
                            flows = c("full", "destination", "attractiveness"),
                            method = c("euclidean"),
                            return_distances = FALSE,
                            ...) {
  check_not_empty(x)
  if (length(x) > 1) {
    xd <- sim_distance(x, flows, method)
    xdm <- as.matrix(xd)
    sum_of_dist <- colSums(xdm)
    best_index <- which.min(sum_of_dist)
    pre <- x[[best_index]]
    attr(pre, "index") <- as.integer(best_index)
    attr(pre, "distortion") <- as.numeric(sum_of_dist[best_index]) / length(x)
  } else {
    pre <- x[[1]]
    xd <- stats::as.dist(0)
    attr(pre, "index") <- 1L
    attr(pre, "distortion") <- 0
  }
  if (return_distances) {
    attr(pre, "distances") <- xd
  }
  pre
}

#' Quantiles of a numeric vector within groups
#'
#' Computes the quantiles of type 7 of [stats::quantile()] (its default) of
#' the values of each group with a single sort of the values, giving the same
#' results as calling [stats::quantile()] on each group.
#'
#' @param x numeric vector of values (without missing values).
#' @param group integer vector of the same length as `x`: the index of the
#'   group of each value, from 1 to `n_groups`.
#' @param n_groups number of groups.
#' @param probs numeric vector of probabilities.
#' @returns a matrix with one row per group and one column per probability
#'   (rows of empty groups are `NA`).
#' @noRd
grouped_quantiles <- function(x, group, n_groups, probs) {
  x <- x[order(group, x)]
  sizes <- tabulate(group, n_groups)
  starts <- cumsum(c(0L, sizes[-n_groups]))
  res <- matrix(NA_real_, nrow = n_groups, ncol = length(probs))
  non_empty <- sizes > 0
  sizes <- sizes[non_empty]
  starts <- starts[non_empty]
  for (k in seq_along(probs)) {
    ## same computation as quantile.default(type = 7), with its default fuzz
    index <- 1 + (sizes - 1) * probs[k]
    lo <- floor(index * (1 + 4 * .Machine$double.eps))
    hi <- ceiling(index)
    qs <- x[starts + lo]
    upper <- x[starts + hi]
    interpolated <- index > lo & upper != qs
    h <- (index - lo)[interpolated]
    qs[interpolated] <- (1 - h) * qs[interpolated] + h * upper[interpolated]
    res[non_empty, k] <- qs
  }
  res
}

#' Quantiles of the flows of a collection of models
#'
#' @param sim_data data frame of the flows of a collection of models, as
#'   given by [fortify.sim_list()].
#' @param flows `"full"`, `"destination"` or `"attractiveness"`, as in
#'   [fortify.sim_list()].
#' @param probs numeric vector of probabilities.
#' @returns a data frame with the location indexes (`origin_idx` and
#'   `destination_idx` for `"full"`, `destination_idx` otherwise) and one
#'   column per probability, named as in [stats::quantile()].
#' @noRd
quantile_sim_data <- function(sim_data, flows, probs) {
  prob_names <- paste0(format(100 * probs, trim = TRUE), "%")
  destinations <- sort(unique(sim_data$destination_idx))
  destination_group <- match(sim_data$destination_idx, destinations)
  if (flows == "full") {
    origins <- sort(unique(sim_data$origin_idx))
    res <- expand.grid(origin_idx = origins, destination_idx = destinations)
    group <- match(sim_data$origin_idx, origins) +
      length(origins) * (destination_group - 1L)
    values <- sim_data$flow
  } else {
    res <- data.frame(destination_idx = as.integer(destinations))
    group <- destination_group
    values <- sim_data[[flows]]
  }
  quantiles <- grouped_quantiles(values, group, nrow(res), probs)
  nb_col <- ncol(res)
  ## by position: the names of the probabilities may be duplicated
  for (k in seq_along(probs)) {
    res[[nb_col + k]] <- quantiles[, k]
  }
  names(res) <- c(names(res)[seq_len(nb_col)], prob_names)
  res
}

#' Compute quantiles of the flows in a collection of spatial interaction models
#'
#' The function computes the specified quantiles for individual or aggregated
#' flows in a collection of spatial interaction models.
#'
#' The exact behaviour depends on the value of `flows`. In all cases, the
#' function returns a data frame. The data frame has one column per quantile,
#' named after the quantile using a percentage-based name, as in the default
#' [stats::quantile()]. For a graphical representation of those quantiles, see
#' [autoplot.sim_list()].
#'
#' -  if `flows="full"`: this is the default case in which the function
#' computes for each pair of origin \eqn{o} and destination \eqn{d} locations
#' the quantiles of the distribution of the flow from \eqn{o} to \eqn{d} in the
#' collection of models (the flows may be normalised before quantile
#' calculations, depending on the value of `normalisation`). In addition to the
#' quantiles, the data frame has two columns:
#'    - `origin_idx`: identifies the origin location by its index from 1 to the number
#' of origin locations;
#'    - `destination_idx`: identifies the destination location by its index from 1
#' to the number of destination locations.
#' -  if `flows="destination"`, the function computes quantiles for each
#' destination location \eqn{d} of the distribution of its incoming flow
#' ([destination_flow()]) in the collection of models. In addition to the
#' quantiles, the data frame has one column `destination_idx` that identifies
#' the destination location by its index from 1 to the number of destination
#' locations.
#' - if `flows="attractiveness"`, the function computes quantiles for each
#' destination location \eqn{d} of the distribution of its attractiveness
#' ([attractiveness()]) in the collection of models. In addition to the
#' quantiles, the data frame has one column `destination_idx` that identifies
#' the destination location by its index from 1 to the number of destination
#' locations.
#'
#' @param x a collection of spatial interaction models, a `sim_list`
#' @param flows `"full"` (default), `"destination"` or `"attractiveness"`, see
#'   details.
#' @param probs numeric vector of probabilities with values in \eqn{[0,1]}.
#' @param normalisation when `flows="full"`, the flows are either used as is,
#'   without normalisation (`normalisation="none"`, default case), or
#'   normalised prior to the calculation of the quantiles, either to sum to one
#'   for each origin location (`normalisation="origin"`) or to sum to one globally
#'   (`normalisation="full"`). This is useful for [autoplot.sim_list()].
#' @param ... additional parameters, not used currently
#' @returns a data frame, see details
#' @seealso [fortify.sim_list()], [autoplot.sim_list()], [median.sim_list()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(distances, production, seq(1.05, 1.45, by = 0.1),
#'   seq(1, 3, by = 0.5) / 400,
#'   attractiveness,
#'   bipartite = FALSE,
#'   epsilon = 0.1, iter_max = 1000
#' )
#' head(quantile(all_flows))
#' head(quantile(all_flows, flows = "destination"))
#' head(quantile(all_flows,
#'   flows = "attractiveness",
#'   probs = c(0.1, 0.3, 0.6, 0.9)
#' ))
quantile.sim_list <- function(x,
                              flows = c(
                                "full", "destination",
                                "attractiveness"
                              ),
                              probs = seq(0, 1, 0.25),
                              normalisation = c("none", "origin", "full"),
                              ...) {
  check_not_empty(x)
  flows <- rlang::arg_match(flows)
  with_normalisation <- !missing(normalisation)
  normalisation <- rlang::arg_match(normalisation)
  if (flows != "full") {
    if (with_normalisation) {
      cli::cli_warn(
        c("{.arg normalisation} is not used when {.arg flows}
is not {.str full}",
          "!" = "{.arg flows} is {.val {flows}} and
{.arg normalisation} is {.val {normalisation}}"
        )
      )
    }
    sim_data <- fortify.sim_list(x,
      data = NULL, flows = flows,
    )
  } else {
    sim_data <- fortify.sim_list(x,
      data = NULL, flows = flows,
      normalisation = normalisation
    )
  }
  quantile_sim_data(sim_data, flows, probs)
}
