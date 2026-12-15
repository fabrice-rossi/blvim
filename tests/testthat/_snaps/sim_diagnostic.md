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
      i The algorithm converged after 2138 iterations:
      * Number of flow evaluations: 2138.
      * Duality gap: 6.04e-07.
      * Estimated convergence rate: 0.9900007.
      * Return status: "converged".

---

    Code
      sim_diagnostic(model_noconv)
    Output
      BLV model obtained with the "linear" algorithm.
      ! The algorithm stopped after 400 iterations:
      * Number of flow evaluations: 401.
      * Duality gap: 6.92.
      * Estimated convergence rate: 0.9984483.
      * Return status: "slow convergence".

---

    Code
      sim_diagnostic(model)
    Output
      BLV model obtained with the "gradient" algorithm.
      ! The algorithm stopped after 242 iterations:
      * Number of potential evaluations: 306.
      * Duality gap: 9.99e-07.
      * Return status: "stalled".

---

    Code
      sim_diagnostic(model)
    Output
      BLV model obtained with the "gradient" algorithm.
      i The algorithm converged after 179 iterations:
      * Number of potential evaluations: 227.
      * Duality gap: 4.04e-05.
      * Return status: "converged".

---

    Code
      sim_diagnostic(model_noconv)
    Output
      BLV model obtained with the "gradient_z" algorithm.
      ! The algorithm stopped after 100 iterations:
      * Number of potential evaluations: 130.
      * Duality gap: 0.015.
      * Return status: "maximum iteration reached".

