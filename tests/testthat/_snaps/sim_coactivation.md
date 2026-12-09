# grid_sim_coactivation checks its parameters

    Code
      grid_sim_coactivation(flows(models[[1]]))
    Condition
      Error in `grid_sim_coactivation()`:
      ! `sim` must be a <sim_list>

---

    Code
      grid_sim_coactivation(models, measure = "phi")
    Condition
      Error in `grid_sim_coactivation()`:
      ! `measure` must be one of "correlation" or "conditional", not "phi".

---

    Code
      grid_sim_coactivation(models, min_variation = 0.6)
    Condition
      Error in `grid_sim_coactivation()`:
      ! `min_variation` must be a single number in [0, 0.5]
      x `min_variation` is 0.6

---

    Code
      grid_sim_coactivation(models, min_variation = "a")
    Condition
      Error in `grid_sim_coactivation()`:
      ! `min_variation` must be a single number in [0, 0.5]
      x `min_variation` is a string

---

    Code
      grid_sim_coactivation(static)
    Condition
      Error in `grid_sim_coactivation()`:
      ! The co-activation needs models computed by `blvim()`
      x The activity of the destinations is not defined for some models.

# autoplot.sim_list checks the parameters of the co-activation

    Code
      ggplot2::autoplot(models, flows = "coactivation", with_positions = TRUE)
    Condition
      Error in `ggplot2::autoplot()`:
      ! The co-activation of the destinations has no map
      i Use `with_positions = FALSE` for its heatmap.

---

    Code
      ggplot2::autoplot(models, flows = "coactivation", coactivation_min_variation = 0.5)
    Condition
      Error in `ggplot2::autoplot()`:
      ! No destination has an activity that varies enough to measure its co-activation
      i Use a smaller `coactivation_min_variation`.

---

    Code
      ggplot2::autoplot(models, flows = "coactivation", coactivation_measure = "phi")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `coactivation_measure` must be one of "correlation" or "conditional", not "phi".

---

    Code
      ggplot2::autoplot(models, flows = "coactivation", coactivation_values = "no")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `coactivation_values` must be `NULL`, `TRUE` or `FALSE`
      x `coactivation_values` is a string

---

    Code
      plot <- ggplot2::autoplot(models, flows = "coactivation", cut_off = 0.1)
    Condition
      Warning in `ggplot2::autoplot()`:
      `cut_off` is only used for the maps, with `with_positions = TRUE`, and for the matrices of the flows and of their shares
    Code
      plot <- ggplot2::autoplot(models, flows = "coactivation", qmin = 0.1)
    Condition
      Warning in `ggplot2::autoplot()`:
      `qmin` is only used when `flows` is "full", "destination" or "attractiveness"
    Code
      plot <- ggplot2::autoplot(models, flows = "coactivation", presence_threshold = 0.1)
    Condition
      Warning in `ggplot2::autoplot()`:
      `presence_threshold` is only used when `flows` is "presence"
    Code
      plot <- ggplot2::autoplot(models, flows = "activity", coactivation_measure = "conditional")
    Condition
      Warning in `ggplot2::autoplot()`:
      `coactivation_measure` is only used when `flows` is "coactivation"
    Code
      plot <- ggplot2::autoplot(models, flows = "full", coactivation_min_variation = 0.1)
    Condition
      Warning in `ggplot2::autoplot()`:
      `coactivation_min_variation` is only used when `flows` is "coactivation"
    Code
      plot <- ggplot2::autoplot(models, flows = "activity", coactivation_values = FALSE)
    Condition
      Warning in `ggplot2::autoplot()`:
      `coactivation_values` is only used when `flows` is "coactivation"

# the co-activation heatmap needs models computed by blvim()

    Code
      ggplot2::autoplot(static, flows = "coactivation")
    Condition
      Error in `ggplot2::autoplot()`:
      ! `flows = "coactivation"` needs models computed by `blvim()`
      x The activity of the destinations is not defined for some models.

