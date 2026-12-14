# sim_blvim objects prints as expected

    Code
      model
    Output
      Spatial interaction model with 40 origin locations and 50 destination locations
      * Model: Wilson's production constrained
      * Parameters: return to scale (alpha) = 1.5 and inverse cost scale (beta) = 1
      i The BLV model converged after 7 iterations.
      i For alpha > 1, the potential can have several local maxima: the model is the
      one reached from its starting point. Several starting points or
      `search = "local"` can find better ones (see `blvim()`).

---

    Code
      model_noconv
    Output
      Spatial interaction model with 40 origin locations and 50 destination locations
      * Model: Wilson's production constrained
      * Parameters: return to scale (alpha) = 1 and inverse cost scale (beta) = 1
      ! The BLV model did not converge after 10 iterations.

