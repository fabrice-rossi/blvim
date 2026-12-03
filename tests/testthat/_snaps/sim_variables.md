# erroneous variable settings are detected

    Code
      static_blvim(config$costs, config$X, 1.5, 1, config$Z, origin_data = list(
        variables = dv))
    Condition
      Error in `check_location_data()`:
      ! `origin_data$variables` must have one row per location (40 rows)
      x `origin_data$variables` has 50 rows

