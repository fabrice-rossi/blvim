# the model functions check the location data before any calculation

    Code
      static_blvim(config$costs, config$X, 1.5, 2, config$Z, origin_data = names)
    Condition
      Error in `static_blvim()`:
      ! `origin_data$names` must be of length 10
      x `origin_data$names` is of length 3

---

    Code
      blvim(config$costs, config$X, 1.5, 2, config$Z, destination_data = names)
    Condition
      Error in `blvim()`:
      ! `destination_data$names` must be of length 12
      x `destination_data$names` is of length 3

---

    Code
      grid_blvim(config$costs, config$X, 1.5, 2, config$Z, origin_data = names)
    Condition
      Error in `grid_blvim()`:
      ! `origin_data$names` must be of length 10
      x `origin_data$names` is of length 3

