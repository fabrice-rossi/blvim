## These tests are alone in their file on purpose. They check with a limit
## on the size of the globals of the futures (future.globals.maxSize) that
## each future carries only its task and its element (800 kB for all of them
## in the first test). A function defined in a test file keeps a reference
## to the source of the whole file (its lines and their parse data), which
## future counts in the size of the globals: about 15 kB here, but about
## 200 kB in the 12 kB of test-parallel.R, close to the limit of 300 kB used
## here, so that a few more tests there would make the first one fail. Keep
## this file short. The functions of the package installed with its source
## kept (in the checks of GitHub Actions and with covr) refer to the source
## of the whole package (about 1 MB): the second test checks that the tasks
## of the models are sent without it.

test_that("blvim_lapply() sends only the function and the elements", {
  skip_if_not_installed("future.apply")
  local_plan(future::sequential)
  ## a free variable X of the function must not be resolved as the list of
  ## the elements (X in future.apply), sent to each future
  items <- rep(list(matrix(0, 100, 100)), 10) # 800 kB
  ## a function whose environment does not hold items (X forced, as by
  ## force_arguments())
  make_task <- function(X) {
    force(X)
    function(item) nrow(item) + length(X)
  }
  environment(make_task) <- baseenv()
  withr::local_options(future.globals.maxSize = 300e3)
  expect_identical(
    blvim_lapply(items, make_task(1:3), parallel = TRUE),
    rep(list(103L), 10)
  )
})

test_that("the models send their tasks without the source of the package", {
  skip_if_not_installed("future.apply")
  local_plan(future::sequential)
  local_mocked_bindings(parallel_plan = function() TRUE)
  ## the source of the package installed with its source kept, read as by a
  ## backtrace: the functions of the package and their byte code refer to it
  invisible(as.character(utils::getSrcref(blvim_lapply)))
  costs <- french_cities_distances[1:10, 1:10] / 1000
  X <- rep(1, 10)
  Z <- blvim_initialise(n = 2)
  withr::local_options(future.globals.maxSize = 100e3)
  expect_s3_class(blvim(costs, X, 1.2, 1 / 200, Z = Z), "sim_blvim")
  for (search in c("independent", "greedy")) {
    expect_s3_class(
      grid_blvim(costs, X, c(1.1, 1.2), 1 / c(100, 200),
        Z = Z, search = search
      ),
      "sim_list"
    )
  }
})
