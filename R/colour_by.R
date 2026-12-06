#' Evaluate an expression of a plot with data masking
#'
#' Evaluates the expression of `disk_colour_by` or `flow_colour_by` (or the
#' `value` of [location_autoplot()]) in `data` with data masking (see
#' [rlang::eval_tidy()]). When the evaluation fails, for instance on an
#' unknown name, the function aborts with the names available in `data`, the
#' original error being kept as the parent of the new one. The
#' expression is evaluated in a data mask even when `data` is `NULL`, so that
#' the `.env` and `.data` pronouns are always available.
#'
#' @param quo the expression to evaluate, a quosure
#' @param data a data frame (or a list) whose columns can be used in the
#'   expression, or `NULL` when there is none
#' @param arg the name of the argument, for the error messages
#' @param what a description of the columns of `data`, for the error messages
#' @param call caller environment for proper error reporting
#' @returns the value of the expression
#' @noRd
eval_colour_by <- function(quo, data, arg, what,
                           call = rlang::caller_env()) {
  tryCatch(
    rlang::eval_tidy(quo, data = if (is.null(data)) list() else data),
    error = function(e) {
      available <- names(data)
      details <- if (length(available) > 0) {
        c("i" = "The {what} are {.field {available}}.")
      } else {
        c("i" = "There are no {what}.")
      }
      cli::cli_abort(
        c("Cannot evaluate {.arg {arg}}.", details),
        parent = e, call = call
      )
    }
  )
}

#' Validate the values of a colour mapping
#'
#' The values of `disk_colour_by` or `flow_colour_by` must be a vector with one
#' value per element (location or flow): numeric, factor, character or
#' logical, possibly with missing values (drawn with the `na.value` of the
#' scale). The function aborts otherwise.
#'
#' @param value the values to validate
#' @param n the expected number of values
#' @param arg the name of the argument, for the error messages
#' @param element the elements that get the values (e.g. `"destination"`), for
#'   the error messages
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly, when the check passes
#' @noRd
check_colour_by_value <- function(value, n, arg, element,
                                  call = rlang::caller_env()) {
  valid_type <- (is.numeric(value) && !is.object(value)) || is.factor(value) ||
    (is.character(value) && !is.object(value)) ||
    (is.logical(value) && !is.object(value))
  if (!valid_type || length(value) != n) {
    cli::cli_abort(
      c("{.arg {arg}} must give a numeric or categorical (factor, character,
logical) vector with one value per {element} ({.val {n}})",
        "x" = "It gives {.obj_type_friendly {value}} of length
{.val {length(value)}}."
      ),
      call = call
    )
  }
  invisible(NULL)
}

#' Values of `disk_colour_by` for the disks of a model
#'
#' Evaluates `disk_colour_by` in the variables of the locations of the disks
#' (see [location_variables()]), unprefixed: the variables of the origins for
#' the productions, of the destinations otherwise.
#'
#' @param quo the expression of `disk_colour_by`, a quosure
#' @param sim a spatial interaction model, whose variables are used
#' @param locations `"origin"` (disks of the productions) or `"destination"`
#' @param call caller environment for proper error reporting
#' @returns a vector with one value per location
#' @noRd
disk_colour_values <- function(quo, sim, locations,
                               call = rlang::caller_env()) {
  if (locations == "origin") {
    variables <- origin_variables(sim)
    n <- nrow(flows(sim))
  } else {
    variables <- destination_variables(sim)
    n <- ncol(flows(sim))
  }
  value <- eval_colour_by(quo, variables, "disk_colour_by",
    paste("variables of the", paste0(locations, "s")),
    call = call
  )
  check_colour_by_value(value, n, "disk_colour_by", locations, call = call)
  unname(value)
}

#' Add the values of `flow_colour_by` to the flows of a model
#'
#' Evaluates `flow_colour_by` in the data frame of the individual flows of
#' `model` returned by `fortify(model, flows, with_positions = TRUE,
#' with_names = TRUE, with_variables = TRUE)` (without the variables when the
#' locations have none), with the `cut_off` of `sim_data`, and adds the
#' values to `sim_data` as the `.flow_colour` column. This data frame is
#' `sim_data` itself, completed with the names and the variables of the
#' locations: its rows are those of `sim_data`, and its columns are in the
#' order of [fortify.sim()].
#'
#' @param sim_data the data frame of the drawn flows of `model` (see
#'   `individual_flows_df()`, with positions, with or without names, without
#'   variables)
#' @param model the spatial interaction model of the flows
#' @param quo the expression of `flow_colour_by`, a quosure
#' @param call caller environment for proper error reporting
#' @returns `sim_data` with the `.flow_colour` column
#' @noRd
add_flow_colour <- function(sim_data, model, quo,
                            call = rlang::caller_env()) {
  data <- sim_data
  if (is.null(data$origin_name)) {
    data$origin_name <- location_labels(
      origin_names(model), nrow(flows(model))
    )[data$origin_idx]
    data$destination_name <- location_labels(
      destination_names(model), ncol(flows(model))
    )[data$destination_idx]
  }
  variables <- location_variables(model)
  if (!is.null(variables$origin) || !is.null(variables$destination)) {
    data <- add_flow_variables(data, variables, call)
  }
  value <- eval_colour_by(quo, data, "flow_colour_by",
    "columns of the flows",
    call = call
  )
  check_colour_by_value(value, nrow(data), "flow_colour_by", "flow drawn",
    call = call
  )
  sim_data$.flow_colour <- unname(value)
  sim_data
}

#' Values of `disk_colour_by` for a map of `autoplot.sim()`
#'
#' Returns the values of `disk_colour_by` for the disks of the map, when the
#' representation uses it: the maps of the destination values, or a flow map
#' with a single kind of disks (the variables of the origins for the
#' productions, see `disk_colour_values()`).
#'
#' @param quo the expression of `disk_colour_by`, a quosure (`NULL` when it is
#'   not given)
#' @param sim a spatial interaction model, whose variables are used
#' @param flows,with_positions the representation, as in `autoplot.sim()`
#' @param show_destination,show_attractiveness,show_production the disks of
#'   the flow maps, as in `autoplot.sim()`
#' @param call caller environment for proper error reporting
#' @returns `NULL` when `disk_colour_by` is not given or not used, the values
#'   of `disk_colour_by` (one per location of the disks) otherwise
#' @noRd
map_disk_colour <- function(quo, sim, flows, with_positions,
                            show_destination, show_attractiveness,
                            show_production, call = rlang::caller_env()) {
  if (rlang::quo_is_null(quo) || !with_positions) {
    return(NULL)
  }
  if (flows %in% c("destination", "attractiveness")) {
    return(disk_colour_values(quo, sim, "destination", call = call))
  }
  destination_disks <- show_destination || show_attractiveness
  if (show_production == destination_disks) {
    ## no disk, or disks of two kinds (an error, see check_sim_colours())
    return(NULL)
  }
  locations <- if (show_production) "origin" else "destination"
  disk_colour_values(quo, sim, locations, call = call)
}
