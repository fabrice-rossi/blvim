#' Compute a collection of Boltzmann-Lotka-Volterra model solutions
#'
#' This function computes a collection of flows between origin locations and
#' destination locations using [blvim()] on a grid of parameters. The flows use
#' the same costs, the same production constraints and the same initial
#' attractivenesses. One model is computed for each combination of an alpha
#' value from `alphas` and a beta value from `betas`. The function returns an
#' object of class `sim_list` which contains the resulting models.
#'
#' ## Initial attractivenesses
#'
#' The `Z` argument is handled as in [blvim()]. When `Z` is `NULL`, a numeric
#' vector or a numeric matrix, all the models of the grid use the same starting
#' points. When `Z` is a generator (a function or an object created by
#' [blvim_initialise()]), it is by default evaluated anew for each pair of
#' parameters, so that each model uses its own (possibly random) starting
#' points. This can introduce spurious variations between neighbouring models
#' of the grid, for instance when several local maxima of the potential are
#' reached from different starting points. With `shared_start = TRUE`, the
#' generator is evaluated only once and the resulting starting points are used
#' for all the models. In this case, the `alpha` and `beta` components of the
#' context given to the generator contain all the values of `alphas` and
#' `betas` rather than a single pair of parameters.
#'
#' @inheritSection static_blvim Location data
#' @inheritParams blvim
#' @param alphas a vector of return to scale parameters
#' @param betas a vector of inverse cost scale parameters
#' @param shared_start if `TRUE` and `Z` is a generator, the generator is
#'   evaluated once and the same starting points are used for all the models
#'   (defaults to `FALSE`, see the Initial attractivenesses section)
#' @param keep_runs if `TRUE` and multiple starting points are used, the
#'   complete fitted models of all the runs are kept in each model of the grid
#'   (see [blvim()] and [sim_runs()], defaults to `FALSE`)
#' @param progress if `TRUE`, a progress bar is shown during the calculation
#'   (defaults to `FALSE`)
#' @returns an object of class `sim_list` containing one spatial interaction
#'   model per pair of parameters
#' @seealso [blvim()] for the underlying model, [sim_df()] to turn the result
#'   into a data frame, and [grid_attractiveness()], [grid_sim_converged()] or
#'   [grid_diversity()] for extracting information from the collection.
#' @export
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness
#' )
#' all_flows
#' length(all_flows)
#' all_flows[[2]]
#'
#' # Same random starting points for all the models
#' shared_flows <- grid_blvim(
#'   distances, production, c(1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, blvim_initialise(n = 5),
#'   shared_start = TRUE
#' )
grid_blvim <- function(costs, X, alphas, betas, Z = NULL,
                       kappa = 1,
                       bipartite = TRUE, origin_data = NULL,
                       destination_data = NULL,
                       epsilon = 0.01,
                       iter_max = 50000,
                       conv_check = lifecycle::deprecated(),
                       precision = 1e-6,
                       algorithm = c(
                         "automatic", "gradient_z", "linear", "quadratic"
                       ),
                       control = blvim_gradient_control(),
                       shared_start = FALSE,
                       keep_runs = FALSE,
                       progress = FALSE) {
  if (lifecycle::is_present(conv_check)) {
    lifecycle::deprecate_soft(
      "0.2.0", "grid_blvim(conv_check)",
      details = "Convergence is now checked at each iteration."
    )
  }
  algorithm <- match.arg(algorithm)
  check_algorithm_alpha(algorithm, alphas, epsilon, precision, iter_max)
  if (!rlang::is_bool(shared_start)) {
    cli::cli_abort(
      "{.arg shared_start} must be {.code TRUE} or {.code FALSE}."
    )
  }
  if (!rlang::is_bool(keep_runs)) {
    cli::cli_abort(
      "{.arg keep_runs} must be {.code TRUE} or {.code FALSE}."
    )
  }
  if (shared_start && (inherits(Z, "blvim_initialise") || is.function(Z))) {
    context <- blvim_context(costs, X, alphas, betas, kappa, bipartite)
    Z <- resolve_blvim_initialise(Z, context)$Z
  }
  params <- expand.grid(alpha = alphas, beta = betas)
  all_models <- vector(mode = "list", length = nrow(params))
  if (progress) { # nocov start
    cli::cli_progress_bar("Computing models", total = length(all_models))
  } # nocov end
  for (k in seq_along(all_models)) {
    all_models[[k]] <- grid_one_blvim(
      costs, X,
      params$alpha[k],
      params$beta[k],
      Z,
      kappa,
      bipartite,
      origin_data,
      destination_data,
      epsilon = epsilon,
      iter_max = iter_max,
      precision = precision,
      algorithm = algorithm,
      control = control,
      keep_runs = keep_runs
    )
    if (progress) { # nocov start
      cli::cli_progress_update()
    } # nocov end
  }
  if (progress) { # nocov start
    cli::cli_progress_done()
  } # nocov end
  new_sim_list(all_models)
}

#' Compute a model with blvim() without its warning about the slow algorithms
#'
#' Calls `blvim()` without its warning about the slow algorithms (of class
#' `blvim_slow_algorithm`), which is given once by `grid_blvim()` for all the
#' models.
#'
#' @param ... arguments passed to `blvim()`
#' @returns the model computed by `blvim()`, an object of class `sim_blvim`
#' @noRd
grid_one_blvim <- function(...) {
  withCallingHandlers(
    blvim(...),
    blvim_slow_algorithm = function(w) invokeRestart("muffleWarning")
  )
}
