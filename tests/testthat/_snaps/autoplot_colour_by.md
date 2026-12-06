# flow_colour_by sees the names and the variables of the locations

    Code
      ggplot2::autoplot(model, with_positions = TRUE, flow_colour_by = nope)
    Condition
      Error in `ggplot2::autoplot()`:
      ! Cannot evaluate `flow_colour_by`.
      i The columns of the flows are x, y, xend, yend, origin_idx, destination_idx, flow, origin_name, destination_name, origin_group, destination_side, and destination_size.
      Caused by error:
      ! object 'nope' not found

# colour mappings are validated

    Code
      ggplot2::autoplot(model, with_positions = TRUE, flow_colour_by = region)
    Condition
      Error in `ggplot2::autoplot()`:
      ! Cannot evaluate `flow_colour_by`.
      i The columns of the flows are x, y, xend, yend, origin_idx, destination_idx, flow, origin_name, destination_name, origin_side, origin_size, destination_side, and destination_size.
      Caused by error:
      ! object 'region' not found

---

    Code
      ggplot2::autoplot(model, with_positions = TRUE, show_destination = TRUE,
        disk_colour_by = region)
    Condition
      Error in `ggplot2::autoplot()`:
      ! Cannot evaluate `disk_colour_by`.
      i The variables of the destinations are side and size.
      Caused by error:
      ! object 'region' not found

