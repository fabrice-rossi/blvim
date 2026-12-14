#' Create a BLV spatial interaction model object
#'
#' Low level constructor of the `sim_blvim` class, the models computed by
#' [blvim()].
#'
#' @param Y,Z,costs,alpha,beta,bipartite,origin_data,destination_data the
#'   components of a production constrained model (see `new_sim_wpc()`)
#' @param iteration the number of iterations of the algorithm
#' @param converged whether the algorithm converged
#' @param kappa the vector of the conversion factors of the destinations
#' @param algorithm the name of the algorithm used to compute the model
#' @param diagnostic the convergence diagnostic of the algorithm
#' @param logs `NULL` or the logs of the runs of a multi-start or local
#'   search (see [sim_logs()])
#' @param runs `NULL` or the models of the runs, a `sim_list` (see
#'   [sim_runs()])
#' @param initial_Z the initial attractivenesses of the selected run
#' @param ... additional named components of the object
#' @param class the subclasses of the object, placed before `"sim_blvim"`
#' @returns an object of class `c(class, "sim_blvim", "sim_wpc", "sim")`
#' @noRd
new_sim_blvim <- function(Y, Z, costs, alpha, beta, bipartite, origin_data,
                          destination_data, iteration, converged, kappa,
                          algorithm,
                          diagnostic, logs, runs, initial_Z, ...,
                          class = character()) {
  new_sim_wpc(Y,
    Z,
    costs = costs,
    alpha = alpha,
    beta = beta,
    bipartite,
    origin_data,
    destination_data,
    iteration = iteration,
    converged = converged,
    kappa = kappa,
    algorithm = algorithm,
    diagnostic = diagnostic,
    logs = logs,
    runs = runs,
    initial_Z = initial_Z,
    ...,
    class = c(class, "sim_blvim")
  )
}

#' cli representation of a BLV model
#'
#' @param sim a BLV model, an object of class `sim_blvim`
#' @param ... additional parameters (passed to the next methods)
#' @param with_search whether to describe the search of the model (see
#'   `sim_search_cli_rep()`), `TRUE` by default; the summary of a collection
#'   of models leaves it out for its median model
#' @returns the value of the last cli call, used for its side effect
#' @noRd
#' @export
sim_cli_rep.sim_blvim <- function(sim, ..., with_search = TRUE) {
  if (sim$converged) {
    status <- "{cli::symbol$info} The BLV model converged after
{.val {sim$iteration}} iterations."
  } else {
    status <- "{cli::symbol$warning} The BLV model did not converge after
{.val {sim$iteration-1}} iterations."
  }
  c(
    NextMethod(),
    cli::cli_text(
      status
    ),
    if (with_search) sim_search_cli_rep(sim)
  )
}

#' Describe the search of a BLV model in its printed representation
#'
#' Emits cli text (in a `cli::cli_format_method()` context) saying how the
#' model was selected (the runs of a multiple start or of a local search, see
#' `sim_logs()`) and, for a converged model, what kind of maximum of the
#' potential it is: the global maximum for `alpha <= 1` (concave potential), a
#' local maximum for `alpha > 1`, with a pointer to the means of finding
#' better ones.
#'
#' @param sim a BLV model, an object of class `sim_blvim`
#' @returns the value of the last cli call, used for its side effect
#' @noRd
sim_search_cli_rep <- function(sim) {
  logs <- sim$logs
  local_search <- !is.null(logs) && "move" %in% names(logs)
  if (!is.null(logs)) {
    selected <- if ("selected" %in% names(logs)) {
      which(logs$selected)[1]
    } else {
      which.max(logs$potential)
    }
    n_runs <- nrow(logs)
    n_configurations <- length(unique(logs$configuration))
    reached <- sum(logs$configuration == logs$configuration[selected])
    origin <- if (local_search) {
      "of a local search"
    } else {
      "from different starting points"
    }
    cli::cli_text(
      "{cli::symbol$info} Best of {.val {n_runs}} runs {origin}:
{.val {n_configurations}} distinct final configuration{?s}, the selected one
reached by {.val {reached}} run{?s} (see {.fn sim_logs})."
    )
  }
  if (sim$converged) {
    if (sim$alpha <= 1) {
      cli::cli_text(
        "{cli::symbol$info} For alpha <= 1, the potential is concave: the model
is its global maximum."
      )
    } else if (local_search) {
      cli::cli_text(
        "{cli::symbol$info} For alpha > 1, the potential can have several local
maxima: the model is the best one found by the local search, not necessarily
the global maximum."
      )
    } else if (is.null(logs)) {
      cli::cli_text(
        "{cli::symbol$info} For alpha > 1, the potential can have several local
maxima: the model is the one reached from its starting point. Several
starting points or {.code search\u00a0=\u00a0\"local\"} can find better ones
(see {.fn blvim})."
      )
    } else {
      cli::cli_text(
        "{cli::symbol$info} For alpha > 1, the potential can have several local
maxima: the model is the best one reached by the runs, not necessarily the
global maximum. {.code search\u00a0=\u00a0\"local\"} can find better ones (see
{.fn blvim})."
      )
    }
  }
}

#' @export
sim_iterations.sim_blvim <- function(sim, ...) {
  sim$iteration
}

#' @export
sim_converged.sim_blvim <- function(sim, ...) {
  sim$converged
}

#' @export
sim_conversion.sim_blvim <- function(sim, ...) {
  sim$kappa
}

#' @export
sim_diagnostic.sim_blvim <- function(sim, ...) {
  new_sim_diagnostic(
    algorithm = sim$algorithm,
    iteration = sim$iteration,
    converged = sim$converged,
    cd = sim$diagnostic,
    ...,
    class = "sim_blvim_diagnostic"
  )
}

#' @export
sim_history.sim_blvim <- function(sim, ...) {
  history <- sim$diagnostic$history
  if (!is.null(history)) {
    history <- new_blvim_history(history,
      active_tolerance = model_active_tolerance(sim, NULL)
    )
  }
  history
}

#' @export
sim_diagnostic_cli_rep.sim_blvim_diagnostic <- function(sim_d, ...) {
  cli::cli_text("BLV model obtained with the {.str {sim_d$algorithm}} algorithm.")
  if (identical(sim_d$cd$status, "converged")) {
    cli::cli_text("{cli::symbol$info} The algorithm converged after
{.val {sim_d$iteration}} iterations:")
  } else {
    cli::cli_text("{cli::symbol$warning} The algorithm stopped after
{.val {sim_d$iteration-1}} iterations:")
  }
  cli::cli_ul()
  if (sim_d$algorithm %in% c("linear", "quadratic", "newton")) {
    cli::cli_li("Number of flow evaluations: {.val {sim_d$cd$eval}}.")
  } else {
    cli::cli_li("Number of potential evaluations: {.val {sim_d$cd$eval}}.")
  }
  cli::cli_li("Duality gap: {.val {signif(sim_d$cd$duality_gap,7)}}.")
  if (!is.null(sim_d$cd$constraint_residual)) {
    cli::cli_li(
      "Relative constraint residual:
{.val {signif(sim_d$cd$constraint_residual,7)}}."
    )
  }
  if (!is.null(sim_d$cd$rate) && !is.na(sim_d$cd$rate)) {
    cli::cli_li("Estimated convergence rate: {.val {signif(sim_d$cd$rate,7)}}.")
  }
  cli::cli_li("Return status: {.str {sim_d$cd$status}}.")
  if (!is.null(sim_d$cd$history)) {
    cli::cli_li("Iteration history ({.val {nrow(sim_d$cd$history)}} rows)
available via {.fn sim_history}.")
  }
}
