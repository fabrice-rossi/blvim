# sim_diagnostic objects prints as expected

    Code
      sim_diagnostic(model)
    Output
      Static spatial interaction model

---

    Code
      sim_diagnostic(model)
    Output
      BLV model obtained with the "linear" algorithm.
      i The algorithm converged after 2135 iterations:
      * Number of flow evaluations: 2135.
      * Duality gap: 6.221054e-07.
      * Estimated convergence rate: 0.9900007.
      * Return status: "converged".

---

    Code
      sim_diagnostic(model_noconv)
    Output
      BLV model obtained with the "linear" algorithm.
      ! The algorithm stopped after 400 iterations:
      * Number of flow evaluations: 401.
      * Duality gap: 6.915909.
      * Estimated convergence rate: 0.9984425.
      * Return status: "slow convergence".

---

    Code
      sim_diagnostic(model)
    Output
      BLV model obtained with the "gradient" algorithm.
      ! The algorithm stopped after 416 iterations:
      * Number of potential evaluations: 529.
      * Duality gap: 1.183232e-06.
      * Return status: "stalled".

---

    Code
      sim_diagnostic(model)
    Output
      BLV model obtained with the "gradient" algorithm.
      i The algorithm converged after 305 iterations:
      * Number of potential evaluations: 390.
      * Duality gap: 4.071842e-05.
      * Return status: "converged".

---

    Code
      sim_diagnostic(model_noconv)
    Output
      BLV model obtained with the "gradient_z" algorithm.
      ! The algorithm stopped after 100 iterations:
      * Number of potential evaluations: 134.
      * Duality gap: 0.09929525.
      * Return status: "maximum iteration reached".

