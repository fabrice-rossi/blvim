# calibrate_beta checks its parameters

    Code
      calibrate_beta(config$costs, config$X)
    Condition
      Error in `calibrate_beta()`:
      ! Exactly one of `mean_cost` and `local_share` must be given.
    Code
      calibrate_beta(config$costs, config$X, mean_cost = 1, local_share = 0.5)
    Condition
      Error in `calibrate_beta()`:
      ! Exactly one of `mean_cost` and `local_share` must be given.
    Code
      calibrate_beta(config$costs, config$X, local_share = 1)
    Condition
      Error in `calibrate_beta()`:
      ! `local_share` must be strictly between 0.166667 and 1 for these costs and productions.
      x `local_share` is 1.
    Code
      calibrate_beta(config$costs, config$X, local_share = NA)
    Condition
      Error in `calibrate_beta()`:
      ! `local_share` must be a non-empty vector of finite numbers
      x `local_share` is NA
    Code
      calibrate_beta(config$costs, config$X, mean_cost = 1e+06)
    Condition
      Error in `calibrate_beta()`:
      ! `mean_cost` must be strictly between 1.23933 and 2.33749 for these costs and productions.
      x `mean_cost` is 1e+06.
    Code
      calibrate_beta(config$costs, -config$X, mean_cost = 1)
    Condition
      Error in `calibrate_beta()`:
      ! `X` must be a vector of finite positive numbers
      x `X` is -1.81801366938744, -0.707116336352192, -0.256881276215427, -1.65094925081357, and -1.80710481926799
    Code
      calibrate_beta(matrix(1, 3, 4), rep(1, 3), mean_cost = 1)
    Condition
      Error in `calibrate_beta()`:
      ! The flows of the static model do not depend on `beta`.
      i Each origin has the same cost for all the destinations it can reach.

