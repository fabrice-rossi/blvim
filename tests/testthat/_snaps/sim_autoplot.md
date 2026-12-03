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

