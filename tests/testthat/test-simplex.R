test_that("Simplex projection returns a point in the specified simplex", {
  withr::local_seed(121)
  ## sample in [-1;1]^20 and then project on the unit simplex
  for (k in 1:20) {
    y <- stats::runif(20, min = -1, max = 1)
    yp <- cpp_test_project_simplex(y)
    expect_all_true(yp >= 0)
    expect_equal(sum(yp), 1)
  }
  ## more general case
  for (k in 1:20) {
    kappas <- stats::runif(20, min = 0.5, max = 1.5)
    y <- stats::runif(20, min = -1, max = 1)
    C_tot <- sum(kappas)
    yp <- cpp_test_project_weighted_simplex(y, kappas, C_tot)
    expect_all_true(yp >= 0)
    expect_equal(sum(yp * kappas), C_tot)
  }
})

test_that("Simplex projection returns the expect projection (central)", {
  withr::local_seed(122)
  for (k in 1:30) {
    ## sample in the simplex
    y <- sample_simplex(rep(1, 20), 1)
    ## move away
    repeat {
      y_ext <- y + sample(c(1, -1), 1) * runif(1, 10 * .Machine$double.eps^0.5, 10)
      ## this should not be necessary
      if (abs(sum(y_ext) - 1) > 10 * .Machine$double.eps^0.5) {
        break
      }
    }
    ## and come back ;-)
    yp <- cpp_test_project_simplex(y_ext)
    expect_equal(yp, y)
  }
  ## weighted case
  for (k in 1:30) {
    ## sample in the simplex
    kappas <- stats::runif(20, min = 0.5, max = 1.5)
    C_tot <- sum(kappas)
    y <- sample_simplex(kappas, C_tot)
    ## move away
    repeat {
      y_ext <- y + sample(c(1, -1), 1) * runif(1, 10 * .Machine$double.eps^0.5, 10) * kappas
      ## this should not be necessary
      if (abs(sum(y_ext * kappas) - C_tot) > 10 * .Machine$double.eps^0.5) {
        break
      }
    }
    ## and come back ;-)
    yp <- cpp_test_project_weighted_simplex(y_ext, kappas, C_tot)
    expect_equal(yp, y)
  }
})

test_that("Weighted simplex projection works with tiny weights", {
  ## the derivative of the constraint is then negligible: the Newton steps are
  ## replaced by bisection steps
  withr::local_seed(124)
  for (k in 1:5) {
    kappas <- stats::runif(10, min = 0.5, max = 1.5) * 1e-7
    y <- sample_simplex(kappas, 1)
    shift <- sample(c(1, -1), 1) * runif(1, 0.1, 10) / mean(kappas)
    yp <- cpp_test_project_weighted_simplex(y + shift * kappas, kappas, 1)
    expect_equal(yp, y)
    expect_equal(sum(yp * kappas), 1)
  }
})

test_that("Simplex projection returns the expect projection (faces)", {
  withr::local_seed(123)
  for (k in 1:30) {
    ## sample in the faces of the simplex
    repeat {
      active <- sample(c(TRUE, FALSE), 20, replace = TRUE)
      sa <- sum(active)
      if (sa > 0 && sa < 20) {
        break
      }
    }
    y <- sample_simplex(rep(1, 20), 1, which(active))
    ## move away
    repeat {
      y_ext <- y + sample(c(1, -1), 1) * runif(1, 0, 10)
      ## this should not be necessary
      if (abs(sum(y_ext) - 1) > 10 * .Machine$double.eps^0.5) {
        break
      }
    }
    ## and come back ;-)
    yp <- cpp_test_project_simplex(y_ext)
    expect_equal(yp, y)
  }
  ## weighted
  for (k in 1:30) {
    ## sample in the faces of the simplex
    kappas <- stats::runif(20, min = 0.5, max = 1.5)
    C_tot <- sum(kappas)
    repeat {
      active <- sample(c(TRUE, FALSE), 20, replace = TRUE)
      sa <- sum(active)
      if (sa > 0 && sa < 20) {
        break
      }
    }
    y <- sample_simplex(kappas, C_tot, which(active))
    ## move away
    repeat {
      y_ext <- y + sample(c(1, -1), 1) * runif(1, 0, 10) * kappas
      ## this should not be necessary
      if (abs(sum(y_ext * kappas) - C_tot) > 10 * .Machine$double.eps^0.5) {
        break
      }
    }
    ## and come back ;-)
    yp <- cpp_test_project_weighted_simplex(y_ext, kappas, C_tot)
    expect_equal(yp, y)
  }
})

test_that("Simplex projection in border cases", {
  expect_equal(cpp_test_project_simplex(numeric()), numeric())
  expect_equal(cpp_test_project_simplex(0.0), 1.0)
  expect_equal(cpp_test_project_simplex(rnorm(1)), 1.0)
  withr::local_seed(444)
  kappas <- runif(10, min = 0.1, max = 10)
  C <- runif(10, min = 5, max = 20)
  for (rep in seq_along(kappas)) {
    expect_equal(
      cpp_test_project_weighted_simplex(numeric(), kappas[rep], C[rep]),
      numeric()
    )
    expect_equal(
      cpp_test_project_weighted_simplex(c(rnorm(1)), kappas[rep], C[rep]),
      C[rep] / kappas[rep]
    )
  }
})

test_that("number_of_faces_capped handles zero, exact, and capped cases", {
  expect_identical(number_of_faces_capped(5L, 0L), 0L)
  expect_identical(number_of_faces_capped(5L, 100L), 30L)
  expect_identical(number_of_faces_capped(5L, 12L), 12L)
  expect_identical(number_of_faces_capped(31L, 100L), 100L)
})

test_that("number_of_nonvertex_faces_capped handles all branches", {
  expect_identical(number_of_nonvertex_faces_capped(5L, 0L), 0L)
  expect_identical(number_of_nonvertex_faces_capped(5L, 100L), 25L)
  expect_identical(number_of_nonvertex_faces_capped(5L, 12L), 12L)
  expect_identical(number_of_nonvertex_faces_capped(31L, 100L), 100L)
})

test_that("argument validation rejects malformed inputs", {
  expect_error(sample_weighted_simplex(1:3, n = -2))
  expect_error(sample_weighted_simplex(1:3, n = NA_real_))
  expect_error(
    sample_weighted_simplex(1:3, face_fraction = -1),
    "is -1"
  )
  ## n is checked before its conversion to an integer
  expect_error(sample_weighted_simplex(1:3, n = 2.5), "n")
  for (kappa in list(c(1, -1), c(1, 0), c(1, NA), c(1, Inf), numeric(), "a")) {
    expect_error(sample_weighted_simplex(kappa), "kappa")
  }
  for (C in list(-1, 0, NA_real_, Inf, c(1, 2))) {
    expect_error(sample_weighted_simplex(1:3, C = C), "C")
  }
  expect_error(
    sample_weighted_simplex(1:3, points_per_face = -1),
    "points_per_face"
  )
  expect_error(
    sample_weighted_simplex(1:3, points_per_face = 1.5),
    "points_per_face"
  )
  expect_error(
    sample_weighted_simplex(1:3, max_partial_attempts = 0),
    "max_partial_attempts"
  )
})

test_that("in dimension 1, all the points are the only point of the simplex", {
  withr::local_seed(1)
  for (face_fraction in c(0, 0.5, 1)) {
    x <- sample_weighted_simplex(2, C = 3, n = 4, face_fraction = face_fraction)
    expect_equal(x$Z, matrix(1.5, 4, 1))
    expect_identical(x$n_face_points, 0L)
  }
  x <- sample_weighted_simplex(2, C = 3, n = 2, support_size = 1)
  expect_equal(x$Z, matrix(1.5, 2, 1))
})

test_that("in dimension 2, the face points are the vertices", {
  withr::local_seed(1)
  kappa <- c(1, 2)
  x <- sample_weighted_simplex(kappa, n = 4, face_fraction = 0.5)
  expect_equal(x$n_face_points, 2L)
  expect_equal(x$faces$count, c(1L, 1L))
  ## the two vertices of the weighted simplex
  expect_equal(x$Z[3:4, ], rbind(c(0, 1 / kappa[2]), c(1 / kappa[1], 0)))
  expect_error(
    sample_weighted_simplex(kappa, n = 4, face_fraction = 1),
    "impossible in dimension 2"
  )
})

test_that("zero face fraction produces only interior points", {
  withr::local_seed(1)
  x <- sample_weighted_simplex(c(1, 2, 3),
    C = 2, n = 20L,
    face_fraction = 0,
    points_per_face = 0L
  )
  check_simplex_sample(x, c(1, 2, 3), 2, 20L, 0L)
  expect_identical(x$n_interior, 20L)
  expect_identical(x$n_face_points, 0L)
  expect_equal(x$selected_face_count, 0)
  expect_true(is.na(x$partial_codim))
})

test_that("points_per_face zero maximizes face coverage", {
  withr::local_seed(2)
  x <- sample_weighted_simplex(rep(1, 5),
    n = 100L,
    face_fraction = 1,
    points_per_face = 0L
  )
  check_simplex_sample(x, rep(1, 5), 1, 100L, 100L)
  expect_equal(x$selected_face_count, 30)
  expect_equal(sum(x$faces$count), 100L)
  expect_equal(sum(x$faces$codim == 4L), 5L)
  expect_true(all(x$faces$count[x$faces$codim == 4L] == 1L))
  expect_lte(max(x$faces$count[x$faces$codim < 4L]), 4L)
})

test_that("positive points_per_face is used when feasible", {
  withr::local_seed(3)
  x <- sample_weighted_simplex(rep(1, 5),
    n = 80L,
    face_fraction = 0.5,
    points_per_face = 4L
  )
  check_simplex_sample(x, rep(1, 5), 1, 80L, 40L)
  expect_equal(x$selected_face_count, 10)
  expect_true(all(x$faces$count <= 4L))
  expect_equal(x$faces$count, rep(4L, 10L))
  expect_equal(x$layer_count[1], 5L)
  expect_equal(x$layer_count[2], 5L)
  expect_equal(x$partial_codim, 2L)
})

test_that("too-small points_per_face is increased with a warning", {
  withr::local_seed(4)
  expect_warning(
    x <- sample_weighted_simplex(rep(1, 5),
      n = 100L,
      face_fraction = 1,
      points_per_face = 2L
    )
  )
  check_simplex_sample(x, rep(1, 5), 1, 100L, 100L)
  expect_identical(x$points_per_face, 4L)
  expect_equal(x$selected_face_count, 25)
  expect_true(all(x$faces$codim < 4L))
  expect_true(all(x$faces$count <= 4L))
})

test_that("vertex capacity is exactly one", {
  withr::local_seed(5)
  # All 14 faces in d=4 are selected. The four codimension-3 faces are vertices.
  x <- sample_weighted_simplex(rep(1, 4),
    n = 30L,
    face_fraction = 1,
    points_per_face = 0L
  )
  check_simplex_sample(x, rep(1, 4), 1, 30L, 30L)
  vertex <- x$faces$codim == 3L
  expect_equal(sum(vertex), 4L)
  expect_equal(x$faces$count[vertex], rep(1L, 4L))
  for (id in which(vertex)) {
    rows <- which(x$face_id == id)
    expect_length(rows, 1L)
    support <- setdiff(seq_len(4), x$faces$zero[[id]])
    expect_length(support, 1L)
    expect_equal(x$Z[rows, support], 1)
  }
})

test_that("dimension two rejects more boundary points than its vertices", {
  expect_error(
    sample_weighted_simplex(c(1, 1),
      n = 3L,
      face_fraction = 1,
      points_per_face = 0L
    )
  )
})

test_that("dimension two supports both vertices exactly once", {
  withr::local_seed(6)
  x <- sample_weighted_simplex(c(2, 4),
    C = 8, n = 2L,
    face_fraction = 1,
    points_per_face = 1L
  )
  check_simplex_sample(x, c(2, 4), 8, 2L, 2L)
  expect_equal(x$selected_face_count, 2)
  expect_equal(x$faces$count, c(1L, 1L))
  expect_equal(sort(x$Z[, 1]), c(0, 4))
  expect_equal(sort(x$Z[, 2]), c(0, 2))
})

test_that("fraction rounding and unequal fair allocation are correct", {
  withr::local_seed(7)
  x <- sample_weighted_simplex(c(1, 2, 3, 4),
    C = 3, n = 11L,
    face_fraction = 0.5,
    points_per_face = 4L
  )
  # round(5.5) uses IEC 60559 ties-to-even in R, hence 6.
  check_simplex_sample(x, c(1, 2, 3, 4), 3, 11L, 6L)
  expect_equal(x$n_interior, 5L)
  expect_equal(x$selected_face_count, 2)
  expect_equal(sort(x$faces$count), c(3L, 3L))
})

test_that("complete codimension layers are enumerated exactly", {
  withr::local_seed(8)
  # d=4: C(4,1)+C(4,2)=10 selected faces.
  x <- sample_weighted_simplex(rep(1, 4),
    n = 10L,
    face_fraction = 1,
    points_per_face = 1L
  )
  expect_equal(x$layer_count, c(4L, 6L, 0L))
  expect_true(is.na(x$partial_codim))
  x_table <- table(x$faces$codim)
  x_table_exp <- c(`1` = 4L, `2` = 6L)
  expect_equal(names(x_table), names(x_table_exp))
  expect_equal(as.numeric(x_table), as.numeric(x_table_exp))
})

test_that("partial layer proposal limit is enforced by C++", {
  # Direct low-level test intentionally bypasses the wrapper. With one allowed
  # proposal, selecting two distinct facets must fail deterministically.
  withr::local_seed(9)
  expect_error(
    sample_weighted_simplex_low_codim_cpp(
      rep(1, 5), 1, 2L, 2L, 2L, 1L, 1L
    ),
    "Could not obtain enough unique faces"
  )
})

test_that("the low-level function rejects too many selected faces", {
  expect_error(
    sample_weighted_simplex_low_codim_cpp(
      rep(1, 3), 1, 7L, 7L, 7L, 1L, 100L
    ),
    "exceeds the number of proper"
  )
})

test_that("random results are reproducible from the R seed", {
  withr::local_seed(10)
  x <- sample_weighted_simplex(rep(1, 6),
    n = 50L,
    face_fraction = 0.6,
    points_per_face = 3L
  )
  withr::local_seed(10)
  y <- sample_weighted_simplex(rep(1, 6),
    n = 50L,
    face_fraction = 0.6,
    points_per_face = 3L
  )
  expect_identical(x, y)
})

test_that("metric simplex projection with a unit metric is Euclidean", {
  withr::local_seed(130)
  for (k in 1:20) {
    y <- stats::runif(20, min = -1, max = 1)
    expect_equal(
      cpp_test_project_simplex_metric(y, rep(1, 20)),
      cpp_test_project_simplex(y)
    )
  }
})

test_that("metric simplex projection is the projection for the weighted norm", {
  withr::local_seed(131)
  for (k in 1:30) {
    metric <- stats::runif(20, min = 0.1, max = 3)
    y <- stats::runif(20, min = -1, max = 1) * sample(c(0.1, 1, 10), 1)
    yp <- cpp_test_project_simplex_metric(y, metric)
    expect_all_true(yp >= 0)
    expect_equal(sum(yp), 1)
    ## v = u / sqrt(metric) turns the problem into a weighted simplex projection
    s <- sqrt(metric)
    expect_equal(yp, s * cpp_test_project_weighted_simplex(y / s, s, 1))
  }
})

test_that("metric simplex projection keeps zero metric coordinates", {
  withr::local_seed(132)
  for (k in 1:20) {
    u <- sample_simplex(rep(1, 10), 1)
    metric <- stats::runif(10, min = 0.1, max = 3)
    fixed <- sample(10, 3)
    metric[fixed] <- 0
    y <- u + stats::rnorm(10) * metric
    yp <- cpp_test_project_simplex_metric(y, metric)
    expect_equal(yp[fixed], u[fixed])
    expect_equal(sum(yp), 1)
    expect_all_true(yp >= 0)
  }
  expect_equal(cpp_test_project_simplex_metric(numeric(), numeric()), numeric())
  expect_equal(cpp_test_project_simplex_metric(rnorm(1), 2), 1)
})

test_that("simplex projections handle huge values without cancellation", {
  ## a huge coordinate: the projection is the corresponding vertex
  expect_equal(cpp_test_project_simplex(c(1e22, 1, 2)), c(1, 0, 0))
  expect_equal(
    cpp_test_project_simplex(c(1e22, 1e22 * (1 + 1e-15), 0)),
    c(0, 1, 0)
  )
  expect_equal(
    cpp_test_project_simplex_metric(c(1e22, 1, 2), c(1, 2, 3)),
    c(1, 0, 0)
  )
  expect_equal(
    cpp_test_project_weighted_simplex(c(1e22, 1, 2), c(2, 1, 1), 4),
    c(2, 0, 0)
  )
  ## huge differences between coordinates
  withr::local_seed(140)
  for (k in 1:20) {
    scale <- 10^stats::runif(1, 5, 22)
    y <- stats::rnorm(20) * scale
    metric <- stats::runif(20, min = 0.1, max = 3)
    kappas <- stats::runif(20, min = 0.5, max = 1.5)
    yp <- cpp_test_project_simplex(y, tol = 10 * .Machine$double.eps)
    expect_all_true(yp >= 0)
    expect_equal(sum(yp), 1)
    yp <- cpp_test_project_simplex_metric(y, metric,
      tol = 10 * .Machine$double.eps
    )
    expect_all_true(yp >= 0)
    expect_equal(sum(yp), 1)
    yp <- cpp_test_project_weighted_simplex(y, kappas, 3,
      tol = 10 * .Machine$double.eps
    )
    expect_all_true(yp >= 0)
    expect_equal(sum(yp * kappas), 3)
  }
})

test_that("starting points on a face of the simplex stay on that face", {
  withr::local_seed(141)
  for (k in 1:20) {
    kappas <- stats::runif(20, min = 0.5, max = 1.5)
    C_tot <- stats::runif(1, min = 1, max = 300)
    active <- sample(c(TRUE, FALSE), 20, replace = TRUE)
    active[1] <- TRUE
    y <- sample_simplex(kappas, C_tot, which(active))
    ys <- cpp_test_start_on_weighted_simplex(y, kappas, C_tot)
    expect_identical(ys == 0, y == 0)
    expect_equal(ys, y)
    expect_equal(sum(ys * kappas), C_tot)
    u <- sample_simplex(rep(1, 20), 1, which(active))
    us <- cpp_test_start_on_simplex(u)
    expect_identical(us == 0, u == 0)
    expect_equal(us, u)
  }
})

test_that("nonnegative starting points of any mass are rescaled", {
  withr::local_seed(142)
  for (k in 1:20) {
    kappas <- stats::runif(20, min = 0.5, max = 1.5)
    total <- stats::runif(1, min = 1, max = 300)
    active <- sample(c(TRUE, FALSE), 20, replace = TRUE)
    active[1] <- TRUE
    ## points of a face and interior points, with a mass too small or too
    ## large
    for (y in list(
      sample_simplex(kappas, total, which(active)),
      sample_simplex(kappas, total, seq_along(kappas))
    )) {
      for (factor in c(0.3, 7)) {
        ys <- cpp_test_start_on_weighted_simplex(factor * y, kappas, total)
        expect_identical(ys == 0, y == 0)
        expect_equal(ys, y)
      }
    }
    u <- sample_simplex(rep(1, 20), 1, which(active))
    us <- cpp_test_start_on_simplex(0.5 * u)
    expect_identical(us == 0, u == 0)
    expect_equal(us, u)
  }
  ## after a kill without renormalisation, the zero destinations stay zero
  u <- c(0.5, 0.3, 0.2, 0, 0)
  u[1] <- 0
  expect_equal(cpp_test_start_on_simplex(u), c(0, 0.6, 0.4, 0, 0))
})

test_that("invalid starting points are projected", {
  y <- c(-1, 2, 3)
  expect_equal(cpp_test_start_on_simplex(y), cpp_test_project_simplex(y))
  expect_equal(
    cpp_test_start_on_weighted_simplex(y, c(1, 1, 1), 1),
    cpp_test_project_weighted_simplex(y, c(1, 1, 1), 1)
  )
  ## the mass overflows
  y <- c(1e308, 1e308, 1)
  expect_equal(cpp_test_start_on_simplex(y), cpp_test_project_simplex(y))
  expect_equal(cpp_test_start_on_simplex(y), c(0.5, 0.5, 0))
  y <- c(0, 0, 0)
  expect_equal(cpp_test_start_on_simplex(y), rep(1 / 3, 3))
  expect_equal(
    cpp_test_start_on_weighted_simplex(y, c(1, 2, 3), 6),
    cpp_test_project_weighted_simplex(y, c(1, 2, 3), 6)
  )
})

test_that("support sizes give the number of positive coordinates", {
  withr::local_seed(11)
  kappa <- c(1, 2, 3, 4, 5, 0.5)
  support_size <- c(1L, 2L, 6L, 3L, 2L, 5L, 6L, 4L)
  x <- sample_weighted_simplex(kappa, C = 2, n = 8, support_size = support_size)
  expect_support_sample(x, kappa, 2, support_size)
  ## a single size is recycled
  x <- sample_weighted_simplex(kappa, C = 2, n = 5, support_size = 3)
  expect_support_sample(x, kappa, 2, rep(3L, 5))
})

test_that("support sizes give distinct faces when there are enough", {
  withr::local_seed(12)
  ## many faces: rejection sampling
  x <- sample_weighted_simplex(rep(1, 20), n = 60, support_size = 3)
  expect_support_sample(x, rep(1, 20), 1, rep(3L, 60))
  expect_equal(anyDuplicated(x$zero), 0L)
  expect_equal(x$points_per_face, 1L)
  ## few faces (15 of each size for 10 points): random order of all the faces
  support_size <- rep(c(2L, 4L), each = 10)
  x <- sample_weighted_simplex(rep(1, 6), n = 20, support_size = support_size)
  expect_support_sample(x, rep(1, 6), 1, support_size)
  expect_equal(anyDuplicated(x$zero[1:10]), 0L)
  expect_equal(anyDuplicated(x$zero[11:20]), 0L)
})

test_that("support sizes reuse the faces evenly when there are not enough", {
  withr::local_seed(13)
  ## 4 faces of support size 3 for 10 points
  x <- sample_weighted_simplex(rep(1, 4), n = 10, support_size = 3)
  expect_support_sample(x, rep(1, 4), 1, rep(3L, 10))
  expect_equal(sort(x$faces$count), c(2L, 2L, 3L, 3L))
  expect_equal(x$points_per_face, 3L)
  ## vertices: 3 faces for 7 points, not counted in points_per_face
  x <- sample_weighted_simplex(1:3, n = 7, support_size = 1)
  expect_support_sample(x, 1:3, 1, rep(1L, 7))
  expect_equal(sort(x$faces$count), c(2L, 2L, 3L))
  expect_equal(x$points_per_face, 0L)
})

test_that("faces of a support size are drawn uniformly", {
  withr::local_seed(14)
  ## 10 faces of support size 2 in dimension 5, drawn with rejection (1 point)
  ## or from a random order of the faces (5 points)
  for (n in c(1, 5)) {
    zeros <- unlist(lapply(seq_len(2000 / n), function(r) {
      x <- sample_weighted_simplex(rep(1, 5), n = n, support_size = 2)
      vapply(x$zero, paste, character(1), collapse = "-")
    }))
    counts <- table(zeros)
    expect_length(counts, 10)
    expect_gt(stats::chisq.test(as.vector(counts))$p.value, 0.001)
  }
})

test_that("support sizes are checked", {
  expect_error(
    sample_weighted_simplex(1:3, n = 4, support_size = 0),
    "between 1 and 3"
  )
  expect_error(sample_weighted_simplex(1:3, n = 4, support_size = 4))
  expect_error(sample_weighted_simplex(1:3, n = 4, support_size = 1.5))
  expect_error(sample_weighted_simplex(1:3, n = 4, support_size = NA))
  expect_error(sample_weighted_simplex(1:3, n = 4, support_size = "a"))
  expect_error(sample_weighted_simplex(1:3, n = 4, support_size = 1:2))
})

test_that("the proposal limit of the support sizes is enforced", {
  withr::local_seed(15)
  expect_error(
    sample_weighted_simplex(rep(1, 20),
      n = 2, support_size = 3,
      max_partial_attempts = 1L
    ),
    "Could not obtain enough unique faces"
  )
})

test_that("samples with support sizes are reproducible from the R seed", {
  withr::local_seed(16)
  support_size <- rep_len(1:8, 30)
  x <- sample_weighted_simplex(rep(1, 8), n = 30, support_size = support_size)
  withr::local_seed(16)
  y <- sample_weighted_simplex(rep(1, 8), n = 30, support_size = support_size)
  expect_identical(x, y)
})
