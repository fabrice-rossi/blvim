# autoplot.sim checks the tolerance of the main flows

    Code
      ggplot2::autoplot(model, "main", main_tolerance = 1)
    Condition
      Error in `ggplot2::autoplot()`:
      ! `main_tolerance` must be a single number in [0, 1)
      x `main_tolerance` is 1

---

    Code
      ggplot2::autoplot(model, "main", main_tolerance = "large")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `main_tolerance` must be a single number in [0, 1)
      x `main_tolerance` is a string

---

    Code
      plot <- ggplot2::autoplot(model, "nodal", main_tolerance = 0.2)
    Condition
      Warning in `ggplot2::autoplot()`:
      `main_tolerance` is only used when `flows` is "main"

---

    Code
      plot <- ggplot2::autoplot(model, with_positions = TRUE, main_tolerance = 0)
    Condition
      Warning in `ggplot2::autoplot()`:
      `main_tolerance` is only used when `flows` is "main"

# autoplot.sim sets the transparency of the segments and disks

    Code
      ggplot2::autoplot(model, with_positions = TRUE, flow_alpha = 2)
    Condition
      Error in `ggplot2::autoplot()`:
      ! `flow_alpha` must be a single value between 0 and 1
      x `flow_alpha` is 2

# autoplot.sim sets the size of the largest disk

    Code
      ggplot2::autoplot(model, "destination", with_positions = TRUE, disk_size = -1)
    Condition
      Error in `ggplot2::autoplot()`:
      ! `disk_size` must be a single positive number
      x `disk_size` is -1

# autoplot.sim checks the parameters of the names

    Code
      ggplot2::autoplot(model, with_positions = TRUE, with_names = TRUE,
        name_avoid_flows = -0.1)
    Condition
      Error in `ggplot2::autoplot()`:
      ! `name_avoid_flows` must be a single number between 0 and 1, `NULL` or `NA`
      x `name_avoid_flows` is -0.1

---

    Code
      ggplot2::autoplot(model, with_positions = TRUE, with_names = TRUE,
        name_avoid_flows = c(0.1, 0.2))
    Condition
      Error in `ggplot2::autoplot()`:
      ! `name_avoid_flows` must be a single number between 0 and 1, `NULL` or `NA`
      x `name_avoid_flows` is a double vector

---

    Code
      ggplot2::autoplot(model, with_positions = TRUE, with_names = TRUE,
        name_avoid_flows = "large")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `name_avoid_flows` must be a single number between 0 and 1, `NULL` or `NA`
      x `name_avoid_flows` is a string

---

    Code
      ggplot2::autoplot(model, with_positions = TRUE, with_names = TRUE,
        name_locations = "some")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `name_locations` must be one of "values" or "all", not "some".

---

    Code
      withr::with_options(list(blvim.name_avoid_size = -1), ggplot2::autoplot(model,
        with_positions = TRUE, with_names = TRUE))
    Condition
      Error in `ggplot2::autoplot()`:
      ! The option `blvim.name_avoid_size` must be a single non negative number
      x `blvim.name_avoid_size` is -1

---

    Code
      withr::with_options(list(blvim.name_avoid_size = "large"), ggplot2::autoplot(
        model, with_positions = TRUE, with_names = TRUE))
    Condition
      Error in `ggplot2::autoplot()`:
      ! The option `blvim.name_avoid_size` must be a single non negative number
      x `blvim.name_avoid_size` is a string

---

    Code
      plot <- ggplot2::autoplot(model, name_avoid_flows = 0.5)
    Condition
      Warning in `ggplot2::autoplot()`:
      `name_avoid_flows` is only used when the names are shown on the flow maps, with `with_positions = TRUE` and `with_names = TRUE`
    Code
      plot <- ggplot2::autoplot(model, with_positions = TRUE, name_locations = "all")
    Condition
      Warning in `ggplot2::autoplot()`:
      `name_locations` is only used when the names are shown on the flow maps, with `with_positions = TRUE` and `with_names = TRUE`
    Code
      plot <- ggplot2::autoplot(model, "destination", with_positions = TRUE,
        with_names = TRUE, name_avoid_flows = NA)
    Condition
      Warning in `ggplot2::autoplot()`:
      `name_avoid_flows` is only used when the names are shown on the flow maps, with `with_positions = TRUE` and `with_names = TRUE`

