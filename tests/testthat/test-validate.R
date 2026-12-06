test_that("check_quantile detects problematic specification", {
  expect_error(check_quantiles(TRUE, 0.5))
  expect_error(check_quantiles(0.1, "b"))
  expect_error(check_quantiles(seq(0, 1, length.out = 2), 1))
  expect_error(check_quantiles(1, seq(0, 1, length.out = 3)))
  expect_error(check_quantiles(-0.1, 1))
  expect_error(check_quantiles(0.5, 2))
  expect_error(check_quantiles(0.5, 0.2))
  expect_no_error(check_quantiles(0.2, 0.7))
})

test_that("check_flag accepts only TRUE and FALSE", {
  expect_no_error(check_flag(TRUE))
  expect_no_error(check_flag(FALSE))
  for (wrong in list(NA, 1, "TRUE", c(TRUE, FALSE), NULL)) {
    expect_error(check_flag(wrong), "must be")
  }
  flag <- 2
  expect_error(check_flag(flag), "`flag`")
})

test_that("check_positive_number and check_number_or_null detect errors", {
  expect_no_error(check_positive_number(1e-3))
  expect_no_error(check_number_or_null(1e-3))
  expect_no_error(check_number_or_null(NULL))
  for (wrong in list(0, -1, Inf, NA_real_, c(1, 2), "a")) {
    expect_error(check_positive_number(wrong), "a positive number")
    expect_error(check_number_or_null(wrong), "NULL. or a positive number")
  }
  expect_error(check_positive_number(NULL), "a positive number")
})

test_that("check_count detects wrong values", {
  expect_no_error(check_count(0))
  expect_no_error(check_count(3L))
  expect_no_error(check_count(1, positive = TRUE))
  expect_error(check_count(0, positive = TRUE), "positive integer")
  for (wrong in list(-1, 1.5, NA_real_, Inf, c(1, 2), "a")) {
    expect_error(check_count(wrong), "non negative integer")
  }
})

test_that("check_attractiveness checks the reached destinations", {
  ## origin 1 reaches only destination 1, origin 3 only destination 2
  costs <- matrix(c(1, Inf, 1, 1, Inf, 1), 3, 2, byrow = TRUE)
  expect_no_error(check_attractiveness(c(0, 1), costs))
  expect_error(
    check_attractiveness(c(0, 1), costs, reach = TRUE),
    "Origin 1 reaches only"
  )
  expect_error(
    check_attractiveness(rbind(c(1, 1), c(1, 1), c(0, 1)), costs,
      reach = TRUE
    ),
    "Origin 1 reaches only destinations with zero attractiveness .in row 3"
  )
  expect_no_error(check_attractiveness(rbind(c(1, 1), c(2, 1)), costs,
    reach = TRUE
  ))
})

test_that("warn_unused_args warns about the given and unused parameters", {
  expect_no_warning(warn_unused_args(c(a = FALSE, b = FALSE), FALSE, "here"))
  expect_no_warning(warn_unused_args(c(a = TRUE, b = TRUE), TRUE, "here"))
  expect_warning(
    warn_unused_args(c(a = FALSE, b = TRUE), FALSE, "for the maps"),
    "`b` is only used for the maps"
  )
  ## named use and reasons
  warnings <- testthat::capture_warnings(warn_unused_args(
    c(a = TRUE, b = TRUE, c = TRUE),
    c(a = FALSE, b = TRUE, c = FALSE),
    c(a = "for A", b = "for B", c = "for C")
  ))
  expect_equal(warnings, c("`a` is only used for A", "`c` is only used for C"))
  ## the defaults of the maps can be overridden
  expect_warning(
    warn_unused_map_args(c(with_labels = TRUE), FALSE, TRUE),
    "`with_labels` is only used when the names are shown"
  )
  expect_no_warning(warn_unused_map_args(
    c(cut_off = TRUE), FALSE, FALSE, used = c(cut_off = TRUE)
  ))
})
