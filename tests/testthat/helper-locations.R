## Random locations for tests. With kappa = TRUE, random conversion factors
## kappa are generated (after all the other random values, so that a given seed
## gives the same locations with and without kappa) and Z is rescaled to the
## weighted simplex sum(kappa * Z) = sum(X). Otherwise kappa is a vector of
## ones. In both cases, config$kappa can be passed to blvim().
create_locations <- function(nprod, ndest, seed = 0, symmetric = FALSE,
                             kappa = FALSE) {
  if (symmetric && nprod != ndest) {
    cli::cli_abort(
      c("symmetric settings must have the same number of production and destination locations",
        "x" = "{.val {nprod}} (production) is different from {.val {ndest}} (destination)"
      )
    )
  }
  withr::local_seed(seed)
  if (symmetric) {
    positions <- matrix(rnorm(nprod * 2), ncol = 2)
    distances <- as.matrix(dist(positions))
    pos_prod <- positions
    pos_dest <- positions
  } else {
    pos_prod <- matrix(rnorm(nprod * 2), ncol = 2)
    pos_dest <- matrix(rnorm(ndest * 2), ncol = 2)
    distances <- as.matrix(dist(rbind(pos_prod, pos_dest)))[1:nprod, (nprod + 1):(nprod + ndest)]
  }
  dimnames(distances) <- NULL
  d_scale <- median(distances[distances > 0])
  production <- runif(nrow(pos_prod), min = 0.1, max = 2)
  attractiveness <- runif(nrow(pos_dest), min = 1, max = 2)
  ## make sure attractivenesses and productions align
  attractiveness <- attractiveness / sum(attractiveness) * sum(production)
  if (kappa) {
    kappas <- runif(ndest, min = 0.5, max = 2)
    attractiveness <- attractiveness / sum(kappas * attractiveness) *
      sum(production)
  } else {
    kappas <- rep(1, ndest)
  }
  list(
    costs = distances, X = production, Z = attractiveness, kappa = kappas,
    pp = pos_prod, pd = pos_dest, scale = d_scale
  )
}

#' A small non bipartite model with a near tie of the largest flows
#'
#' Four locations A (0, 0), B (1, 0), C (-1, 0) and D (0, 3), with unit
#' productions, costs equal to the distances, `alpha = beta = 1` and the
#' attractivenesses `c(0.2, 1, z_c, 1)` (static model). The largest flow of A
#' goes to B, and its flow to C is `z_c` times this flow (an exact tie for
#' `z_c = 1`); B, C and D send their largest flow to themselves.
#'
#' @param z_c the attractiveness of C
#' @returns a `sim_wpc` object with names and positions
#' @noRd
main_test_model <- function(z_c = 0.95) {
  positions <- matrix(c(0, 1, -1, 0, 0, 0, 0, 3), ncol = 2)
  locations <- list(names = c("A", "B", "C", "D"), positions = positions)
  static_blvim(as.matrix(dist(positions)), rep(1, 4), 1, 1,
    c(0.2, 1, z_c, 1),
    bipartite = FALSE, origin_data = locations, destination_data = locations
  )
}

#' A small collection of non bipartite models with positions and names
#'
#' @returns a `sim_list` of 6 models of `grid_blvim()` on 10 locations,
#'   computed with `precision = 1e-6`
#' @noRd
main_test_models <- function() {
  config <- create_locations(10, 10, seed = 2026, symmetric = TRUE)
  locations <- list(names = LETTERS[1:10], positions = config$pp)
  grid_blvim(config$costs, config$X,
    alphas = c(1.1, 1.3, 1.5),
    betas = 1 / c(0.5, 1),
    config$Z,
    bipartite = FALSE, precision = 1e-6,
    origin_data = locations, destination_data = locations
  )
}

#' A collection of models with alternating centres
#'
#' 11 equally spaced locations on a line, with uniform productions: the
#' central location F is the only centre at small `beta`, then pairs of
#' centres appear (C and I, D and H, E and G), then three or four centres.
#'
#' @returns a `sim_list` of 20 models of `grid_blvim()`, computed with
#'   `precision = 1e-6`, with names and positions
#' @noRd
coactivation_test_models <- function() {
  positions <- cbind(x = seq(0, 1, length.out = 11), y = 0)
  locations <- list(names = LETTERS[1:11], positions = positions)
  grid_blvim(as.matrix(stats::dist(positions)), rep(1, 11),
    alphas = c(1.1, 1.3), betas = 1:10, rep(1, 11),
    bipartite = FALSE, precision = 1e-6,
    origin_data = locations, destination_data = locations
  )
}
