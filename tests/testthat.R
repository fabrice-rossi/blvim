# This file is part of the standard setup for testthat.
# It is recommended that you do not modify it.
#
# Where should you do additional test configuration?
# Learn more about the roles of various files in:
# * https://r-pkgs.org/testing-design.html#sec-tests-files-overview
# * https://testthat.r-lib.org/articles/special-files.html

library(testthat)
library(blvim)

## Parallel tests (Config/testthat/parallel in DESCRIPTION) use more than two
## cores on average, which CRAN does not allow: run them sequentially unless
## NOT_CRAN is set (as by devtools) or TESTTHAT_PARALLEL is set explicitly.
if (!identical(Sys.getenv("NOT_CRAN"), "true") &&
  identical(Sys.getenv("TESTTHAT_PARALLEL"), "")) {
  Sys.setenv(TESTTHAT_PARALLEL = "false")
}

test_check("blvim")
