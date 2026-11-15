# stability is printed correctly

    Code
      sim_stability(two_zone_model(1.2, 0.2))
    Output
      
      -- Stability under the linear dynamics --
      
      * Status: stable (strict local maximum of the potential).
      * Active destinations: 2 out of 2.
      * Stability margin: -0.3333.
      * Slowest relaxation time: 3.
      * Largest eigenvalues: -0.3333.
    Code
      sim_stability(two_zone_model(1.2, 0.6))
    Output
      
      -- Stability under the linear dynamics --
      
      * Status: unstable (1 positive rate).
      * Active destinations: 2 out of 2.
      * Stability margin: 0.125.
      * Largest eigenvalues: 0.125.
    Code
      sim_stability(two_zone_model(1.2, 0.3, c(1, 0)))
    Output
      
      -- Stability under the linear dynamics --
      
      * Status: stable (strict local maximum of the potential).
      * Active destinations: 1 out of 2.
      * Stability margin: -1.
      * Slowest relaxation time: 1.
    Code
      sim_stability(stability_test_model(2))
    Output
      
      -- Stability under the linear dynamics --
      
      * Status: stable (strict local maximum of the potential).
      * Active destinations: 8 out of 25.
      * Stability margin: -0.2432.
      * Slowest relaxation time: 4.112.
      * Largest eigenvalues: -0.2432, -0.6309, -0.8233, -0.8717, -0.9038 (and 2
      more).

