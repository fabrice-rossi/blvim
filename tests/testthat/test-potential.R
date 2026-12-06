test_that("potential is NA when it cannot be computed", {
  config <- create_locations(40, 50, seed = 0)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_true(is.na(sim_potential(model)))
})

test_that("potential is correctly computed", {
  for (k in 1:5) {
    config <- create_locations(35 + k, 45 + k, seed = k)
    withr::local_seed(2 * k)
    kappas <- runif(45 + k, min = 0.5, max = 1.5)
    model <- blvim(config$costs, config$X, 1.5, 1, config$Z,
      kappa = kappas,
      precision = .Machine$double.eps^0.5
    )
    exp_c <- exp(-inverse_cost(model) * costs(model))
    z_alpha <- attractiveness(model)^(return_to_scale(model))
    the_potential <- as.numeric(production(model) %*% log(exp_c %*% z_alpha)) / return_to_scale(model) - sum(kappas * attractiveness(model))
    expect_equal(sim_potential(model), the_potential)
  }
})

test_that("Jacobian is NA when it cannot be computed", {
  config <- create_locations(40, 50, seed = 0)
  model <- static_blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_true(is.na(sim_residual_jacobian(model)))
})

test_that("Jacobian is correctly computed", {
  for (k in 1:5) {
    config <- create_locations(35 + k, 45 + k, seed = k)
    withr::local_seed(2 * k)
    kappas <- runif(45 + k, min = 0.5, max = 1.5)
    ## the reference implementation assumes positive attractivenesses, as
    ## obtained with the BLV algorithms
    model <- blvim(config$costs, config$X, 1.5, 25, config$Z,
      kappa = kappas, algorithm = "linear",
      precision = .Machine$double.eps^0.5
    )
    expect_equal(sim_residual_jacobian(model),
      residual_jacobian_non_zero(model),
      tolerance = 1e-5
    )
  }
})

test_that("restricted Jacobian is the Jacobian of the restricted model", {
  config <- create_locations(20, 25, seed = 1, kappa = TRUE)
  model <- blvim(config$costs, config$X, 1.5, 10, config$Z,
    kappa = config$kappa
  )
  active <- sim_active(model)
  expect_true(any(!active) && sum(active) > 2)
  jacobian <- sim_residual_jacobian(model, active_only = TRUE)
  expect_equal(dim(jacobian), rep(sum(active), 2))
  expect_equal(jacobian, sim_residual_jacobian(model)[active, active])
  dnames <- destination_names(model)[active]
  expect_equal(dimnames(jacobian), list(dnames, dnames))
})

test_that("restricted Jacobian is finite for alpha < 1", {
  config <- create_locations(20, 25, seed = 2, kappa = TRUE)
  model <- blvim(config$costs, config$X, 0.8, 1, config$Z,
    kappa = config$kappa, algorithm = "linear"
  )
  ## a destination with a zero attractiveness makes the full Jacobian infinite
  model$Z[1] <- 0
  expect_false(all(is.finite(sim_residual_jacobian(model))))
  jacobian <- sim_residual_jacobian(model, active_only = TRUE)
  expect_equal(dim(jacobian), c(24, 24))
  expect_true(all(is.finite(jacobian)))
})

test_that("restricted Jacobian parameters are checked", {
  config <- create_locations(10, 10, seed = 1)
  model <- blvim(config$costs, config$X, 1.5, 1, config$Z)
  expect_error(sim_residual_jacobian(model, active_only = "yes"))
  expect_error(sim_residual_jacobian(model, active_only = NA))
  expect_error(sim_residual_jacobian(model, active_tolerance = -1))
  expect_error(sim_residual_jacobian(model, active_tolerance = "a"))
})

## naive (underflowing) reference of the potential
naive_potential <- function(costs, X, alpha, beta, Z, kappa) {
  S <- exp(-beta * costs) %*% (Z^alpha)
  sum(X * log(S)) / alpha - sum(kappa * Z)
}

test_that("the potential is computed without underflow", {
  config <- create_locations(10, 15, seed = 3)
  Z <- config$Z
  Z[c(2, 5)] <- 0
  kappa <- seq(1, 2, length.out = 15)
  for (beta in c(1, 5)) {
    expect_equal(
      internal_sim_potential(config$costs, config$X, 1.3, beta, Z, kappa),
      naive_potential(config$costs, config$X, 1.3, beta, Z, kappa)
    )
  }
  ## shifting the costs of each origin i by c_i shifts the potential by
  ## -beta sum_i X_i c_i / alpha, while the naive version underflows
  shift <- seq(1000, 2000, length.out = 10)
  shifted <- config$costs + shift
  expect_equal(naive_potential(shifted, config$X, 1.3, 5, Z, kappa), -Inf)
  expect_equal(
    internal_sim_potential(shifted, config$X, 1.3, 5, Z, kappa),
    internal_sim_potential(config$costs, config$X, 1.3, 5, Z, kappa) -
      5 * sum(config$X * shift) / 1.3
  )
  ## an origin without production that reaches no destination is ignored
  X <- config$X
  X[1] <- 0
  shifted <- config$costs
  shifted[1, ] <- 1e4
  expect_true(is.nan(naive_potential(shifted, X, 1.3, 1, Z, kappa)))
  expect_equal(
    internal_sim_potential(shifted, X, 1.3, 1, Z, kappa),
    internal_sim_potential(config$costs, X, 1.3, 1, Z, kappa)
  )
})

test_that("blvim and sim_potential work at large beta (#36)", {
  config <- create_locations(10, 15, seed = 3)
  shift <- seq(1000, 2000, length.out = 10)
  withr::local_seed(1)
  Z <- matrix(runif(3 * 15, min = 0.5, max = 1.5), nrow = 3)
  model <- blvim(config$costs, config$X, 1.3, 5, Z)
  shifted <- blvim(config$costs + shift, config$X, 1.3, 5, Z)
  ## the two runs follow different rounding errors and agree only up to
  ## their precision
  expect_equal(attractiveness(shifted), attractiveness(model),
    tolerance = 1e-5
  )
  expect_true(all(is.finite(sim_logs(shifted)$potential)))
  expect_equal(
    sim_potential(shifted),
    sim_potential(model) - 5 * sum(config$X * shift) / 1.3
  )
})

test_that("log_received_flow gives the flow per unit of Z^alpha", {
  config <- create_locations(10, 15, seed = 3)
  Z <- config$Z
  Z[c(2, 5)] <- 0
  W <- exp(-2 * config$costs)
  S <- W %*% (Z^1.3)
  expected <- colSums(config$X / as.vector(S) * W)
  log_s <- log_s_origins(config$costs, 1.3, 2, Z)
  expect_equal(
    exp(log_received_flow(config$costs, config$X, 2, log_s)), expected
  )
  ## invariant when the costs of each origin are shifted
  shifted <- config$costs + seq(1000, 2000, length.out = 10)
  log_s <- log_s_origins(shifted, 1.3, 2, Z)
  expect_equal(exp(log_received_flow(shifted, config$X, 2, log_s)), expected)
  ## origins without production are ignored, no flow without them
  expect_equal(
    log_received_flow(config$costs, rep(0, 10), 2, log_s),
    rep(-Inf, 15)
  )
})

test_that("the Jacobian is computed without underflow", {
  config <- create_locations(10, 15, seed = 3, kappa = TRUE)
  Z <- config$Z
  Z[c(2, 5)] <- 0
  for (alpha in c(0.8, 1, 1.3)) {
    jacobian <- residual_jacobian(
      config$costs, config$X, alpha, 5, Z, config$kappa
    )
    ## naive reference
    W <- exp(-5 * config$costs)
    S <- as.vector(W %*% Z^alpha)
    expected <- -alpha * outer(Z^alpha, Z^(alpha - 1)) *
      crossprod(config$X * W / S, W / S)
    diag(expected) <- diag(expected) - config$kappa +
      alpha * Z^(alpha - 1) * colSums(config$X * W / S)
    expect_equal(jacobian, expected)
    ## invariant when the costs of each origin are shifted
    shifted <- config$costs + seq(1000, 2000, length.out = 10)
    expect_equal(
      residual_jacobian(shifted, config$X, alpha, 5, Z, config$kappa),
      jacobian
    )
  }
})

test_that("stability and sensitivity work at large beta (#36)", {
  config <- create_locations(10, 15, seed = 3, kappa = TRUE)
  shift <- seq(1000, 2000, length.out = 10)
  for (alpha in c(1, 1.3)) {
    model <- blvim(config$costs, config$X, alpha, 5, config$Z,
      kappa = config$kappa
    )
    shifted <- blvim(config$costs + shift, config$X, alpha, 5, config$Z,
      kappa = config$kappa
    )
    ## the two equilibria agree only up to the precision of the runs
    expect_equal(sim_stability(shifted), sim_stability(model),
      tolerance = 1e-5
    )
    expect_equal(sim_sensitivity(shifted), sim_sensitivity(model),
      tolerance = 1e-5
    )
  }
})

test_that("the solvers return the potential of their result", {
  config <- create_locations(10, 15, seed = 4)
  withr::local_seed(5)
  kappa <- runif(15, min = 0.5, max = 1.5)
  X <- config$X
  ## an origin without production
  X[2] <- 0
  shift <- seq(1000, 2000, length.out = 10)
  for (algorithm in c("gradient", "gradient_z", "linear", "quadratic",
                      "newton")) {
    alpha <- if (algorithm == "newton") 0.8 else 1.3
    for (costs in list(config$costs, config$costs + shift)) {
      pre <- one_blvim(costs, X, alpha, 5, config$Z, kappa,
        epsilon = 0.05, iter_max = 2000L, precision = 1e-6,
        algorithm = algorithm, control = blvim_gradient_control(),
        with_kappa = TRUE, active_tolerance = 1e-5
      )
      expect_equal(
        pre$potential,
        internal_sim_potential(costs, X, alpha, 5, pre$Z[, 1], kappa)
      )
    }
  }
  ## the potentials of the logs are those of the runs
  Z <- matrix(runif(3 * 15, min = 0.5, max = 1.5), nrow = 3)
  model <- blvim(config$costs, config$X, 1.3, 5, Z, kappa = kappa,
    keep_runs = TRUE
  )
  expect_equal(
    sim_logs(model)$potential,
    vapply(sim_runs(model), sim_potential, numeric(1))
  )
})
