#' Validate inputs of interaction models
#'
#' This function validates its inputs and abort in case of problems.
#'
#' @param costs a cost matrix of size (n,p)
#' @param X a vector of production constraints of size n
#' @param alpha a positive return to scale parameter
#' @param beta a positive inverse cost scale parameter
#' @param Z a vector of destination attractivenesses of size p
#' @param call caller environment for proper error reporting
#'
#' @noRd
#' @returns nothing
check_configuration <- function(costs, X, alpha, beta, Z, kappa, bipartite,
                                call = rlang::caller_env()) {
  if (is.matrix(Z)) {
    len_Z <- ncol(Z)
  } else {
    len_Z <- length(Z)
  }
  ## basic check for bipartite
  if (!bipartite && length(X) != len_Z) {
    cli::cli_abort(
      c("If {.arg bipartite} is {.val FALSE}, origin and location data must be equal.",
        "x" = "the model has {.val {length(X)}} origin locations and {.val {len_Z}} destination locations"
      ),
      call = call
    )
  }
  if (!is.matrix(costs)) {
    cli::cli_abort("{.arg costs} must be a matrix",
      call = call
    )
  }
  if (nrow(costs) != length(X)) {
    cli::cli_abort(
      c("{.arg costs} must have {.val {length(X)}} rows",
        "x" = "{.arg costs} has {.val {nrow(costs)}} rows"
      ),
      call = call
    )
  }
  if (ncol(costs) != len_Z) {
    cli::cli_abort(
      c("{.arg costs} must have {.val {len_Z}} columns",
        "x" = "{.arg costs} has {.val {ncol(costs)}} columns"
      ),
      call = call
    )
  }
  if (!is.numeric(costs) || anyNA(costs) || any(costs == -Inf)) {
    cli::cli_abort(
      paste(
        "{.arg costs} must contain numbers or {.code Inf},",
        "without missing values"
      ),
      call = call
    )
  }
  unreachable <- which(rowSums(is.finite(costs)) == 0)
  if (length(unreachable) > 0) {
    cli::cli_abort(
      c("Each origin must reach at least one destination",
        "x" = paste(
          "all the costs of {cli::qty(length(unreachable))}origin{?s}",
          "{.val {unreachable}} are infinite"
        )
      ),
      call = call
    )
  }
  if (!is.numeric(alpha) || length(alpha) != 1 || is.na(alpha) || !is.finite(alpha) || alpha <= 0) {
    cli::cli_abort(
      c("{.arg alpha} must be a finite positive number",
        "x" = "{.arg alpha} is {.val {head(alpha)}}"
      ),
      call = call
    )
  }
  if (!is.numeric(beta) || length(beta) != 1 || is.na(beta) || !is.finite(beta) || beta <= 0) {
    cli::cli_abort(
      c("{.arg beta} must be a finite positive number",
        "x" = "{.arg beta} is {.val {head(beta)}}"
      ),
      call = call
    )
  }
  if (!is.numeric(kappa) || anyNA(kappa) || any(!is.finite(kappa)) || any(kappa <= 0)) {
    cli::cli_abort(
      c("{.arg kappa} must be a vector of finite positive numbers",
        "x" = "{.arg kappa} is {.val {head(kappa)}}"
      ),
      call = call
    )
  }
  if (!is.numeric(X) || anyNA(X) || any(!is.finite(X)) || any(X <= 0)) {
    cli::cli_abort(
      c("{.arg X} must be a vector of finite positive numbers",
        "x" = "{.arg X} is {.val {head(X)}}"
      ),
      call = call
    )
  }
}

#' Validate quantile specification
#'
#' The function verifies that qmin and qmax are numerical values such that
#' 0<=qmin<qmax<=1. It aborts in case of problem.
#'
#' @param qmin low quantile
#' @param qmax high quantile
#' @param call caller environment for proper error reporting
#'
#' @returns nothing
#' @noRd
check_quantiles <- function(qmin, qmax, call = rlang::caller_env()) {
  if (!is.numeric(qmin) || length(qmin) != 1 || qmin < 0 || qmin > 1) {
    cli::cli_abort(
      c("{.arg qmin} must be a number between 0 and 1",
        "x" = "{.arg qmin} is {.val {qmin}}"
      ),
      call = call
    )
  }
  if (!is.numeric(qmax) || length(qmax) != 1 || qmax < 0 || qmax > 1) {
    cli::cli_abort(
      c("{.arg qmax} must be a number between 0 and 1",
        "x" = "{.arg qmax} is {.val {qmax}}"
      ),
      call = call
    )
  }
  if (qmin > qmax) {
    cli::cli_abort(
      c("{.arg qmin} cannot be larger than or equal to {.arg qmax}",
        "x" = "{.arg qmin} = {.val {qmin}} > {.val {qmax}} = {.arg qmax}"
      ),
      call = call
    )
  }
}

check_dots_named <- function(dot_list, call = rlang::caller_env()) {
  if (length(dot_list) > 0) {
    dot_list_names <- names(dot_list)
    if (is.null(dot_list_names)) {
      cli::cli_abort(
        "arguments in ... must be named",
        call = call
      )
    }
    if (any(dot_list_names == "")) {
      cli::cli_abort(
        "all arguments in ... must be named",
        call = call
      )
    }
  }
}

#' Validate the preconditioner of the gradient algorithms
#'
#' The preconditioner of the gradient algorithms must have one value per
#' destination (`"automatic"` uses the gradient ascent for alpha >= 1). The
#' function aborts when `algorithm` is `"automatic"`, `"gradient"` or
#' `"gradient_z"` and the preconditioner of `control` is not `NULL` and does
#' not have one value per column of `costs`.
#'
#' @param algorithm the name of the algorithm (the `algorithm` parameter of
#'   `blvim()` or `grid_blvim()`)
#' @param control a list of options of the gradient algorithms, as produced by
#'   `blvim_gradient_control()`, whose `preconditioner` element is `NULL` or a
#'   numeric vector
#' @param costs a cost matrix with one column per destination
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes
#' @noRd
check_preconditioner <- function(algorithm, control, costs,
                                 call = rlang::caller_env()) {
  if (algorithm %in% c("automatic", "gradient", "gradient_z") &&
    !is.null(control$preconditioner) &&
    length(control$preconditioner) != ncol(costs)) {
    cli::cli_abort(
      c("The {.arg preconditioner} must have one value per destination location",
        "x" = "{.arg preconditioner} has {.val {length(control$preconditioner)}} values for {.val {ncol(costs)}} destinations"
      ),
      call = call
    )
  }
}

#' Validate values of the destinations
#'
#' The function verifies that `value` is a numeric vector of finite values with
#' one value per destination of `sim`. It aborts in case of problem.
#'
#' @param sim a spatial interaction model object (an object of class `sim`)
#' @param value the values to validate
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes
#' @noRd
check_destination_value <- function(sim, value, call = rlang::caller_env()) {
  n_dest <- length(attractiveness(sim))
  if (!is.numeric(value) || length(value) != n_dest) {
    cli::cli_abort(
      c("{.arg value} must be a numeric vector with one value per destination
({.val {n_dest}})",
        "x" = "{.arg value} is {.obj_type_friendly {value}} of length
{.val {length(value)}}"
      ),
      call = call
    )
  }
  if (!all(is.finite(value))) {
    cli::cli_abort("{.arg value} must not contain missing or infinite values",
      call = call
    )
  }
}

#' Validate the transformation of the scale of the individual flows
#'
#' `flow_transform` must name a transformation or be a transformation object of
#' the scales package: the function aborts otherwise. It is only used by the
#' representations of the individual flows (`"full"` and `"nodal"`): a warning
#' is issued when it is given (`with_flow_transform`) for another
#' representation.
#'
#' @param flow_transform the name of a transformation (a string) or a
#'   transformation object (of class `transform` or `trans`)
#' @param with_flow_transform `TRUE` when `flow_transform` was given (not
#'   missing) in the call of the calling function
#' @param flows the type of representation of the flows (the `flows` parameter
#'   of `autoplot.sim()` or `grid_autoplot()`)
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes without a warning
#' @noRd
check_flow_transform <- function(flow_transform, with_flow_transform, flows,
                                 call = rlang::caller_env()) {
  is_transform <- inherits(flow_transform, c("transform", "trans"))
  if (!rlang::is_string(flow_transform) && !is_transform) {
    cli::cli_abort(
      c("{.arg flow_transform} must be the name of a transformation or a
transformation object",
        "x" = "{.arg flow_transform} is {.obj_type_friendly {flow_transform}}"
      ),
      call = call
    )
  }
  if (with_flow_transform && !flows %in% c("full", "nodal")) {
    cli::cli_warn(
      "{.arg flow_transform} is not used when {.arg flows} is {.val {flows}}",
      call = call
    )
  }
}

#' Validate the range of the widths of the lines of the individual flows
#'
#' `flow_linewidth` must be `NULL` or the range of the widths of the lines that
#' represent the individual flows (two finite non negative values in
#' increasing order, equal values being accepted): the function aborts
#' otherwise. It is only used by the position-based representations of the
#' individual flows: a warning is issued when it is given
#' (`with_flow_linewidth`, a non `NULL` value) for another representation.
#'
#' @param flow_linewidth `NULL` or a numeric vector of length two, the widths
#'   of the lines of the smallest and of the largest flows
#' @param with_flow_linewidth `TRUE` when `flow_linewidth` was given, i.e. is
#'   not `NULL`
#' @param flows the type of representation of the flows (the `flows` parameter
#'   of `autoplot.sim()` or `grid_autoplot()`): the individual flows are
#'   represented by `"full"` and `"nodal"`
#' @param with_positions whether the representation is based on the positions
#'   of the locations (the `with_positions` parameter of the calling function)
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes without a warning
#' @noRd
check_flow_linewidth <- function(flow_linewidth, with_flow_linewidth, flows,
                                 with_positions, call = rlang::caller_env()) {
  if (!is.null(flow_linewidth) &&
    (!is.numeric(flow_linewidth) || length(flow_linewidth) != 2 ||
      !all(is.finite(flow_linewidth)) || any(flow_linewidth < 0) ||
      flow_linewidth[1] > flow_linewidth[2])) {
    cli::cli_abort(
      c("{.arg flow_linewidth} must be {.code NULL} or two non negative values
in increasing order",
        "x" = "{.arg flow_linewidth} is {.obj_type_friendly {flow_linewidth}}"
      ),
      call = call
    )
  }
  if (with_flow_linewidth &&
    (!with_positions || !flows %in% c("full", "nodal"))) {
    cli::cli_warn(
      "{.arg flow_linewidth} is only used for the {.val full} and {.val nodal}
flows with {.code with_positions = TRUE}",
      call = call
    )
  }
}

check_autoplot_params <- function(sim,
                                  with_names, with_positions,
                                  show_destination,
                                  show_attractiveness,
                                  show_production,
                                  cut_off,
                                  adjust_limits, with_labels,
                                  call = rlang::caller_env()) {
  if (!rlang::is_logical(with_names)) {
    cli::cli_abort(
      c("{.arg with_names} must be a logical value",
        "x" = "{.arg with_names} is {.val {with_names}}"
      ),
      call = call
    )
  }
  if (!rlang::is_logical(with_positions)) {
    cli::cli_abort(
      c("{.arg with_positions} must be a logical value",
        "x" = "{.arg with_positions} is {.val {with_positions}}"
      ),
      call = call
    )
  }
  if (!rlang::is_logical(show_destination)) {
    cli::cli_abort(
      c("{.arg show_destination} must be a logical value",
        "x" = "{.arg show_destination} is {.val {show_destination}}"
      ),
      call = call
    )
  }
  if (!rlang::is_logical(show_attractiveness)) {
    cli::cli_abort(
      c("{.arg show_attractiveness} must be a logical value",
        "x" = "{.arg show_attractiveness} is {.val {show_attractiveness}}"
      ),
      call = call
    )
  }
  if (!rlang::is_logical(show_production)) {
    cli::cli_abort(
      c("{.arg show_production} must be a logical value",
        "x" = "{.arg show_production} is {.val {show_production}}"
      ),
      call = call
    )
  }
  if (show_destination && show_attractiveness) {
    cli::cli_abort("only one of {.arg show_destination} and
{.arg show_attractiveness} can be {.val TRUE}",
      call = call
    )
  }
  if (show_production && !sim_is_bipartite(sim)) {
    if (show_destination) {
      cli::cli_abort("only one of {.arg show_production} and
{.arg show_destination} can be {.val TRUE} if the model is not bipartite",
        call = call
      )
    }
    if (show_attractiveness) {
      cli::cli_abort("only one of {.arg show_production} and
{.arg show_attractiveness} can be {.val TRUE} if the model is not bipartite",
        call = call
      )
    }
  }
  if (!is.numeric(cut_off) || cut_off < 0) {
    cli::cli_abort(
      c("{.arg cut_off} must be non negative number",
        "x" = "{.arg cut_off} is {.val {cut_off}}"
      ),
      call = call
    )
  }
  if (!rlang::is_logical(adjust_limits)) {
    cli::cli_abort(
      c("{.arg adjust_limits} must be a logical value",
        "x" = "{.arg adjust_limits} is {.val {adjust_limits}}"
      ),
      call = call
    )
  }
  if (!rlang::is_logical(with_labels)) {
    cli::cli_abort(
      c("{.arg with_labels} must be a logical value",
        "x" = "{.arg with_labels} is {.val {with_labels}}"
      ),
      call = call
    )
  }
}
