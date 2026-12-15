#' Rescaled attractivenesses of a final configuration
#'
#' Computes the rescaled attractivenesses
#' U_j = kappa_j Z_j / sum_k kappa_k Z_k of a final configuration.
#'
#' @param Z a numeric vector of attractivenesses, one per destination
#' @param kappa the conversion factors of the destinations, a numeric vector
#'   with one value per destination (or a single value)
#' @returns a numeric vector of rescaled attractivenesses, one per destination,
#'   which sum to one
#' @noRd
rescaled_attractiveness <- function(Z, kappa) {
  U <- kappa * Z
  U / sum(U)
}

#' Default tolerance for the identification of the final configurations
#'
#' Default tolerance for the identification of the final configurations of the
#' runs of `blvim()`, as a function of the convergence precision.
#'
#' @param precision the convergence precision of the algorithm (the
#'   `precision` parameter of `blvim()`)
#' @returns the tolerance, `sqrt(precision)`
#' @noRd
default_configuration_tolerance <- function(precision) {
  sqrt(precision)
}

#' Group the final configurations of the runs of `blvim()`
#'
#' Groups the final configurations of the runs of `blvim()` (one row of `U` per
#' run). Two final configurations are identical when they have the same active
#' destinations (U_j > `active_tolerance`) and their U differ by at most
#' `configuration_tolerance` (max norm). The runs are processed by decreasing
#' potential and compared to the best run of each configuration found so far,
#' so that the configurations are numbered by decreasing best potential. As
#' only runs with the same active destinations can share a configuration, the
#' runs are first grouped by active destinations, and a run is only compared
#' to the configurations of its group, in their order (a run whose activity
#' is undefined, with a missing value of U, shares no configuration): the
#' local search of the greedy search records thousands of runs per model,
#' with hundreds of configurations.
#'
#' @param U a numeric matrix of the rescaled attractivenesses of the final
#'   configurations (see `rescaled_attractiveness()`), with one row per run
#'   and one column per destination
#' @param potential a numeric vector of the final potentials of the runs
#' @param active_tolerance a destination is active in a final configuration
#'   when its rescaled attractiveness is larger than `active_tolerance`
#' @param configuration_tolerance largest difference (max norm) between the
#'   rescaled attractivenesses of two identical final configurations (defaults
#'   to the tolerance for the default precision `1e-6` of `blvim()`)
#' @returns a data frame with one row per run, in the order of the rows of `U`,
#'   and two integer columns: `n_active`, the number of active destinations of
#'   the run, and `configuration`, the number of its final configuration
#' @noRd
run_configurations <- function(U, potential, active_tolerance,
                               configuration_tolerance =
                                 default_configuration_tolerance(1e-6)) {
  active <- active_destinations(U, active_tolerance)
  ## the active destinations of each run, as a key
  keys <- vapply(seq_len(nrow(active)), function(k) {
    if (anyNA(active[k, ])) {
      NA_character_
    } else {
      paste(which(active[k, ]), collapse = " ")
    }
  }, "")
  group <- match(keys, unique(keys))
  ## the best run of each configuration of each group, by configuration
  representatives <- vector(mode = "list", length = max(c(0L, group)))
  configuration <- rep(NA_integer_, nrow(U))
  n_configurations <- 0L
  for (k in order(potential, decreasing = TRUE)) {
    if (!is.na(keys[k])) {
      for (best in representatives[[group[k]]]) {
        if (isTRUE(max(abs(U[k, ] - U[best, ])) <= configuration_tolerance)) {
          configuration[k] <- configuration[best]
          break
        }
      }
    }
    if (is.na(configuration[k])) {
      n_configurations <- n_configurations + 1L
      configuration[k] <- n_configurations
      if (!is.na(keys[k])) {
        representatives[[group[k]]] <- c(representatives[[group[k]]], k)
      }
    }
  }
  data.frame(
    n_active = as.integer(rowSums(active)),
    configuration = configuration
  )
}

#' Best run of each final configuration
#'
#' Finds the index of the best run (largest potential) of each final
#' configuration, in the order of the configurations.
#'
#' @param logs a data frame with one row per run and (at least) the columns
#'   `configuration` and `potential`, such as the `blvim_logs` data frame
#'   produced by `sim_logs()`
#' @returns an integer vector of row indices of `logs`, one per final
#'   configuration, by increasing configuration number
#' @noRd
best_configuration_runs <- function(logs) {
  best <- order(logs$configuration, -logs$potential)
  best[!duplicated(logs$configuration[best])]
}

#' Best runs by potential
#'
#' Orders runs (or final configurations) by decreasing potential, keeps those
#' that lose at most a given potential relative to the best one, and then the
#' first ones.
#'
#' @param potential a numeric vector of potentials, one per run or
#'   configuration
#' @param top `NULL` or a positive integer: the number of best elements to
#'   keep
#' @param max_loss `NULL` or a non-negative number: largest loss relative to
#'   the best potential \eqn{P^*}, per unit of production, \eqn{(P^* - P) /
#'   \sum_i X_i}, when `production` is given, relative otherwise,
#'   \eqn{(P^* - P) / |P^*|} (absolute loss \eqn{P^* - P} when \eqn{P^*} is
#'   zero)
#' @param production `NULL` for the relative loss, or the total production
#'   \eqn{\sum_i X_i} of the model for the loss per unit of production
#' @returns an integer vector of indices of `potential`, by decreasing
#'   potential, ties in their original order
#' @noRd
select_best_runs <- function(potential, top = NULL, max_loss = NULL,
                             production = NULL) {
  selected <- order(-potential)
  if (!is.null(max_loss)) {
    best <- max(potential, na.rm = TRUE)
    loss <- best - potential[selected]
    scale <- if (is.null(production)) abs(best) else production
    if (scale != 0) {
      loss <- loss / scale
    }
    selected <- selected[!is.na(loss) & loss <= max_loss]
  }
  if (!is.null(top)) {
    selected <- utils::head(selected, top)
  }
  selected
}

#' Runs selected by sim_runs()
#'
#' Computes the indices of the runs returned by `sim_runs()`: all the runs or
#' the best run of each final configuration, optionally restricted to the
#' best ones by potential (see `select_best_runs()`).
#'
#' @param logs a `blvim_logs` data frame produced by `sim_logs()`, with the
#'   total production of the model in its `production` attribute
#' @param unique whether to keep one run per final configuration
#' @param loss_type `"production"` for the loss per unit of production,
#'   `"relative"` for the relative loss (see `select_best_runs()`)
#' @inheritParams select_best_runs
#' @returns an integer vector of row indices of `logs`
#' @noRd
selected_runs <- function(logs, unique, top = NULL, max_loss = NULL,
                          loss_type = "production") {
  index <- if (unique) best_configuration_runs(logs) else seq_len(nrow(logs))
  if (!is.null(top) || !is.null(max_loss)) {
    production <- NULL
    if (loss_type == "production") {
      production <- attr(logs, "production", exact = TRUE)
      stopifnot(!is.null(production))
    }
    index <- index[select_best_runs(
      logs$potential[index], top, max_loss, production
    )]
  }
  index
}

#' Check the top argument of sim_runs()
#'
#' @param top the value to check
#' @param call the environment of the call, for the error message
#' @returns `NULL`, invisibly; called for its side effect (an error when `top`
#'   is neither `NULL` nor a positive integer)
#' @noRd
check_top <- function(top, call = rlang::caller_env()) {
  valid <- is.null(top) ||
    (rlang::is_scalar_integerish(top, finite = TRUE) && top >= 1)
  if (!valid) {
    cli::cli_abort("{.arg top} must be {.code NULL} or a positive integer",
      call = call
    )
  }
  invisible(NULL)
}

#' Check the max_loss argument of sim_runs() and sim_configurations()
#'
#' @param max_loss the value to check
#' @param call the environment of the call, for the error message
#' @returns `NULL`, invisibly; called for its side effect (an error when
#'   `max_loss` is neither `NULL` nor a non-negative number)
#' @noRd
check_max_loss <- function(max_loss, call = rlang::caller_env()) {
  valid <- is.null(max_loss) ||
    (is.numeric(max_loss) && length(max_loss) == 1L &&
      is.finite(max_loss) && max_loss >= 0)
  if (!valid) {
    cli::cli_abort(
      "{.arg max_loss} must be {.code NULL} or a non-negative number",
      call = call
    )
  }
  invisible(NULL)
}

#' Create a blvim_logs object
#'
#' @param logs a data frame with the columns produced by `sim_logs()`
#' @param production `NULL` or the total production of the model, kept in the
#'   `production` attribute (used by `summary.blvim_logs()`)
#' @returns the data frame, with class `blvim_logs`
#' @noRd
new_blvim_logs <- function(logs, production = NULL) {
  class(logs) <- c("blvim_logs", setdiff(class(logs), "blvim_logs"))
  attr(logs, "production") <- production
  logs
}

#' Check the columns of the logs of the runs
#'
#' Aborts when `object` lacks one of the columns of the logs used by
#' `summary.blvim_logs()` and `autoplot.blvim_logs()`.
#'
#' @param object a data frame, normally of class `blvim_logs`
#' @returns `NULL`, invisibly; called for its side effect of aborting when a
#'   column is missing
#' @noRd
check_blvim_logs <- function(object) {
  needed <- c(
    "run", "potential", "iterations", "converged", "status", "gap",
    "evaluations", "n_active", "configuration"
  )
  missing_columns <- setdiff(needed, names(object))
  if (length(missing_columns) > 0) {
    cli::cli_abort(c(
      "{.arg object} must contain the columns produced by {.fn sim_logs}",
      "x" = "Missing column{?s}: {.field {missing_columns}}"
    ))
  }
}

#' Status of each run of `blvim()`
#'
#' Determines the status of each run: the status reported by the algorithm
#' when available (logs created before version 0.2 may lack it), the
#' convergence otherwise.
#'
#' @param logs a data frame of class `blvim_logs` produced by `sim_logs()`,
#'   with the columns `converged` and `status`
#' @returns a character vector with one value per run: the `status` of the run
#'   when it is not missing, `"converged"` or `"not converged"` otherwise
#' @noRd
run_status <- function(logs) {
  status <- ifelse(logs$converged, "converged", "not converged")
  with_status <- !is.na(logs$status)
  status[with_status] <- logs$status[with_status]
  status
}

#' Minimum, median and maximum of a vector
#'
#' @param x a numeric vector, possibly with missing values (ignored)
#' @returns a named numeric vector with components `min`, `median` and `max`,
#'   or `NULL` when `x` has no non-missing value
#' @noRd
range_summary <- function(x) {
  x <- x[!is.na(x)]
  if (length(x) == 0) {
    NULL
  } else {
    c(min = min(x), median = stats::median(x), max = max(x))
  }
}

#' Summary of the runs of a multiple start blvim
#'
#' Summarises the runs of [blvim()] described by [sim_logs()]: convergence of
#' the runs, cost of the runs, and distinct final configurations reached by
#' the runs.
#'
#' The final configurations are identified as explained in [sim_logs()]. The
#' number of runs that reach the configuration of the selected run (the best
#' one) measures the reliability of the multiple starts. When this
#' configuration is reached by a single run, a better one might have been
#' missed and more starting points are advisable.
#'
#' @param object a data frame of class `blvim_logs` produced by [sim_logs()]
#' @param ... additional parameters (not used currently)
#'
#' @returns an object of class `summary_blvim_logs` and `list` with the
#'   following elements:
#'
#'   - `n_runs`: number of runs;
#'   - `n_converged`: number of runs that converged;
#'   - `status`: number of runs for each status reported by the algorithm;
#'   - `iterations`, `evaluations`: minimum, median and maximum number of
#'     iterations and of evaluations of the runs (`evaluations` is `NULL` for
#'     algorithms that do not report it);
#'   - `max_gap`: largest final duality gap of the converged runs (`NA` when
#'     not reported);
#'   - `configurations`: a data frame with one row per final configuration,
#'     by decreasing potential, with columns `configuration`, `potential` (best
#'     potential of its runs), `loss` (potential lost relative to the best
#'     one per unit of production, see [sim_configurations()], when the
#'     logs give the total production, as those of [sim_logs()] do),
#'     `n_active`, `runs` (number of runs reaching it), `share` (proportion of
#'     the runs) and `converged` (number of converged runs reaching it);
#'   - `selected_converged`: whether the selected run converged.
#' @seealso [sim_logs()], [blvim()], [autoplot.blvim_logs()],
#'   [sim_configurations()] to compare the configurations with the best one
#' @export
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000
#' production <- rep(1, 15)
#' set.seed(1)
#' starts <- blvim_initialise(n = 20)
#' model <- blvim(distances, production, 1.5, 1 / 50, starts,
#'   bipartite = FALSE
#' )
#' summary(sim_logs(model))
summary.blvim_logs <- function(object, ...) {
  check_blvim_logs(object)
  runs <- split(seq_len(nrow(object)), object$configuration)
  ids <- as.integer(names(runs))
  configurations <- data.frame(
    configuration = ids,
    potential = vapply(runs, function(k) max(object$potential[k]), numeric(1)),
    n_active = vapply(runs, function(k) object$n_active[k[1]], integer(1)),
    runs = lengths(runs, use.names = FALSE),
    share = lengths(runs, use.names = FALSE) / nrow(object),
    converged = vapply(runs, function(k) sum(object$converged[k]), integer(1))
  )
  configurations <- configurations[order(ids), ]
  rownames(configurations) <- NULL
  production <- attr(object, "production")
  if (!is.null(production)) {
    loss <- (max(configurations$potential) - configurations$potential) /
      production
    configurations <- cbind(
      configurations[c("configuration", "potential")],
      loss = loss,
      configurations[setdiff(
        names(configurations),
        c("configuration", "potential")
      )]
    )
  }
  status <- object$status[!is.na(object$status)]
  if (length(status) > 0) {
    status <- table(status)
  } else {
    status <- NULL
  }
  gaps <- object$gap[object$converged & !is.na(object$gap)]
  if ("selected" %in% names(object)) {
    selected <- object$selected
  } else {
    selected <- seq_len(nrow(object)) == which.max(object$potential)
  }
  structure(
    list(
      n_runs = nrow(object),
      n_converged = sum(object$converged),
      status = status,
      iterations = range_summary(object$iterations),
      evaluations = range_summary(object$evaluations),
      max_gap = if (length(gaps) > 0) max(gaps) else NA_real_,
      configurations = configurations,
      selected_converged = all(object$converged[selected])
    ),
    class = c("summary_blvim_logs", "list")
  )
}

#' Print a range summary as a cli list item
#'
#' @param label the label of the item
#' @param values a range summary computed by `range_summary()`, or `NULL`
#'   (nothing is printed)
#' @returns `NULL`, invisibly; called for its side effect of printing the
#'   item
#' @noRd
cli_range <- function(label, values) {
  if (!is.null(values)) {
    values <- signif(values, 4)
    cli::cli_li(
      "{label}: median {.val {values[['median']]}},
range [{.val {values[['min']]}}, {.val {values[['max']]}}]."
    )
  }
}

#' @export
format.summary_blvim_logs <- function(x, ...) {
  configurations <- x$configurations
  best <- configurations[1, ]
  potential <- signif(best$potential, 7)
  if (nrow(configurations) > 1) {
    second <- signif(configurations$potential[2], 7)
    difference <- signif(best$potential - configurations$potential[2], 4)
  }
  cli::cli_format_method({
    cli::cli_h2("Summary of {.val {x$n_runs}} run{?s} of blvim")
    cli::cli_ul()
    cli::cli_li(
      "{.val {x$n_converged}} of {.val {x$n_runs}} run{?s} converged."
    )
    if (!is.null(x$status)) {
      status <- paste0(names(x$status), " (", as.vector(x$status), ")")
      cli::cli_li("Status: {status}.")
    }
    cli_range("Iterations", x$iterations)
    cli_range("Evaluations", x$evaluations)
    if (!is.na(x$max_gap)) {
      cli::cli_li(
        "Largest duality gap of the converged runs:
{.val {signif(x$max_gap, 4)}}."
      )
    }
    cli::cli_end()
    cli::cli_h3("Final configurations")
    cli::cli_text(
      "{.val {nrow(configurations)}} distinct configuration{?s}. The best one
(potential {.val {potential}}, {.val {best$n_active}} active
destination{?s}) was reached by {.val {best$runs}} of {.val {x$n_runs}}
run{?s}."
    )
    if (nrow(configurations) > 1) {
      cli::cli_text(
        "The second best potential is {.val {second}} (difference
{.val {difference}})."
      )
      shown <- utils::head(configurations, 5)
      shown$share <- signif(shown$share, 3)
      cli::cli_verbatim(utils::capture.output(
        print(shown, row.names = FALSE, digits = 6)
      ))
      if (nrow(configurations) > 5) {
        cli::cli_text("... and {.val {nrow(configurations) - 5}} more.")
      }
    }
    if (x$n_runs > 1 && best$runs == 1) {
      cli::cli_alert_warning(
        "The best configuration was reached by a single run: more starting
points might find a better one."
      )
    }
    if (!x$selected_converged) {
      cli::cli_alert_warning("The selected run did not converge.")
    }
  })
}

#' @export
#' @param x an object of class `summary_blvim_logs` produced by
#'   [summary.blvim_logs()]
#' @rdname summary.blvim_logs
print.summary_blvim_logs <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}

#' Plot the runs of a multiple start blvim
#'
#' Displays the runs of [blvim()] described by [sim_logs()].
#'
#' With `type = "staircase"` (default), the final potentials of the runs are
#' shown by decreasing value as a function of their rank. Each plateau
#' corresponds to a final configuration, and its width to the number of runs
#' that reach it.
#'
#' With `type = "scatter"`, the final potential of each run is shown as a
#' function of its number of evaluations (of the potential for the gradient
#' and sequential quadratic programming algorithms, of the flows for the
#' Newton method, `"linear"` and `"quadratic"`).
#'
#' In both cases, the colour gives the status of the run (see [sim_logs()]).
#'
#' @param object a data frame of class `blvim_logs` produced by [sim_logs()]
#' @param type the type of graphical representation, `"staircase"` or
#'   `"scatter"`
#' @param ... not used, must be empty (an error is raised otherwise, e.g.
#'   for a misspelled argument name)
#' @returns a ggplot object
#' @seealso [sim_logs()], [summary.blvim_logs()], and
#'   `vignette("graphics")` for an overview of the graphical
#'   representations of the package
#' @exportS3Method ggplot2::autoplot
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' distances <- french_cities_distances[1:15, 1:15] / 1000
#' production <- rep(1, 15)
#' set.seed(1)
#' starts <- blvim_initialise(n = 20)
#' model <- blvim(distances, production, 1.5, 1 / 50, starts,
#'   bipartite = FALSE
#' )
#' ggplot2::autoplot(sim_logs(model))
#' ggplot2::autoplot(sim_logs(model), "scatter")
autoplot.blvim_logs <- function(object, type = c("staircase", "scatter"),
                                ...) {
  rlang::check_dots_empty()
  check_blvim_logs(object)
  type <- rlang::arg_match(type)
  runs <- data.frame(
    potential = object$potential,
    status = run_status(object)
  )
  if (type == "staircase") {
    runs$rank <- rank(-runs$potential, ties.method = "first")
    runs <- runs[order(runs$rank), ]
    ggplot2::ggplot(runs, ggplot2::aes(.data$rank, .data$potential)) +
      ggplot2::geom_step(colour = "grey") +
      ggplot2::geom_point(ggplot2::aes(colour = .data$status)) +
      ggplot2::labs(x = "rank of the run", y = "final potential", colour = NULL)
  } else {
    if (all(is.na(object$evaluations))) {
      runs$cost <- object$iterations
      cost_label <- "iterations"
    } else {
      runs$cost <- object$evaluations
      cost_label <- "evaluations"
    }
    ggplot2::ggplot(runs, ggplot2::aes(.data$cost, .data$potential)) +
      ggplot2::geom_point(ggplot2::aes(colour = .data$status)) +
      ggplot2::labs(x = cost_label, y = "final potential", colour = NULL)
  }
}
