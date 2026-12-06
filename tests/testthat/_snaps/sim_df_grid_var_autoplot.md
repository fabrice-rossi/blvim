# grid_var_autoplot shows the shares of the nodal and main flows

    Code
      plot <- grid_var_autoplot(models_df, range, flows = "nodal", main_tolerance = 0.2)
    Condition
      Warning in `grid_var_autoplot()`:
      `main_tolerance` is only used when `flows` is "main"
    Code
      plot <- grid_var_autoplot(models_df, range, flows = "main", qmax = 0.9)
    Condition
      Warning in `grid_var_autoplot()`:
      `qmax` is only used when `flows` is "full", "destination" or "attractiveness"

---

    Code
      grid_var_autoplot(bipartite, alpha, flows = "nodal")
    Condition
      Error in `grid_var_autoplot()`:
      ! `flows = "nodal"` is only available for non bipartite models
      i The nodal structure is based on terminals, see `terminals()`.

