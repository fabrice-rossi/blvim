# fortify.sim detects errors with the location variables

    Code
      ggplot2::fortify(model, with_names = TRUE, with_variables = TRUE)
    Condition
      Error in `ggplot2::fortify()`:
      ! Cannot add the origin variables name and idx
      x The data frame already contains origin_name and origin_idx.
      i Rename the variables with `origin_variables<-()`.

