#' Control parameters for the blvim algorithms
#'
#' This function returns a list of parameters used to tune the projected
#' gradient ascent of [blvim()], used by the `"automatic"` algorithm for
#' \eqn{\alpha\geq 1} and by the `"gradient_z"` algorithm. Most of these
#' parameters control the line search algorithm, which is a standard
#' backtracking method with the Armijo stopping criterion. The
#' `preconditioner` parameter changes the geometry used for the gradient steps.
#' The other algorithms of [blvim()], including the Newton method used by
#' `"automatic"` for \eqn{\alpha<1}, use only the `history` parameter.
#'
#' @param rho_init Initial value of the gradient step in the line search. The
#'   step is applied to the rescaled attractivenesses \eqn{U_j}, which sum to
#'   one, and has the same meaning for the gradient ascent of `"automatic"`
#'   and for `"gradient_z"`; see [blvim()].
#' @param shrink Shrink factor for the gradient step in the line search.
#' @param sufficient_increase Relative sufficient increase in the line search.
#' @param ls_iter_max Maximum number of iterations of the line search.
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
#'   depends on the scale of the gradient, proportional to the total
#'   production.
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
  if (!rlang::is_bool(history)) {
    cli::cli_abort(
      c("{.arg history} must be {.val TRUE} or {.val FALSE}",
        "x" = "{.arg history} is {.val {head(history)}}"
      )
    )
  }
  valid_first_step <- is.null(first_step) || (
    is.numeric(first_step) && length(first_step) == 1 &&
      is.finite(first_step) && first_step > 0
  )
  if (!valid_first_step) {
    cli::cli_abort(
      c("{.arg first_step} must be {.code NULL} or a positive number",
        "x" = "{.arg first_step} is {.val {head(first_step)}}"
      )
    )
  }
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
#' `S = sum(X)^alpha A * row_scale`. The histories of the Newton method and of
#' the Boltzmann-Lotka-Volterra algorithms have the same format and are
#' converted in the same way.
#'
#' @param history the iteration history recorded by the C++ code (component
#'   `history` of the result of `blv_gradient()`, `blv_newton()` or `blv()`),
#'   a data frame with one row per iteration, of which the columns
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
#' projected gradient ascent for `alpha >= 1` and the Newton method for
#' `alpha < 1`, where the potential is strictly concave (its maximum is
#' interior and unique). The other algorithms are used as is.
#'
#' @param algorithm the algorithm selected by the user, one of `"automatic"`,
#'   `"gradient_z"`, `"linear"` or `"quadratic"`
#' @param alpha the return to scale parameter (a single value)
#' @returns a character string: `"gradient"` or `"newton"` for
#'   `"automatic"`, `algorithm` otherwise
#' @noRd
resolve_algorithm <- function(algorithm, alpha) {
  if (algorithm == "automatic") {
    if (alpha < 1) "newton" else "gradient"
  } else {
    algorithm
  }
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
#' For \eqn{\alpha < 1}, the potential is strictly concave and the Newton
#' method reaches its unique maximum from any starting point: `blvim()` and
#' the greedy search of `grid_blvim()` use only the first of several starting
#' points. This function informs the user with a message of classes
#' `blvim_single_start` and `blvim_grid_condition`. `grid_blvim()` mutes the
#' messages of its calls to `blvim()` (see `with_grid_conditions()`) and gives
#' instead a single message for the whole grid (see
#' `report_single_starts()`).
#'
#' @param alpha the return to scale parameter of the model (smaller than 1)
#' @param n_starts the number of starting points given by the user
#' @returns `NULL`, invisibly; called for its side effect of signalling the
#'   message
#' @noRd
signal_single_start <- function(alpha, n_starts) {
  cli::cli_inform(
    c("For {.code alpha < 1}, the equilibrium does not depend on the starting
      point.",
      "i" = "Only the first of the {n_starts} starting points is used (for
      {.code alpha = {alpha}})."
    ),
    class = c("blvim_single_start", "blvim_grid_condition"),
    alpha = alpha,
    n_starts = n_starts
  )
}

one_blvim <- function(costs, X, alpha, beta, Z,
                      all_kappa,
                      epsilon,
                      iter_max,
                      precision,
                      algorithm,
                      control,
                      with_kappa,
                      active_tolerance) {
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
      first_step = if (is.null(control$first_step)) 0 else control$first_step
    )
  } else if (algorithm == "newton") {
    pre <- blv_newton(costs, X, alpha, beta, Z, all_kappa, iter_max, precision,
      record_history = record_history,
      active_tolerance = active_tolerance
    )
  } else {
    pre <- blv(
      costs, X, alpha, beta, Z, all_kappa, epsilon, iter_max, precision,
      quadratic = algorithm == "quadratic", with_kappa,
      record_history = record_history,
      active_tolerance = active_tolerance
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
#' uses a projected gradient ascent of the potential for \eqn{\alpha\geq 1}
#' and a Newton method for \eqn{\alpha<1}. The model can be run from a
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
#' best maximum, each improvement being followed by a new local search.
#'
#' The options of the search are set by `greedy_control` (see
#' [blvim_greedy_control()], which describes the moves and the order in which
#' they are tried; its `neighbours` option is not used). The active and
#' inactive destinations of the moves are defined by `active_tolerance`. When
#' the possible moves of a kind are more numerous than the `max_trials`
#' option, a part of them is drawn at random, as are the starting points of
#' the random restarts: the result can then depend on the state of the random
#' number generator. The local search is also used with a single starting
#' point. For \eqn{\alpha\leq 1}, the potential is concave and all its local
#' maxima are global: the local search is skipped, with a message of class
#' `blvim_local_search_skipped`, and `search = "local"` gives the same result
#' as `search = "independent"`.
#'
#' The ascents of the local search are recorded as runs of the model:
#' [sim_logs()] gives the runs of the starting points (in their order) followed
#' by those of the local search, with the kind of `move` (`"start"`,
#' `"kill"`, `"activate"`, `"swap"` or `"random"`), the `destinations`
#' concerned (the number of active destinations of the starting point for
#' `"random"`) and whether the move was `accepted`, and `keep_runs = TRUE`
#' keeps the corresponding models.
#'
#' ## Default algorithm
#'
#' Computing an equilibrium is equivalent to finding a local maximum of the
#' potential function; see [sim_potential()]. The default `"automatic"`
#' algorithm selects its method according to \eqn{\alpha}:
#'
#' * for \eqn{\alpha\geq 1}, it maximises the potential with a projected
#'   gradient ascent, reported as `"gradient"` by [sim_diagnostic()] (see
#'   below);
#' * for \eqn{\alpha<1}, the potential is strictly concave: it has a unique
#'   maximum, at which all the attractivenesses are positive (but some can be
#'   astronomically small). The algorithm solves the equilibrium equations
#'   with a Newton method, reported as `"newton"` by [sim_diagnostic()] (see
#'   below). As the solution does not depend on the starting point, only the
#'   first of multiple starting points is used, with a message of class
#'   `blvim_single_start`: [sim_logs()] reports a single run. When `Z` is
#'   created by [blvim_initialise()], all its starting points are still
#'   generated, so that the random numbers drawn do not depend on
#'   \eqn{\alpha}.
#'
#' Both methods work with rescaled variables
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
#' The projected gradient ascent of `"automatic"` (for \eqn{\alpha\geq 1})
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
#' iteration, where \eqn{m} is the stability margin of the equilibrium (see
#' [sim_stability()]). As \eqn{m\leq\alpha-1}, this factor is at most
#' \eqn{1-\epsilon(1-\alpha)}, and the algorithm needs up to about
#' \eqn{\log\delta/\log(1-\epsilon(1-\alpha))} iterations (where
#' \eqn{\delta} is `precision`), more than 100,000 for \eqn{\alpha=0.99}
#' with the default values of `epsilon` and `precision`. This upper estimate
#' is close to the actual number of iterations when \eqn{m} is close to
#' \eqn{\alpha-1}, which is the case when the range of interaction is long
#' compared to the distances between the destinations, or when some
#' destinations are close to each other. With a short range of interaction,
#' the convergence can be much faster. The `"quadratic"` update multiplies the
#' corrections by the attractivenesses: its speed depends on their scale, and
#' it is much slower when some of them are small, as is common for
#' \eqn{\alpha} close to one. For \eqn{\alpha=1}, the convergence of both
#' algorithms can be arbitrarily slow. The `"linear"` algorithm is also slow
#' for \eqn{\alpha} slightly above one, where the destinations that vanish at
#' the equilibrium first decay very slowly: the same formula with
#' \eqn{|1-\alpha|} then gives a rough estimate of the number of iterations
#' (a heuristic, not a bound). When \eqn{|1-\alpha|<0.1}, `blvim()` warns if
#' the estimated number of iterations is larger than `iter_max` (for
#' \eqn{\alpha\leq 1} only with the `"quadratic"` update), and always for
#' \eqn{\alpha=1}.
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
#'   \gamma \leq \delta\,(1 + s),
#'   \qquad
#'   s = \max\left(1, \sum_i X_i, \max_j |g_j|\right),
#' }
#'
#' where \eqn{\delta} is specified by `precision`. As the iterates of the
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
#'   must equal `ncol(costs)`. For \eqn{\alpha<1}, the default algorithm uses
#'   only the first starting point (see the Default algorithm section).
#'
#' @param kappa A strictly positive numeric vector of conversion factors
#'   between destination attractivenesses and incoming flows. A scalar is
#'   recycled to all destinations. The default `1` gives the standard balance
#'   equations without destination-specific conversion factors.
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
#'   tolerance, used by all the algorithms; see the Convergence section.
#'
#' @param algorithm A character string selecting the equilibrium algorithm. It
#'   must be one of `"automatic"` (default), `"gradient_z"` (for
#'   \eqn{\alpha\geq 1}), `"linear"`, or `"quadratic"`; see the sections
#'   below.
#'
#' @param control A list of parameters for the algorithms, normally produced
#'   by [blvim_gradient_control()]. Only its `history` parameter is used by
#'   `"linear"`, `"quadratic"` and the Newton method of `"automatic"`
#'   (\eqn{\alpha<1}).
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
#'   When multiple starting points are used, the returned object represents the
#'   run with the largest final potential. Run summaries are available through
#'   [sim_logs()] and contain:
#'
#'   * `run`: index of the starting point;
#'   * `potential`: final potential;
#'   * `iterations`: number of reported iterations;
#'   * `converged`: whether the run converged (see the Convergence section);
#'   * `status`: stopping status of the algorithm;
#'   * `gap`: final duality gap;
#'   * `evaluations`: number of evaluations of the potential (gradient
#'     algorithms) or of the flows (Newton method, `"linear"` and
#'     `"quadratic"`);
#'   * `n_active`: number of active destinations of the final configuration;
#'   * `configuration`: identifier of the final configuration, shared by the
#'     runs that reach the same configuration and numbered by decreasing
#'     potential (see [sim_logs()] for the tolerances used to compare the
#'     final configurations);
#'   * `selected`: whether the run is the returned one.
#'
#'   With `search = "local"`, the logs also contain the runs of the local
#'   search, with the additional columns `move`, `destinations` and
#'   `accepted` (see the Local search section).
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
#' The independent calculations, the runs of the multiple starting points of
#' `blvim()` and the models of `grid_blvim()` with `search = "independent"`,
#' are spread over the workers of the plan set with [future::plan()] when the
#' \pkg{future.apply} package is installed and the plan has several workers,
#' for instance:
#'
#' ```r
#' future::plan(future::multisession, workers = 4)
#' models <- grid_blvim(costs, X, alphas, betas, blvim_initialise(n = 20))
#' future::plan(future::sequential)
#' ```
#'
#' The results do not depend on the plan: the starting points generated by
#' [blvim_initialise()] (or by a function) are drawn in the main process,
#' before the parallel calculations, exactly as in a sequential calculation
#' (with `shared_start = FALSE`, the starting points of all the models of
#' `grid_blvim()` are then held in memory at once). The workers use a single
#' thread of the linear algebra library, whatever the size of the models (see
#' the section "Threads"): for models with 500 destinations or more, the
#' results can therefore differ from a sequential calculation with a
#' multi-threaded library by rounding errors. The progress of a parallel
#' calculation of `grid_blvim()` (with `progress = TRUE`) is reported by the
#' workers with the \pkg{progressr} package, when it is installed: it is
#' shown with the handlers set by [progressr::handlers()], or a cli progress
#' bar when none is set. Within a
#' parallel calculation (for instance `grid_blvim()` called by the workers of
#' another parallel calculation), the calculations are sequential, as the
#' default nested plan has a single worker.
#'
#' With `search = "local"`, `blvim()` computes the runs of its starting points
#' in parallel, then its local search sequentially, with the random number
#' generator of the session. The greedy search of `grid_blvim()` follows the
#' values of `beta` for each value of `alpha` in parallel (its first phase),
#' then restarts the models from their neighbours sequentially. As the search
#' of each value of `alpha` and the neighbour restarts draw their random
#' numbers (some of the candidate moves, the random restarts) from their own
#' streams of the L'Ecuyer-CMRG generator, created from the seed of the
#' session before the parallel calculation, its results do not depend on the
#' plan either. As the first phase computes the values of `alpha` with a
#' single worker each, it can use at most as many workers as there are values
#' of `alpha`.
#'
#' With workers on other machines, such as a `cluster` plan on the nodes of
#' a computing cluster, set `gc = FALSE` in the plan, for instance
#' `future::plan(future::cluster, workers = cl, gc = FALSE)`. The
#' calculations are split into about four futures per worker, and recent
#' versions of \pkg{future} make each worker collect its garbage after each
#' future by default, an exchange with the main process that can cost about
#' a second per future with remote workers. The workers still collect their
#' garbage when needed.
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
#' # Default algorithm: gradient ascent on the potential for alpha >= 1
#' gradient_flows <- blvim(
#'   distances, production, 1.5, 1 / 250, attractiveness
#' )
#' gradient_flows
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
  check_positive_tolerance(active_tolerance)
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
  check_configuration(costs, X, alpha, beta, Z, kappa, bipartite)
  if (algorithm == "newton" && is.matrix(Z) && nrow(Z) > 1) {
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
      algorithm, control, with_kappa, active_tolerance,
      keep_flows = keep_runs || !parallel
    )
    if (parallel) {
      parallel_runs <- blvim_lapply(
        lapply(seq_len(nrow(Z)), function(k) Z[k, ]), run_task,
        parallel = TRUE
      )
    }
    for (k in seq_len(nrow(Z))) {
      pre <- if (parallel) parallel_runs[[k]] else run_task(Z[k, ])
      pre_potential <- internal_sim_potential(costs, X, alpha, beta, pre$Z[, 1], all_kappa)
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
        all_sims[[k]] <- new_sim_blvim(pre$Y, pre$Z[, 1], costs, alpha, beta,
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
    if (is.null(pre$Y)) {
      ## flows of the best run, dropped by the parallel workers: run it again,
      ## with a single thread as in the workers
      pre <- parallel_task(Z[best_run, ], blvim_run_task(
        costs, X, alpha, beta, all_kappa, epsilon, iter_max, precision,
        algorithm, control, with_kappa, active_tolerance,
        keep_flows = TRUE
      ))
    }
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
#' @param keep_flows whether to keep the flows `Y` in the result: they are
#'   dropped in the parallel workers (when the runs are not kept), so that
#'   the memory used does not grow with the number of starting points
#' @returns a function of a starting point, which returns the result of
#'   `one_blvim()`, without its component `Y` when `keep_flows` is `FALSE`
#' @noRd
blvim_run_task <- function(costs, X, alpha, beta, all_kappa, epsilon,
                           iter_max, precision, algorithm, control,
                           with_kappa, active_tolerance, keep_flows) {
  force_arguments()
  function(Z) {
    pre <- one_blvim(
      costs, X, alpha, beta, Z, all_kappa, epsilon, iter_max,
      precision, algorithm, control, with_kappa, active_tolerance
    )
    if (!keep_flows) {
      pre$Y <- NULL
    }
    pre
  }
}

#' Extract spatial interaction models produced by individual runs
#'
#' Extracts the spatial interaction model objects produced by the individual
#' algorithm runs performed by [blvim()].
#'
#' @param sim A spatial interaction model object produced by [blvim()], i.e. an
#'   object of class `sim` and `sim_blvim`
#' @param unique A logical scalar. If `TRUE`, only one model is returned for
#'   each distinct final configuration, the one with the largest potential
#'   (see details).
#' @inheritParams sim_logs
#' @param top `NULL` (default) or a positive integer: the number of best runs
#'   to keep (the number of best distinct final configurations when `unique`
#'   is `TRUE`), see the Selection of the best runs section.
#' @param potential_gap `NULL` (default) or a non-negative number: the largest
#'   relative gap between the potential of a kept run and the best potential,
#'   see the Selection of the best runs section.
#'
#' @returns A `sim_list` containing the available spatial interaction models
#'   produced by the algorithm runs.
#'
#'   For a single run, a one-element `sim_list` containing `sim` is returned. For
#'   multiple runs retained with `keep_runs = TRUE`, the models are returned in
#'   the same order as the starting points supplied to [blvim()] when `unique`
#'   is `FALSE`, and in the order of the final configurations when `unique` is
#'   `TRUE`. When `top` or `potential_gap` is given, the models are returned
#'   by decreasing potential.
#'
#'   When multiple runs were performed with `keep_runs = FALSE`, only the
#'   model associated with the largest final potential was retained: the
#'   function returns `NULL` when `unique` is `FALSE` and throws an error when
#'   `unique` is `TRUE`.
#'
#' @details See [blvim()] for details on how the `Z` and `keep_runs` arguments
#' determine the number of runs and whether the resulting spatial interaction
#' models are retained.
#'
#' With `unique = TRUE`, the runs are grouped by final configuration as in
#' [sim_logs()], using `configuration_tolerance` and `active_tolerance`. The
#' `k`-th element of the result is the best run of configuration `k`: the
#' first element is the model returned by [blvim()] and the potentials are
#' decreasing. The tolerances are not used when `unique` is `FALSE`.
#'
#' The location data of the returned models (names, positions and variables
#' of the origin and destination locations) are those of `sim`, including
#' modifications made after the call to [blvim()], for instance with
#' [`destination_positions<-()`] or [`location_names<-()`].
#'
#' Use [sim_logs()] to extract the summary information recorded for multiple
#' runs.
#'
#' @section Selection of the best runs:
#' Distinct local maxima of the potential can be very similar: they often
#' differ only by the activity of a few small destinations. As two runs reach
#' the same final configuration only when they have the same active
#' destinations (see [sim_logs()]), no value of `configuration_tolerance` can
#' group such maxima. `top` and `potential_gap` select instead the runs (or
#' the final configurations when `unique` is `TRUE`) by their potential, which
#' [blvim()] maximises.
#'
#' When `top` or `potential_gap` is given, the runs are sorted by decreasing
#' potential, the runs with the same potential being kept in their original
#' order. Let \eqn{P^*} be the largest potential of the runs. `potential_gap`
#' keeps the runs whose potential \eqn{P} satisfies
#' \deqn{\frac{P^* - P}{|P^*|} \leq \textrm{potential\_gap},}{(P* - P) /
#' |P*| <= potential_gap,}
#' a relative gap that does not depend on the sign of the potential (which is
#' often negative). When \eqn{P^* = 0}, the absolute gap \eqn{P^* - P} is
#' used instead. `top` then keeps (at most) the `top` first runs. For
#' instance, `potential_gap = 1e-3` keeps the runs whose potential is within
#' 0.1% of the best one and `potential_gap = 0` the runs that reach exactly
#' the best potential.
#'
#' @examples
#' distances <- french_cities_distances[1:10, 1:10] / 1000
#' production <- rep(1, 10)
#' attractiveness <- log(french_cities$area[1:10])
#' attractiveness <- attractiveness / sum(attractiveness) * sum(production)
#'
#' # A single run produces a one-element sim_list
#' single <- blvim(
#'   distances,
#'   production,
#'   1.5,
#'   1 / 250,
#'   attractiveness
#' )
#' length(sim_runs(single))
#'
#' # Multiple runs, with all spatial interaction models retained
#' starts <- rbind(
#'   attractiveness,
#'   rev(attractiveness)
#' )
#'
#' multiple <- blvim(
#'   distances,
#'   production,
#'   1.5,
#'   1 / 250,
#'   starts,
#'   keep_runs = TRUE
#' )
#'
#' runs <- sim_runs(multiple)
#' length(runs)
#'
#' # One model per distinct final configuration
#' set.seed(1)
#' many <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 10),
#'   bipartite = FALSE, keep_runs = TRUE
#' )
#' distinct <- sim_runs(many, unique = TRUE)
#' length(distinct)
#' grid_sim_potential(distinct)
#'
#' # The three best runs, and the configurations within 20% of the best one
#' grid_sim_potential(sim_runs(many, top = 3))
#' grid_sim_potential(sim_runs(many, unique = TRUE, potential_gap = 0.2))
#'
#' @seealso
#' [blvim()] for computing equilibrium spatial interaction models,
#' [sim_logs()] for summaries of the individual runs, and [sim_list()] for
#' collections of spatial interaction models.
#'
#' @export
sim_runs <- function(sim, unique = FALSE, configuration_tolerance = NULL,
                     active_tolerance = NULL, top = NULL,
                     potential_gap = NULL) {
  if (!inherits(sim, "sim_blvim")) {
    cli::cli_abort("{.arg sim} must be an object of class {.cls sim_blvim}")
  }
  if (!rlang::is_bool(unique)) {
    cli::cli_abort("{.arg unique} must be {.code TRUE} or {.code FALSE}")
  }
  check_tolerance(configuration_tolerance)
  check_tolerance(active_tolerance)
  check_top(top)
  check_potential_gap(potential_gap)
  if (is.null(sim$logs)) {
    ## single run (kept by any selection)
    return(sim_list(list(sim), validate = FALSE))
  }
  runs <- sim$runs
  if (is.null(runs)) {
    if (!unique) {
      return(NULL)
    }
    cli::cli_abort(c(
      "The models of the individual runs are not available",
      "i" = "Use {.code keep_runs = TRUE} in {.fn blvim} to keep them."
    ))
  }
  ## location data may have been modified after the call to blvim()
  attr(runs, "common")$origin <- sim$origin
  attr(runs, "common")$destination <- sim$destination
  if (!unique && is.null(top) && is.null(potential_gap)) {
    return(runs)
  }
  logs <- sim_logs(sim,
    configuration_tolerance = configuration_tolerance,
    active_tolerance = active_tolerance
  )
  runs[selected_runs(logs, unique, top, potential_gap)]
}


#' Extract summaries of individual algorithm runs
#'
#' Extracts the summary information recorded for the individual algorithm runs
#' performed by [blvim()].
#'
#' @param sim A spatial interaction model object produced by [blvim()], i.e. an
#'   object of class `sim` and `sim_blvim`
#' @param configuration_tolerance `NULL` or a positive number: largest
#'   difference between the rescaled attractivenesses of two runs that reach
#'   the same final configuration (see details). The default `NULL` uses the
#'   value chosen by [blvim()], the square root of its `precision`.
#' @param active_tolerance `NULL` or a positive number: threshold on the
#'   rescaled attractivenesses above which a destination is active (see
#'   details). The default `NULL` uses the tolerance of the model (see the
#'   Tolerance of the active destinations section of [sim_active()]).
#'
#' @returns A data frame of class `blvim_logs` with one row per starting point
#'   and the following columns:
#'
#'   * `run`: index of the run, from 1 to the number of starting points;
#'   * `potential`: final value of the potential;
#'   * `iterations`: number of iterations;
#'   * `converged`: whether the run converged;
#'   * `status`: stopping status reported by the algorithm;
#'   * `gap`: final duality gap (see the Convergence section of [blvim()]);
#'   * `evaluations`: number of evaluations of the potential (gradient
#'     algorithms) or of the flows (Newton method, `"linear"` and
#'     `"quadratic"`);
#'   * `n_active`: number of active destinations of the final configuration;
#'   * `configuration`: identifier of the final configuration (see details);
#'   * `selected`: whether the run is the one returned by [blvim()].
#'
#' @details
#' The rows are in the same order as the starting points supplied to
#' [blvim()]. Run summaries are retained independently of the value of
#' `keep_runs`.
#'
#' The final configuration of a run is described by its rescaled
#' attractivenesses \eqn{U_j = \kappa_j Z_j / \sum_k \kappa_k Z_k}. A
#' destination is active when \eqn{U_j} is larger than `active_tolerance`
#' (the tolerance of the model by default, see [sim_active()]). Two runs reach
#' the same configuration when they have the same active destinations and their
#' rescaled attractivenesses differ by at most `configuration_tolerance`
#' (maximum of the absolute differences). By default, this tolerance is the
#' square root of the `precision` used by [blvim()] (\eqn{10^{-3}} for the
#' default precision),
#' which leaves a safety margin with respect to the accuracy of the final
#' configurations, in particular when the potential is flat around a maximum.
#'
#' The configurations are numbered by decreasing best potential, so that
#' configuration 1 is the one of the selected run. They are identified
#' greedily: the runs are processed by decreasing potential and each run is
#' compared to the best run of each configuration found so far. With a large
#' `configuration_tolerance`, the result can therefore depend on the order of
#' the potentials. The number of runs that reach the best configuration
#' measures the reliability of the multiple starts: when it is reached by a
#' single run, more starting points might find a better one.
#'
#' The configurations are recomputed by `sim_logs()` from the final rescaled
#' attractivenesses of the runs, which [blvim()] always retains: changing the
#' tolerances does not require `keep_runs = TRUE`.
#'
#' The `summary()` and `autoplot()` methods of the result (see
#' [summary.blvim_logs()] and [autoplot.blvim_logs()]) describe and display
#' these summaries.
#'
#' See [blvim()] for details on how the nature of `Z` determines the number of
#' runs. Use [sim_runs()] to extract the complete spatial interaction models
#' produced by the runs when they are available.
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000
#' production <- rep(1, 15)
#'
#' # Multiple runs from random starting points
#' set.seed(1)
#' starts <- blvim_initialise(n = 20)
#' model <- blvim(distances, production, 1.5, 1 / 50, starts,
#'   bipartite = FALSE
#' )
#' logs <- sim_logs(model)
#' head(logs)
#'
#' # The run returned by blvim()
#' logs[logs$selected, ]
#'
#' # Number of runs reaching each final configuration
#' table(logs$configuration)
#'
#' # A single run gives a one-row data frame
#' single <- blvim(distances, production, 1.5, 1 / 50, rep(1, 15),
#'   bipartite = FALSE
#' )
#' sim_logs(single)
#'
#' @seealso [blvim()], [sim_runs()], [sim_diagnostic()],
#'   [summary.blvim_logs()], [autoplot.blvim_logs()]
#'
#' @export
sim_logs <- function(sim, configuration_tolerance = NULL,
                     active_tolerance = NULL) {
  if (!inherits(sim, "sim_blvim")) {
    cli::cli_abort("{.arg sim} must be an object of class {.cls sim_blvim}")
  }
  check_tolerance(configuration_tolerance)
  active_tolerance <- model_active_tolerance(sim, active_tolerance)
  if (is.null(sim$logs)) {
    sim_diag <- sim$diagnostic
    na_if_null <- function(x, na) if (is.null(x)) na else x
    logs <- data.frame(
      run = 1L,
      potential = sim_potential(sim),
      iterations = sim_iterations(sim),
      converged = sim_converged(sim),
      status = na_if_null(sim_diag$status, NA_character_),
      gap = na_if_null(sim_diag$duality_gap, NA_real_),
      evaluations = na_if_null(sim_diag$eval, NA_integer_),
      n_active = sum(active_destinations(
        rescaled_attractiveness(sim$Z, sim$kappa), active_tolerance
      )),
      configuration = 1L,
      selected = TRUE
    )
  } else {
    logs <- sim$logs
    if (is.null(configuration_tolerance)) {
      configuration_tolerance <- sim$configuration_tolerance
    }
    configurations <- run_configurations(
      sim$final_U, logs$potential,
      active_tolerance = active_tolerance,
      configuration_tolerance = configuration_tolerance
    )
    logs$n_active <- configurations$n_active
    logs$configuration <- configurations$configuration
  }
  new_blvim_logs(logs)
}


#' @export
initial_attractiveness.sim_blvim <- function(sim, ...) {
  sim$initial_Z
}
