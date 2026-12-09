#' Validate the inputs of the interaction models
#'
#' Validates the model given to `static_blvim()`, `blvim()` or
#' `grid_blvim()`, before any calculation, and aborts in case of problems:
#' the costs (a numeric matrix without missing values or `-Inf`, in which
#' each origin reaches at least one destination), the productions, the return
#' to scale and inverse cost parameters (single values, or non-empty vectors
#' for `grid_blvim()`), the conversion factors, the starting points or
#' attractivenesses (see `check_attractiveness()`) and `bipartite`.
#'
#' @param costs a cost matrix of size \eqn{(n, p)}
#' @param X a vector of production constraints of size \eqn{n} (positive
#'   values)
#' @param alpha a positive return to scale parameter (a vector of such
#'   parameters for `grid_blvim()`)
#' @param beta a positive inverse cost scale parameter (a vector of such
#'   parameters for `grid_blvim()`)
#' @param Z the destination attractivenesses of `static_blvim()` (a vector of
#'   size \eqn{p}), or the starting points of `blvim()` and `grid_blvim()`:
#'   `NULL`, a vector of size \eqn{p}, a matrix with \eqn{p} columns (one
#'   starting point per row) or a generator (a function or an object created
#'   by `blvim_initialise()`, evaluated later and checked by
#'   `resolve_blvim_initialise()`)
#' @param kappa the conversion factors of the destinations: a single positive
#'   value or a vector of \eqn{p} positive values
#' @param bipartite whether the origin and destination locations are
#'   distinct; when `FALSE`, the numbers of origins and destinations must be
#'   equal
#' @param model the function whose inputs are checked: `"static"` for
#'   `static_blvim()`, `"dynamic"` for `blvim()` and `"grid"` for
#'   `grid_blvim()` (where `alpha` and `beta` are the vectors `alphas` and
#'   `betas`)
#' @param call caller environment for proper error reporting
#'
#' @returns `NULL`, invisibly; called for its side effect
#' @noRd
check_model_inputs <- function(costs, X, alpha, beta, Z, kappa, bipartite,
                               model = c("dynamic", "static", "grid"),
                               call = rlang::caller_env()) {
  model <- match.arg(model)
  check_costs_production(costs, X, call = call)
  check_flag(bipartite, call = call)
  if (!bipartite && nrow(costs) != ncol(costs)) {
    cli::cli_abort(
      c(
        paste(
          "If {.arg bipartite} is {.val FALSE}, the numbers of origins and",
          "destinations must be equal."
        ),
        "x" = paste(
          "The model has {.val {nrow(costs)}} origin locations and",
          "{.val {ncol(costs)}} destination locations."
        )
      ),
      call = call
    )
  }
  grid <- model == "grid"
  check_model_parameter(alpha, if (grid) "alphas" else "alpha", grid, call)
  check_model_parameter(beta, if (grid) "betas" else "beta", grid, call)
  check_kappa(kappa, ncol(costs), call)
  is_generator <- inherits(Z, "blvim_initialise") || is.function(Z)
  if (model == "static") {
    if (is.null(Z) || is_generator || is.matrix(Z)) {
      cli::cli_abort(
        c("{.arg Z} must be a numeric vector",
          "x" = "{.arg Z} is {.obj_type_friendly {Z}}"
        ),
        call = call
      )
    }
  }
  if (!is.null(Z) && !is_generator) {
    check_attractiveness(Z, costs, reach = model == "static", call = call)
  }
  invisible(NULL)
}

#' Validate the costs and the productions of an interaction model
#'
#' Checks that the costs are a numeric matrix without missing values or
#' `-Inf`, in which each origin reaches at least one destination (with a
#' finite cost), and that the productions are finite positive numbers, one
#' per origin. Used by `check_model_inputs()` and `calibrate_beta()`.
#'
#' @param costs a cost matrix of size \eqn{(n, p)}
#' @param X a vector of production constraints of size \eqn{n}
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly; called for its side effect
#' @noRd
check_costs_production <- function(costs, X, call = rlang::caller_env()) {
  if (!is.matrix(costs) || !is.numeric(costs)) {
    cli::cli_abort(
      c("{.arg costs} must be a numeric matrix",
        "x" = "{.arg costs} is {.obj_type_friendly {costs}}"
      ),
      call = call
    )
  }
  if (anyNA(costs) || any(costs == -Inf)) {
    cli::cli_abort(
      paste(
        "{.arg costs} must contain numbers or {.code Inf},",
        "without missing values"
      ),
      call = call
    )
  }
  if (!is.numeric(X) || length(X) == 0L || !all(is.finite(X) & X > 0)) {
    cli::cli_abort(
      c("{.arg X} must be a vector of finite positive numbers",
        "x" = if (length(X) == 0L) {
          "{.arg X} is empty"
        } else {
          "{.arg X} is {.val {head(X)}}"
        }
      ),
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
  invisible(NULL)
}

#' Validate the parameters of the calculations of the dynamic models
#'
#' Validates the parameters shared by `blvim()` and `grid_blvim()` that
#' control the calculation of the models.
#'
#' @param epsilon the update intensity of the Boltzmann-Lotka-Volterra
#'   algorithms (a positive number)
#' @param iter_max the maximum number of iterations (a positive integer)
#' @param precision the convergence tolerance (a positive number)
#' @param keep_runs whether to keep the runs (a flag)
#' @param active_tolerance the threshold on the rescaled attractivenesses of
#'   the active destinations (a positive number)
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly; called for its side effect
#' @noRd
check_run_parameters <- function(epsilon, iter_max, precision, keep_runs,
                                 active_tolerance,
                                 call = rlang::caller_env()) {
  check_positive_number(epsilon, call = call)
  check_count(iter_max, positive = TRUE, call = call)
  check_positive_number(precision, call = call)
  check_flag(keep_runs, call = call)
  check_positive_number(active_tolerance, call = call)
  invisible(NULL)
}

#' Validate the return to scale or the inverse cost parameter
#'
#' @param value the value to check
#' @param arg the name of the argument, for the error message
#' @param several whether `value` can contain several values (a non-empty
#'   vector of parameters for `grid_blvim()`); otherwise it must be a single
#'   value
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly; called for its side effect (an error when
#'   `value` does not contain finite positive numbers)
#' @noRd
check_model_parameter <- function(value, arg, several,
                                  call = rlang::caller_env()) {
  valid <- is.numeric(value) && length(value) >= 1L &&
    (several || length(value) == 1L) && all(is.finite(value) & value > 0)
  if (!valid) {
    if (several && is.numeric(value) && length(value) > 0L) {
      wrong <- value[!(is.finite(value) & value > 0)]
      bullet <- "{.arg {arg}} contains {.val {head(wrong)}}"
    } else {
      bullet <- wrong_value_bullet(value)
    }
    cli::cli_abort(
      c(
        if (several) {
          "{.arg {arg}} must be a non-empty vector of finite positive numbers"
        } else {
          "{.arg {arg}} must be a finite positive number"
        },
        "x" = bullet
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Validate the conversion factors
#'
#' @param kappa the conversion factors, as given to `blvim()` or
#'   `grid_blvim()`: a single value or one value per destination, finite and
#'   positive
#' @param p the number of destinations
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly; called for its side effect
#' @noRd
check_kappa <- function(kappa, p, call = rlang::caller_env()) {
  valid <- is.numeric(kappa) && length(kappa) > 0L &&
    all(is.finite(kappa) & kappa > 0)
  if (!valid) {
    cli::cli_abort(
      c("{.arg kappa} must be a vector of finite positive numbers",
        "x" = if (length(kappa) == 0L) {
          "{.arg kappa} is empty"
        } else {
          "{.arg kappa} is {.val {head(kappa)}}"
        }
      ),
      call = call
    )
  }
  if (!length(kappa) %in% c(1L, p)) {
    cli::cli_abort(
      c(
        paste(
          "{.arg kappa} must have a single value or one value per",
          "destination ({p})"
        ),
        "x" = "{.arg kappa} has {length(kappa)} values"
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Validate attractivenesses
#'
#' Checks attractivenesses given by the user (or generated by a starting point
#' generator): a numeric vector with one value per destination, or a numeric
#' matrix with one column per destination and one row per starting point. The
#' values must be finite and non-negative, and not all zero (in each starting
#' point). With `reach = TRUE`, each origin must also reach (with a finite
#' cost) at least one destination with a positive attractiveness, otherwise
#' its flows are not defined. This is not required from the starting points of
#' `blvim()`: the Newton method used for \eqn{\alpha<1} and the sequential
#' quadratic programming method used for \eqn{\alpha=1} do not depend on
#' them.
#'
#' @param Z the attractivenesses to check
#' @param costs the cost matrix of the model (checked)
#' @param reach whether each origin must reach a destination with a positive
#'   attractiveness
#' @param what the description of `Z` in the error messages, a cli template
#'   (capitalised at the start of the sentences)
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly; called for its side effect
#' @noRd
check_attractiveness <- function(Z, costs, reach = FALSE, what = "{.arg Z}",
                                 call = rlang::caller_env()) {
  p <- ncol(costs)
  ## what, at the start of a sentence
  what_start <- paste0(toupper(substr(what, 1L, 1L)), substring(what, 2L))
  if (!is.numeric(Z) || (is.array(Z) && length(dim(Z)) != 2L)) {
    cli::cli_abort(
      c(
        paste(
          what_start, "must be a numeric vector, a numeric matrix, a",
          "function or a {.cls blvim_initialise} object"
        ),
        "x" = paste(what_start, "is {.obj_type_friendly {Z}}")
      ),
      call = call
    )
  }
  if (is.matrix(Z)) {
    if (nrow(Z) == 0L || ncol(Z) != p) {
      cli::cli_abort(
        c(
          paste(
            what_start, "must have at least one row and one column per",
            "destination ({p})"
          ),
          "x" = paste(what_start, "has {nrow(Z)} rows and {ncol(Z)} columns")
        ),
        call = call
      )
    }
  } else if (length(Z) != p) {
    cli::cli_abort(
      c(paste(what_start, "must have one value per destination ({p})"),
        "x" = paste(what_start, "has {length(Z)} values")
      ),
      call = call
    )
  }
  wrong <- Z[!(is.finite(Z) & Z >= 0)]
  if (length(wrong) > 0L) {
    cli::cli_abort(
      c(paste(what_start, "must contain finite non-negative numbers"),
        "x" = paste(what_start, "contains {.val {head(unique(wrong))}}")
      ),
      call = call
    )
  }
  starts <- if (is.matrix(Z)) Z else matrix(Z, nrow = 1L)
  null_starts <- which(rowSums(starts > 0) == 0L)
  if (length(null_starts) > 0L) {
    cli::cli_abort(
      c(
        if (is.matrix(Z)) {
          paste(
            "Each row of", what, "(a starting point) must contain a",
            "positive value"
          )
        } else {
          paste(what_start, "must contain a positive value")
        },
        "x" = if (is.matrix(Z)) {
          paste(
            "All the values of {cli::qty(length(null_starts))}row{?s}",
            "{.val {null_starts}} are zero"
          )
        } else {
          "All its values are zero"
        }
      ),
      call = call
    )
  }
  if (!reach) {
    return(invisible(NULL))
  }
  ## origins that reach only destinations with zero attractiveness
  isolated <- which((starts > 0) %*% t(is.finite(costs)) == 0, arr.ind = TRUE)
  if (length(isolated) > 0L) {
    row <- min(isolated[, 1])
    origins <- sort(isolated[isolated[, 1] == row, 2])
    cli::cli_abort(
      c(
        paste(
          "Each origin must reach a destination with a positive",
          "attractiveness in", what
        ),
        "x" = paste(
          "{cli::qty(length(origins))}Origin{?s} {.val {head(origins)}}",
          "{cli::qty(length(origins))}reach{?es/} only destinations with",
          "zero attractiveness",
          if (is.matrix(Z)) {
            "(in row {.val {row}})"
          } else {
            ""
          }
        )
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Description of a wrong value in an error message
#'
#' Returns the cli template of the bullet that describes a wrong value in the
#' error messages of the checks: the value itself when it is a short atomic
#' vector, its type otherwise. The template refers to the variables `arg`
#' (the name of the argument) and `value` (its value), which must exist in
#' the environment where the message is interpolated.
#'
#' @param value the wrong value
#' @returns a character string, a cli template
#' @noRd
wrong_value_bullet <- function(value) {
  atomic <- is.numeric(value) || is.logical(value) || is.character(value)
  short_atomic <- atomic && length(value) >= 1L && length(value) <= 5L
  if (short_atomic) {
    "{.arg {arg}} is {.val {value}}"
  } else {
    "{.arg {arg}} is {.obj_type_friendly {value}}"
  }
}

#' Check a flag
#'
#' Checks that a value is `TRUE` or `FALSE` (see [rlang::is_bool()]).
#'
#' @param value the value to check
#' @param arg the name of the argument, for the error message
#' @param call the environment of the call, for the error message
#' @returns `NULL`, invisibly; called for its side effect (an error when the
#'   value is not a flag)
#' @noRd
check_flag <- function(value, arg = rlang::caller_arg(value),
                       call = rlang::caller_env()) {
  if (!rlang::is_bool(value)) {
    cli::cli_abort(
      c("{.arg {arg}} must be {.code TRUE} or {.code FALSE}",
        "x" = wrong_value_bullet(value)
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Check a positive number
#'
#' Checks that a value is a finite positive number (not `NULL`), for instance
#' a tolerance.
#'
#' @param value the value to check
#' @param arg the name of the argument, for the error message
#' @param call the environment of the call, for the error message
#' @param null_ok whether `NULL` is a valid value (used by
#'   `check_number_or_null()`)
#' @returns `NULL`, invisibly; called for its side effect (an error when the
#'   value is not a positive number)
#' @noRd
check_positive_number <- function(value, arg = rlang::caller_arg(value),
                                  call = rlang::caller_env(),
                                  null_ok = FALSE) {
  if (null_ok && is.null(value)) {
    return(invisible(NULL))
  }
  valid <- is.numeric(value) && length(value) == 1L && is.finite(value) &&
    value > 0
  if (!valid) {
    cli::cli_abort(
      c(
        if (null_ok) {
          "{.arg {arg}} must be {.code NULL} or a positive number"
        } else {
          "{.arg {arg}} must be a positive number"
        },
        "x" = wrong_value_bullet(value)
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Check a positive number or `NULL`
#'
#' Checks that a value is `NULL` or a finite positive number: a
#' `NULL`-tolerant wrapper of `check_positive_number()`, for instance for a
#' tolerance whose `NULL` value selects a default.
#'
#' @param value the value to check
#' @param arg the name of the argument, for the error message
#' @param call the environment of the call, for the error message
#' @returns `NULL`, invisibly; called for its side effect (an error when the
#'   value is neither `NULL` nor a positive number)
#' @noRd
check_number_or_null <- function(value, arg = rlang::caller_arg(value),
                                 call = rlang::caller_env()) {
  check_positive_number(value, arg = arg, call = call, null_ok = TRUE)
}

#' Check a fraction
#'
#' Checks that a value is a single number in the open interval \eqn{(0, 1)}.
#'
#' @param value the value to check
#' @param arg the name of the argument, for the error message
#' @param call the environment of the call, for the error message
#' @returns `NULL`, invisibly; called for its side effect (an error when the
#'   value is not in \eqn{(0, 1)})
#' @noRd
check_fraction <- function(value, arg = rlang::caller_arg(value),
                           call = rlang::caller_env()) {
  valid <- is.numeric(value) && length(value) == 1L && !is.na(value) &&
    value > 0 && value < 1
  if (!valid) {
    cli::cli_abort(
      c("{.arg {arg}} must be a number in (0, 1)",
        "x" = wrong_value_bullet(value)
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Check a count
#'
#' Checks that a value is a single non negative (or positive) whole number.
#'
#' @param value the value to check
#' @param positive whether the value must be positive (non negative
#'   otherwise)
#' @param arg the name of the argument, for the error message
#' @param call the environment of the call, for the error message
#' @returns `NULL`, invisibly; called for its side effect (an error when the
#'   value is not a count)
#' @noRd
check_count <- function(value, positive = FALSE,
                        arg = rlang::caller_arg(value),
                        call = rlang::caller_env()) {
  valid <- rlang::is_scalar_integerish(value, finite = TRUE) &&
    value >= if (positive) 1 else 0
  if (!valid) {
    cli::cli_abort(
      c(
        if (positive) {
          "{.arg {arg}} must be a positive integer"
        } else {
          "{.arg {arg}} must be a non negative integer"
        },
        "x" = wrong_value_bullet(value)
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Validate the with_variables parameter of the fortify methods
#'
#' @param with_variables the value to validate, which must be `TRUE` or
#'   `FALSE`
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when `with_variables` is valid
#' @noRd
check_with_variables <- function(with_variables, call = rlang::caller_env()) {
  if (!rlang::is_bool(with_variables)) {
    cli::cli_abort(
      c("{.arg with_variables} must be {.code TRUE} or {.code FALSE}",
        "x" = "{.arg with_variables} is {.obj_type_friendly {with_variables}}"
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Validate quantile specification
#'
#' The function verifies that qmin and qmax are numerical values such that
#' 0<=qmin<=qmax<=1 (equal quantiles are allowed). It aborts in case of
#' problem.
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
      c("{.arg qmin} cannot be larger than {.arg qmax}",
        "x" = "{.arg qmin} = {.val {qmin}} > {.val {qmax}} = {.arg qmax}"
      ),
      call = call
    )
  }
}

#' Validate the preconditioner of the gradient algorithms
#'
#' The preconditioner of the gradient algorithms must have one value per
#' destination (`"automatic"` uses the gradient ascent for alpha > 1). The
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

#' Validate values of the locations
#'
#' The function verifies that `value` is a vector with one value per location
#' (`n` values), either numeric with finite values only, or categorical (a
#' factor, a character vector or a logical vector, possibly with missing
#' values). It aborts in case of problem.
#'
#' @param value the values to validate
#' @param n the number of locations
#' @param locations `"destination"` or `"origin"`, for the error messages
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes
#' @noRd
check_location_value <- function(value, n, locations,
                                 call = rlang::caller_env()) {
  valid_type <- (is.numeric(value) && !is.object(value)) || is.factor(value) ||
    (is.character(value) && !is.object(value)) ||
    (is.logical(value) && !is.object(value))
  if (!valid_type || length(value) != n) {
    cli::cli_abort(
      c("{.arg value} must be a numeric or categorical (factor, character,
logical) vector with one value per {locations} ({.val {n}})",
        "x" = "{.arg value} is {.obj_type_friendly {value}} of length
{.val {length(value)}}"
      ),
      call = call
    )
  }
  if (is.numeric(value) && !all(is.finite(value))) {
    cli::cli_abort(
      c("{.arg value} must not contain missing or infinite values",
        "i" = "Only categorical values can be missing."
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Validate the transformation of the scale of the individual flows
#'
#' `flow_transform` must name a transformation or be a transformation object of
#' the scales package: the function aborts otherwise. It is only used by the
#' representations of the individual flows (`"full"`, `"nodal"` and `"main"`,
#' see `individual_flow_types()`): a warning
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
  warn_unused_args(
    c(flow_transform = with_flow_transform),
    flows %in% individual_flow_types(),
    "for the individual flows, when {.arg flows} is {.val full}, {.val nodal}
or {.val main}",
    call = call
  )
}

#' Condition of use of the parameters of the arrows of the flow maps
#'
#' @returns the end of the warnings about the parameters of the arrows given
#'   for a figure that is not a flow map (see `warn_unused_args()`)
#' @noRd
flow_lines_reason <- function() {
  "when the individual flows are drawn as arrows, with
{.code with_positions = TRUE}"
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
#'   represented by `"full"`, `"nodal"` and `"main"`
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
  warn_unused_args(
    c(flow_linewidth = with_flow_linewidth),
    with_positions && flows %in% individual_flow_types(),
    flow_lines_reason(),
    call = call
  )
}

#' Validate the tolerance of the main flows
#'
#' The tolerance of the main flows (`main_tolerance` of the graphical
#' functions, `tolerance` of `main_flows()`) must be a single number in
#' \eqn{[0, 1)}: the function aborts otherwise. It is only used by the
#' representations of the main flows: a warning is issued when it is given
#' (`with_value`) for another representation.
#'
#' @param value the tolerance
#' @param with_value `TRUE` when the tolerance was given (not missing) in the
#'   call of the calling function
#' @param flows the representation (the `flows` parameter of the calling
#'   function), `"main"` by default
#' @param arg the name of the parameter, for the messages
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes without a warning
#' @noRd
check_main_tolerance <- function(value, with_value = FALSE, flows = "main",
                                 arg = "main_tolerance",
                                 call = rlang::caller_env()) {
  is_number <- rlang::is_scalar_double(value) || rlang::is_scalar_integer(value)
  if (!is_number || is.na(value) || value < 0 || value >= 1) {
    problem <- if (is_number) {
      "{.arg {arg}} is {.val {value}}"
    } else {
      "{.arg {arg}} is {.obj_type_friendly {value}}"
    }
    cli::cli_abort(
      c("{.arg {arg}} must be a single number in [0, 1)",
        "x" = problem
      ),
      call = call
    )
  }
  warn_unused_args(
    rlang::set_names(with_value, arg), flows == "main",
    "when {.arg flows} is {.val main}",
    call = call
  )
}

#' Validate the threshold of the present flows
#'
#' The threshold of the present flows (`presence_threshold` of the
#' variability plots) must be a single number in \eqn{(0, 1]}: the function
#' aborts otherwise. It is only used by the representations of the present
#' flows: a warning is issued when it is given (`with_value`) for another
#' representation.
#'
#' @param value the threshold
#' @param with_value `TRUE` when the threshold was given (not missing) in the
#'   call of the calling function
#' @param flows the representation (the `flows` parameter of the calling
#'   function), `"presence"` by default
#' @param arg the name of the parameter, for the messages
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes without a warning
#' @noRd
check_presence_threshold <- function(value, with_value = FALSE,
                                     flows = "presence",
                                     arg = "presence_threshold",
                                     call = rlang::caller_env()) {
  is_number <- rlang::is_scalar_double(value) || rlang::is_scalar_integer(value)
  if (!is_number || is.na(value) || value <= 0 || value > 1) {
    problem <- if (is_number) {
      "{.arg {arg}} is {.val {value}}"
    } else {
      "{.arg {arg}} is {.obj_type_friendly {value}}"
    }
    cli::cli_abort(
      c("{.arg {arg}} must be a single number in (0, 1]",
        "x" = problem
      ),
      call = call
    )
  }
  warn_unused_args(
    rlang::set_names(with_value, arg), flows == "presence",
    "when {.arg flows} is {.val presence}",
    call = call
  )
}

#' Validate the parameters of the co-activation
#'
#' The threshold of the destinations kept by the co-activation
#' (`min_variation` of `grid_sim_coactivation()`,
#' `coactivation_min_variation` of the variability plots) must be a single
#' number in \eqn{[0, 0.5]}: the function aborts otherwise. The threshold,
#' the measure (`coactivation_measure`) and the display of the values
#' (`coactivation_values`) are only used by the co-activation heatmap: a
#' warning is issued when they are given for another representation.
#'
#' @param value the threshold
#' @param with_value `TRUE` when the threshold was given (not missing) in the
#'   call of the calling function
#' @param with_measure `TRUE` when the measure was given
#' @param with_values `TRUE` when the display of the values was given
#' @param flows the representation (the `flows` parameter of the calling
#'   function), `"coactivation"` by default
#' @param arg the name of the threshold parameter, for the messages
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes without a warning
#' @noRd
check_min_variation <- function(value, with_value = FALSE,
                                with_measure = FALSE,
                                with_values = FALSE,
                                flows = "coactivation",
                                arg = "min_variation",
                                call = rlang::caller_env()) {
  is_number <- rlang::is_scalar_double(value) || rlang::is_scalar_integer(value)
  if (!is_number || is.na(value) || value < 0 || value > 0.5) {
    problem <- if (is_number) {
      "{.arg {arg}} is {.val {value}}"
    } else {
      "{.arg {arg}} is {.obj_type_friendly {value}}"
    }
    cli::cli_abort(
      c("{.arg {arg}} must be a single number in [0, 0.5]",
        "x" = problem
      ),
      call = call
    )
  }
  warn_unused_args(
    c(
      rlang::set_names(with_value, arg),
      coactivation_measure = with_measure,
      coactivation_values = with_values
    ),
    flows == "coactivation",
    "when {.arg flows} is {.val coactivation}",
    call = call
  )
}

#' Validate the display of the co-activation values
#'
#' `coactivation_values` must be `NULL` (automatic display) or a single
#' logical value: the function aborts otherwise.
#'
#' @param value the value of `coactivation_values`
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes
#' @noRd
check_coactivation_values <- function(value, call = rlang::caller_env()) {
  if (!is.null(value) && !rlang::is_bool(value)) {
    cli::cli_abort(
      c("{.arg coactivation_values} must be {.code NULL}, {.code TRUE} or
{.code FALSE}",
        "x" = "{.arg coactivation_values} is {.obj_type_friendly {value}}"
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Validate a transparency parameter
#'
#' `value` must be a single value between 0 (transparent) and 1 (opaque): the
#' function aborts otherwise.
#'
#' @param value the value of the transparency parameter
#' @param arg the name of the parameter, for the error message
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes
#' @noRd
check_alpha_value <- function(value, arg, call = rlang::caller_env()) {
  is_number <- rlang::is_scalar_double(value) ||
    rlang::is_scalar_integer(value)
  if (!is_number || is.na(value) || value < 0 || value > 1) {
    problem <- if (is_number) {
      "{.arg {arg}} is {.val {value}}"
    } else {
      "{.arg {arg}} is {.obj_type_friendly {value}}"
    }
    cli::cli_abort(
      c("{.arg {arg}} must be a single value between 0 and 1",
        "x" = problem
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Validate the transparency of the flow segments
#'
#' `flow_alpha` (transparency of the segments of the individual flows) must
#' be a single value between 0 and 1: the function aborts otherwise. It is
#' only used by the flow maps (individual flows drawn as segments, with
#' positions): a warning is issued when it is given for another
#' representation.
#'
#' @param flow_alpha the transparency of the segments
#' @param with_flow_alpha `TRUE` when `flow_alpha` (or the deprecated `alpha`
#'   of `...`) was given in the call of the calling function
#' @param with_flow_lines `TRUE` when the representation is a flow map
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes without a warning
#' @noRd
check_flow_alpha <- function(flow_alpha, with_flow_alpha, with_flow_lines,
                             call = rlang::caller_env()) {
  check_alpha_value(flow_alpha, "flow_alpha", call = call)
  warn_unused_args(
    c(flow_alpha = with_flow_alpha), with_flow_lines, flow_lines_reason(),
    call = call
  )
}

#' Validate the parameters of the disks
#'
#' `disk_alpha` (transparency of the disks) must be a single value between 0
#' and 1, and `disk_size` (size of the largest disk, the `max_size` parameter
#' of `ggplot2::scale_size_area()`) a single positive number: the function
#' aborts otherwise. They are only used by the representations with disks: a
#' warning is issued when they are given for another representation.
#'
#' @param disk_alpha the transparency of the disks
#' @param with_disk_alpha `TRUE` when `disk_alpha` was given (not missing) in
#'   the call of the calling function
#' @param disk_size the size of the largest disk
#' @param with_disk_size `TRUE` when `disk_size` was given (not missing) in
#'   the call of the calling function
#' @param with_disks `TRUE` when the representation includes disks
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes without a warning
#' @noRd
check_disk_params <- function(disk_alpha, with_disk_alpha,
                              disk_size, with_disk_size,
                              with_disks, call = rlang::caller_env()) {
  check_alpha_value(disk_alpha, "disk_alpha", call = call)
  is_number <- rlang::is_scalar_double(disk_size) ||
    rlang::is_scalar_integer(disk_size)
  if (!is_number || !is.finite(disk_size) || disk_size <= 0) {
    problem <- if (is_number) {
      "{.arg disk_size} is {.val {disk_size}}"
    } else {
      "{.arg disk_size} is {.obj_type_friendly {disk_size}}"
    }
    cli::cli_abort(
      c("{.arg disk_size} must be a single positive number",
        "x" = problem
      ),
      call = call
    )
  }
  warn_unused_args(
    c(disk_alpha = with_disk_alpha, disk_size = with_disk_size), with_disks,
    "when disks are shown, with {.code with_positions = TRUE}",
    call = call
  )
}

#' Validate the parameters of the names of the flow maps
#'
#' `name_avoid_flows` (the names avoid the drawn arrows whose flow is at
#' least this fraction of the largest drawn flow) must be `NULL`, `NA` (no
#' repulsion from the arrows) or a single number between 0 and 1: the
#' function aborts otherwise. The size of the zones avoided around the arrows
#' is given by the package option `blvim.name_avoid_size` (see
#' `name_avoid_size_option()`), checked only when the repulsion is used.
#' `name_locations` must have been matched with `rlang::arg_match()` by the
#' calling function. Both parameters are only used by the flow maps with
#' names: a warning is issued for each of them that was given in the call (not
#' only taken from its default value or from the option) of another
#' representation.
#'
#' @param name_avoid_flows the threshold of the arrows avoided by the names
#' @param with_name_avoid_flows `TRUE` when `name_avoid_flows` was given in
#'   the call of the calling function
#' @param with_name_locations `TRUE` when `name_locations` was given in the
#'   call of the calling function
#' @param used `TRUE` when the representation is a flow map with names
#' @param call caller environment for proper error reporting
#' @returns `NULL` when the names do not avoid the arrows (repulsion disabled
#'   or not used), otherwise a list with `threshold`, the value of
#'   `name_avoid_flows`, and `size`, the size of the avoided zones
#' @noRd
check_name_params <- function(name_avoid_flows, with_name_avoid_flows,
                              with_name_locations, used,
                              call = rlang::caller_env()) {
  ## NA (of any type but character) disables the repulsion
  is_na <- rlang::is_scalar_atomic(name_avoid_flows) &&
    !is.character(name_avoid_flows) && is.na(name_avoid_flows)
  disabled <- is.null(name_avoid_flows) || is_na
  if (!disabled) {
    is_number <- rlang::is_scalar_double(name_avoid_flows) ||
      rlang::is_scalar_integer(name_avoid_flows)
    if (!is_number || name_avoid_flows < 0 || name_avoid_flows > 1) {
      problem <- if (is_number) {
        "{.arg name_avoid_flows} is {.val {name_avoid_flows}}"
      } else {
        "{.arg name_avoid_flows} is {.obj_type_friendly {name_avoid_flows}}"
      }
      cli::cli_abort(
        c("{.arg name_avoid_flows} must be a single number between 0 and 1,
{.code NULL} or {.code NA}",
          "x" = problem
        ),
        call = call
      )
    }
  }
  warn_unused_args(
    c(
      name_avoid_flows = with_name_avoid_flows,
      name_locations = with_name_locations
    ),
    used,
    "when the names are shown on the flow maps, with
{.code with_positions = TRUE} and {.code with_names = TRUE}",
    call = call
  )
  if (disabled || !used) {
    return(NULL)
  }
  list(threshold = name_avoid_flows, size = name_avoid_size_option(call))
}

#' Size of the zones of the arrows avoided by the names
#'
#' Reads and validates the package option `blvim.name_avoid_size` (1 when it
#' is not set): a single non negative number, the `point.size` of ggrepel of
#' the points placed along the arrows avoided by the names (see
#' `flow_avoid_points()`). The function aborts when the option is invalid.
#'
#' @param call caller environment for proper error reporting
#' @returns the size of the avoided zones
#' @noRd
name_avoid_size_option <- function(call = rlang::caller_env()) {
  size <- getOption("blvim.name_avoid_size", 1)
  is_number <- rlang::is_scalar_double(size) || rlang::is_scalar_integer(size)
  if (!is_number || !is.finite(size) || size < 0) {
    problem <- if (is_number) {
      "{.code blvim.name_avoid_size} is {.val {size}}"
    } else {
      "{.code blvim.name_avoid_size} is {.obj_type_friendly {size}}"
    }
    cli::cli_abort(
      c("The option {.code blvim.name_avoid_size} must be a single non
negative number",
        "x" = problem
      ),
      call = call
    )
  }
  size
}

#' Validate a colour parameter of the figures
#'
#' A colour parameter is either `NULL` (when `null_ok` is `TRUE`), a single
#' colour (when `levels` is `NULL`), or a named character vector with one
#' colour per level of a categorical aesthetic (when `levels` is given): its
#' names must be exactly `levels`, in any order. The colours are those
#' accepted by [grDevices::col2rgb()] as character strings (colour names or
#' hexadecimal codes), and only the levels in `na_levels` can be `NA`. The
#' function aborts otherwise.
#'
#' @param value the value of the colour parameter
#' @param arg the name of the parameter, for the error messages
#' @param levels `NULL` for a single colour, or the names of the colours
#' @param na_levels the levels whose colour can be `NA`
#' @param null_ok whether `NULL` is accepted
#' @param call caller environment for proper error reporting
#' @returns `value`, ordered by `levels` when they are given, invisibly
#' @noRd
check_colour_param <- function(value, arg, levels = NULL,
                               na_levels = character(), null_ok = TRUE,
                               call = rlang::caller_env()) {
  if (is.null(value) && null_ok) {
    return(invisible(value))
  }
  if (is.null(levels)) {
    if (!rlang::is_string(value) || !is_colour(value)) {
      cli::cli_abort(
        c(
          paste0(
            "{.arg {arg}} must be ", if (null_ok) "{.code NULL} or ",
            "a single colour"
          ),
          "x" = if (rlang::is_string(value)) {
            "{.val {value}} is not a colour"
          } else {
            "{.arg {arg}} is {.obj_type_friendly {value}}"
          }
        ),
        call = call
      )
    }
    return(invisible(value))
  }
  if (is.logical(value) && all(is.na(value))) {
    ## only missing colours, e.g. c(a = NA, b = NA): a logical vector
    storage.mode(value) <- "character"
  }
  expected <- paste0("{.arg {arg}} must be ",
    if (null_ok) "{.code NULL} or ",
    "a named character vector of colours with the names {.val {levels}}"
  )
  if (!is.character(value) || is.null(names(value)) ||
    anyDuplicated(names(value)) || !setequal(names(value), levels)) {
    cli::cli_abort(
      c(expected,
        "x" = if (is.character(value) && !is.null(names(value))) {
          "{.arg {arg}} has the names {.val {names(value)}}"
        } else {
          "{.arg {arg}} is {.obj_type_friendly {value}}"
        }
      ),
      call = call
    )
  }
  value <- value[levels]
  missing_colours <- is.na(value) & !levels %in% na_levels
  if (any(missing_colours)) {
    bad <- levels[missing_colours]
    cli::cli_abort(
      c("{.arg {arg}} cannot have a missing colour for {.val {bad}}",
        "i" = if (length(na_levels) > 0) {
          "Only {.val {na_levels}} can be {.code NA}."
        }
      ),
      call = call
    )
  }
  invalid <- !is.na(value) & !vapply(value, is_colour, logical(1))
  if (any(invalid)) {
    cli::cli_abort(
      c("{.arg {arg}} must contain valid colours",
        "x" = paste(
          "{.val {unname(value[invalid])}} {?is/are} not",
          "{?a colour/colours}"
        )
      ),
      call = call
    )
  }
  invisible(value)
}

#' Test whether a string is a colour
#'
#' @param x a character string
#' @returns `TRUE` if [grDevices::col2rgb()] accepts `x` (a colour name or a
#'   hexadecimal code), `FALSE` otherwise (including `NA`)
#' @noRd
is_colour <- function(x) {
  !is.na(x) && tryCatch(
    {
      grDevices::col2rgb(x)
      TRUE
    },
    error = function(e) FALSE
  )
}

#' Warn about parameters that are not used
#'
#' Issues a warning "`arg` is only used ..." for each parameter that was
#' given in the call of the calling function but is not used by the
#' requested representation: the single message style of the unused
#' parameters of the graphical functions.
#'
#' @param given named logical vector: `TRUE` for the parameters given in the
#'   call of the calling function
#' @param used `TRUE` for the parameters used by the requested
#'   representation: a single logical value for all the parameters of
#'   `given`, or a named logical vector (with all the names of `given`)
#' @param reasons for each parameter, when it is used (completes "`arg` is
#'   only used ...", with cli markup): a single string for all the
#'   parameters, or a named character vector (with all the names of `given`)
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly
#' @noRd
warn_unused_args <- function(given, used, reasons,
                             call = rlang::caller_env()) {
  args <- names(given)
  if (is.null(names(used))) {
    used <- rlang::set_names(rep_len(used, length(args)), args)
  }
  if (is.null(names(reasons))) {
    reasons <- rlang::set_names(rep_len(reasons, length(args)), args)
  }
  for (arg in args[given & !used[args]]) {
    ## the reasons contain cli markup, they are part of the message format
    cli::cli_warn(paste("{.arg {arg}} is only used", reasons[[arg]]),
      call = call
    )
  }
  invisible(NULL)
}

#' Warn about the unused parameters of the maps
#'
#' Warns (see `warn_unused_args()`) about the parameters of the maps that
#' were given for a figure that does not use them: `cut_off`,
#' `adjust_limits` and the `show_*` parameters are only used by the maps
#' (`with_positions = TRUE`), and `with_labels` by the maps with names.
#'
#' @param given named logical vector: `TRUE` for the parameters given in the
#'   call of the calling function, among `cut_off`, `adjust_limits`,
#'   `with_labels`, `show_destination`, `show_attractiveness` and
#'   `show_production`
#' @param with_names,with_positions the corresponding parameters of the
#'   calling function
#' @param used named logical vector overriding the default use of some
#'   parameters (e.g. `cut_off`, also used by some figures without
#'   positions)
#' @param reasons named character vector overriding the default reasons of
#'   the parameters of `used`
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly
#' @noRd
warn_unused_map_args <- function(given, with_names, with_positions,
                                 used = logical(), reasons = character(),
                                 call = rlang::caller_env()) {
  map_reason <- "for the maps, with {.code with_positions = TRUE}"
  default_used <- c(
    cut_off = with_positions,
    adjust_limits = with_positions,
    with_labels = with_positions && with_names,
    show_destination = with_positions,
    show_attractiveness = with_positions,
    show_production = with_positions
  )
  default_reasons <- c(
    cut_off = map_reason,
    adjust_limits = map_reason,
    with_labels = "when the names are shown on the maps, with
{.code with_positions = TRUE} and {.code with_names = TRUE}",
    show_destination = "for the flow maps, with {.code with_positions = TRUE}",
    show_attractiveness = "for the flow maps, with
{.code with_positions = TRUE}",
    show_production = "for the flow maps, with {.code with_positions = TRUE}"
  )
  default_used[names(used)] <- used
  default_reasons[names(reasons)] <- reasons
  warn_unused_args(given, default_used, default_reasons, call = call)
}

#' Colour of the segments given by the deprecated colour in ...
#'
#' Before `flow_colour`, the colour of the segments of the flow maps of
#' `autoplot.sim()` and `grid_autoplot()` was given by a `colour` (or `color`)
#' parameter in `...`, passed to the segment layer. This alias is deprecated
#' (soft deprecation, see `lifecycle::deprecate_soft()`): it gives the value
#' of `flow_colour` when the latter is `NULL`. The function aborts when both
#' are given. For the variability plots of a collection, the alias gives the
#' colour of the medians, now the `"median"` element of `quantile_colours`
#' (`new_arg`).
#'
#' @param dots the list of the additional parameters of the calling function
#' @param value the value of the new parameter (`flow_colour`, or the colour
#'   of the medians)
#' @param with_value `TRUE` when the new parameter was given
#' @param fn the name of the calling function, for the deprecation message
#' @param new_arg the name of the new parameter
#' @param call caller environment for proper error reporting
#' @param user_env environment of the code that called the calling function,
#'   see `lifecycle::deprecate_soft()`
#' @returns the colour given by the alias, or `value` without alias
#' @noRd
dots_colour <- function(dots, value, with_value, fn, new_arg = "flow_colour",
                        call = rlang::caller_env(),
                        user_env = rlang::caller_env(2)) {
  colour_names <- intersect(c("colour", "color"), names(dots))
  if (length(colour_names) == 0) {
    return(value)
  }
  old_arg <- colour_names[1]
  if (with_value || length(colour_names) > 1) {
    given <- c(if (with_value) new_arg, colour_names)
    cli::cli_abort(
      c("{.arg {given}} cannot be given together",
        "i" = "{.arg {colour_names}} {?is/are} deprecated: use only
{.arg {new_arg}}."
      ),
      call = call
    )
  }
  lifecycle::deprecate_soft(
    "0.2.0", paste0(fn, "(", old_arg, ")"), paste0(fn, "(", new_arg, ")"),
    env = call, user_env = user_env
  )
  dots[[old_arg]]
}

#' Transparency of the segments given by the deprecated alpha in ...
#'
#' Before `flow_alpha`, the transparency of the segments of the flow maps of
#' `autoplot.sim()` and `grid_autoplot()` was given by an `alpha` parameter in
#' `...`, passed to the segment layer. This alias is deprecated (soft
#' deprecation, see `lifecycle::deprecate_soft()`): it gives the value of
#' `flow_alpha` when the latter is missing. The function aborts when both are
#' given.
#'
#' @param dots the list of the additional parameters of the calling function
#' @param flow_alpha the `flow_alpha` parameter of the calling function
#' @param with_flow_alpha `TRUE` when `flow_alpha` was given (not missing)
#' @param fn the name of the calling function, for the deprecation message
#' @param call caller environment for proper error reporting
#' @param user_env environment of the code that called the calling function,
#'   see `lifecycle::deprecate_soft()`
#' @returns the transparency of the segments
#' @noRd
dots_flow_alpha <- function(dots, flow_alpha, with_flow_alpha, fn,
                            call = rlang::caller_env(),
                            user_env = rlang::caller_env(2)) {
  if (!rlang::has_name(dots, "alpha")) {
    return(flow_alpha)
  }
  if (with_flow_alpha) {
    cli::cli_abort(
      c("{.arg flow_alpha} and {.arg alpha} cannot be both given",
        "i" = "{.arg alpha} is deprecated: use only {.arg flow_alpha}."
      ),
      call = call
    )
  }
  lifecycle::deprecate_soft(
    "0.2.0", paste0(fn, "(alpha)"), paste0(fn, "(flow_alpha)"),
    env = call, user_env = user_env
  )
  dots$alpha
}

#' Validate the common parameters of the plots of the models
#'
#' Checks the parameters shared by `autoplot.sim()`, `autoplot.sim_list()`,
#' `grid_autoplot()`, `grid_var_autoplot()`, `location_autoplot()` and the
#' plots of the stability and of the sensitivity: the flags must be single
#' logical values (`TRUE` or `FALSE`, not `NA`), `cut_off` a single non
#' negative number, and the disks of the flow maps must be compatible (only
#' one of `show_destination` and `show_attractiveness`, and
#' `show_production` with one of them only for bipartite models). The
#' function aborts otherwise.
#'
#' @param sim the spatial interaction model or collection (only used to know
#'   whether it is bipartite when `show_production` is `TRUE`)
#' @param with_names,with_positions,adjust_limits,with_labels the flags of
#'   the plot
#' @param show_destination,show_attractiveness,show_production the flags of
#'   the disks of the flow maps
#' @param cut_off the cut-off of the plot
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the parameters are valid
#' @noRd
check_autoplot_params <- function(sim,
                                  with_names, with_positions,
                                  show_destination,
                                  show_attractiveness,
                                  show_production,
                                  cut_off,
                                  adjust_limits, with_labels,
                                  call = rlang::caller_env()) {
  flags <- list(
    with_names = with_names,
    with_positions = with_positions,
    show_destination = show_destination,
    show_attractiveness = show_attractiveness,
    show_production = show_production
  )
  for (flag in names(flags)) {
    check_autoplot_flag(flags[[flag]], flag, call = call)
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
  valid_cut_off <- is.numeric(cut_off) && length(cut_off) == 1 &&
    !is.na(cut_off) && cut_off >= 0
  if (!valid_cut_off) {
    cli::cli_abort(
      c("{.arg cut_off} must be a single non negative number",
        "x" = "{.arg cut_off} is {.val {cut_off}}"
      ),
      call = call
    )
  }
  check_autoplot_flag(adjust_limits, "adjust_limits", call = call)
  check_autoplot_flag(with_labels, "with_labels", call = call)
  invisible(NULL)
}

#' Validate a flag of the plots of the models
#'
#' @param value the value of the flag
#' @param arg the name of the flag, for the error message
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when `value` is `TRUE` or `FALSE`
#' @noRd
check_autoplot_flag <- function(value, arg, call = rlang::caller_env()) {
  if (!rlang::is_bool(value)) {
    cli::cli_abort(
      c("{.arg {arg}} must be {.val {TRUE}} or {.val {FALSE}}",
        "x" = "{.arg {arg}} is {.obj_type_friendly {value}}"
      ),
      call = call
    )
  }
  invisible(NULL)
}
