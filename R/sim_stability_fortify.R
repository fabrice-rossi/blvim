#' Validate the parameters of the plots of a stability analysis
#'
#' Validates the parameters of the fortify and autoplot methods of
#' `sim_stability` objects. The function aborts when `with_positions` is
#' `TRUE` for the spectrum and, for an eigenvector, when the equilibrium has
#' no eigenvector, when `which` is not an integer between 1 and the number of
#' eigenvectors, or when `with_positions` is `TRUE` and the positions of the
#' destinations are missing. It warns when `with_names` is `TRUE` for the
#' spectrum.
#'
#' @param object the stability analysis of an equilibrium, an object of class
#'   `sim_stability`
#' @param type `"spectrum"` or `"eigenvector"` (already matched)
#' @param which the rank of the eigenvector, used when `type` is
#'   `"eigenvector"`
#' @param with_names whether the names of the destinations are requested
#' @param with_positions whether the representation is based on the positions
#'   of the destinations
#' @param cut_off cut-off limit, not used (it is validated by
#'   `check_autoplot_params()`)
#' @param call caller environment for proper error reporting
#' @returns nothing useful (an invisible value) when the parameters are valid
#' @noRd
check_stability_plot_params <- function(object, type, which, with_names,
                                        with_positions, cut_off,
                                        call = rlang::caller_env()) {
  if (type == "spectrum") {
    if (with_positions) {
      cli::cli_abort(
        c("{.arg with_positions} cannot be {.val {TRUE}} when
{.arg type} is {.str spectrum}",
          "i" = "Use {.code type = \"eigenvector\"} to display an
eigenvector on a map."
        ),
        call = call
      )
    }
    warn_unused_args(
      c(with_names = with_names), FALSE,
      "when {.arg type} is {.val eigenvector}",
      call = call
    )
  } else {
    n_vectors <- length(object$eigenvalues)
    if (n_vectors == 0) {
      cli::cli_abort(
        c("The equilibrium has no eigenvector to display",
          "i" = "Eigenvectors are only defined with at least two active
destinations."
        ),
        call = call
      )
    }
    if (!rlang::is_scalar_integerish(which) || which < 1 || which > n_vectors) {
      cli::cli_abort(
        c("{.arg which} must be an integer between 1 and {.val {n_vectors}}",
          "x" = "{.arg which} is {.val {which}}"
        ),
        call = call
      )
    }
    if (with_positions && is.null(object$positions)) {
      cli::cli_abort("Missing destination location positions", call = call)
    }
  }
}

#' Absolute values relative to the largest one
#'
#' @param values a numeric vector
#' @returns the absolute values of `values` divided by their maximum (the
#'   absolute values themselves when they are all zero), the values compared
#'   to the relative `cut_off` of the eigenvectors and of the derivatives
#' @noRd
relative_magnitude <- function(values) {
  max_value <- max(abs(values))
  if (max_value > 0) abs(values) / max_value else abs(values)
}

#' Data of the plots of the stability of an equilibrium
#'
#' Computes the data frame of [fortify.sim_stability()] (see its
#' documentation for the columns) without validating the parameters: the
#' rates of the linear dynamics in decreasing order (`type = "spectrum"`) or
#' the components of the eigenvector of rank `which`, with the format of
#' `destination_values_df()`.
#'
#' @param object the stability analysis, a `sim_stability` object
#' @param type,which,with_names,with_positions,cut_off,with_variables as in
#'   [fortify.sim_stability()]
#' @returns a data frame
#' @noRd
fortify_stability_internal <- function(object, type, which, with_names,
                                       with_positions, cut_off,
                                       with_variables = FALSE) {
  if (type == "spectrum") {
    kinds <- c("eigenvalue", "transverse rate")
    rates <- data.frame(
      rate = c(object$eigenvalues, object$transverse),
      kind = factor(
        rep(kinds, c(length(object$eigenvalues), length(object$transverse))),
        levels = kinds
      )
    )
    rates <- rates[order(rates$rate, decreasing = TRUE), ]
    rownames(rates) <- NULL
    data.frame(rank = seq_len(nrow(rates)), rates)
  } else {
    values <- object$eigenvectors[, which]
    destination_values_df(values, "component", with_names, with_positions,
      positions = object$positions, cut_off = cut_off,
      cut_values = relative_magnitude(values),
      variables = requested_variables(object$variables, with_variables)
    )
  }
}

#' Turn the stability analysis of an equilibrium into a data frame
#'
#' This function extracts from the stability analysis of an equilibrium
#' computed by [sim_stability()] data frames that can be used to produce
#' graphical representations. [autoplot.sim_stability()] leverages this
#' function to produce its graphical representations.
#'
#' With `type = "spectrum"` (default value), the data frame has one row per
#' rate of the linear dynamics around the equilibrium, in decreasing order, and
#' three columns:
#'   - `rank`: the rank of the rate, from 1 for the largest one (the stability
#'   margin)
#'   - `rate`: the value of the rate
#'   - `kind`: a factor identifying eigenvalues (`"eigenvalue"`, for the
#'   active destinations) and transverse rates (`"transverse rate"`, for the
#'   inactive destinations)
#'
#' With `type = "eigenvector"`, the data frame contains the components of the
#' eigenvector of rank `which` (the slowest direction of return to the
#' equilibrium for `which = 1`), with one row per destination, in the same
#' format as for [fortify.sim()] with `flows = "attractiveness"`: the
#' components are in the `component` column, after `destination_idx` (the
#' index of the destination) and before `name` (if `with_names` is `TRUE`),
#' the coordinates of the destinations coming first when `with_positions` is
#' `TRUE`. When
#' `with_positions` is `TRUE`, the destinations whose component is smaller than
#' `cut_off` times the largest component in absolute value are excluded: as
#' the scale of an eigenvector is arbitrary, `cut_off` is relative, as for
#' [fortify.sim_sensitivity()]. When `with_variables` is `TRUE`,
#' the variables of the destinations (see [destination_variables()]) are added
#' as the last columns, prefixed by `destination_`, as in [fortify.sim()].
#'
#' @param model the stability analysis of an equilibrium, an object of class
#'   `sim_stability` produced by [sim_stability()]
#' @param data not used
#' @param type `"spectrum"` (default) or `"eigenvector"`, see details
#' @param which the rank of the eigenvector extracted when
#'   `type = "eigenvector"` (default: 1, the slowest direction)
#' @param with_names specifies whether the extracted data frame includes
#'   destination names when `type = "eigenvector"` (`FALSE` by default)
#' @param with_positions specifies whether the extracted data frame is based on
#'   destination positions when `type = "eigenvector"` (`FALSE` by default)
#' @param cut_off relative cut-off limit for inclusion of a destination in the
#'   position-based data frame (default: 0.01), see details. The default value
#'   removes the negligible components.
#' @param with_variables specifies whether the extracted data frame includes
#'   the variables of the destinations when `type = "eigenvector"` (`FALSE` by
#'   default)
#' @param ... not used, must be empty (an error is raised otherwise, e.g.
#'   for a misspelled argument name)
#'
#' @exportS3Method ggplot2::fortify
#' @seealso [sim_stability()], [autoplot.sim_stability()],
#'   [fortify.sim_sensitivity()], and
#'   `vignette("graphics")` for an overview of the graphical
#'   representations of the package and of the data behind them
#' @returns a data frame, see details
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' locations <- list(names = french_cities$name[1:15], positions = positions)
#' model <- blvim(distances, rep(1, 15), 1.5, 1 / 50, rep(1, 15),
#'   origin_data = locations, destination_data = locations,
#'   bipartite = FALSE
#' )
#' stability <- sim_stability(model)
#' ggplot2::fortify(stability)
#' ggplot2::fortify(stability, type = "eigenvector", with_names = TRUE)
#' ggplot2::fortify(stability, type = "eigenvector", with_positions = TRUE)
fortify.sim_stability <- function(model, data,
                                  type = c("spectrum", "eigenvector"),
                                  which = 1,
                                  with_names = FALSE,
                                  with_positions = FALSE,
                                  cut_off = 0.01,
                                  with_variables = FALSE,
                                  ...) {
  rlang::check_dots_empty()
  with_cut_off <- !missing(cut_off)
  check_autoplot_params(
    NULL, with_names, with_positions, FALSE, FALSE, FALSE,
    cut_off, FALSE, FALSE
  )
  type <- rlang::arg_match(type)
  check_with_variables(with_variables)
  check_stability_plot_params(
    model, type, which, with_names, with_positions,
    cut_off
  )
  warn_unused_args(
    c(with_variables = with_variables), type == "eigenvector",
    "when {.arg type} is {.val eigenvector}"
  )
  if (type == "eigenvector") {
    warn_unused_map_args(c(cut_off = with_cut_off), with_names, with_positions)
  }
  fortify_stability_internal(
    model, type, which, with_names, with_positions,
    cut_off, with_variables
  )
}

#' Check that the derivatives of a sensitivity are available
#'
#' The derivatives of [sim_sensitivity()] are `NA` when the Jacobian of the
#' residual map is singular: the function then aborts.
#'
#' @param object the sensitivity, a `sim_sensitivity` object
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the derivatives are available
#' @noRd
check_sensitivity <- function(object, call = rlang::caller_env()) {
  if (anyNA(object)) {
    cli::cli_abort(
      c("The derivatives of the attractivenesses are not available",
        "i" = "The Jacobian of the residual map is singular."
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Match the parameters selected for a sensitivity
#'
#' Returns the parameters selected by the user, in the order of the columns
#' of the `sim_sensitivity` object (`"alpha"` then the cost parameter, see
#' [sim_sensitivity()]), without duplicates. The function aborts when a value
#' is not a column of the object.
#'
#' @param parameter `NULL` (all the parameters) or a character vector of the
#'   parameters selected by the user, among the columns of `object`
#' @param object the sensitivity, a `sim_sensitivity` object
#' @param call caller environment for proper error reporting
#' @returns a character vector of column names of `object`, in their order
#' @noRd
match_sensitivity_parameter <- function(parameter, object,
                                        call = rlang::caller_env()) {
  available <- colnames(object)
  if (is.null(parameter)) {
    return(available)
  }
  parameter <- rlang::arg_match(
    parameter, available,
    multiple = TRUE, error_call = call
  )
  intersect(available, parameter)
}

#' Name of the values of a sensitivity
#'
#' @param object the sensitivity, a `sim_sensitivity` object
#' @returns `"elasticity"` when the object holds elasticities (see
#'   [sim_sensitivity()]), `"derivative"` otherwise
#' @noRd
sensitivity_value_name <- function(object) {
  if (isTRUE(attr(object, "elasticity"))) "elasticity" else "derivative"
}

#' Data of the plots of the sensitivity of an equilibrium
#'
#' Computes the data frame of [fortify.sim_sensitivity()] (see its
#' documentation for the columns) without validating the parameters: the
#' derivatives with respect to each parameter of `parameters`, stacked, in
#' the format of `destination_values_df()` plus the `parameter` factor.
#'
#' @param object the sensitivity, a `sim_sensitivity` object
#' @param parameters the parameters, columns of `object` in their order (see
#'   `match_sensitivity_parameter()`)
#' @param with_names,with_positions,cut_off,with_variables as in
#'   [fortify.sim_sensitivity()]
#' @returns a data frame
#' @noRd
fortify_sensitivity_internal <- function(object, parameters, with_names,
                                         with_positions, cut_off,
                                         with_variables = FALSE) {
  derivatives <- unclass_sensitivity(object)
  variables <- requested_variables(attr(object, "variables"), with_variables)
  value_name <- sensitivity_value_name(object)
  parts <- lapply(parameters, function(parameter) {
    values <- derivatives[, parameter]
    part <- destination_values_df(values, value_name,
      with_names, with_positions,
      positions = attr(object, "positions"), cut_off = cut_off,
      cut_values = relative_magnitude(values), variables = variables
    )
    part$parameter <- factor(rep(parameter, nrow(part)), levels = parameters)
    part
  })
  result <- do.call(rbind, parts)
  rownames(result) <- NULL
  result
}

#' Turn the sensitivity of an equilibrium into a data frame
#'
#' This function extracts from the derivatives of the attractivenesses at
#' equilibrium computed by [sim_sensitivity()] a data frame that can be used to
#' produce graphical representations. [autoplot.sim_sensitivity()] leverages
#' this function to produce its graphical representations.
#'
#' The data frame is in a long format, with one row per destination and per
#' parameter selected by `parameter` (both by default). The derivatives are in
#' the `derivative` column (the `elasticity` column for the elasticities, see
#' [sim_sensitivity()]), while the `parameter` column is a factor
#' identifying the parameter (`"alpha"` or the cost parameter of the object,
#' `"beta"` by default). The other columns are
#' the ones of [fortify.sim()] with `flows = "attractiveness"`:
#' `destination_idx` (the index of the destination) and optionally `name`,
#' preceded by the coordinates of the destinations when `with_positions` is
#' `TRUE`. When `with_variables` is `TRUE`, the variables
#' of the destinations (see [destination_variables()]) are added as the last
#' columns, prefixed by `destination_`, as in [fortify.sim()].
#'
#' As the derivatives with respect to the two parameters can have very
#' different orders of magnitude, `cut_off` is relative: when `with_positions`
#' is `TRUE`, a destination is excluded for a parameter when the absolute value
#' of its derivative is smaller than `cut_off` times the largest absolute value
#' of the derivatives with respect to this parameter.
#'
#' @param model the derivatives of the attractivenesses at equilibrium, an
#'   object of class `sim_sensitivity` produced by [sim_sensitivity()]
#' @param data not used
#' @param parameter the parameters with respect to which the derivatives are
#'   extracted: `"alpha"`, the cost parameter of `model` (`"beta"`,
#'   `"cost_scale"` or `"beta/alpha"`, see [sim_sensitivity()]) or both
#'   (`NULL`, the default)
#' @param with_names specifies whether the extracted data frame includes
#'   destination names (`FALSE` by default)
#' @param with_positions specifies whether the extracted data frame is based on
#'   destination positions (`FALSE` by default)
#' @param cut_off relative cut-off limit for inclusion of a destination in the
#'   position-based data frame (default: 0.01), see details
#' @param with_variables specifies whether the extracted data frame includes
#'   the variables of the destinations (`FALSE` by default)
#' @param ... not used, must be empty (an error is raised otherwise, e.g.
#'   for a misspelled argument name)
#'
#' @exportS3Method ggplot2::fortify
#' @seealso [sim_sensitivity()], [autoplot.sim_sensitivity()],
#'   [fortify.sim_stability()], and
#'   `vignette("graphics")` for an overview of the graphical
#'   representations of the package and of the data behind them
#' @returns a data frame, see details
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
#' colnames(positions) <- c("longitude", "latitude")
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' locations <- list(names = french_cities$name[1:15], positions = positions)
#' model <- blvim(distances, rep(1, 15), 1.5, 1 / 50, rep(1, 15),
#'   origin_data = locations, destination_data = locations,
#'   bipartite = FALSE
#' )
#' sensitivity <- sim_sensitivity(model)
#' ggplot2::fortify(sensitivity, with_names = TRUE)
#' ggplot2::fortify(sensitivity, with_positions = TRUE)
#' ggplot2::fortify(sensitivity, parameter = "beta", with_positions = TRUE)
fortify.sim_sensitivity <- function(model, data,
                                    parameter = NULL,
                                    with_names = FALSE,
                                    with_positions = FALSE,
                                    cut_off = 0.01,
                                    with_variables = FALSE,
                                    ...) {
  rlang::check_dots_empty()
  with_cut_off <- !missing(cut_off)
  check_autoplot_params(
    NULL, with_names, with_positions, FALSE, FALSE, FALSE,
    cut_off, FALSE, FALSE
  )
  parameter <- match_sensitivity_parameter(parameter, model)
  check_with_variables(with_variables)
  check_sensitivity(model)
  if (with_positions && is.null(attr(model, "positions"))) {
    cli::cli_abort("Missing destination location positions")
  }
  warn_unused_map_args(c(cut_off = with_cut_off), with_names, with_positions)
  fortify_sensitivity_internal(
    model, parameter, with_names, with_positions,
    cut_off, with_variables
  )
}
