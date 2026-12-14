#' Control parameters for the blvim algorithms
#'
#' This function returns a list of parameters used to tune the projected
#' gradient ascent of [blvim()], used by the `"automatic"` algorithm for
#' \eqn{\alpha > 1} and by the `"gradient_z"` algorithm. Most of these
#' parameters control the line search algorithm, which is a standard
#' backtracking method with the Armijo stopping criterion. The
#' `preconditioner` parameter changes the geometry used for the gradient steps.
#' The other algorithms of [blvim()], including the methods used by
#' `"automatic"` for \eqn{\alpha\leq 1} (sequential quadratic programming
#' for \eqn{\alpha=1}, Newton method for \eqn{\alpha<1}), use only the
#' `history` parameter.
#'
#' @param rho_init Initial value of the gradient step in the line search, a
#'   positive number. The step is applied to the rescaled attractivenesses
#'   \eqn{U_j}, which sum to one, along the gradient of the potential per
#'   unit of production, so that it does not depend on the scale of the
#'   productions. It has the same meaning for the gradient ascent of
#'   `"automatic"` and for `"gradient_z"`; see [blvim()].
#' @param shrink Shrink factor for the gradient step in the line search, a
#'   number in \eqn{(0, 1)}.
#' @param sufficient_increase Relative sufficient increase in the line search,
#'   a number in \eqn{(0, 1)}.
#' @param ls_iter_max Maximum number of iterations of the line search, a
#'   positive integer.
#' @param preconditioner `NULL` (default) or a vector of strictly positive
#'   values with one value per destination location. The gradient of the
#'   potential with respect to the variables of the algorithm (the
#'   rescaled attractivenesses \eqn{U_j} for `"automatic"` and the
#'   attractivenesses \eqn{Z_j} for `"gradient_z"`) is multiplied
#'   component-wise by this vector, and trial points are projected onto the
#'   simplex using the corresponding weighted Euclidean norm. The resulting
#'   preconditioner is rescaled to a unit mean in the \eqn{U_j} variables, so
#'   that `rho_init` keeps its meaning. Only the relative values of the
#'   `preconditioner` matter. The preconditioner does not change the solutions
#'   of the problem, but it changes the path followed by the algorithm, and
#'   therefore possibly the local maximum it converges to.
#' @param history A logical scalar. If `TRUE`, all the algorithms (including
#'   `"linear"` and `"quadratic"`) record the history of their iterations,
#'   which can be retrieved with
#'   [sim_history()]. When multiple starting points are used in [blvim()], the
#'   history is kept only for the retained models (the selected one, or all of
#'   them when `keep_runs = TRUE`).
#' @param first_step `NULL` (default) or a positive number: the maximal
#'   Euclidean length of the first step of the gradient ascent, in the
#'   rescaled attractivenesses \eqn{U_j}, which sum to one (the limit applies
#'   to the trial step before its projection onto the simplex: with a
#'   `preconditioner` or the `"gradient_z"` algorithm, the projected step can
#'   be slightly longer). The step then
#'   grows by a factor 1.25 after each step accepted without shrinking, up to
#'   the steps allowed by `rho_init`. A short first step keeps the ascent close
#'   to its starting point: with \eqn{\alpha>1}, a long first step can set
#'   small attractivenesses to zero, from where they cannot grow again. With
#'   `NULL`, the first trial step is given by `rho_init` only, whose effect
#'   depends on the size of the gradient.
#' @returns a list containing the values of the parameters, to be used as the
#'   `control` argument of [blvim()] or [grid_blvim()]
#' @seealso [blvim()], [grid_blvim()], [sim_history()]
#' @references Armijo, Larry (1966), "Minimization of functions having Lipschitz
#'   continuous first partial derivatives", Pacific J. Math. 16 (1): 1–3
#'   \doi{10.2140/pjm.1966.16.1}
#' @export
#' @examples
#' blvim_gradient_control(0.5, 0.7, 1e-4, 25)
#' ## favour moves of the first destination
#' blvim_gradient_control(preconditioner = c(10, rep(1, 9)))
#' ## a first step of length at most 0.001
#' blvim_gradient_control(first_step = 1e-3)
blvim_gradient_control <- function(rho_init = 0.5,
                                   shrink = 0.5,
                                   sufficient_increase = 1e-5,
                                   ls_iter_max = 50,
                                   preconditioner = NULL,
                                   history = FALSE,
                                   first_step = NULL) {
  check_positive_number(rho_init)
  check_fraction(shrink)
  check_fraction(sufficient_increase)
  check_count(ls_iter_max, positive = TRUE)
  valid_preconditioner <- is.null(preconditioner) || (
    is.numeric(preconditioner) && length(preconditioner) > 0 &&
      !anyNA(preconditioner) && all(is.finite(preconditioner)) &&
      all(preconditioner > 0)
  )
  if (!valid_preconditioner) {
    cli::cli_abort(
      c(
        paste(
          "{.arg preconditioner} must be {.code NULL} or a vector of finite",
          "positive numbers"
        ),
        "x" = "{.arg preconditioner} is {.val {head(preconditioner)}}"
      )
    )
  }
  if (!is.null(preconditioner)) {
    preconditioner <- as.double(preconditioner)
  }
  check_flag(history)
  check_number_or_null(first_step)
  list(
    rho_init = rho_init,
    shrink = shrink,
    sufficient_increase = sufficient_increase,
    ls_iter_max = ls_iter_max,
    preconditioner = preconditioner,
    history = history,
    first_step = if (is.null(first_step)) NULL else as.double(first_step)
  )
}

#' User facing data frame of an iteration history
#'
#' Converts the iteration history of the projected ascent into the user facing
#' data frame (the one of `sim_history()`, before the addition of the
#' `blvim_history` class). The merit of the ascent is minus the potential up
#' to a constant: on the simplex `sum(kappa Z) = sum(X)` and
#' `S = sum(X)^alpha A * row_scale`. The histories of the sequential quadratic
#' programming method, of the Newton method and of the
#' Boltzmann-Lotka-Volterra algorithms have the same format and are converted
#' in the same way.
#'
#' @param history the iteration history recorded by the C++ code (component
#'   `history` of the result of `blv_gradient()`, `blv_sqp()`, `blv_newton()`
#'   or `blv()`), a data frame with one row per iteration, of which the columns
#'   `iteration`, `residual`, `merit`, `accepted_scale`, `step_norm`,
#'   `line_search_reductions`, `active` and `minimum_U` are used
#' @param X a vector of origin productions
#' @returns a data frame with one row per iteration and the columns
#'   `iteration`, `gap`, `potential`, `step`, `step_norm`,
#'   `line_search_reductions`, `n_active` and `min_U` (see `sim_history()`)
#' @noRd
ascent_history <- function(history, X) {
  X_tot <- sum(X)
  data.frame(
    iteration = history$iteration,
    gap = history$residual,
    potential = X_tot * log(X_tot) - X_tot - history$merit,
    step = history$accepted_scale,
    step_norm = history$step_norm,
    line_search_reductions = history$line_search_reductions,
    n_active = history$active,
    min_U = history$minimum_U
  )
}

#' Algorithm actually used by blvim()
#'
#' Returns the algorithm actually used by `blvim()`: `"automatic"` selects the
#' projected gradient ascent for `alpha > 1`, the sequential quadratic
#' programming method for `alpha = 1`, where the potential is concave, and the
#' Newton method for `alpha < 1`, where the potential is strictly concave (its
#' maximum is interior and unique). The other algorithms are used as is.
#'
#' @param algorithm the algorithm selected by the user, one of `"automatic"`,
#'   `"gradient_z"`, `"linear"` or `"quadratic"`
#' @param alpha the return to scale parameter (a single value)
#' @returns a character string: `"gradient"`, `"sqp"` or `"newton"` for
#'   `"automatic"`, `algorithm` otherwise
#' @noRd
resolve_algorithm <- function(algorithm, alpha) {
  if (algorithm == "automatic") {
    if (alpha < 1) {
      "newton"
    } else if (alpha == 1) {
      "sqp"
    } else {
      "gradient"
    }
  } else {
    algorithm
  }
}

#' Whether an algorithm reaches the maximum from any starting point
#'
#' The algorithms selected by `"automatic"` for `alpha <= 1` (the Newton
#' method for `alpha < 1` and the sequential quadratic programming method for
#' `alpha = 1`) maximise a concave potential and reach its maximum from any
#' starting point: `blvim()` and the greedy search of `grid_blvim()` use then
#' only the first of several starting points (see `signal_single_start()`).
#'
#' @param algorithm the algorithm, resolved by `resolve_algorithm()`
#' @returns `TRUE` for the algorithms that use a single starting point,
#'   `FALSE` otherwise
#' @noRd
single_start_algorithm <- function(algorithm) {
  algorithm %in% c("newton", "sqp")
}

#' Estimated number of iterations of the Boltzmann-Lotka-Volterra algorithms
#'
#' Estimates the number of iterations of the Boltzmann-Lotka-Volterra
#' algorithms for `alpha` close to 1, as
#' `log(precision) / log(1 - min(epsilon |1 - alpha|, 1))`. For `alpha < 1`,
#' near the equilibrium, the linear update multiplies the error by about
#' `1 + epsilon m` at each iteration, where `m` is the stability margin (see
#' `vignette("stability")`). As `m <= alpha - 1`, the factor is at most
#' `1 - epsilon (1 - alpha)`: this is an upper estimate, close to the actual
#' number of iterations when `m` is close to `alpha - 1` (long range of
#' interaction, or destinations close to each other). The quadratic update
#' multiplies the corrections by the attractivenesses: the same estimate is a
#' rough indication of its speed, which is much lower when some
#' attractivenesses are small. For `alpha` slightly above 1, the destinations
#' that vanish at the equilibrium first decay very slowly with the linear
#' update, and the same estimate is used with `|1 - alpha|` (heuristic, not a
#' bound). For `alpha = 1`, the convergence can be arbitrarily slow (`Inf`).
#'
#' @param alpha a vector of return to scale parameters
#' @param epsilon the update intensity of the algorithms
#' @param precision the convergence tolerance of the algorithms
#' @returns a numeric vector with the estimated number of iterations for each
#'   value of `alpha` (`Inf` for `alpha = 1`)
#' @noRd
blv_expected_iterations <- function(alpha, epsilon, precision) {
  ifelse(alpha == 1,
    Inf,
    log(precision) / log1p(-pmin(epsilon * abs(1 - alpha), 1))
  )
}

#' Check the choice of the algorithm for alpha
#'
#' Gives the errors and warnings about the choice of the algorithm of
#' `blvim()` and `grid_blvim()` (`alpha` can be a vector). The `"gradient_z"`
#' algorithm requires `alpha >= 1` (error). The Boltzmann-Lotka-Volterra
#' algorithms warn (with a warning of classes `blvim_slow_algorithm` and
#' `blvim_grid_condition`, the latter letting `grid_blvim()` mute it in the
#' calls to `blvim()`) when
#' `alpha` is so close to 1 (from below, or from both sides for `"linear"`)
#' that they may not converge within `iter_max` iterations, according to
#' `blv_expected_iterations()`. Far from 1
#' (`|1 - alpha| >= close_to_one`), they are not slower than usual and
#' never warn, whatever `iter_max`.
#'
#' @param algorithm the algorithm selected by the user, one of `"automatic"`,
#'   `"gradient_z"`, `"linear"` or `"quadratic"` (before its resolution by
#'   `resolve_algorithm()`)
#' @param alpha a return to scale parameter or a vector of such parameters
#' @param epsilon the update intensity of the Boltzmann-Lotka-Volterra
#'   algorithms
#' @param precision the convergence tolerance of the algorithms
#' @param iter_max the maximum number of iterations of each run
#' @param close_to_one the width of the window around `alpha = 1` in which
#'   the Boltzmann-Lotka-Volterra algorithms can warn about their convergence
#' @param call caller environment for proper error and warning reporting
#' @returns `NULL`, invisibly; called for its side effects of aborting when
#'   `"gradient_z"` is used with `alpha < 1` and of warning about the slow
#'   algorithms
#' @noRd
check_algorithm_alpha <- function(algorithm, alpha, epsilon, precision,
                                  iter_max, close_to_one = 0.1,
                                  call = rlang::caller_env()) {
  if (algorithm == "gradient_z" && any(alpha < 1)) {
    cli::cli_abort(
      c("The {.val gradient_z} algorithm requires {.code alpha >= 1}.",
        "x" = "{.arg alpha} is {.val {min(alpha)}}.",
        "i" = "Use the default {.val automatic} algorithm for
        {.code alpha < 1}."
      ),
      call = call
    )
  }
  if (algorithm %in% c("linear", "quadratic")) {
    ## the quadratic update is as slow for alpha > 1 as close to 1
    close <- alpha[abs(1 - alpha) < close_to_one]
    if (algorithm == "quadratic") {
      close <- close[close <= 1]
    }
    expected <- blv_expected_iterations(close, epsilon, precision)
    slow <- which(expected > iter_max)
    if (length(slow) > 0) {
      worst <- which.min(abs(close[slow] - 1))
      worst_alpha <- close[slow][worst]
      if (worst_alpha == 1) {
        detail <- "For {.code alpha = 1}, its convergence can be arbitrarily
        slow."
      } else {
        needed <- format(signif(expected[slow][worst], 2),
          big.mark = ",", scientific = FALSE
        )
        detail <- "For {.code alpha = {worst_alpha}}, it can need about {needed}
        iterations to reach {.arg precision}, more than {.arg iter_max}
        ({iter_max})."
      }
      cli::cli_warn(
        c("The {.val {algorithm}} algorithm converges very slowly for
          {.code alpha} close to 1.",
          "i" = detail,
          "i" = "The default {.val automatic} algorithm is much faster."
        ),
        class = c("blvim_slow_algorithm", "blvim_grid_condition"),
        call = call
      )
    }
  }
  invisible(NULL)
}

#' Signal that a single starting point is used
#'
#' For \eqn{\alpha \leq 1}, the potential is concave and the algorithms of
#' `"automatic"` (the Newton method for \eqn{\alpha < 1}, the sequential
#' quadratic programming method for \eqn{\alpha = 1}) reach its maximum from
#' any starting point: `blvim()` and
#' the greedy search of `grid_blvim()` use only the first of several starting
#' points. This function informs the user with a message of classes
#' `blvim_single_start` and `blvim_grid_condition`. `grid_blvim()` mutes the
#' messages of its calls to `blvim()` (see `with_grid_conditions()`) and gives
#' instead a single message for the whole grid (see
#' `report_single_starts()`).
#'
#' @param alpha the return to scale parameter of the model (at most 1)
#' @param n_starts the number of starting points given by the user
#' @returns `NULL`, invisibly; called for its side effect of signalling the
#'   message
#' @noRd
signal_single_start <- function(alpha, n_starts) {
  cli::cli_inform(
    c("For {.code alpha <= 1}, the maximum of the potential does not depend on
      the starting point.",
      "i" = "Only the first of the {n_starts} starting points is used (for
      {.code alpha = {alpha}})."
    ),
    class = c("blvim_single_start", "blvim_grid_condition"),
    alpha = alpha,
    n_starts = n_starts
  )
}

#' Run of an equilibrium algorithm from one starting point
#'
#' Calls the C++ solver of the algorithm (`blv_gradient()`, `blv_sqp()`,
#' `blv_newton()` or `blv()`) from the starting point `Z` and collects its
#' convergence diagnostic.
#'
#' @param costs,X,alpha,beta the model, as in `blvim()`
#' @param Z a vector of starting attractivenesses (one value per destination)
#' @param all_kappa the conversion factors, one value per destination
#' @param epsilon,iter_max,precision,control,active_tolerance the parameters
#'   of the calculation, as in `blvim()`
#' @param algorithm the algorithm, resolved by `resolve_algorithm()`
#' @param with_kappa whether there are real conversion factors (`kappa`
#'   different from 1), used by the `"linear"` and `"quadratic"` algorithms
#' @param return_flows whether the solver builds the flows `Y`: without them,
#'   the flows of the result can be computed by
#'   `we_oc(costs, X, alpha, beta, Z)` from its attractivenesses
#' @returns the list returned by the solver, with components `Z` (a one
#'   column matrix of the final attractivenesses), `Y` (the flows, `NULL`
#'   when `return_flows` is `FALSE`), `iter`, `converged`, `potential` (the
#'   final potential), ..., and `diagnostic`, the convergence diagnostic of
#'   the run (see `sim_diagnostic()`)
#' @noRd
one_blvim <- function(costs, X, alpha, beta, Z,
                      all_kappa,
                      epsilon,
                      iter_max,
                      precision,
                      algorithm,
                      control,
                      with_kappa,
                      active_tolerance,
                      return_flows = TRUE) {
  record_history <- isTRUE(control$history)
  if (algorithm %in% c("gradient", "gradient_z")) {
    ## "gradient" is the Euclidean ascent in U, "gradient_z" is the ascent in Z,
    ## i.e. the ascent in U with the diagonal metric kappa^2 (times the
    ## preconditioner in Z)
    if (algorithm == "gradient_z") {
      metric <- all_kappa^2
    } else {
      metric <- rep(1, length(all_kappa))
    }
    if (!is.null(control$preconditioner)) {
      metric <- metric * control$preconditioner
    }
    ## a constant metric is the Euclidean metric in U (faster code path)
    if (all(metric == metric[1])) {
      metric <- NULL
    }
    pre <- blv_gradient(costs, X, alpha, beta, Z, all_kappa,
      metric = metric,
      rho_init = control$rho_init,
      shrink = control$shrink,
      c = control$sufficient_increase,
      iter_max = iter_max,
      ls_iter_max = control$ls_iter_max,
      precision = precision,
      record_history = record_history,
      active_tolerance = active_tolerance,
      first_step = if (is.null(control$first_step)) 0 else control$first_step,
      return_flows = return_flows
    )
  } else if (algorithm == "sqp") {
    pre <- blv_sqp(costs, X, beta, Z, all_kappa, iter_max, precision,
      record_history = record_history,
      active_tolerance = active_tolerance,
      return_flows = return_flows
    )
  } else if (algorithm == "newton") {
    pre <- blv_newton(costs, X, alpha, beta, Z, all_kappa, iter_max, precision,
      record_history = record_history,
      active_tolerance = active_tolerance,
      return_flows = return_flows
    )
  } else {
    pre <- blv(
      costs, X, alpha, beta, Z, all_kappa, epsilon, iter_max, precision,
      quadratic = algorithm == "quadratic", with_kappa,
      record_history = record_history,
      active_tolerance = active_tolerance,
      return_flows = return_flows
    )
  }
  convergence_diagnostic <- list(
    status = pre$status,
    duality_gap = pre$gap,
    eval = pre$eval
  )
  if (algorithm %in% c("linear", "quadratic")) {
    convergence_diagnostic$rate <- pre$rate
    if (algorithm == "quadratic") {
      convergence_diagnostic$constraint_residual <- pre$constraint_residual
    }
  }
  if (!is.null(pre$history)) {
    convergence_diagnostic$history <- ascent_history(pre$history, X)
  }
  pre$diagnostic <- convergence_diagnostic
  pre
}

#' Compute an equilibrium solution of the Harris and Wilson model
#'
#' `blvim()` computes equilibrium flows between origin and destination locations
#' in the Harris and Wilson spatial interaction model. At equilibrium,
#' destination attractivenesses satisfy
#' \deqn{
#'   \forall j,\quad
#'   \kappa_j Z_j = \sum_{i=1}^{n} Y_{ij},
#' }
#' where \eqn{Y_{ij}} is the flow from origin \eqn{i} to destination \eqn{j},
#' \eqn{Z_j} is the attractiveness of destination \eqn{j}, and
#' \eqn{\kappa_j} converts attractiveness into incoming flow. Flows are
#' computed using the production-constrained entropy-maximising model
#' implemented by [static_blvim()].
#'
#' Several iterative algorithms are available. The default, `"automatic"`,
#' uses a projected gradient ascent of the potential for \eqn{\alpha>1}, a
#' sequential quadratic programming method for \eqn{\alpha=1} and a Newton
#' method for \eqn{\alpha<1}. The model can be run from a
#' single initial attractiveness vector or from several starting points. In
#' the latter case, the solution with the largest final potential is returned
#' (see [sim_potential()]).
#'
#' ## Initialisation and multiple runs
#'
#' Initial destination attractivenesses are specified through `Z`:
#'
#' * If `Z` is `NULL`, one starting point is constructed automatically.
#' * If `Z` is a numeric vector, the algorithm is run once from that vector.
#' * If `Z` is a numeric matrix, each row is used as an independent starting
#'   point (only the first row for \eqn{\alpha<1} with the default
#'   algorithm, see below).
#' * If `Z` is an object created by [blvim_initialise()], its initialiser is
#'   evaluated using the model context. The resulting vector or matrix is then
#'   handled in the same way as an explicitly supplied `Z`.
#'
#' In the bipartite case, automatic initialisation uses the centre of mass of
#' the weighted simplex:
#'
#' \deqn{
#'   Z_j^0 =
#'   \frac{\sum_i X_i}{p\kappa_j},
#' }
#'
#' where \eqn{p} is the number of destinations. In the non-bipartite case, it
#' uses
#'
#' \deqn{
#'   Z_j^0 = \frac{X_j}{\kappa_j}.
#' }
#'
#' Automatic initialisation therefore produces a single run. Use a matrix or
#' [blvim_initialise()] to perform multiple runs.
#'
#' For multiple runs, all starting points use the same model parameters,
#' algorithm, convergence settings, and algorithm-specific controls. The final
#' potential is evaluated for each run, and the run with the strictly largest
#' potential is selected (see [sim_potential()]). If several runs have the same
#' largest potential, the first is selected.
#'
#' Summaries of all runs are stored in the returned model and can be obtained
#' with [sim_logs()]. If `keep_runs = TRUE`, the complete fitted models are
#' retained and can be obtained with [sim_runs()].
#'
#' ## Local search
#'
#' For \eqn{\alpha>1}, the potential has in general many local maxima, most
#' often with different sets of active destinations (see
#' `vignette("potential")`), and many starting points can be needed to reach
#' the global maximum. With
#' `search = "local"`, the best run of the starting points is improved by the
#' local search of the greedy search of [grid_blvim()]: the ascent is
#' restarted from the current maximum modified by killing an active
#' destination or by reactivating an inactive one, and the first move that
#' increases the potential is accepted (or the best one, with the
#' `improvement` option of [blvim_greedy_control()]). When no kill or
#' reactivation improves the potential, swaps of an active and an inactive
#' destination are tried. The search stops when no move improves the
#' potential. Optionally (`random_restarts` option), it is followed by ascents
#' from random starting points with about as many active destinations as the
#' best maximum, and (`perturbation_restarts` option) by ascents from the best
#' maximum with a few active destinations removed and a few inactive ones
#' added at random, each improvement being followed by a new local search.
#'
#' The options of the search are set by `greedy_control` (see
#' [blvim_greedy_control()], which describes the moves and the order in which
#' they are tried; its `neighbours` option is not used). The active and
#' inactive destinations of the moves are defined by `active_tolerance`. When
#' the possible moves of a kind are more numerous than the `max_trials`
#' option, a part of them is drawn at random, as are the starting points of the
#' random restarts and of the restarts around the maximum: the result can then
#' depend on the state of the random number generator. The local search is also
#' used with a single starting point. For \eqn{\alpha\leq 1}, the potential is
#' concave and all its local maxima are global: the local search is skipped,
#' with a message of class `blvim_local_search_skipped`, and `search = "local"`
#' gives the same result as `search = "independent"`.
#'
#' The ascents of the local search are recorded as runs of the model:
#' [sim_logs()] gives the runs of the starting points (in their order) followed
#' by those of the local search, with the kind of `move` (`"start"`,
#' `"kill"`, `"activate"`, `"swap"`, `"random"` or `"perturbation"`), the
#' `destinations` concerned (the number of active destinations of the
#' starting point for `"random"`, the removed and added destinations for
#' `"perturbation"`) and whether the move was `accepted`, and
#' `keep_runs = TRUE` keeps the corresponding models.
#'
#' ## Default algorithm
#'
#' The equilibria are the critical points of the potential function on the
#' simplex (see [sim_potential()]), and the stable equilibria are its local
#' maxima (see [sim_stability()]): the algorithms search for a local maximum.
#' The default `"automatic"` algorithm selects its method according to
#' \eqn{\alpha}:
#'
#' * for \eqn{\alpha>1}, it maximises the potential with a projected
#'   gradient ascent, reported as `"gradient"` by [sim_diagnostic()] (see
#'   below);
#' * for \eqn{\alpha=1}, the potential is concave: all its local maxima are
#'   global, and the maximum is unique unless the columns of the matrix of
#'   the \eqn{\exp(-\beta c_{ij})} are linearly dependent (for instance when
#'   two destinations have the same costs). Some attractivenesses are often
#'   zero at the maximum. The algorithm maximises the potential with a
#'   sequential quadratic programming method, reported as `"sqp"` by
#'   [sim_diagnostic()] (see below);
#' * for \eqn{\alpha<1}, the potential is strictly concave: it has a unique
#'   maximum, at which all the attractivenesses are positive (but some can be
#'   astronomically small). The algorithm solves the equilibrium equations
#'   with a Newton method, reported as `"newton"` by [sim_diagnostic()] (see
#'   below).
#'
#' For \eqn{\alpha\leq 1}, as the maximum of the potential does not depend
#' on the starting point, only the first of multiple starting points is used,
#' with a message of class `blvim_single_start`: [sim_logs()] reports a single
#' run. When `Z` is created by [blvim_initialise()], all its starting points
#' are still generated, so that the random numbers drawn do not depend on
#' \eqn{\alpha}.
#'
#' These methods work with rescaled variables
#' \eqn{U_j = \kappa_j Z_j / \sum_{i=1}^{n} X_i} satisfying
#'
#' \deqn{
#'   \sum_{j=1}^{p} U_j = 1.
#' }
#'
#' As the flows depend only on the ratios of the attractivenesses, a starting
#' point can be given at any scale: it is multiplied by a constant to satisfy
#' this constraint, its zero attractivenesses staying zero (a starting point
#' with negative values or with only zeros is instead projected onto the
#' simplex).
#'
#' ## Gradient algorithms
#'
#' The projected gradient ascent of `"automatic"` (for \eqn{\alpha>1})
#' and the `"gradient_z"` algorithm differ only by the geometry used for the
#' gradient steps. The former uses the Euclidean geometry of the \eqn{U_j}.
#' The `"gradient_z"` algorithm uses the Euclidean geometry of the
#' attractivenesses \eqn{Z_j}, which amounts to preconditioning the gradient in
#' \eqn{U_j} by \eqn{\kappa_j^2}. The preconditioner is rescaled to a unit mean
#' so that `rho_init` (see [blvim_gradient_control()]) has a similar meaning for
#' both algorithms. When all the \eqn{\kappa_j} are equal, the two algorithms
#' are identical (up to rounding errors). Otherwise, as the potential is not
#' concave in general, they can converge to different local maxima from the
#' same starting point. They can also converge to solutions different from
#' those obtained with the `"linear"` and `"quadratic"` algorithms. The
#' `"gradient_z"` algorithm requires \eqn{\alpha\geq 1}: for
#' \eqn{\alpha<1}, the gradient of the potential is infinite when an
#' attractiveness vanishes.
#'
#' An arbitrary diagonal preconditioner can be specified with the
#' `preconditioner` parameter of [blvim_gradient_control()]. It multiplies the
#' gradient with respect to the variables of the algorithm, \eqn{U_j} for
#' `"automatic"` and \eqn{Z_j} for `"gradient_z"`. For instance,
#' `"automatic"` with a preconditioner equal to \eqn{\kappa_j^2} is
#' equivalent to `"gradient_z"` without preconditioner (for
#' \eqn{\alpha\geq 1}).
#'
#' Both gradient algorithms use projected ascent with a backtracking line
#' search and an Armijo sufficient-increase condition. They stop at convergence
#' (see below), after `iter_max` iterations, when the steps become negligible
#' (status `"stalled"`) or when the line search fails. The `epsilon` argument
#' is not used. Line-search and other internal parameters can be modified
#' through `control`; see [blvim_gradient_control()].
#'
#' ## Sequential quadratic programming method
#'
#' For \eqn{\alpha=1}, the potential is, up to a constant,
#'
#' \deqn{
#'   \sum_{i=1}^{n} X_i \log \sum_{j=1}^{p} W_{ij} U_j - \sum_{i=1}^{n} X_i
#'   \sum_{j=1}^{p} U_j,
#'   \qquad
#'   W_{ij} = \frac{\exp(-\beta c_{ij})}{\kappa_j},
#' }
#'
#' a concave function whose maximum over the \eqn{U_j\geq 0} is on the
#' simplex: maximising it is the estimation of the proportions of a mixture
#' with known components, for which the `"linear"` update with
#' \eqn{\epsilon=1} is the EM algorithm. The convergence of the latter, as of
#' the gradient ascent, is slow when some attractivenesses vanish at the
#' maximum and when the maximum is ill-conditioned (destinations whose rows of
#' \eqn{W} are nearly proportional, or inactive destinations close to their
#' activation). The `"automatic"` algorithm uses instead a sequential
#' quadratic programming method, as in Kim et al. (2020): each iteration
#' maximises the quadratic approximation of the potential subject to
#' \eqn{U_j\geq 0} with an active set method, then performs a backtracking
#' line search towards the solution and rescales the \eqn{U_j} onto the
#' simplex. When the line search fails, the algorithm takes instead the
#' fixed-point step \eqn{U_j \leftarrow D_j / \sum_i X_i}. The method
#' converges in a few iterations, each one costing \eqn{O(np^2 + p^3)}
#' operations. Unlike the gradient ascent and the BLV algorithms, it can
#' activate a destination whose starting attractiveness is zero. A destination
#' that no origin can reach (infinite costs) receives no flow: its
#' attractiveness is zero at the maximum. The iterations stop at convergence,
#' after `iter_max` iterations or when the steps become negligible (status
#' `"stalled"`). The `epsilon` argument and the line-search parameters of
#' [blvim_gradient_control()] are not used.
#'
#' ## Newton method
#'
#' For \eqn{\alpha<1}, the `"automatic"` algorithm solves the equilibrium
#' equations \eqn{\kappa_j Z_j = D_j} (see below for \eqn{D_j}) in the
#' logarithms of the rescaled attractivenesses, \eqn{v_j=\log U_j}, which
#' represent accurately the astronomically small values:
#'
#' \deqn{
#'   F_j(v) = \log\frac{U_j\sum_{i=1}^{n} X_i}{D_j} = 0.
#' }
#'
#' The eigenvalues of the Jacobian matrix of \eqn{F} are between
#' \eqn{1-\alpha} and 1. The Newton steps are combined with a backtracking
#' line search on the norm of \eqn{F}. When the line search fails, the
#' algorithm takes instead the fixed-point step
#' \eqn{U_j \leftarrow D_j / \sum_i X_i}, i.e. the `"linear"` update with
#' \eqn{\epsilon=1}, which increases the potential. The method converges in
#' a few iterations, more when \eqn{\alpha} is very close to one. A
#' starting point with zero attractivenesses is first moved slightly into the
#' interior of the simplex. A destination that no origin can reach (infinite
#' costs) receives no flow: its attractiveness is zero at the equilibrium and
#' the method solves the equations of the other destinations. The iterations
#' stop at convergence, after `iter_max` iterations or when the steps become
#' negligible (status `"stalled"`). The `epsilon` argument and the line-search
#' parameters of [blvim_gradient_control()] are not used.
#'
#' ## Boltzmann-Lotka-Volterra algorithms
#'
#' The `"linear"` and `"quadratic"` algorithms are the historical
#' Boltzmann-Lotka-Volterra (BLV) dynamics. At each iteration, flows are
#' computed with [static_blvim()]. The total flow received by destination
#' \eqn{j} is
#'
#' \deqn{
#'   D_j = \sum_{i=1}^{n} Y_{ij}.
#' }
#'
#' Attractivenesses are then updated to bring \eqn{\kappa_j Z_j} closer to
#' \eqn{D_j}:
#'
#' 1. `"linear"` uses the original update rule proposed by Harris and Wilson
#'    (1978):
#'
#'    \deqn{
#'      Z_j^{t+1}
#'      =
#'      Z_j^t
#'      +
#'      \epsilon
#'      \left(
#'        \frac{D_j^t}{\kappa_j} - Z_j^t
#'      \right).
#'    }
#'
#' 2. `"quadratic"` uses the update rule proposed by Wilson (2008):
#'
#'    \deqn{
#'      Z_j^{t+1}
#'      =
#'      Z_j^t
#'      +
#'      \epsilon
#'      \left(
#'        \frac{D_j^t}{\kappa_j} - Z_j^t
#'      \right) Z_j^t.
#'    }
#'
#' For both algorithms, \eqn{\epsilon} is specified by `epsilon` and should
#' generally be smaller than one. These updates are gradient steps on the
#' potential with a fixed step and no line search. They converge linearly at
#' best, and slowly when a destination vanishes (especially with the quadratic
#' rule), when \eqn{\alpha} is close to one or when the parameters are close
#' to a bifurcation. They are kept for historical reasons: the `"automatic"`
#' algorithm is much faster and more reliable.
#'
#' For \eqn{\alpha<1}, near the equilibrium, the `"linear"` update multiplies
#' the distance to the equilibrium by about \eqn{1+\epsilon m} at each
#' iteration, where \eqn{m\leq\alpha-1} is the stability margin of the
#' equilibrium (see [sim_stability()]): it needs up to about
#' \eqn{\log\delta/\log(1-\epsilon(1-\alpha))} iterations (where
#' \eqn{\delta} is `precision`), more than 100,000 for \eqn{\alpha=0.99}
#' with the default values of `epsilon` and `precision`, and fewer with a short
#' range of interaction. The `"quadratic"` update is much slower when some
#' attractivenesses are small, as is common for \eqn{\alpha} close to one.
#' For \eqn{\alpha=1}, the convergence of both algorithms can be arbitrarily
#' slow, and the `"linear"` algorithm is also slow for \eqn{\alpha} slightly
#' above one, where the destinations that vanish at the equilibrium first
#' decay very slowly (the same estimate with \eqn{|1-\alpha|} is then a
#' heuristic, not a bound; see `vignette("potential")` for the details). When
#' \eqn{|1-\alpha|<0.1}, `blvim()` warns if the estimated number of
#' iterations is larger than `iter_max`, and always for
#' \eqn{\alpha=1}: with the `"linear"` update for \eqn{\alpha} on both sides
#' of one, with the `"quadratic"` update only for \eqn{\alpha\leq 1}.
#'
#' For \eqn{\alpha<1}, a destination whose attractiveness is zero keeps a
#' zero attractiveness with both update rules, while the equilibrium has
#' positive attractivenesses only. Started on a face of the simplex, the
#' algorithms stop immediately with the status `"stuck on a face"`.
#'
#' The convergence rate of the BLV algorithms is estimated from the evolution
#' of the convergence criterion over windows of 100 iterations. When it shows
#' that the precision cannot be reached within the remaining iterations, the
#' algorithm stops early with the status `"slow convergence"`. The estimated
#' rate is reported by [sim_diagnostic()]: a value close to one denotes a slow
#' convergence.
#'
#' ## Convergence
#'
#' All the algorithms use the same convergence criterion, the duality gap of
#' the maximisation of the potential, evaluated at the rescaled
#' attractivenesses \eqn{U_j = \kappa_j Z_j / \sum_k \kappa_k Z_k}:
#'
#' \deqn{
#'   \gamma = \max_j g_j - \sum_{j=1}^{p} g_j U_j,
#'   \qquad
#'   g_j = \frac{D_j}{U_j}.
#' }
#'
#' As \eqn{\sum_j g_j U_j = \sum_i X_i}, \eqn{\gamma / \sum_i X_i} is the
#' largest relative excess \eqn{D_j / (\kappa_j Z_j) - 1} of the flow received
#' by a destination over its attractiveness, up to a normalisation of the
#' attractivenesses. It vanishes exactly at the equilibria, including those
#' with vanishing destinations (for \eqn{\alpha<1}, \eqn{g_j} is infinite
#' when \eqn{U_j=0}, and so is \eqn{\gamma}). An algorithm has converged
#' when
#'
#' \deqn{
#'   \gamma \leq \delta\,s,
#'   \qquad
#'   s = \max\left(\sum_i X_i, \max_j |g_j|\right),
#' }
#'
#' where \eqn{\delta} is specified by `precision`. As \eqn{\gamma} and
#' \eqn{s} are proportional to \eqn{\sum_i X_i}, the test does not depend
#' on the scale of the productions: near an equilibrium, it requires the
#' largest relative excess to be smaller than about \eqn{\delta}. For \eqn{\alpha=1}, as
#' the potential is concave, \eqn{\gamma} bounds the distance between the
#' potential of the result and the maximum potential: a converged result is a
#' certified global maximum. The gap bounds the potential, not the
#' attractivenesses: when the potential is almost flat between the maximum and
#' a point where a destination that vanishes at the maximum keeps a small
#' attractiveness, this point can reach the precision. The sequential
#' quadratic programming method used by `"automatic"` for \eqn{\alpha=1}
#' therefore also requires the solution of its next quadratic subproblem to
#' keep the active destinations of the current point (see [sim_active()]),
#' and takes its step otherwise. As the iterates of the
#' `"quadratic"` algorithm do not satisfy the constraint
#' \eqn{\sum_j \kappa_j Z_j = \sum_i X_i}, this algorithm also requires its
#' relative residual,
#' \eqn{|\sum_j \kappa_j Z_j - \sum_i X_i|/\sum_i X_i}, to be smaller than
#' \eqn{\delta}. See
#' `vignette("potential")` for details. The stopping status, the final gap and
#' the number of evaluations are reported by [sim_diagnostic()] and, for
#' multiple runs, by [sim_logs()].
#'
#' The gradient algorithms reach the default `precision` in usual cases, but
#' values below about `1e-8` are often out of reach in double precision: the
#' runs then stop with the status `"stalled"` and are reported as not
#' converged, after a number of iterations that depends on the rounding
#' errors, and thus on the platform.
#'
#' @param Z Initial destination attractivenesses. This can be `NULL` for
#'   automatic single-point initialisation, a numeric vector with one value per
#'   destination, a numeric matrix with one starting point per row, or an
#'   object created by [blvim_initialise()]. The number of columns of a matrix
#'   must equal `ncol(costs)`. The values must be finite and non-negative,
#'   and not all zero in a starting point. For \eqn{\alpha<1}, the default
#'   algorithm uses only the first starting point (see the Default algorithm
#'   section of [blvim()]).
#'
#' @param kappa A strictly positive numeric vector of conversion factors
#'   between destination attractivenesses and incoming flows, with one value
#'   per destination, or a single value used for all destinations. The
#'   default `1` gives the standard balance equations without
#'   destination-specific conversion factors.
#'
#' @param epsilon A positive numeric scalar giving the update intensity for
#'   the `"linear"` and `"quadratic"` algorithms. It is not used by the other
#'   algorithms.
#'
#' @param iter_max A positive integer giving the maximum number of iterations
#'   for each run.
#'
#' @param conv_check Deprecated. Convergence is now checked at each iteration
#'   and this argument is ignored.
#'
#' @param precision A positive numeric scalar giving the convergence
#'   tolerance, used by all the algorithms; see the Convergence section of
#'   [blvim()].
#'
#' @param algorithm A character string selecting the equilibrium algorithm. It
#'   must be one of `"automatic"` (default), `"gradient_z"` (for
#'   \eqn{\alpha\geq 1}), `"linear"`, or `"quadratic"`; see the Default
#'   algorithm section of [blvim()] and the following ones.
#'
#' @param control A list of parameters for the algorithms, normally produced
#'   by [blvim_gradient_control()]. Only its `history` parameter is used by
#'   `"linear"`, `"quadratic"` and the methods of `"automatic"` for
#'   \eqn{\alpha\leq 1}.
#'
#' @param keep_runs A logical scalar controlling whether complete fitted models
#'   are retained when multiple starting points are used. If `FALSE`, only the
#'   selected model and the run summaries are retained. If `TRUE`, all fitted
#'   models are stored in a `sim_list`. This argument has no effect for a
#'   single starting point (unless `search = "local"`).
#'
#' @param search A character string: `"independent"` (default) to keep the
#'   best of the runs of the starting points, or `"local"` to improve it with
#'   a local search over the active destinations, for \eqn{\alpha>1} (see the
#'   Local search section).
#'
#' @param greedy_control The options of the local search, created by
#'   [blvim_greedy_control()] (only used with `search = "local"`).
#'
#' @param active_tolerance A positive number: a destination is active when its
#'   rescaled attractiveness is larger than `active_tolerance` (see
#'   [sim_active()]). It is used for the number of active destinations of the
#'   iteration histories and of the runs and is stored in the model, as the
#'   default of the functions that analyse it. Defaults to the value of the
#'   `blvim.active_tolerance` option, or `1e-5` when the option is not set
#'   (see the Tolerance of the active destinations section of [sim_active()]).
#'
#' @inheritParams static_blvim
#'
#' @returns An object inheriting from `sim` and `sim_blvim`. It contains the
#'   equilibrium flow matrix, final destination attractivenesses, initial
#'   attractivenesses of the selected run, and convergence information.
#'
#'   When multiple starting points are used (or with `search = "local"`), the
#'   returned object represents the run with the largest final potential.
#'   Summaries of all the runs (potential, convergence, number of active
#'   destinations, final configuration and, with `search = "local"`, the moves
#'   of the local search) are available through [sim_logs()].
#'
#'   If `keep_runs = TRUE`, the complete fitted models are additionally
#'   available through [sim_runs()], in the same order as the runs.
#'
#'   When the `history` parameter of [blvim_gradient_control()] is `TRUE`, the
#'   iteration history of the algorithm is available through
#'   [sim_history()] for the returned model and, if `keep_runs = TRUE`, for
#'   each model returned by [sim_runs()]. It is not kept for the other runs.
#'
#' @section Threads:
#'
#' For the models with less than 500 destinations, the linear algebra library
#' uses a single thread during the calculation, which is faster with a
#' multi-threaded BLAS. This is set by the `blvim.threads` option (see the
#' package options in [blvim-package]).
#'
#' @section Parallel computation:
#'
#' With several starting points, the runs are spread over the workers of the
#' plan set with [future::plan()], when the \pkg{future.apply} package is
#' installed and the plan has several workers, for instance:
#'
#' ```r
#' future::plan(future::multisession, workers = 4)
#' model <- blvim(costs, X, alpha, beta, blvim_initialise(n = 100))
#' future::plan(future::sequential)
#' ```
#'
#' The starting points generated by [blvim_initialise()] (or by a function)
#' are drawn in the main process, before the runs, so that the result does
#' not depend on the plan. With `search = "local"`, the runs of the starting
#' points are computed in parallel, then the local search from the best of
#' them, in the main process: its random numbers (some of the candidate
#' moves and the restarts) come from its own random stream, created before
#' the runs, so that the result does not depend on the plan either.
#'
#' The section "Parallel computation" of [blvim-package] describes what
#' holds for all the parallel calculations of the package: the threads of the
#' workers, the calls of `blvim()` by the workers of another parallel
#' calculation and the workers on other machines.
#'
#' @inheritSection static_blvim Location data
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#'
#' # Rescale attractivenesses to total production
#' attractiveness <- attractiveness / sum(attractiveness) * sum(production)
#'
#' # Default algorithm: gradient ascent on the potential for alpha > 1
#' gradient_flows <- blvim(
#'   distances, production, 1.5, 1 / 250, attractiveness
#' )
#' gradient_flows
#'
#' # sequential quadratic programming for alpha = 1
#' sqp_flows <- blvim(
#'   distances, production, 1, 1 / 250, attractiveness
#' )
#' sim_diagnostic(sqp_flows)
#'
#' # and Newton method for alpha < 1
#' newton_flows <- blvim(
#'   distances, production, 0.8, 1 / 250, attractiveness
#' )
#' sim_diagnostic(newton_flows)
#'
#' # Gradient ascent using the geometry of the attractivenesses
#' z_gradient_flows <- blvim(
#'   distances, production, 1.5, 1 / 250, attractiveness,
#'   algorithm = "gradient_z"
#' )
#'
#' # Original Harris-Wilson update rule
#' linear_flows <- blvim(
#'   distances, production, 1.5, 1 / 250, attractiveness,
#'   algorithm = "linear"
#' )
#' sim_diagnostic(linear_flows)
#'
#' # Wilson's quadratic update rule
#' quadratic_flows <- blvim(
#'   distances, production, 1.5, 1 / 250, attractiveness,
#'   algorithm = "quadratic"
#' )
#'
#' # Automatic single-point initialisation
#' automatic_flows <- blvim(
#'   distances, production, 1.5, 1 / 250
#' )
#'
#' # Multiple explicitly supplied starting points
#' starts <- rbind(
#'   attractiveness,
#'   c(rep(0, 5), rep(sum(production) / 5, 5))
#' )
#' multistart_flows <- blvim(
#'   distances, production, 1.5, 1 / 250,
#'   Z = starts,
#'   keep_runs = TRUE
#' )
#'
#' # Generate starting points when the model context is known
#' generated_flows <- blvim(
#'   distances, production, 1.5, 1 / 250,
#'   Z = blvim_initialise(n = 20, face_fraction = 0.5)
#' )
#'
#' # Local search from the maximum reached from attractiveness (some
#' # candidate moves can be drawn at random)
#' set.seed(1)
#' local_flows <- blvim(
#'   distances, production, 1.5, 1 / 250, attractiveness,
#'   search = "local"
#' )
#' c(sim_potential(gradient_flows), sim_potential(local_flows))
#' logs <- sim_logs(local_flows)
#' table(logs$move)
#' logs[logs$accepted, c("potential", "move", "destinations")]
#'
#' @references
#' Harris, B., & Wilson, A. G. (1978). "Equilibrium Values and Dynamics of
#' Attractiveness Terms in Production-Constrained Spatial-Interaction Models",
#' Environment and Planning A: Economy and Space, 10(4), 371-388.
#' \doi{10.1068/a100371}
#'
#' Wilson, A. (2008). "Boltzmann, Lotka and Volterra and spatial structural
#' evolution: an integrated methodology for some dynamical systems",
#' Journal of the Royal Society Interface, 5, 865-871.
#' \doi{10.1098/rsif.2007.1288}
#'
#' Osawa, M., Akamatsu, T., & Kogure, Y. (2025). "Most likely retail
#' agglomeration patterns: Potential maximization and stochastic stability of
#' spatial equilibria". <https://arxiv.org/abs/2011.06778v2>
#'
#' Kim, Y., Carbonetto, P., Stephens, M., & Anitescu, M. (2020). "A Fast
#' Algorithm for Maximum Likelihood Estimation of Mixture Proportions Using
#' Sequential Quadratic Programming", Journal of Computational and Graphical
#' Statistics, 29(2), 261-273. \doi{10.1080/10618600.2019.1689985}
#'
#' @seealso
#' [static_blvim()] for the underlying production-constrained interaction
#' model, [blvim_initialise()] for generated starting points,
#' [blvim_gradient_control()] for gradient and line-search parameters,
#' [sim_potential()] for the potential function, and [grid_blvim()] for
#' systematic exploration of parameter values. Multiple-run summaries and
#' fitted models can be obtained with [sim_logs()] and [sim_runs()].
#'
#' @export
blvim <- function(costs, X, alpha, beta, Z = NULL,
                  kappa = 1,
                  bipartite = TRUE, origin_data = NULL, destination_data = NULL,
                  epsilon = 0.01,
                  iter_max = 50000,
                  conv_check = lifecycle::deprecated(),
                  precision = 1e-6,
                  algorithm = c(
                    "automatic", "gradient_z", "linear", "quadratic"
                  ),
                  control = blvim_gradient_control(),
                  keep_runs = FALSE,
                  search = c("independent", "local"),
                  greedy_control = blvim_greedy_control(),
                  active_tolerance = getOption(
                    "blvim.active_tolerance", 1e-5
                  )) {
  check_model_inputs(costs, X, alpha, beta, Z, kappa, bipartite)
  location <- model_location_data(
    costs, bipartite, origin_data, destination_data
  )
  origin_data <- location$origin
  destination_data <- location$destination
  check_run_parameters(
    epsilon, iter_max, precision, keep_runs, active_tolerance
  )
  if (lifecycle::is_present(conv_check)) {
    lifecycle::deprecate_soft(
      "0.2.0", "blvim(conv_check)",
      details = "Convergence is now checked at each iteration."
    )
  }
  algorithm <- match.arg(algorithm)
  search <- match.arg(search)
  check_greedy_control(
    greedy_control, !missing(greedy_control), search, "local"
  )
  check_algorithm_alpha(algorithm, alpha, epsilon, precision, iter_max)
  algorithm <- resolve_algorithm(algorithm, alpha)
  check_preconditioner(algorithm, control, costs)
  ## no real kappa when kappa == 1
  with_kappa <- !isTRUE(kappa == 1)
  context <- blvim_context(costs, X, alpha, beta, kappa, bipartite)
  local_blas_threads(ncol(costs))
  all_kappa <- context$kappa

  if (is.null(Z)) {
    ## automatic initialisation
    if (bipartite) {
      Z <- (sum(X) / length(all_kappa)) / all_kappa
    } else {
      Z <- X / all_kappa
    }
  } else {
    resolved <- resolve_blvim_initialise(Z, context)
    Z <- resolved$Z
  }
  if (single_start_algorithm(algorithm) && is.matrix(Z) && nrow(Z) > 1) {
    ## the unique equilibrium is reached from any starting point: keep a
    ## single run (as a one row matrix, to keep its logs)
    signal_single_start(alpha, nrow(Z))
    Z <- Z[1, , drop = FALSE]
  }
  if (search == "local") {
    if (greedy_with_moves(alpha, algorithm)) {
      return(blvim_local_search(
        costs, X, alpha, beta, Z, kappa, all_kappa, bipartite, origin_data,
        destination_data, epsilon, iter_max, precision, algorithm, control,
        greedy_control, active_tolerance, keep_runs
      ))
    }
    report_local_search_skipped(alpha)
  }
  logs <- NULL
  all_sims <- NULL
  final_U <- NULL
  configuration_tolerance <- default_configuration_tolerance(precision)
  if (is.matrix(Z)) {
    ## multiple start
    best_potential <- -Inf
    best_sim <- NULL
    best_init <- Z[1, ]
    logs <- data.frame(
      run = seq_len(nrow(Z)),
      potential = rep(NA_real_, nrow(Z)),
      iterations = rep(NA_integer_, nrow(Z)),
      converged = rep(NA, nrow(Z)),
      status = rep(NA_character_, nrow(Z)),
      gap = rep(NA_real_, nrow(Z)),
      evaluations = rep(NA_integer_, nrow(Z))
    )
    final_U <- matrix(NA_real_, nrow(Z), ncol(Z))
    best_run <- 1L
    if (keep_runs) {
      all_sims <- vector(mode = "list", nrow(Z))
    }
    parallel <- parallel_plan()
    run_task <- blvim_run_task(
      costs, X, alpha, beta, all_kappa, epsilon, iter_max, precision,
      algorithm, control, with_kappa, active_tolerance
    )
    if (parallel) {
      parallel_runs <- blvim_lapply(
        lapply(seq_len(nrow(Z)), function(k) Z[k, ]), run_task,
        parallel = TRUE
      )
    }
    for (k in seq_len(nrow(Z))) {
      pre <- if (parallel) parallel_runs[[k]] else run_task(Z[k, ])
      pre_potential <- pre$potential
      logs$potential[k] <- pre_potential
      logs$iterations[k] <- pre$iter + 1L
      logs$converged[k] <- pre$converged
      final_U[k, ] <- rescaled_attractiveness(pre$Z[, 1], all_kappa)
      pre_diag <- pre$diagnostic
      if (length(pre_diag) > 0) {
        logs$status[k] <- pre_diag$status
        logs$gap[k] <- pre_diag$duality_gap
        logs$evaluations[k] <- pre_diag$eval
      }
      if (pre_potential > best_potential) {
        best_potential <- pre_potential
        best_sim <- pre
        best_init <- Z[k, ]
        best_run <- k
      }
      if (keep_runs) {
        all_sims[[k]] <- new_sim_blvim(
          we_oc(costs, X, alpha, beta, pre$Z[, 1]), pre$Z[, 1], costs,
          alpha, beta,
          bipartite, origin_data, destination_data,
          iteration = pre$iter + 1L,
          converged = pre$converged,
          kappa = all_kappa,
          algorithm = algorithm,
          diagnostic = pre$diagnostic,
          logs = NULL,
          runs = NULL,
          initial_Z = Z[k, ],
          active_tolerance = active_tolerance
        )
      }
    }
    pre <- best_sim
    ## the runs do not build their flows: those of the best run only
    pre$Y <- we_oc(costs, X, alpha, beta, pre$Z[, 1])
    logs <- cbind(
      logs,
      run_configurations(final_U, logs$potential,
        active_tolerance = active_tolerance,
        configuration_tolerance = configuration_tolerance
      ),
      selected = seq_len(nrow(Z)) == best_run
    )
    if (keep_runs) {
      all_sims <- sim_list(all_sims, validate = FALSE)
    }
  } else {
    best_init <- Z
    pre <- one_blvim(
      costs, X, alpha, beta, Z, all_kappa, epsilon, iter_max,
      precision, algorithm, control, with_kappa, active_tolerance
    )
  }
  new_sim_blvim(pre$Y, pre$Z[, 1], costs, alpha, beta,
    bipartite, origin_data, destination_data,
    iteration = pre$iter + 1L,
    converged = pre$converged,
    kappa = all_kappa,
    algorithm = algorithm,
    diagnostic = pre$diagnostic,
    logs = logs,
    runs = all_sims,
    initial_Z = best_init,
    final_U = final_U,
    configuration_tolerance = configuration_tolerance,
    active_tolerance = active_tolerance
  )
}

#' Calculation of a run of a multiple start blvim()
#'
#' Returns the function that computes a run of `blvim()` from one starting
#' point, created in this function so that its environment contains only the
#' data of the calculation (it is sent to the parallel workers, see
#' `blvim_lapply()`).
#'
#' @param costs,X,alpha,beta,all_kappa the model, as in `one_blvim()`
#' @param epsilon,iter_max,precision,algorithm,control the parameters of the
#'   calculation, as in `one_blvim()`
#' @param with_kappa,active_tolerance the other parameters of the
#'   calculation, as in `one_blvim()`
#' @returns a function of a starting point, which returns the result of
#'   `one_blvim()` without the flows `Y` (`NULL`), so that the memory used
#'   does not grow with the number of starting points: the flows of the runs
#'   that are kept are computed from their attractivenesses by `we_oc()`
#' @noRd
blvim_run_task <- function(costs, X, alpha, beta, all_kappa, epsilon,
                           iter_max, precision, algorithm, control,
                           with_kappa, active_tolerance) {
  force_arguments()
  function(Z) {
    one_blvim(
      costs, X, alpha, beta, Z, all_kappa, epsilon, iter_max,
      precision, algorithm, control, with_kappa, active_tolerance,
      return_flows = FALSE
    )
  }
}

#' @export
initial_attractiveness.sim_blvim <- function(sim, ...) {
  pre <- sim$initial_Z
  names(pre) <- destination_names(sim)
  pre
}
