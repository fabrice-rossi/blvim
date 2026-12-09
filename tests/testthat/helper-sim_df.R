test_sim_df_modifications <- function(models_df, models) {
  names_before <- names(models_df)
  ## standard modification data.frame style
  models_df$renyi <- grid_diversity(sim_column(models_df), "renyi", 3)
  expect_true(is_sim_df(models_df))
  expect_equal(models_df$renyi, grid_diversity(sim_column(models_df), "renyi", 3))
  expect_equal(names(models_df), c(names_before, "renyi"))
  ## extraction without the sim column
  models_df_nosim <- models_df[c(1:3)]
  expect_true(is_df_not_sim_df(models_df_nosim))
  ## extraction with the sim column
  models_df_sim <- models_df[c("sim", "alpha")]
  expect_true(is_df_not_sim_df(models_df_sim))
  ## replacing sim by a non sim_list
  models_df_nosim <- models_df
  models_df_nosim$sim <- NULL
  expect_true(is_df_not_sim_df(models_df_nosim))
  models_df_nosim <- models_df
  models_df_nosim$sim <- grid_diversity(models, "renyi", 1.5)
  expect_true(is_df_not_sim_df(models_df_nosim))
  ## removing a core column
  models_df_noalpha <- models_df
  models_df_noalpha$alpha <- NULL
  expect_true(is_df_not_sim_df(models_df_noalpha))
  ## same thing with [[
  models_df_nosim <- models_df
  models_df_nosim[["sim"]] <- NULL
  expect_s3_class(models_df_nosim, "data.frame")
  expect_false(inherits(models_df_nosim, "sim_df"))
  models_df_nosim <- models_df
  models_df_nosim[[8]] <- NULL
  expect_true(is_df_not_sim_df(models_df_nosim))
  models_df_nosim <- models_df
  models_df_nosim[[8]] <- grid_diversity(models, "renyi", 1.5)
  expect_true(is_df_not_sim_df(models_df_nosim))
  models_df_noalpha <- models_df
  models_df_noalpha[[1]] <- NULL
  expect_true(is_df_not_sim_df(models_df_noalpha))
  ## replacing sim by a sim_list
  models_df_sim <- models_df
  models_df_sim$sim <- models
  expect_true(is_sim_df(models_df_sim))
  models_df_sim <- models_df
  models_df_sim[[8]] <- models
  expect_true(is_sim_df(models_df_sim))
  ## internal modifications
  models_df_sim <- models_df
  models_df_sim[1, "renyi"] <- 12
  expect_true(is_sim_df(models_df_sim))
  expect_equal(models_df_sim$renyi[1], 12)
  ## core columns cannot be modified
  models_df_sim <- models_df
  expect_error(models_df_sim[1, 3] <- 12, "Automatic columns")
  expect_error(models_df_sim[1, "alpha"] <- 99, "Automatic columns")
  expect_error(models_df_sim[, "alpha"] <- 0, "Automatic columns")
  expect_error(models_df_sim[[1, "beta"]] <- 99, "Automatic columns")
  expect_identical(models_df_sim, models_df)
  ## new columns with [<- and [[<-
  n <- nrow(models_df)
  models_df_sim <- models_df
  models_df_sim[, "extra"] <- seq_len(n)
  expect_true(is_sim_df(models_df_sim))
  expect_equal(models_df_sim$extra, seq_len(n))
  models_df_sim <- models_df
  models_df_sim["extra"] <- seq_len(n)
  expect_true(is_sim_df(models_df_sim))
  expect_equal(models_df_sim$extra, seq_len(n))
  models_df_sim <- models_df
  models_df_sim[[ncol(models_df) + 1]] <- seq_len(n)
  expect_true(is_sim_df(models_df_sim))
  expect_equal(models_df_sim[[ncol(models_df) + 1]], seq_len(n))
  ## full replacement by itself
  models_df_sim <- models_df
  models_df_sim[] <- models_df
  expect_true(is_sim_df(models_df_sim))
  expect_equal(models_df_sim, models_df)
  ## partial replacement of the sim column
  models_df_sim <- models_df
  new_sims <- sim_column(models_df)[c(n, seq_len(n)[-1])]
  models_df_sim[1, "sim"] <- sim_column(models_df)[n]
  expect_true(is_sim_df(models_df_sim))
  expect_equal(sim_column(models_df_sim), new_sims)
  expect_equal(models_df_sim$alpha, sapply(new_sims, return_to_scale))
  expect_equal(models_df_sim$beta, sapply(new_sims, inverse_cost))
  expect_equal(models_df_sim$diversity, grid_diversity(new_sims))
  expect_equal(models_df_sim$iterations, grid_sim_iterations(new_sims))
  models_df_sim <- models_df
  models_df_sim[, 8] <- models[seq_len(nrow(models_df))]
  expect_true(is_sim_df(models_df_sim))
  models_df_sim <- models_df
  models_df_sim[, "sim"] <- models[seq_len(nrow(models_df))]
  expect_true(is_sim_df(models_df_sim))
  models_df_sim <- models_df
  models_df_sim[, 8] <- models_df$alpha
  expect_true(is_df_not_sim_df(models_df_sim))
  models_df_sim <- models_df
  models_df_sim[, "sim"] <- models_df$beta
  expect_true(is_df_not_sim_df(models_df_sim))
  models_df_sim <- models_df
  models_df_sim[, 8] <- NULL
  expect_true(is_df_not_sim_df(models_df_sim))
  models_df_sim <- models_df
  models_df_sim[, "sim"] <- NULL
  expect_true(is_df_not_sim_df(models_df_sim))
}

test_sim_df_names <- function(models_df, models) {
  expect_equal(sim_column(models_df), models)
  models_df$truc <- models_df$alpha + models_df$beta
  save_models_df <- models_df
  new_names <- paste(names(models_df), "_", sample(letters, ncol(models_df)), sep = "")
  names(models_df) <- new_names
  expect_equal(names(models_df), new_names)
  expect_true(is_df_not_sim_df(models_df))
  models_df_nosim <- save_models_df
  names(models_df_nosim) <- c(names(models_df_nosim)[1:7], NA, "bar")
  expect_true(is_df_not_sim_df(models_df_nosim))
  ## we can only rename truc and the sim column
  models_df <- save_models_df
  names(models_df)[8] <- "bidule"
  expect_true(is_sim_df(models_df))
  expect_equal(names(models_df)[8], "bidule")
  names(models_df)[8] <- "my_sim_column"
  expect_true(is_sim_df(models_df))
  expect_equal(names(models_df)[8], "my_sim_column")
  expect_equal(sim_column(models_df), models)
}
