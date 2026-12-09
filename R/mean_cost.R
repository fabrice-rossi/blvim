#' Compute the mean cost of the trips of a spatial interaction model
#'
#' The mean cost of the trips of a spatial interaction model is the average of
#' the costs weighted by the flows,
#'
#' \deqn{
#'   \bar{c}=\frac{\sum_{i=1}^{n}\sum_{j=1}^{p}Y_{ij}c_{ij}}
#'   {\sum_{i=1}^{n}\sum_{j=1}^{p}Y_{ij}},
#' }
#'
#' where \eqn{Y_{ij}} is the flow from origin \eqn{i} to destination \eqn{j}
#' (see [flows()]) and \eqn{c_{ij}} the corresponding cost (see [costs()]):
#' with travel times as costs, the mean duration of a trip. It summarises the
#' spatial extent of the exchanges, as [diversity()] summarises the
#' concentration of the activity, and is a natural statistic to compare to
#' observed data (see [calibrate_beta()]). The flows between locations that
#' cannot reach each other (infinite costs) are zero and do not contribute
#' to the mean. The function applies also to a collection of spatial
#' interaction models (a `sim_list`), and the mean costs of the models of a
#' `sim_df` are given in its `mean_cost` column (see [sim_df()]).
#'
#' @param sim a spatial interaction model object (an object of class `sim`) or
#'   a collection of spatial interaction models (an object of class
#'   `sim_list`)
#' @param ... additional parameters (not used)
#' @returns the mean cost of the trips of the model. In the case of a
#'   `sim_list`, the function returns a numeric vector with one value per
#'   spatial interaction model.
#' @seealso [flows()], [costs()], [grid_mean_cost()], [calibrate_beta()],
#'   [diversity()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' model <- static_blvim(distances, production, 1.5, 1 / 100, attractiveness,
#'   bipartite = FALSE
#' )
#' mean_cost(model)
#' ## longer trips with a larger cost scale
#' mean_cost(static_blvim(distances, production, 1.5, 1 / 200, attractiveness,
#'   bipartite = FALSE
#' ))
mean_cost <- function(sim, ...) {
  UseMethod("mean_cost")
}

#' @export
#' @rdname mean_cost
mean_cost.sim <- function(sim, ...) {
  rlang::check_dots_empty()
  Y <- flows(sim)
  used <- Y > 0
  sum(Y[used] * costs(sim)[used]) / sum(Y)
}

#' @export
#' @rdname mean_cost
mean_cost.sim_list <- function(sim, ...) {
  rlang::check_dots_empty()
  sim_list_sapply(sim, mean_cost, empty = numeric())
}

#' Compute the mean costs of the trips of a collection of spatial interaction
#' models
#'
#' The function computes for each spatial interaction model of its `sim_list`
#' parameter the [mean_cost()] of its trips and returns the values as a
#' vector.
#'
#' Note that [mean_cost()] is generic and can be applied directly to
#' `sim_list` objects. The current function is provided to be explicit in R
#' code about what is a single model and what is a collection of models (using
#' function names that start with `"grid_"`).
#'
#' @param sim a collection of spatial interaction models, an object of class
#'   `sim_list`
#' @param ... additional parameters (not used)
#' @returns a vector of mean costs, one per spatial interaction model
#' @seealso [mean_cost()], [grid_diversity()] and [grid_blvim()]
#' @export
#'
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- log(french_cities$population[1:15])
#' attractiveness <- log(french_cities$area[1:15])
#' all_flows <- grid_blvim(
#'   distances, production, c(1.1, 1.25, 1.5),
#'   c(1, 2, 3, 4) / 500, attractiveness,
#'   bipartite = FALSE
#' )
#' grid_mean_cost(all_flows) ## should be a length 12 vector
grid_mean_cost <- function(sim, ...) {
  mean_cost(sim, ...)
}

#' Calibrate the inverse cost scale of a spatial interaction model
#'
#' The parameter \eqn{\beta} multiplies the costs in the spatial interaction
#' models: \eqn{1/\beta} is a cost scale, in the unit of the costs, and a
#' range of values of \eqn{\beta} that suits a data set has no reason to suit
#' another one. This function computes the values of \eqn{\beta} at which the
#' flows of the static model with equal attractivenesses reach a target,
#' either a mean cost of the trips (see [mean_cost()]) or a share of local
#' trips. They give a range of meaningful values of \eqn{\beta} for a data
#' set, before any calculation of equilibria.
#'
#' With equal attractivenesses, the flows of the production constrained model
#' (see [static_blvim()]) do not depend on \eqn{\alpha}:
#'
#' \deqn{
#'   Y_{ij}=X_i\frac{\exp(-\beta c_{ij})}{\sum_{l=1}^{p}\exp(-\beta c_{il})}.
#' }
#'
#' When \eqn{\beta} increases, the trips concentrate on the cheapest
#' destinations of their origin: their mean cost decreases from the mean of
#' the costs (at \eqn{\beta=0}) to the mean of the smallest cost of each
#' origin (when \eqn{\beta} tends to infinity), and their share of local
#' trips, the share of the trips that go to the cheapest destination (or
#' destinations) of their origin, increases to 1. A share of local trips close
#' to 1 gives the smallest value of \eqn{\beta} at which there is almost no
#' exchange between the locations: in a non-bipartite model with zero costs
#' on the diagonal, the cheapest destination of an origin is the origin
#' itself, and the local trips stay in their location. The definition holds
#' for bipartite models, where it means that almost all the trips go to the
#' cheapest destination of their origin. A target mean cost can come from
#' observed data, for instance an average duration of the shopping trips,
#' keeping in mind that the mean cost of the equilibria of [blvim()] differs
#' from the one of equal attractivenesses (their concentration in a few
#' destinations makes the trips longer in general).
#'
#' Exactly one of `mean_cost` and `local_share` must be given. The values of
#' \eqn{\beta} are found by root finding on \eqn{\log\beta}, both targets
#' being monotonic functions of \eqn{\beta}. A target that cannot be
#' reached (outside of the range described above) gives an error.
#'
#' @param costs a cost matrix, with one row per origin and one column per
#'   destination
#' @param X a vector of positive productions, one per origin: the weights of
#'   the origins in the mean cost and in the share of local trips
#' @param mean_cost a numeric vector of target mean costs of the trips (in the
#'   unit of `costs`), or `NULL`
#' @param local_share a numeric vector of target shares of local trips, in
#'   \eqn{(0, 1)}, or `NULL`
#' @param tolerance the relative tolerance on \eqn{\beta}
#' @returns a numeric vector of values of \eqn{\beta}, one per target value
#' @seealso [mean_cost()], [static_blvim()], [grid_blvim()]
#' @export
#'
#' @examples
#' ## travel times in minutes between the cities of Ile-de-France
#' idf <- french_cities$region == 11
#' times <- french_cities_times[idf, idf] / 60
#' trips <- french_cities$population[idf] / 1000
#' ## cost scales (in minutes) at which 95% and 50% of the trips stay in
#' ## their city
#' 1 / calibrate_beta(times, trips, local_share = c(0.95, 0.5))
#' ## cost scale at which the mean trip lasts 10 minutes
#' 1 / calibrate_beta(times, trips, mean_cost = 10)
calibrate_beta <- function(costs, X, mean_cost = NULL, local_share = NULL,
                           tolerance = 1e-8) {
  check_costs_production(costs, X)
  check_positive_number(tolerance)
  if (is.null(mean_cost) == is.null(local_share)) {
    cli::cli_abort(
      "Exactly one of {.arg mean_cost} and {.arg local_share} must be given."
    )
  }
  ## costs shifted by the smallest cost of their origin: the cheapest
  ## destinations have a zero shifted cost and a weight of one, which avoids
  ## underflows at large beta
  row_min <- apply(costs, 1, min)
  shifted <- costs - row_min
  cheapest <- shifted == 0
  finite <- is.finite(shifted)
  differences <- shifted[finite & shifted > 0]
  if (length(differences) == 0) {
    cli::cli_abort(c(
      "The flows of the static model do not depend on {.arg beta}.",
      "i" = "Each origin has the same cost for all the destinations it can
      reach."
    ))
  }
  weights <- X / sum(X)
  shares <- function(beta) {
    W <- exp(-beta * shifted)
    ## at beta = 0, 0 * Inf is not a number
    W[!finite] <- 0
    W / rowSums(W)
  }
  statistic <- if (is.null(mean_cost)) {
    targets <- local_share
    check_targets(local_share)
    function(beta) sum(weights * rowSums(shares(beta) * cheapest))
  } else {
    targets <- mean_cost
    check_targets(mean_cost)
    used_costs <- costs
    used_costs[!finite] <- 0
    function(beta) sum(weights * rowSums(shares(beta) * used_costs))
  }
  ## range of the statistic: at beta = 0 and at an infinite beta
  limits <- c(
    statistic(0),
    if (is.null(mean_cost)) 1 else sum(weights * row_min)
  )
  low <- min(limits)
  high <- max(limits)
  outside <- !(targets > low & targets < high)
  if (any(outside)) {
    what <- if (is.null(mean_cost)) "local_share" else "mean_cost"
    cli::cli_abort(c(
      "{.arg {what}} must be strictly between {signif(low, 6)} and
      {signif(high, 6)} for these costs and productions.",
      "x" = "{.arg {what}} is {targets[outside]}."
    ))
  }
  ## bracket of log(beta) around the scale of the cost differences
  log_beta_0 <- -log(stats::median(differences))
  vapply(targets, function(target) {
    f <- function(log_beta) statistic(exp(log_beta)) - target
    lower <- log_beta_0 - 1
    upper <- log_beta_0 + 1
    while (sign(f(lower)) == sign(f(upper))) {
      lower <- lower - 2
      upper <- upper + 2
    }
    exp(stats::uniroot(f, c(lower, upper), tol = tolerance)$root)
  }, numeric(1))
}

#' Validate the targets of calibrate_beta()
#'
#' @param value the target values, a non-empty numeric vector of finite
#'   numbers (their range is checked by `calibrate_beta()`)
#' @param arg the name of the argument
#' @param call caller environment for proper error reporting
#' @returns `NULL`, invisibly; called for its side effect
#' @noRd
check_targets <- function(value, arg = rlang::caller_arg(value),
                          call = rlang::caller_env()) {
  if (!is.numeric(value) || length(value) == 0L || !all(is.finite(value))) {
    cli::cli_abort(
      c("{.arg {arg}} must be a non-empty vector of finite numbers",
        "x" = wrong_value_bullet(value)
      ),
      call = call
    )
  }
  invisible(NULL)
}
