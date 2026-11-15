## helper functions

.sim_S <- function(sim) {
  Z <- attractiveness(sim)
  C <- costs(sim)
  beta <- inverse_cost(sim)
  alpha <- return_to_scale(sim)
  W <- exp(-beta * C)
  W %*% (Z^alpha)
}

## potential

internal_sim_potential <- function(costs, X, alpha, beta, Z, kappa) {
  W <- exp(-beta * costs)
  S <- W %*% (Z^alpha)
  sum(X * log(S)) / alpha - sum(kappa * Z)
}

#' @export
sim_potential.sim_blvim <- function(sim, ...) {
  X <- production(sim)
  alpha <- return_to_scale(sim)
  Z <- attractiveness(sim)
  S <- .sim_S(sim)
  kappa <- sim_conversion(sim)

  sum(X * log(S)) / alpha - sum(kappa * Z)
}

## Jacobian of the residual map

## Jacobian of G = D - kappa Z with respect to Z, computed on the destinations
## given by the columns of costs (and the entries of Z and kappa): when these
## are the active destinations, this is the Jacobian of the restricted model
residual_jacobian <- function(costs, X, alpha, beta, Z, kappa) {
  W <- exp(-beta * costs)
  Z_alpha <- Z^alpha
  Z_alpha_1 <- Z^(alpha - 1)

  ZkZj <- outer(Z_alpha, Z_alpha_1)
  WZalpha <- as.vector(W %*% Z_alpha)
  Wnorm <- W / WZalpha
  XWnorm <- Wnorm * X
  coreval <- crossprod(XWnorm, Wnorm)
  JG <- -alpha * ZkZj * coreval
  diag(JG) <- diag(JG) - kappa + alpha * Z_alpha_1 * colSums(XWnorm)
  JG
}

## Active destinations of a model: U_j = kappa_j Z_j / sum_k kappa_k Z_k larger
## than active_tolerance (as in sim_logs())
sim_active <- function(sim, active_tolerance = default_active_tolerance) {
  U <- rescaled_attractiveness(attractiveness(sim), sim_conversion(sim))
  active <- U > active_tolerance
  names(active) <- destination_names(sim)
  active
}

check_active_tolerance <- function(active_tolerance,
                                   call = rlang::caller_env()) {
  if (is.null(active_tolerance)) {
    cli::cli_abort("{.arg active_tolerance} must be a positive number",
      call = call
    )
  }
  check_tolerance(active_tolerance, call = call)
}

#' @export
#' @rdname sim_residual_jacobian
sim_residual_jacobian.sim_blvim <- function(sim, active_only = FALSE,
                                            active_tolerance = 1e-5, ...) {
  if (!rlang::is_bool(active_only)) {
    cli::cli_abort("{.arg active_only} must be {.code TRUE} or {.code FALSE}")
  }
  check_active_tolerance(active_tolerance)
  kappa <- sim_conversion(sim)
  Z <- attractiveness(sim)
  C <- costs(sim)
  dnames <- destination_names(sim)
  if (active_only) {
    active <- sim_active(sim, active_tolerance)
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
