norm_2 <- function(x) {
  tmp <- max(abs(x))
  tmp * sqrt(sum((abs(x) / tmp)^2))
}

## Duality gap of the potential maximisation and its scale at the
## attractivenesses Z (normalised to the unit simplex), given the incoming flows
## D (see the Convergence section of blvim())
r_gap <- function(Z, D, kappa) {
  U <- kappa * Z / sum(kappa * Z)
  g <- ifelse(U > 0, D / U, 0)
  lambda <- sum(g * U)
  list(
    gap = max(g) - lambda,
    scale = max(1, abs(lambda), max(abs(g)))
  )
}

## Euclidean projection on the unit simplex (sort based)
r_project_simplex <- function(y) {
  u <- sort(y, decreasing = TRUE)
  css <- cumsum(u)
  k <- max(which(u - (css - 1) / seq_along(u) > 0))
  tau <- (css[k] - 1) / k
  pmax(y - tau, 0)
}

## Production constrained flows (rows scaled by their maximum to avoid
## underflows)
r_flows <- function(costs, X, alpha, beta, Z) {
  log_W <- -beta * costs
  W <- exp(log_W - apply(log_W, 1, max))
  XZeC <- sweep(W, 2, Z^alpha, "*")
  sweep(XZeC, 1, X / rowSums(XZeC), "*")
}

## Reference R implementations of the algorithms of blvim(). For "linear" and
## "quadratic", the iterates are those of the C++ implementation (without the
## early stop on slow convergence). For "gradient", this is a basic projected
## gradient ascent in U = kappa Z / sum(X) with Armijo backtracking: it reaches
## the same maximum as blvim() when the latter is unique, but not with the
## same iterates.
r_blvim <- function(costs, X, alpha, beta, Z_init,
                    kappa = 1,
                    algorithm = c("gradient", "linear", "quadratic"),
                    epsilon = 0.01,
                    iter_max = 50000,
                    precision = 1e-6) {
  algorithm <- match.arg(algorithm)
  kappa <- rep_len(kappa, ncol(costs))
  if (algorithm == "gradient") {
    r_gradient(costs, X, alpha, beta, Z_init, kappa, iter_max, precision)
  } else {
    r_blv(
      costs, X, alpha, beta, Z_init, kappa, algorithm == "quadratic",
      epsilon, iter_max, precision
    )
  }
}

r_blv <- function(costs, X, alpha, beta, Z_init, kappa, quadratic,
                  epsilon, iter_max, precision) {
  X_tot <- sum(X)
  Z <- Z_init
  converged <- FALSE
  for (iter in 0:iter_max) {
    if (any(!is.finite(Z)) || any(Z < 0)) {
      break
    }
    Y <- r_flows(costs, X, alpha, beta, Z)
    D <- colSums(Y)
    gap <- r_gap(Z, D, kappa)
    constraint_residual <- if (quadratic) {
      abs(sum(kappa * Z) - X_tot) / X_tot
    } else {
      0
    }
    if (max(gap$gap / (1 + gap$scale), constraint_residual) <= precision) {
      converged <- TRUE
      break
    }
    if (iter == iter_max) {
      break
    }
    delta_Z <- D / kappa - Z
    if (quadratic) {
      delta_Z <- delta_Z * Z
    }
    Z <- Z + epsilon * delta_Z
  }
  model <- new_sim(Y, Z, TRUE, NULL, NULL, iteration = iter)
  model$iterations <- iter
  model$gap <- gap$gap
  model$constraint_residual <- constraint_residual
  model$converged <- converged
  model
}

r_gradient <- function(costs, X, alpha, beta, Z_init, kappa, iter_max,
                       precision, rho_init = 0.5, shrink = 0.5,
                       armijo = 1e-4) {
  X_tot <- sum(X)
  U <- r_project_simplex(kappa * Z_init / X_tot)
  log_W <- -beta * costs
  log_W <- sweep(log_W, 2, alpha * log(kappa))
  W <- exp(log_W - apply(log_W, 1, max))
  converged <- FALSE
  for (iter in 0:iter_max) {
    A <- drop(W %*% U^alpha)
    g <- U^(alpha - 1) * drop(crossprod(W, X / A))
    g[U == 0] <- 0
    lambda <- sum(g * U)
    gap <- max(g) - lambda
    if (gap <= precision * (1 + max(1, abs(lambda), max(abs(g))))) {
      converged <- TRUE
      break
    }
    if (iter == iter_max) {
      break
    }
    rho <- rho_init
    repeat {
      ## step along the gradient of the potential per unit of production
      U_new <- r_project_simplex(U + rho * (g - lambda) / X_tot)
      step <- U_new - U
      ## increase of the potential computed from the relative changes of A,
      ## as in the C++ code: the difference of the two potentials cancels
      ## near the maximum and the line search could fail on some platforms
      A_new <- drop(W %*% U_new^alpha)
      increase <- sum(X * log1p((A_new - A) / A)) / alpha
      if (increase >= armijo * sum(g * step) || rho < 1e-12) {
        break
      }
      rho <- rho * shrink
    }
    U <- U_new
  }
  Z <- X_tot * U / kappa
  model <- new_sim(r_flows(costs, X, alpha, beta, Z), Z, TRUE, NULL, NULL,
    iteration = iter
  )
  model$iterations <- iter
  model$gap <- gap
  model$converged <- converged
  model
}
