# main_flows validates the tolerance

    Code
      main_flows(model, tolerance = 1)
    Condition
      Error in `main_flows()`:
      ! `tolerance` must be a single number in [0, 1)
      x `tolerance` is 1

---

    Code
      main_flows(model, tolerance = -0.1)
    Condition
      Error in `main_flows()`:
      ! `tolerance` must be a single number in [0, 1)
      x `tolerance` is -0.1

---

    Code
      main_flows(model, tolerance = c(0.1, 0.2))
    Condition
      Error in `main_flows()`:
      ! `tolerance` must be a single number in [0, 1)
      x `tolerance` is a double vector

---

    Code
      main_flows(model, tolerance = "a")
    Condition
      Error in `main_flows()`:
      ! `tolerance` must be a single number in [0, 1)
      x `tolerance` is a string

---

    Code
      main_flows(model, tolerance = NA_real_)
    Condition
      Error in `main_flows()`:
      ! `tolerance` must be a single number in [0, 1)
      x `tolerance` is NA

# fortify.sim extracts the main flows

    Code
      df <- ggplot2::fortify(model, flows = "nodal", main_tolerance = 0.2)
    Condition
      Warning in `ggplot2::fortify()`:
      `main_tolerance` is only used when `flows` is "main"
      ! `flows` is "nodal"

---

    Code
      ggplot2::fortify(model, flows = "main", main_tolerance = 2)
    Condition
      Error in `ggplot2::fortify()`:
      ! `main_tolerance` must be a single number in [0, 1)
      x `main_tolerance` is 2

# fortify.sim_list extracts the nodal and main flows of each model

    Code
      df <- ggplot2::fortify(models, flows = "main", normalisation = "origin")
    Condition
      Warning in `ggplot2::fortify()`:
      `normalisation` is not used when `flows` is not "full"
      ! `flows` is "main" and `normalisation` is "origin"
    Code
      df <- ggplot2::fortify(models, main_tolerance = 0.3)
    Condition
      Warning in `ggplot2::fortify()`:
      `main_tolerance` is only used when `flows` is "main"
      ! `flows` is "full"

---

    Code
      ggplot2::fortify(bipartite, flows = "nodal")
    Condition
      Error in `ggplot2::fortify()`:
      ! `flows = "nodal"` is only available for non bipartite models
      i The nodal structure is based on terminals, see `terminals()`.

