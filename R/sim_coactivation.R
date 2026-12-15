#' Co-activation of the destinations of a collection of spatial interaction
#' models
#'
#' The function measures how the activity of the destinations of the models of
#' a collection (see [sim_active()]) varies jointly: whether two destinations
#' tend to be active in the same models, or in alternation. This reveals
#' competitions between centres that the share of the models in which each
#' destination is active (see [grid_sim_active()]) cannot show: for instance,
#' a central destination that is active alone in some models and a pair of
#' destinations that are active together in the other ones.
#'
#' Two measures are available:
#'
#' - `"correlation"` (default): the correlation over the models of the
#'   activity indicators of the destinations (1 when the destination is
#'   active, 0 otherwise), also known as the phi coefficient. It is close to
#'   -1 for destinations active in alternation (one or the other), close to 1
#'   for destinations active in the same models, and close to 0 when the
#'   activity of a destination says nothing about the activity of the other.
#' - `"conditional"`: the share of the models in which the destination of the
#'   column is active, among the models in which the destination of the row
#'   is active. This measure is not symmetric: it shows the nesting of the
#'   centres. A value of 1 means that the destination of the column is
#'   always active when the destination of the row is (for instance when a
#'   small centre exists only with a larger one), and a value of 0 that the
#'   two destinations are never active together.
#'
#' Both measures are only defined for the destinations whose activity varies
#' in the collection. A destination active in almost all the models (or in
#' almost none) gives measures based on very few models: the function keeps
#' only the destinations that are active in at least `min_variation` of the
#' models and inactive in at least `min_variation` of the models (and that are
#' active in some models and inactive in others, even when `min_variation` is
#' 0).
#'
#' The activity of the destinations is only defined for models computed by
#' [blvim()] (or [grid_blvim()]): the function aborts otherwise.
#'
#' @param sim a collection of spatial interaction models computed by
#'   [blvim()], an object of class `sim_list`
#' @param measure the co-activation measure, `"correlation"` (default) or
#'   `"conditional"`, see details
#' @param min_variation the smallest share of the models in which a kept
#'   destination is active, and in which it is inactive, a number in
#'   \eqn{[0, 0.5]} (0.05 by default), see details
#' @param ... additional parameters for the [sim_active()] function (e.g.
#'   `active_tolerance`)
#'
#' @returns a square numeric matrix with one row and one column per kept
#'   destination, in the order of the destinations, whose row and column
#'   names are the names of the destinations (their indexes when the
#'   destinations have no names). Its diagonal is 1. The `activity` attribute
#'   gives the share of the models in which each destination (kept or not) is
#'   active, as a named numeric vector.
#' @seealso [grid_sim_active()], [sim_active()], the `"coactivation"`
#'   representation of [autoplot.sim_list()] and [grid_var_autoplot()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   bipartite = FALSE
#' )
#' destination_names(all_flows) <- french_cities$name[1:15]
#' ## share of the models in which each destination is active
#' attr(grid_sim_coactivation(all_flows), "activity")
#' ## correlations of the activity of the destinations that vary enough
#' round(grid_sim_coactivation(all_flows), 2)
#' ## share of the models in which the destination of the column is active,
#' ## among those in which the destination of the row is active
#' round(grid_sim_coactivation(all_flows, measure = "conditional"), 2)
grid_sim_coactivation <- function(sim,
                                  measure = c("correlation", "conditional"),
                                  min_variation = 0.05, ...) {
  if (!inherits(sim, "sim_list")) {
    cli::cli_abort("{.arg sim} must be a {.cls sim_list}")
  }
  measure <- rlang::arg_match(measure)
  check_min_variation(min_variation)
  active <- coactivation_active(sim, ...)
  kept <- coactivation_kept(active, min_variation)
  values <- coactivation_values(active[, kept, drop = FALSE], measure)
  labels <- location_labels(destination_names(sim), ncol(active))
  dimnames(values) <- list(labels[kept], labels[kept])
  attr(values, "activity") <- stats::setNames(colMeans(active), labels)
  values
}

#' Activity matrix of a collection for the co-activation
#'
#' @param sim_list a collection of spatial interaction models
#' @param ... additional parameters for [sim_active()]
#' @param flows the name of the representation, for the error message
#'   (`NULL` for `grid_sim_coactivation()`)
#' @param call caller environment for proper error reporting
#' @returns the logical matrix of the activity of the destinations, one row
#'   per model (see [grid_sim_active()])
#' @noRd
coactivation_active <- function(sim_list, ..., flows = NULL,
                                call = rlang::caller_env()) {
  active <- grid_sim_active(sim_list, ...)
  if (anyNA(active)) {
    what <- if (is.null(flows)) {
      "The co-activation"
    } else {
      "{.code flows = \"{flows}\"}"
    }
    cli::cli_abort(
      c(paste(what, "needs models computed by {.fn blvim}"),
        "x" = "The activity of the destinations is not defined for some
models."
      ),
      call = call
    )
  }
  active
}

#' Destinations whose activity varies enough
#'
#' @param active the logical matrix of the activity of the destinations, one
#'   row per model
#' @param min_variation the smallest share of the models in which a kept
#'   destination is active, and in which it is inactive
#' @returns a logical vector, `TRUE` for the kept destinations: active in
#'   some models and inactive in others, in at least `min_variation` of the
#'   models in both cases
#' @noRd
coactivation_kept <- function(active, min_variation) {
  share <- colMeans(active)
  variation <- pmin(share, 1 - share)
  variation > 0 & variation >= min_variation
}

#' Co-activation measure of destinations whose activity varies
#'
#' @param active the logical matrix of the activity of the destinations, one
#'   row per model, restricted to destinations that are active in some models
#'   and inactive in others
#' @param measure `"correlation"` or `"conditional"`
#' @returns a square matrix with one row and one column per destination: the
#'   correlations of the activity indicators, or the share of the models in
#'   which the destination of the column is active among those in which the
#'   destination of the row is active
#' @noRd
coactivation_values <- function(active, measure) {
  indicators <- active + 0
  if (ncol(indicators) == 0) {
    return(matrix(numeric(), 0, 0))
  }
  if (measure == "correlation") {
    values <- stats::cor(indicators)
  } else {
    values <- crossprod(indicators) / colSums(indicators)
  }
  dimnames(values) <- NULL
  values
}

#' Normalised gap between the conditional and the global activity
#'
#' Compares the share of the models in which a destination `j` is active
#' among those in which a destination `i` is active, `P(j | i)`, with the
#' share of all the models in which `j` is active, `P(j)`: the gap
#' `P(j | i) - P(j)` is divided by `1 - P(j)` when it is positive and by
#' `P(j)` otherwise, giving a value between -1 (`j` is never active when `i`
#' is) and 1 (`j` is always active when `i` is), 0 when the activity of `i`
#' does not change the share of `j`.
#'
#' @param conditional the matrix of the conditional shares `P(j | i)`
#' @param share the shares `P(j)` of the destinations of the columns, in
#'   \eqn{(0, 1)}
#' @returns the matrix of the normalised gaps
#' @noRd
conditional_contrast <- function(conditional, share) {
  gap <- sweep(conditional, 2, share)
  scale <- matrix(share, nrow(gap), ncol(gap), byrow = TRUE)
  scale[gap > 0] <- 1 - scale[gap > 0]
  gap / scale
}

#' Data of the co-activation heatmap of a collection
#'
#' @param sim_list a collection of spatial interaction models computed by
#'   [blvim()]
#' @param measure `"correlation"` or `"conditional"`
#' @param min_variation the threshold of the kept destinations, see
#'   `coactivation_kept()`
#' @param call caller environment for proper error reporting
#' @returns a data frame with one row per pair of destinations (the row
#'   destination varying first) and the columns `row_idx` and `column_idx`
#'   (the indexes of the destinations), `coactivation` (the value of the
#'   measure, `NA` on the diagonal and when one of the destinations is not
#'   kept), `fill` (the represented colour value: the correlation, or the
#'   normalised gap of the conditional share, see `conditional_contrast()`),
#'   `activity` (the share of the models in which the row destination is
#'   active) and `kept` (`TRUE` when the row destination is kept)
#' @noRd
coactivation_sim_data <- function(sim_list, measure, min_variation,
                                  call = rlang::caller_env()) {
  active <- coactivation_active(sim_list, flows = "coactivation", call = call)
  share <- colMeans(active)
  kept <- coactivation_kept(active, min_variation)
  n <- ncol(active)
  values <- matrix(NA_real_, n, n)
  fill <- values
  if (any(kept)) {
    kept_values <- coactivation_values(active[, kept, drop = FALSE], measure)
    values[kept, kept] <- kept_values
    fill[kept, kept] <- if (measure == "correlation") {
      kept_values
    } else {
      conditional_contrast(kept_values, share[kept])
    }
  }
  diag(values) <- NA
  diag(fill) <- NA
  data.frame(
    row_idx = as.vector(row(values)),
    column_idx = as.vector(col(values)),
    coactivation = as.vector(values),
    fill = as.vector(fill),
    activity = share[as.vector(row(values))],
    kept = kept[as.vector(row(values))]
  )
}

#' Order of the destinations of the co-activation heatmap
#'
#' The kept destinations are ordered by an average linkage hierarchical
#' clustering of their dissimilarities `1 - correlation`, computed on the
#' whole collection, so that the groups of destinations active together are
#' contiguous. The dissimilarities are rounded to 12 decimals: destinations
#' active in exactly the same models, frequent in a grid, have a zero
#' dissimilarity up to rounding errors, which would otherwise decide their
#' order and make it depend on the platform; their exact ties are broken in
#' the same way everywhere. The destinations that are only kept in some
#' groups of [grid_var_autoplot()] follow, in their order.
#'
#' @param sim_list the whole collection of spatial interaction models
#' @param shown the indexes of the represented destinations
#' @param min_variation the threshold of the kept destinations
#' @returns the indexes of `shown`, in the order of the heatmap
#' @noRd
coactivation_order <- function(sim_list, shown, min_variation) {
  active <- grid_sim_active(sim_list)
  kept <- which(coactivation_kept(active, min_variation))
  kept <- kept[kept %in% shown]
  if (length(kept) > 2) {
    correlation <- coactivation_values(active[, kept, drop = FALSE],
      "correlation"
    )
    clusters <- stats::hclust(stats::as.dist(round(1 - correlation, 12)),
      method = "average"
    )
    kept <- kept[clusters$order]
  }
  c(kept, sort(setdiff(shown, kept)))
}

#' Share of activity of a hidden destination, as a percentage
#'
#' Whole percentages are written without decimal, the others with one
#' decimal, so that a share does not seem to reach the threshold of the
#' kept destinations by rounding (a share of 1.6% written 2% with a
#' threshold of 2%). The shares that one decimal would write as 0.0 or
#' 100.0 are written "<0.1" and ">99.9".
#'
#' @param share shares of activity, in \eqn{[0, 1]}
#' @returns a character vector of percentages, without the percent sign
#' @noRd
format_activity_share <- function(share) {
  percent <- 100 * share
  whole <- abs(percent - round(percent)) < 1e-9
  text <- sprintf("%.1f", percent)
  text[whole] <- sprintf("%.0f", round(percent[whole]))
  text[!whole & percent < 0.05] <- "<0.1"
  text[!whole & percent >= 99.95] <- ">99.9"
  text
}

#' Caption of the co-activation heatmap
#'
#' Names the destinations that are not represented, at most 10 of them,
#' with their share of models in which they are active for a single
#' collection (see `format_activity_share()`).
#'
#' @param labels the labels of all the destinations
#' @param hidden the indexes of the destinations not represented
#' @param share the share of the models in which each destination is active
#'   (`NULL` for the groups of [grid_var_autoplot()])
#' @param min_variation the threshold of the kept destinations
#' @returns a string, `NULL` when all the destinations are represented
#' @noRd
coactivation_caption <- function(labels, hidden, share, min_variation) {
  if (length(hidden) == 0) {
    return(NULL)
  }
  names <- labels[hidden]
  if (!is.null(share)) {
    names <- sprintf("%s (%s%%)", names, format_activity_share(share[hidden]))
  }
  if (length(names) > 10) {
    names <- c(names[1:10], sprintf("and %d others", length(names) - 10))
  }
  header <- if (min_variation > 0) {
    sprintf(
      "Not shown, active or inactive in less than %s%% of the models: ",
      format(100 * min_variation)
    )
  } else {
    "Not shown, active in all the models or in none: "
  }
  paste(strwrap(paste0(header, paste(names, collapse = ", ")), width = 90),
    collapse = "\n"
  )
}

#' Co-activation heatmap of a collection
#'
#' Draws the co-activation measure of each pair of represented destinations
#' as a tile whose colour goes from red (-1) to blue (1) through a light grey
#' (0), with its value as text (white on the darkest tiles), and the share
#' of the models in which each destination is active on the diagonal (in
#' bold). Without values (`values` `FALSE`, or `NULL` with more than
#' `max_values` represented destinations), the tiles have no border, and the
#' axes are not labelled when `with_names` is `FALSE`. The represented
#' destinations are those kept in the collection (or in at least one group of
#' [grid_var_autoplot()]), ordered by `coactivation_order()`; the pairs of a
#' group in which a destination is not kept are drawn in grey without value.
#'
#' @param sim_list the whole collection of spatial interaction models
#' @param sim_data the data of the heatmap, see `coactivation_sim_data()`
#'   (and the facet column)
#' @param with_names if `TRUE`, the destinations are labelled by their
#'   names, otherwise by their indexes
#' @param measure `"correlation"` or `"conditional"`
#' @param min_variation the threshold of the kept destinations
#' @param facet_var name of the facet column of `sim_data`, `NULL` without
#'   facets
#' @param values whether to write the values in the tiles, `NULL` to write
#'   them when at most `max_values` destinations are represented
#' @param max_values the largest number of represented destinations whose
#'   values are written when `values` is `NULL`
#' @param call caller environment for proper error reporting
#' @returns a ggplot object
#' @noRd
coactivation_heatmap <- function(sim_list, sim_data, with_names, measure,
                                 min_variation, facet_var = NULL,
                                 values = NULL, max_values = 20,
                                 call = rlang::caller_env()) {
  n <- ncol(costs(sim_list))
  shown <- sort(unique(sim_data$row_idx[sim_data$kept]))
  if (length(shown) == 0) {
    cli::cli_abort(
      c("No destination has an activity that varies enough to measure its
co-activation",
        "i" = "Use a smaller {.arg coactivation_min_variation}."
      ),
      call = call
    )
  }
  order <- coactivation_order(sim_list, shown, min_variation)
  if (is.null(values)) {
    values <- length(shown) <= max_values
  }
  labels <- if (with_names) {
    location_labels(destination_names(sim_list), n)
  } else {
    as.character(seq_len(n))
  }
  sim_data <- sim_data[
    sim_data$row_idx %in% shown & sim_data$column_idx %in% shown, ,
    drop = FALSE
  ]
  diagonal <- sim_data$row_idx == sim_data$column_idx
  ## no negative zero in the labels
  value_label <- if (measure == "correlation") {
    sprintf("%.2f", round(sim_data$coactivation, 2) + 0)
  } else {
    sprintf("%.0f", round(100 * sim_data$coactivation))
  }
  sim_data$label <- ifelse(diagonal,
    sprintf("%.0f%%", 100 * sim_data$activity),
    ifelse(is.na(sim_data$coactivation), "", value_label)
  )
  sim_data$diagonal <- diagonal
  ## white values on the darkest tiles
  sim_data$.text_colour <- ifelse(
    !is.na(sim_data$fill) & abs(sim_data$fill) > 0.6, "white", "black"
  )
  sim_data$column <- factor(sim_data$column_idx, levels = order)
  sim_data$row <- factor(sim_data$row_idx, levels = rev(order))
  if (is.null(facet_var)) {
    share <- colMeans(grid_sim_active(sim_list))
  } else {
    share <- NULL
  }
  caption <- coactivation_caption(labels, setdiff(seq_len(n), shown), share,
    min_variation
  )
  fill_scale <- if (measure == "correlation") {
    ggplot2::scale_fill_gradient2("correlation",
      low = "#b2182b", mid = "#f7f7f7", high = "#2166ac",
      limits = c(-1, 1), na.value = "grey90"
    )
  } else {
    ggplot2::scale_fill_gradient2("conditional\nactivity",
      low = "#b2182b", mid = "#f7f7f7", high = "#2166ac",
      limits = c(-1, 1), na.value = "grey90",
      breaks = c(-1, 0, 1), labels = c("never", "as usual", "always")
    )
  }
  axis_titles <- if (measure == "correlation") {
    c("destination", "destination")
  } else {
    c("active destination", "given that this destination is active")
  }
  x_labels <- labels[order]
  pre <- ggplot2::ggplot(
    sim_data,
    ggplot2::aes(
      x = .data[["column"]], y = .data[["row"]], fill = .data[["fill"]]
    )
  )
  if (values) {
    pre <- pre +
      ggplot2::geom_tile(colour = "white") +
      ggplot2::geom_text(
        ggplot2::aes(
          label = .data[["label"]],
          colour = .data[[".text_colour"]],
          fontface = ifelse(.data[["diagonal"]], "bold", "plain")
        ),
        size = 2.5
      ) +
      ggplot2::scale_colour_identity()
  } else {
    pre <- pre + ggplot2::geom_tile()
  }
  pre <- pre +
    fill_scale +
    ggplot2::scale_x_discrete(axis_titles[1],
      labels = stats::setNames(x_labels, order), drop = FALSE
    ) +
    ggplot2::scale_y_discrete(axis_titles[2],
      labels = stats::setNames(x_labels, order), drop = FALSE
    ) +
    ggplot2::coord_fixed() +
    ggplot2::labs(caption = caption)
  if (values || with_names) {
    pre + rotate_x_names(x_labels)
  } else {
    ## the indexes of many destinations cannot be read
    pre + ggplot2::theme(
      axis.text = ggplot2::element_blank(),
      axis.ticks = ggplot2::element_blank()
    )
  }
}
