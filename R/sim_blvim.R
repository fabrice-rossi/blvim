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

#' @export
sim_cli_rep.sim_blvim <- function(sim, ...) {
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
    )
  )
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
