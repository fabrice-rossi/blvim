# grid_autoplot reports the problems of max_sims

    Code
      grid_autoplot(models_df, max_sims = 0)
    Condition
      Error in `grid_autoplot()`:
      ! `max_sims` must be a positive number
      x `max_sims` is 0

---

    Code
      grid_autoplot(models_df, max_sims = 3)
    Condition
      Error in `grid_autoplot()`:
      ! Too many spatial interaction models (4 > `max_sims` = 3)

# grid_autoplot checks the parameters of the names

    Code
      grid_autoplot(models_df, with_positions = TRUE, with_names = TRUE,
        name_avoid_flows = 1.5)
    Condition
      Error in `grid_autoplot()`:
      ! `name_avoid_flows` must be a single number between 0 and 1, `NULL` or `NA`
      x `name_avoid_flows` is 1.5

---

    Code
      plot <- grid_autoplot(models_df, flows = "destination", with_positions = TRUE,
        with_names = TRUE, name_locations = "all")
    Condition
      Warning in `grid_autoplot()`:
      `name_locations` is only used when the names are shown on the flow maps, with `with_positions = TRUE` and `with_names = TRUE`

# grid_autoplot represents the main flows

    Code
      plot <- grid_autoplot(models_df, flows = "full", main_tolerance = 0.3)
    Condition
      Warning in `grid_autoplot()`:
      `main_tolerance` is only used when `flows` is "main"
      ! `flows` is "full"

