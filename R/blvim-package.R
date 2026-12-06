#' @section Package options:
#'
#' - `blvim.name_avoid_flows`: default value of the `name_avoid_flows`
#'   argument of the flow maps with names ([autoplot.sim()],
#'   [grid_autoplot()], [autoplot.sim_list()] and [grid_var_autoplot()]),
#'   0.25 when the option is not set: with ggrepel, the names avoid the drawn
#'   arrows whose flow is at least this fraction of the largest drawn flow.
#'   `options(blvim.name_avoid_flows = NA)` disables this repulsion.
#' - `blvim.name_avoid_size`: size of the zones avoided by the names along
#'   the arrows (the `point.size` of ggrepel), a non negative number, 1 when
#'   the option is not set. Larger values keep the names further from the
#'   arrows, 0 lets them touch the arrows.
#'
#' @keywords internal
"_PACKAGE"

## usethis namespace: start
#' @importFrom Rcpp sourceCpp
#' @useDynLib blvim, .registration = TRUE
#' @importFrom stats median
#' @importFrom stats quantile
#' @importFrom rlang .data
## usethis namespace: end
NULL
