## Quantities of the model computed on the log scale. At large beta, the terms
## exp(-beta c_ij) underflow to zero: the sums over the destinations and over
## the origins are computed with the largest term factored out (log-sum-exp),
## as in the C++ algorithms.

#' Logarithms of the S_i terms of the origins, without underflow
#'
#' Computes the logarithm of `S_i = sum_j Z_j^alpha exp(-beta c_ij)` for each
#' origin `i`, without underflow at large `beta` (the largest term of each
#' row is factored out of the sum).
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination (the `c_ij`)
#' @param alpha the return to scale parameter
#' @param beta the inverse cost scale parameter
#' @param Z a vector of destination attractivenesses (one value per column of
#'   `costs`), possibly with zero values
#' @returns a numeric vector with one value `log(S_i)` per origin (`-Inf` for
#'   an origin whose terms all vanish)
#' @noRd
log_s_origins <- function(costs, alpha, beta, Z) {
  A <- -beta * costs + rep(alpha * log(Z), each = nrow(costs))
  m <- A[cbind(seq_len(nrow(A)), max.col(A, ties.method = "first"))]
  log_s <- m + log(rowSums(exp(A - m)))
  log_s[m == -Inf] <- -Inf
  log_s
}

#' Logarithms of the flows received per unit of attractiveness, without
#' underflow
#'
#' Computes, for each destination `j`, the logarithm of
#' `g_j = sum_i X_i exp(-beta c_ij) / S_i`, the flow `D_j` received by the
#' destination divided by `Z_j^alpha` (for a destination with `Z_j > 0`). For
#' a destination with `Z_j = 0` (or not included in the `S_i`), this is the
#' flow it would receive per unit of `Z_j^alpha`. When the `S_i` are computed
#' on all the destinations, the partial derivatives of the potential are
#' `df/dZ_j = Z_j^(alpha - 1) g_j - kappa_j`. The origins with a zero
#' production are left out of the sum, and the largest term of each column is
#' factored out (no underflow at large `beta`).
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination considered (the `c_ij`)
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param beta the inverse cost scale parameter
#' @param log_s a vector of the logarithms of the `S_i` (see
#'   `log_s_origins()`), finite for the origins with a positive production
#' @returns a numeric vector with one value per column of `costs` (`-Inf` for
#'   a destination that receives no flow from the origins with a positive
#'   production)
#' @noRd
log_received_flow <- function(costs, X, beta, log_s) {
  keep <- X > 0
  if (!any(keep)) {
    return(rep(-Inf, ncol(costs)))
  }
  B <- log(X[keep]) - log_s[keep] - beta * costs[keep, , drop = FALSE]
  m <- apply(B, 2, max)
  log_flow <- m + log(colSums(exp(sweep(B, 2, m))))
  log_flow[m == -Inf] <- -Inf
  log_flow
}

#' Shares of the destinations in the flows of the origins, without underflow
#'
#' Computes the matrix of the shares `P_ij = Z_j^alpha exp(-beta c_ij) / S_i`
#' of the destinations in the flows of the origins, from the logarithms of the
#' `S_i`, without underflow at large `beta`. More generally, computes
#' `Z_j^power exp(-beta c_ij) / S_i`, with the convention `0^0 = 1`.
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination considered (the `c_ij`)
#' @param beta the inverse cost scale parameter
#' @param Z a vector of destination attractivenesses (one value per column of
#'   `costs`)
#' @param log_s a vector of the logarithms of the `S_i` (see
#'   `log_s_origins()`), computed on the destinations of `costs`
#' @param power the power of the attractivenesses (the return to scale
#'   parameter `alpha` for the shares)
#' @returns a matrix with the dimensions of `costs`
#' @noRd
model_shares <- function(costs, beta, Z, log_s, power) {
  log_z_power <- if (power == 0) rep(0, length(Z)) else power * log(Z)
  log_p <- -beta * costs - log_s + rep(log_z_power, each = nrow(costs))
  exp(log_p)
}

#' Potential of the model, without underflow
#'
#' Computes the potential of the model,
#' `sum_i X_i log(S_i) / alpha - sum_j kappa_j Z_j`, without underflow: the
#' logarithms of the `S_i` are computed by `log_s_origins()` and the origins
#' with a zero production are left out of the sum.
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param alpha the return to scale parameter
#' @param beta the inverse cost scale parameter
#' @param Z a vector of destination attractivenesses (one value per column of
#'   `costs`)
#' @param kappa a vector of conversion factors between attractivenesses and
#'   incoming flows (one value per destination)
#' @returns the potential, a numeric value
#' @noRd
internal_sim_potential <- function(costs, X, alpha, beta, Z, kappa) {
  log_s <- log_s_origins(costs, alpha, beta, Z)
  sum((X * log_s)[X > 0]) / alpha - sum(kappa * Z)
}

#' @export
sim_potential.sim_blvim <- function(sim, ...) {
  internal_sim_potential(
    costs(sim), production(sim), return_to_scale(sim), inverse_cost(sim),
    attractiveness(sim), sim_conversion(sim)
  )
}

## Jacobian of the residual map

#' Jacobian of the residual map
#'
#' Computes the Jacobian matrix of `G = D - kappa Z` with respect to `Z`,
#' where `D_j = sum_i Y_ij` is the flow received by destination `j`, on the
#' destinations given by the columns of `costs` (and the entries of `Z` and
#' `kappa`): when these are the active destinations, this is the Jacobian of
#' the restricted model.
#'
#' With `P_ij = Z_j^alpha W_ij / S_i` (the shares) and
#' `Q_ij = Z_j^(alpha - 1) W_ij / S_i`, where `W_ij = exp(-beta c_ij)`, the
#' entry `(k, j)` is `-alpha sum_i X_i P_ik Q_ij`, plus
#' `alpha sum_i X_i Q_ij - kappa_j` on the diagonal. Both matrices are
#' computed from the logarithms of the `S_i`, without underflow at large
#' `beta` (see `model_shares()`).
#'
#' @param costs a cost matrix with one row per origin and one column per
#'   destination considered
#' @param X a vector of origin productions (one value per row of `costs`)
#' @param alpha the return to scale parameter
#' @param beta the inverse cost scale parameter
#' @param Z a vector of destination attractivenesses (one value per column of
#'   `costs`)
#' @param kappa a vector of conversion factors between attractivenesses and
#'   incoming flows (one value per column of `costs`)
#' @param log_s,P the logarithms of the `S_i` (see `log_s_origins()`) and the
#'   shares `P_ij` of the model, computed by default (given by the callers
#'   that already hold them, see `restricted_model()`)
#' @returns a square matrix with one row and one column per destination
#'   considered, without dimension names, whose entry `(k, j)` is the
#'   derivative of `G_k` with respect to `Z_j`
#' @noRd
residual_jacobian <- function(costs, X, alpha, beta, Z, kappa,
                              log_s = log_s_origins(costs, alpha, beta, Z),
                              P = model_shares(costs, beta, Z, log_s, alpha)) {
  Q <- model_shares(costs, beta, Z, log_s, alpha - 1)
  JG <- -alpha * crossprod(X * P, Q)
  diag(JG) <- diag(JG) - kappa + alpha * colSums(X * Q)
  unname(JG)
}

#' @export
#' @rdname sim_residual_jacobian
sim_residual_jacobian.sim_blvim <- function(sim, active_only = FALSE,
                                            active_tolerance = NULL, ...) {
  if (!rlang::is_bool(active_only)) {
    cli::cli_abort("{.arg active_only} must be {.code TRUE} or {.code FALSE}")
  }
  active_tolerance <- model_active_tolerance(sim, active_tolerance)
  kappa <- sim_conversion(sim)
  Z <- attractiveness(sim)
  C <- costs(sim)
  dnames <- destination_names(sim)
  if (active_only) {
    active <- sim_active(sim, active_tolerance = active_tolerance)
    kappa <- kappa[active]
    Z <- Z[active]
    C <- C[, active, drop = FALSE]
    dnames <- dnames[active]
  }
  JG <- residual_jacobian(
    C, production(sim), return_to_scale(sim),
    inverse_cost(sim), Z, kappa
  )
  dimnames(JG) <- list(dnames, dnames)
  JG
}
