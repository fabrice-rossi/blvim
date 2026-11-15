#' Compute a collection of Boltzmann-Lotka-Volterra model solutions
#'
#' This function computes a collection of flows between origin locations and
#' destination locations using [blvim()] on a grid of parameters. The flows use
#' the same costs, the same production constraints and the same initial
#' attractivenesses. One model is computed for each combination of an alpha
#' value from `alphas` and a beta value from `betas`. The function returns an
#' object of class `sim_list` which contains the resulting models.
#'
#' @inheritSection static_blvim Location data
#' @inheritParams blvim
#' @param alphas a vector of return to scale parameters
#' @param betas a vector of inverse cost scale parameters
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
grid_blvim <- function(costs, X, alphas, betas, Z = NULL,
                       kappa = 1,
                       bipartite = TRUE, origin_data = NULL,
                       destination_data = NULL,
                       epsilon = 0.01,
                       iter_max = 50000,
                       conv_check = lifecycle::deprecated(),
                       precision = 1e-6,
                       algorithm = c(
                         "gradient", "gradient_z", "linear", "quadratic"
                       ),
                       control = blvim_gradient_control(),
                       progress = FALSE) {
  if (lifecycle::is_present(conv_check)) {
    lifecycle::deprecate_soft(
      "0.2.0", "grid_blvim(conv_check)",
      details = "Convergence is now checked at each iteration."
    )
  }
  algorithm <- match.arg(algorithm)
  params <- expand.grid(alpha = alphas, beta = betas)
  all_models <- vector(mode = "list", length = nrow(params))
  if (progress) { # nocov start
    cli::cli_progress_bar("Computing models", total = length(all_models))
  } # nocov end
  for (k in seq_along(all_models)) {
    all_models[[k]] <- blvim(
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
      control = control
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
