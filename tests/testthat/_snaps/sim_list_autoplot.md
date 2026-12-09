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

# autoplot.sim_list checks the threshold of the present flows

    Code
      ggplot2::autoplot(models, flows = "presence", presence_threshold = 0)
    Condition
      Error in `ggplot2::autoplot()`:
      ! `presence_threshold` must be a single number in (0, 1]
      x `presence_threshold` is 0

---

    Code
      ggplot2::autoplot(models, flows = "presence", presence_threshold = 1.5)
    Condition
      Error in `ggplot2::autoplot()`:
      ! `presence_threshold` must be a single number in (0, 1]
      x `presence_threshold` is 1.5

---

    Code
      ggplot2::autoplot(models, flows = "presence", presence_threshold = c(0.1, 0.2))
    Condition
      Error in `ggplot2::autoplot()`:
      ! `presence_threshold` must be a single number in (0, 1]
      x `presence_threshold` is a double vector

---

    Code
      plot <- ggplot2::autoplot(models, flows = "main", presence_threshold = 0.1)
    Condition
      Warning in `ggplot2::autoplot()`:
      `presence_threshold` is only used when `flows` is "presence"
    Code
      plot <- ggplot2::autoplot(models, flows = "presence", main_tolerance = 0.2)
    Condition
      Warning in `ggplot2::autoplot()`:
      `main_tolerance` is only used when `flows` is "main"
    Code
      plot <- ggplot2::autoplot(models, flows = "presence", qmin = 0.1)
    Condition
      Warning in `ggplot2::autoplot()`:
      `qmin` is only used when `flows` is "full", "destination" or "attractiveness"

# autoplot.sim_list checks the parameters of the shares

    Code
      ggplot2::autoplot(models, flows = "main", main_tolerance = -1)
    Condition
      Error in `ggplot2::autoplot()`:
      ! `main_tolerance` must be a single number in [0, 1)
      x `main_tolerance` is -1

---

    Code
      plot <- ggplot2::autoplot(models, flows = "nodal", main_tolerance = 0.2)
    Condition
      Warning in `ggplot2::autoplot()`:
      `main_tolerance` is only used when `flows` is "main"
    Code
      plot <- ggplot2::autoplot(models, flows = "main", qmin = 0.1)
    Condition
      Warning in `ggplot2::autoplot()`:
      `qmin` is only used when `flows` is "full", "destination" or "attractiveness"
    Code
      plot <- ggplot2::autoplot(models, flows = "nodal", normalisation = "full")
    Condition
      Warning in `ggplot2::autoplot()`:
      `normalisation` is only used when `flows` is "full"
    Code
      plot <- ggplot2::autoplot(models, flows = "main", with_positions = TRUE,
        flow_transform = "sqrt")
    Condition
      Warning in `ggplot2::autoplot()`:
      `flow_transform` is only used when the quantiles of the flows are drawn as arrows, with `flows = "full"` and `with_positions = TRUE`
    Code
      plot <- ggplot2::autoplot(models, flows = "main", with_positions = TRUE,
        disk_size = 3)
    Condition
      Warning in `ggplot2::autoplot()`:
      `disk_size` is only used when disks are shown, with `with_positions = TRUE`
    Code
      plot <- ggplot2::autoplot(models, flows = "main", quantile_colours = c(upper = "grey80",
        median = "black", lower = "grey40"))
    Condition
      Warning in `ggplot2::autoplot()`:
      `quantile_colours` is only used for the individual flows (`flows = "full"`) and for the maps of the destination values (with `with_positions = TRUE`)

---

    Code
      ggplot2::autoplot(bipartite, flows = "nodal")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `flows = "nodal"` is only available for non bipartite models
      i The nodal structure is based on terminals, see `terminals()`.

