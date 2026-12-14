## Stability of the equilibria and sensitivity to the parameters (see
## vignette("stability"))

#' Restricted model on the active destinations of a sim_blvim
#'
#' Computes the model restricted to the active destinations of a `sim_blvim`
#' object: the shares P (n x m) and the quantities needed by the stability and
#' sensitivity analyses. Here n is the number of origins, p the number of
#' destinations and m the number of active destinations.
#'
#' @param sim a `sim_blvim` object
#' @param active_tolerance a positive number: a destination is active when its
#'   rescaled attractiveness is larger than `active_tolerance` (see
#'   `sim_active()`)
#' @returns a list with the following elements:
#'
#'   - `active`: a logical vector of length p identifying the active
#'     destinations, named after the destinations (see `sim_active()`);
#'   - `alpha`, `beta`: the parameters of the model;
#'   - `X`: the productions of the origins (length n);
#'   - `Z`: the attractivenesses of the active destinations (length m);
#'   - `kappa`: the conversion factors of all the destinations (length p);
#'   - `Z_all`: the attractivenesses of all the destinations (length p);
#'   - `converged`: `TRUE` when the model converged, `FALSE` otherwise;
#'   - `costs`: the cost matrix (n x p);
#'   - `log_S`: the logarithms of the sums over the active destinations
#'     S_i = sum_j W_ij Z_j^alpha, where W_ij = exp(-beta c_ij) (length n);
#'   - `P`: the shares P_ij = W_ij Z_j^alpha / S_i of the active destinations
#'     (n x m).
#'
#'   `log_S` and `P` are computed without underflow at large `beta` (see
#'   `log_s_origins()` and `model_shares()`).
#' @noRd
restricted_model <- function(sim, active_tolerance) {
  active <- sim_active(sim, active_tolerance = active_tolerance)
  alpha <- return_to_scale(sim)
  beta <- inverse_cost(sim)
  Z <- attractiveness(sim)[active]
  costs <- costs(sim)
  active_costs <- costs[, active, drop = FALSE]
  log_S <- log_s_origins(active_costs, alpha, beta, Z)
  P <- model_shares(active_costs, beta, Z, log_S, alpha)
  list(
    active = active,
    alpha = alpha,
    beta = beta,
    X = production(sim),
    Z = Z,
    kappa = sim_conversion(sim),
    Z_all = attractiveness(sim),
    converged = isTRUE(sim_converged(sim)),
    costs = costs,
    log_S = log_S,
    P = P
  )
}

#' Normalise an eigenvector
#'
#' Normalises a vector to a unit Euclidean norm, with its largest component (in
#' absolute value) positive.
#'
#' @param v a non zero numeric vector
#' @returns the normalised vector: `v` divided by its Euclidean norm, and
#'   multiplied by -1 when its largest component (in absolute value) is
#'   negative
#' @noRd
normalise_mode <- function(v) {
  v <- v / sqrt(sum(v^2))
  if (v[which.max(abs(v))] < 0) {
    v <- -v
  }
  v
}

#' Spectrum of the linear dynamics on the tangent space
#'
#' Computes the eigenvalues and eigenvectors of the Jacobian
#' J = diag(Z / kappa) H of the linear dynamics restricted to the tangent space
#' T = {v : kappa^T v = 0}, as the symmetric generalised problem
#' Q^T H Q y = lambda Q^T diag(kappa / Z) Q y, with Q an orthonormal basis of
#' T. Here H = diag(1 / Z) JG, symmetrised to remove rounding errors.
#'
#' @param JG the Jacobian of the residual map G = D - kappa Z of the model
#'   restricted to the active destinations (m x m, where m is the number of
#'   active destinations), as computed by `residual_jacobian()`
#' @param Z the attractivenesses of the active destinations (length m)
#' @param kappa the conversion factors of the active destinations (length m)
#' @returns a list with two elements: `values`, the m - 1 eigenvalues in
#'   decreasing order, and `vectors`, an m x (m - 1) matrix whose columns are
#'   the corresponding eigenvectors (in the coordinates of the active
#'   destinations), normalised by `normalise_mode()`. With fewer than two
#'   active destinations, `values` is empty and `vectors` has no column
#' @noRd
tangent_spectrum <- function(JG, Z, kappa) {
  m <- length(Z)
  if (m < 2) {
    return(list(values = numeric(0), vectors = matrix(0, m, 0)))
  }
  H <- JG / Z
  H <- (H + t(H)) / 2
  Q <- qr.Q(qr(cbind(kappa, diag(m))))[, -1, drop = FALSE]
  A <- crossprod(Q, H %*% Q)
  R <- chol(crossprod(Q, (kappa / Z) * Q))
  R_inv <- backsolve(R, diag(m - 1))
  S <- crossprod(R_inv, A %*% R_inv)
  decomposition <- eigen((S + t(S)) / 2, symmetric = TRUE)
  vectors <- Q %*% R_inv %*% decomposition$vectors
  vectors <- apply(vectors, 2, normalise_mode)
  list(
    values = decomposition$values,
    vectors = matrix(vectors, nrow = m)
  )
}

#' Transverse rates of the inactive destinations
#'
#' Computes the linear rates of the inactive destinations under the linear
#' dynamics: alpha D_j / (kappa_j Z_j) - 1, evaluated at Z_j = 0 for
#' alpha >= 1. The rates are then -1 for alpha > 1 and, for alpha = 1, the
#' derivative dD_j / dZ_j at Z_j = 0 divided by kappa_j, minus 1. For
#' alpha < 1, the rate is evaluated at the attractiveness of the destination,
#' below the activity threshold but positive at an equilibrium. It is `Inf`
#' for a zero attractiveness, unless the model converged (the rate is then
#' alpha - 1), and -1 for a destination that no origin reaches.
#'
#' @param model the restricted model of a `sim_blvim` object, as returned by
#'   `restricted_model()`
#' @returns a numeric vector of rates, one per inactive destination, named
#'   after the destinations when they have names (empty when all the
#'   destinations are active)
#' @noRd
transverse_rates <- function(model) {
  inactive <- !model$active
  if (!any(inactive)) {
    return(stats::setNames(numeric(0), character(0)))
  }
  if (model$alpha > 1) {
    rates <- rep(-1, sum(inactive))
  } else if (model$alpha == 1) {
    ## dD_j / dZ_j at Z_j = 0, divided by kappa_j, minus 1
    log_inflow <- log_received_flow(
      model$costs[, inactive, drop = FALSE], model$X, model$beta, model$log_S
    )
    rates <- exp(log_inflow - log(model$kappa[inactive])) - 1
  } else {
    ## the "inactive" destinations are below the activity threshold but
    ## positive at an equilibrium: their rate is then close to alpha - 1. It is
    ## infinite for a zero attractiveness (Z_j^(alpha - 1) = Inf), unless the
    ## model converged: the zero is then a positive value that underflowed
    ## (only the Newton method converges for alpha < 1 with zeros). A
    ## destination that no origin reaches receives no flow: its rate is -1
    Z_inactive <- model$Z_all[inactive]
    log_inflow <- log_received_flow(
      model$costs[, inactive, drop = FALSE], model$X, model$beta, model$log_S
    )
    rates <- model$alpha * exp((model$alpha - 1) * log(Z_inactive) +
      log_inflow - log(model$kappa[inactive])) - 1
    if (model$converged) {
      rates[Z_inactive == 0] <- model$alpha - 1
    }
    rates[log_inflow == -Inf] <- -1
  }
  stats::setNames(as.vector(rates), names(model$active)[inactive])
}

#' Stability of an equilibrium of the Harris and Wilson model
#'
#' The function analyses the linear stability of the equilibrium computed by
#' [blvim()] under the linear Boltzmann-Lotka-Volterra dynamics. It returns `NA`
#' when applied to spatial interaction models for which the dynamics is not
#' defined.
#'
#' The stability of an equilibrium is analysed with respect to the continuous
#' version of the `"linear"` dynamics of [blvim()],
#'
#' \deqn{\frac{dZ_j}{dt}=\frac{D_j}{\kappa_j}-Z_j,}
#'
#' with a time unit of \eqn{1/\epsilon} iterations. The equilibria that are
#' linearly stable for this dynamics are exactly the strict local maxima of the
#' potential ([sim_potential()]). This also holds for other dynamics, such as
#' the `"quadratic"` one, but the speed at which an equilibrium attracts the
#' perturbed configurations depends on the dynamics (see
#' `vignette("stability")`).
#'
#' For the linear dynamics, the weighted sum \eqn{\sum_j \kappa_j Z_j} relaxes
#' towards the total production at rate 1, whatever the configuration. The
#' function therefore reports the eigenvalues of the Jacobian of the dynamics
#' restricted to the active destinations (see [sim_residual_jacobian()]) and to
#' the perturbations that leave this sum unchanged,
#' \eqn{\{\mathbf{v}:\sum_j \kappa_j v_j=0\}}. They are real and larger than or
#' equal to \eqn{-1}. In addition, each inactive destination has a transverse
#' rate: \eqn{-1} for \eqn{\alpha>1} and the KKT margin of the destination for
#' \eqn{\alpha=1}. For \eqn{\alpha<1}, the attractivenesses are all positive
#' at an equilibrium, but some can be astronomically small: the destinations
#' below `active_tolerance` (see [sim_active()]) are analysed separately, with
#' the rate
#' \eqn{\alpha D_j/(\kappa_j Z_j)-1}, close to \eqn{\alpha-1} at an
#' equilibrium. This rate is `Inf` (unstable) for a zero attractiveness,
#' except in a converged model, where a zero is a positive value too small to be
#' represented (for \eqn{\alpha} very close to one) and has the rate
#' \eqn{\alpha-1}. The analysis is thus restricted to the destinations above
#' `active_tolerance` for \eqn{\alpha<1} too, although the maximum of the
#' potential is then unique and interior: the tiny destinations only
#' contribute their transverse rates, and their negligible flows are left out
#' of the restricted model, whose eigenvalues neglect their coupling with the
#' other destinations.
#'
#' The stability margin is the largest of all these rates. When it is negative,
#' the equilibrium is stable and \eqn{-1/\text{margin}} is its slowest
#' relaxation time. After a small perturbation, the deviation from the
#' equilibrium is a combination of the eigenvectors, each one decaying at the
#' rate given by its eigenvalue, so that the deviation ends up along the
#' eigenvector of the largest eigenvalue: the slowest direction of return to
#' the equilibrium. When the equilibrium loses its stability, this eigenvector
#' gives the direction in which the attractivenesses start to reorganise. See
#' `vignette("stability")` for an interpretation of the eigenvectors.
#'
#' The analysis is meaningful at an equilibrium only, i.e. for a converged
#' model (see [sim_converged()]).
#'
#' The printed representation of the result is a summary of the analysis
#' (status, number of active destinations, stability margin, slowest
#' relaxation time and largest eigenvalues). `summary()` returns the result
#' itself, so that it prints the same summary.
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or a
#'   collection of spatial interaction models (an object of class `sim_list`)
#' @param tolerance rates whose absolute value is smaller than `tolerance` are
#'   considered as zero (default `1e-6`)
#' @inheritParams sim_residual_jacobian
#' @param ... additional parameters
#'
#' @returns an object of class `sim_stability`, a list with the following
#'   components, or `NA` when the stability cannot be analysed. For a
#'   `sim_list`, a list of such objects, one per model.
#'
#'   - `eigenvalues`: the eigenvalues of the Jacobian of the linear dynamics
#'   restricted to the active destinations and to the perturbations that leave
#'   \eqn{\sum_j \kappa_j Z_j} unchanged, in decreasing order
#'   - `eigenvectors`: a matrix whose columns are the corresponding
#'   eigenvectors, normalised to a unit Euclidean norm, with one row per
#'   destination (zero for the inactive ones)
#'   - `transverse`: the transverse rates of the inactive destinations
#'   - `margin`: the stability margin, the largest eigenvalue or transverse rate
#'   - `slowest_direction`: the eigenvector of the largest eigenvalue, i.e. the
#'   first column of `eigenvectors` (`NA` with less than two active
#'   destinations)
#'   - `index`: the number of rates larger than `tolerance`
#'   - `stable`: `TRUE` if the margin is smaller than `-tolerance`, `FALSE` if
#'   it is larger than `tolerance` and `NA` otherwise (degenerate case)
#'   - `active`: a logical vector identifying the active destinations
#'   - `positions`: the positions of the destinations (see
#'   [destination_positions()]), used by [autoplot.sim_stability()]
#'   - `variables`: the variables of the destinations (see
#'   [destination_variables()]), used by [fortify.sim_stability()]
#'
#' @seealso [sim_stability_margin()], [sim_sensitivity()],
#'   [sim_residual_jacobian()], [sim_potential()] and
#'   [autoplot.sim_stability()] for graphical representations
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
#'   bipartite = FALSE
#' )
#' stability <- sim_stability(model)
#' stability
#' stability$eigenvalues
#' stability$slowest_direction
sim_stability <- function(sim, ...) {
  UseMethod("sim_stability")
}

#' @export
#' @rdname sim_stability
sim_stability.sim <- function(sim, ...) {
  NA
}

#' @export
#' @rdname sim_stability
sim_stability.sim_blvim <- function(sim, tolerance = 1e-6,
                                    active_tolerance = NULL, ...) {
  active_tolerance <- model_active_tolerance(sim, active_tolerance)
  check_positive_number(tolerance)
  local_blas_threads(length(attractiveness(sim)))
  model <- restricted_model(sim, active_tolerance)
  active <- model$active
  JG <- residual_jacobian(
    model$costs[, active, drop = FALSE], model$X, model$alpha,
    model$beta, model$Z, model$kappa[active],
    log_s = model$log_S, P = model$P
  )
  spectrum <- tangent_spectrum(JG, model$Z, model$kappa[active])
  eigenvectors <- matrix(0,
    nrow = length(active), ncol = length(spectrum$values),
    dimnames = list(names(active), NULL)
  )
  eigenvectors[active, ] <- spectrum$vectors
  transverse <- transverse_rates(model)
  rates <- c(spectrum$values, transverse)
  margin <- if (length(rates) > 0) max(rates) else NA_real_
  if (length(spectrum$values) > 0) {
    slowest_direction <- eigenvectors[, 1]
  } else {
    slowest_direction <- stats::setNames(
      rep(NA_real_, length(active)), names(active)
    )
  }
  stable <- if (is.na(margin) || abs(margin) <= tolerance) {
    NA
  } else {
    margin < 0
  }
  structure(
    list(
      eigenvalues = spectrum$values,
      eigenvectors = eigenvectors,
      transverse = transverse,
      margin = margin,
      slowest_direction = slowest_direction,
      index = sum(rates > tolerance),
      stable = stable,
      active = active,
      positions = destination_positions(sim),
      variables = destination_variables(sim)
    ),
    class = c("sim_stability", "list")
  )
}

#' @export
#' @rdname sim_stability
sim_stability.sim_list <- function(sim, ...) {
  lapply(sim, sim_stability, ...)
}

#' @export
format.sim_stability <- function(x, ...) {
  n_active <- sum(x$active)
  n_dest <- length(x$active)
  margin <- signif(x$margin, 4)
  status <- if (is.na(x$stable)) {
    "degenerate (a rate is numerically zero)"
  } else if (x$stable) {
    "stable (strict local maximum of the potential)"
  } else {
    paste0("unstable (", x$index, " positive rate", if (x$index > 1) "s", ")")
  }
  cli::cli_format_method({
    cli::cli_h2("Stability under the linear dynamics")
    cli::cli_ul()
    cli::cli_li("Status: {status}.")
    cli::cli_li("Active destinations: {.val {n_active}} out of {.val {n_dest}}.")
    if (!is.na(x$margin)) {
      cli::cli_li("Stability margin: {.val {margin}}.")
      if (x$margin < 0) {
        cli::cli_li("Slowest relaxation time: {.val {signif(-1 / x$margin, 4)}}.")
      }
    }
    if (length(x$eigenvalues) > 0) {
      shown <- paste(signif(utils::head(x$eigenvalues, 5), 4), collapse = ", ")
      if (length(x$eigenvalues) > 5) {
        shown <- paste0(shown, " (and ", length(x$eigenvalues) - 5, " more)")
      }
      cli::cli_li("Largest eigenvalues: {shown}.")
    }
    cli::cli_end()
  })
}

#' @export
print.sim_stability <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}

#' @export
#' @param object an object of class `sim_stability` produced by
#'   `sim_stability()`
#' @rdname sim_stability
summary.sim_stability <- function(object, ...) {
  object
}

#' Stability margin of an equilibrium of the Harris and Wilson model
#'
#' The function returns the stability margin of the equilibrium computed by
#' [blvim()], as defined by [sim_stability()]: a negative value means that the
#' equilibrium is stable, and the closer to zero, the slower the return to the
#' equilibrium after a small perturbation. The margin reaches zero when the
#' equilibrium loses its stability. The function returns `NA` when applied to
#' spatial interaction models for which the stability cannot be analysed.
#'
#' @inheritParams sim_stability
#' @param ... additional parameters passed to [sim_stability()]
#' @returns the stability margin of the model, or a numeric vector with one value
#'   per model for a `sim_list`
#' @seealso [sim_stability()], [grid_sim_stability_margin()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
#'   bipartite = FALSE
#' )
#' sim_stability_margin(model)
sim_stability_margin <- function(sim, ...) {
  UseMethod("sim_stability_margin")
}

#' @export
sim_stability_margin.sim <- function(sim, ...) {
  NA_real_
}

#' @export
sim_stability_margin.sim_blvim <- function(sim, ...) {
  sim_stability(sim, ...)$margin
}

#' @export
sim_stability_margin.sim_list <- function(sim, ...) {
  vapply(sim, sim_stability_margin, numeric(1), ...)
}

#' Compute the stability margins of a collection of spatial interaction models
#'
#' The function reports the stability margin of each spatial interaction model
#' of its `sim_list` parameter (see [sim_stability_margin()]): a negative
#' value means that the equilibrium is stable.
#'
#' Note that [sim_stability_margin()] is generic and can be applied directly to
#' `sim_list` objects. The current function is provided to be explicit in R code
#' about what is a single model and what is a collection of models (using
#' function names that start with `"grid_"`).
#'
#' @param sim a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @param ... additional parameters passed to [sim_stability()]
#' @returns a numeric vector of stability margins, one per spatial interaction
#'   model (`NA` for models without a stability analysis)
#' @seealso [sim_stability_margin()], [sim_stability()], [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000 ## convert to km
#' production <- rep(1, 10)
#' attractiveness <- rep(1, 10)
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   bipartite = FALSE
#' )
#' grid_sim_stability_margin(all_flows)
grid_sim_stability_margin <- function(sim, ...) {
  sim_stability_margin(sim, ...)
}

#' Sensitivity of an equilibrium of the Harris and Wilson model to its
#' parameters
#'
#' The function computes the derivatives of the attractivenesses at the
#' equilibrium computed by [blvim()] with respect to the parameters
#' \eqn{\alpha} ([return_to_scale()]) and \eqn{\beta} ([inverse_cost()]). It
#' returns `NA` when applied to spatial interaction models for which the
#' equilibrium is not defined.
#'
#' At a strict local maximum of the potential, the equilibrium
#' \eqn{\mathbf{Z}^*} is a smooth function of the parameters. Its derivative
#' with respect to \eqn{\theta} (\eqn{\alpha} or \eqn{\beta}) is given by the
#' implicit function theorem,
#'
#' \deqn{\frac{d\mathbf{Z}^*}{d\theta}=-J_G^{-1}\frac{\partial
#' \mathbf{D}}{\partial\theta},}
#'
#' where \eqn{J_G} is the Jacobian of the residual map
#' ([sim_residual_jacobian()]) and the partial derivatives of the destination
#' flows \eqn{\mathbf{D}} are taken at fixed attractivenesses. The computation is
#' done on the model restricted to the active destinations, as inactive
#' destinations remain inactive for small changes of the parameters (for
#' \eqn{\alpha>1}): their derivatives are zero. For \eqn{\alpha<1}, all the
#' attractivenesses are positive at the equilibrium, but the destinations
#' below `active_tolerance` (see [sim_active()]) are also left out of the
#' restricted model, with their negligible flows, as in [sim_stability()]:
#' their derivatives are set to zero. The derivatives satisfy
#' \eqn{\sum_j\kappa_j dZ^*_j/d\theta=0}, as \eqn{\sum_j\kappa_j Z^*_j} is equal
#' to the total production whatever the parameters.
#'
#' The derivatives become large close to a bifurcation, when the stability
#' margin ([sim_stability_margin()]) approaches zero. If \eqn{J_G} is singular,
#' the derivatives are `NA` with a warning. The analysis is meaningful at an
#' equilibrium only, i.e. for a converged model (see [sim_converged()]). See
#' `vignette("stability")` for details.
#'
#' @section Other parameters and elasticities:
#'
#' The second parameter can be changed with `cost_parameter`:
#'
#' - `"beta"` (default): the derivatives with respect to \eqn{\alpha} (at fixed
#'   \eqn{\beta}) and to \eqn{\beta} (at fixed \eqn{\alpha});
#' - `"cost_scale"`: the derivative with respect to the cost scale
#'   \eqn{1/\beta} (at fixed \eqn{\alpha}), in units of attractiveness per
#'   unit of cost, \eqn{dZ^*_j/d(1/\beta)=-\beta^2dZ^*_j/d\beta}. The
#'   derivative with respect to \eqn{\alpha} does not change;
#' - `"beta/alpha"`: the derivatives in the parameters \eqn{\alpha} and
#'   \eqn{\gamma=\beta/\alpha}. As the probability of a trip from \eqn{i} to
#'   \eqn{j} is proportional to \eqn{(Z_j\exp(-\gamma c_{ij}))^\alpha},
#'   \eqn{\gamma} sets the weights \eqn{Z_j\exp(-\gamma c_{ij})} of the
#'   destinations and \eqn{\alpha} how strongly the trips concentrate on the
#'   destinations of largest weight. A change of \eqn{\alpha} at fixed
#'   \eqn{\beta} changes both, which is why the derivatives with respect to
#'   \eqn{\alpha} and \eqn{\beta} are often strongly (negatively)
#'   correlated. Here, the derivative with respect to \eqn{\alpha} is taken
#'   at fixed \eqn{\gamma}, \eqn{dZ^*_j/d\alpha+\gamma dZ^*_j/d\beta}, and
#'   the derivative with respect to \eqn{\gamma} at fixed \eqn{\alpha},
#'   \eqn{\alpha dZ^*_j/d\beta}.
#'
#' With `elasticity = TRUE`, the function returns the elasticities
#' \eqn{(dZ^*_j/d\theta)(\theta/Z^*_j)} instead of the derivatives: the
#' relative change of the attractiveness per relative change of the
#' parameter (e.g. in percents per percent). They do not depend on the units
#' of the costs and of the attractivenesses, and can be compared between the
#' parameters and between the destinations. They are defined for the active
#' destinations only: those of the inactive destinations are set to zero, as
#' their attractiveness remains zero. The elasticities with respect to
#' \eqn{1/\beta} are the opposite of those with respect to \eqn{\beta}, and
#' those with respect to \eqn{\beta/\alpha} are equal to them; with
#' `cost_parameter = "beta/alpha"`, the elasticity with respect to
#' \eqn{\alpha} is the sum of the elasticities with respect to \eqn{\alpha}
#' and \eqn{\beta} of the default parameters: the relative change of the
#' attractiveness when both parameters increase by the same percentage.
#'
#' @inheritParams sim_stability
#' @inheritParams sim_residual_jacobian
#' @param cost_parameter the second parameter of the derivatives: `"beta"`
#'   (default), `"cost_scale"` (\eqn{1/\beta}) or `"beta/alpha"` (see the
#'   Other parameters and elasticities section)
#' @param elasticity if `TRUE`, the function returns the elasticities of the
#'   attractivenesses instead of their derivatives (see the Other parameters
#'   and elasticities section). Defaults to `FALSE`
#' @returns an object of class `sim_sensitivity`: a \eqn{p\times 2} matrix,
#'   where \eqn{p} is the number of destinations, with columns `alpha` and
#'   `beta` (or the column named by `cost_parameter`) containing the
#'   derivatives (or the elasticities) of the attractivenesses with respect
#'   to the corresponding parameter, or `NA` when the equilibrium is not
#'   defined. The positions and the variables of the destinations (see
#'   [destination_positions()] and [destination_variables()]) are kept in the
#'   `positions` and `variables` attributes for [autoplot.sim_sensitivity()]
#'   and [fortify.sim_sensitivity()], and the `elasticity` attribute says
#'   whether the values are elasticities. For a `sim_list`, a list of such
#'   objects, one per model.
#' @seealso [sim_stability()], [sim_residual_jacobian()], [attractiveness()]
#'   and [autoplot.sim_sensitivity()] for graphical representations
#' @export
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
#'   bipartite = FALSE
#' )
#' sim_sensitivity(model)
#' ## in percents per percent, the return to scale at a fixed beta / alpha
#' sim_sensitivity(model, cost_parameter = "beta/alpha", elasticity = TRUE)
sim_sensitivity <- function(sim, ...) {
  UseMethod("sim_sensitivity")
}

#' @export
#' @rdname sim_sensitivity
sim_sensitivity.sim <- function(sim, ...) {
  NA
}

#' @export
#' @rdname sim_sensitivity
sim_sensitivity.sim_blvim <- function(sim, active_tolerance = NULL,
                                      cost_parameter = c(
                                        "beta", "cost_scale",
                                        "beta/alpha"
                                      ),
                                      elasticity = FALSE, ...) {
  cost_parameter <- rlang::arg_match(cost_parameter)
  check_flag(elasticity)
  active_tolerance <- model_active_tolerance(sim, active_tolerance)
  local_blas_threads(length(attractiveness(sim)))
  model <- restricted_model(sim, active_tolerance)
  active <- model$active
  costs <- model$costs[, active, drop = FALSE]
  XP <- model$X * model$P
  ## partial derivatives of D at fixed Z; the shares are zero for the
  ## infinite costs, which are set to zero to avoid 0 * Inf = NaN
  finite_costs <- costs
  finite_costs[is.infinite(finite_costs)] <- 0
  mean_cost <- rowSums(model$P * finite_costs)
  dD_dbeta <- -colSums(XP * (finite_costs - mean_cost))
  log_Z <- log(model$Z)
  mean_log_Z <- as.vector(model$P %*% log_Z)
  dD_dalpha <- colSums(XP * outer(-mean_log_Z, log_Z, "+"))
  JG <- residual_jacobian(
    costs, model$X, model$alpha, model$beta, model$Z,
    model$kappa[active],
    log_s = model$log_S, P = model$P
  )
  result <- matrix(0,
    nrow = length(active), ncol = 2,
    dimnames = list(names(active), c("alpha", "beta"))
  )
  derivatives <- tryCatch(
    -solve(JG, cbind(dD_dalpha, dD_dbeta)),
    error = function(e) {
      cli::cli_warn(c(
        "The Jacobian of the residual map is singular.",
        "i" = "The derivatives are set to {.code NA}."
      ))
      NA_real_
    }
  )
  result[active, ] <- derivatives
  result <- sensitivity_parametrisation(
    result, model$alpha, model$beta, cost_parameter
  )
  if (elasticity) {
    value <- c(
      alpha = model$alpha, beta = model$beta, cost_scale = 1 / model$beta,
      "beta/alpha" = model$beta / model$alpha
    )[colnames(result)]
    result[active, ] <- sweep(result[active, , drop = FALSE], 2, value, "*") /
      model$Z
  }
  structure(result,
    class = "sim_sensitivity",
    positions = destination_positions(sim),
    variables = destination_variables(sim),
    elasticity = elasticity
  )
}

#' Derivatives of the attractivenesses in another parametrisation
#'
#' Turns the derivatives of the attractivenesses with respect to `alpha` (at
#' fixed `beta`) and `beta` (at fixed `alpha`) into the derivatives in the
#' parameters `alpha` and `cost_parameter` (see the Other parameters and
#' elasticities section of [sim_sensitivity()]), by the chain rule.
#'
#' @param derivatives a matrix with one row per destination and the columns
#'   `alpha` and `beta`
#' @param alpha,beta the parameters of the model
#' @param cost_parameter `"beta"`, `"cost_scale"` or `"beta/alpha"`
#' @returns a matrix with one row per destination and the columns `alpha` and
#'   `cost_parameter`
#' @noRd
sensitivity_parametrisation <- function(derivatives, alpha, beta,
                                        cost_parameter) {
  d_alpha <- derivatives[, "alpha"]
  d_beta <- derivatives[, "beta"]
  result <- switch(cost_parameter,
    beta = cbind(d_alpha, d_beta),
    cost_scale = cbind(d_alpha, -beta^2 * d_beta),
    "beta/alpha" = cbind(d_alpha + beta / alpha * d_beta, alpha * d_beta)
  )
  dimnames(result) <- list(rownames(derivatives), c("alpha", cost_parameter))
  result
}

#' @export
print.sim_sensitivity <- function(x, ...) {
  print(unclass_sensitivity(x), ...)
  invisible(x)
}

#' Summary of the sensitivity of an equilibrium to its parameters
#'
#' This function summarises the derivatives (or the elasticities) of the
#' attractivenesses computed by [sim_sensitivity()]: the destinations whose
#' attractiveness is the most sensitive to each parameter, and the
#' correlation between the two parameters.
#'
#' The most sensitive destinations to a parameter are those of largest
#' absolute derivative (or elasticity); their values keep their sign: as
#' \eqn{\sum_j\kappa_j Z^*_j} does not depend on the parameters, some
#' attractivenesses increase when others decrease. The correlation is the
#' Pearson correlation of the two columns over the destinations with a
#' nonzero value (the inactive destinations have zero derivatives), computed
#' with at least three such destinations. A strong negative correlation
#' between the derivatives with respect to \eqn{\alpha} and \eqn{\beta}
#' means that the two parameters act mostly in opposite directions on the
#' same destinations: `cost_parameter = "beta/alpha"` in [sim_sensitivity()]
#' separates their effects (see its Other parameters and elasticities
#' section).
#'
#' @param object an object of class `sim_sensitivity` produced by
#'   [sim_sensitivity()]
#' @param top the number of most sensitive destinations given for each
#'   parameter (defaults to 5)
#' @param ... additional parameters (not used currently)
#'
#' @returns an object of class `summary_sim_sensitivity` and `list` with the
#'   following elements:
#'
#'   - `parameters`: the names of the two parameters (`alpha` and `beta`, or
#'     the cost parameter of [sim_sensitivity()]);
#'   - `elasticity`: whether the values are elasticities;
#'   - `n_destinations`: the number of destinations;
#'   - `n_nonzero`: the number of destinations with a nonzero value (`NA`
#'     when the derivatives are `NA`, for a singular Jacobian);
#'   - `correlation`: the correlation between the two parameters (see
#'     details), `NA` with less than three destinations with a nonzero value;
#'   - `most_sensitive`: a list with one data frame per parameter (named by
#'     the parameters), with the columns `destination` (name, or index when
#'     the destinations have no names) and `value`, for the `top`
#'     destinations of largest absolute value, by decreasing absolute value
#'     (`NULL` when the derivatives are `NA`).
#' @seealso [sim_sensitivity()], [autoplot.sim_sensitivity()]
#' @export
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' attractiveness <- rep(1, 15)
#' model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
#'   bipartite = FALSE,
#'   destination_data = list(names = french_cities$name[1:15])
#' )
#' summary(sim_sensitivity(model))
#' summary(sim_sensitivity(model, cost_parameter = "beta/alpha",
#'   elasticity = TRUE
#' ), top = 3)
summary.sim_sensitivity <- function(object, top = 5, ...) {
  check_count(top, positive = TRUE)
  values <- unclass_sensitivity(object)
  parameters <- colnames(values)
  destinations <- rownames(values)
  if (is.null(destinations)) {
    destinations <- seq_len(nrow(values))
  }
  defined <- !anyNA(values)
  nonzero <- rowSums(values != 0) > 0
  most_sensitive <- NULL
  correlation <- NA_real_
  if (defined) {
    most_sensitive <- lapply(parameters, function(parameter) {
      value <- values[, parameter]
      kept <- order(abs(value), decreasing = TRUE)
      kept <- utils::head(kept[value[kept] != 0], top)
      data.frame(destination = destinations[kept], value = unname(value[kept]))
    })
    names(most_sensitive) <- parameters
    if (sum(nonzero) >= 3) {
      correlation <- stats::cor(values[nonzero, 1], values[nonzero, 2])
    }
  }
  structure(
    list(
      parameters = parameters,
      elasticity = isTRUE(attr(object, "elasticity")),
      n_destinations = nrow(values),
      n_nonzero = if (defined) sum(nonzero) else NA_integer_,
      correlation = correlation,
      most_sensitive = most_sensitive
    ),
    class = c("summary_sim_sensitivity", "list")
  )
}

#' @export
format.summary_sim_sensitivity <- function(x, ...) {
  kind <- if (x$elasticity) "Elasticities" else "Derivatives"
  tables <- lapply(names(x$most_sensitive), function(parameter) {
    table <- x$most_sensitive[[parameter]]
    table$value <- signif(table$value, 4)
    names(table)[2] <- parameter
    c(
      cli::cli_format_method(
        cli::cli_h3("Most sensitive destinations to {.field {parameter}}")
      ),
      utils::capture.output(print(table, row.names = FALSE))
    )
  })
  c(
    cli::cli_format_method({
      cli::cli_h2("Sensitivity of the equilibrium to its parameters")
      list_id <- cli::cli_ul()
      cli::cli_li(
        "{kind} of the attractivenesses with respect to
{.field {x$parameters[1]}} and {.field {x$parameters[2]}}."
      )
      if (is.na(x$n_nonzero)) {
        cli::cli_li(
          "{cli::symbol$warning} The derivatives are not defined (singular
Jacobian)."
        )
      } else {
        cli::cli_li(
          "Destinations with a nonzero value: {.val {x$n_nonzero}} out of
{.val {x$n_destinations}}."
        )
        if (!is.na(x$correlation)) {
          cli::cli_li(
            "Correlation between {.field {x$parameters[1]}} and
{.field {x$parameters[2]}}: {.val {signif(x$correlation, 3)}}."
          )
        }
      }
      cli::cli_end(list_id)
    }),
    unlist(tables)
  )
}

#' @export
#' @param x an object of class `summary_sim_sensitivity` produced by
#'   [summary.sim_sensitivity()]
#' @rdname summary.sim_sensitivity
print.summary_sim_sensitivity <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}

#' Matrix of derivatives of a sim_sensitivity object
#'
#' Returns the matrix of derivatives of a `sim_sensitivity` object, without
#' its class and its `positions` and `variables` attributes.
#'
#' @param x an object of class `sim_sensitivity` produced by
#'   `sim_sensitivity()`
#' @returns a numeric matrix with one row per destination and two columns,
#'   `alpha` and the cost parameter
#' @noRd
unclass_sensitivity <- function(x) {
  attr(x, "positions") <- NULL
  attr(x, "variables") <- NULL
  attr(x, "elasticity") <- NULL
  unclass(x)
}

#' @export
#' @rdname sim_sensitivity
sim_sensitivity.sim_list <- function(sim, ...) {
  lapply(sim, sim_sensitivity, ...)
}
