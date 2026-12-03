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

