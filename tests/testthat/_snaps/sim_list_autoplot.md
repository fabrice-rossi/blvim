# autoplot.sim_list checks the parameters of the names

    Code
      ggplot2::autoplot(models, with_positions = TRUE, with_names = TRUE,
        name_avoid_flows = 2)
    Condition
      Error in `ggplot2::autoplot()`:
      ! `name_avoid_flows` must be a single number between 0 and 1, `NULL` or `NA`
      x `name_avoid_flows` is 2

---

    Code
      ggplot2::autoplot(models, with_positions = TRUE, with_names = TRUE,
        name_locations = "some")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `name_locations` must be one of "values" or "all", not "some".

---

    Code
      plot <- ggplot2::autoplot(models, flows = "destination", with_positions = TRUE,
        with_names = TRUE, name_avoid_flows = 0.5, name_locations = "all")
    Condition
      Warning in `ggplot2::autoplot()`:
      `name_avoid_flows` is only used when the names are shown on the flow maps, with `with_positions = TRUE` and `with_names = TRUE`
      Warning in `ggplot2::autoplot()`:
      `name_locations` is only used when the names are shown on the flow maps, with `with_positions = TRUE` and `with_names = TRUE`

# autoplot.sim_list shows the activity of the destinations

    Code
      ggplot2::autoplot(static, flows = "activity")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `flows = "activity"` needs models computed by `blvim()`
      x The activity of the destinations is not defined for some models.

