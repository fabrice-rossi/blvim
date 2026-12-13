## This test is alone in its file on purpose. It checks with a limit on the
## size of the globals of the futures (future.globals.maxSize) that each
## future carries only its task and its element (800 kB for all of them). A
## function defined in a test file keeps a reference to the source of the
## whole file (its lines and their parse data), which future counts in the
## size of the globals: about 15 kB here, but about 200 kB in the 12 kB of
## test-parallel.R, close to the limit of 300 kB used here, so that a few
## more tests there would make this one fail. Keep this file short. The
## functions of the package installed with its source kept (in the checks of
## GitHub Actions and with covr) refer to the source of the whole package:
## blvim_lapply() sends parallel_task() without it.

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
