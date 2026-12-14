# summary.sim summarises a static model

    Code
      result
    Output
      
      -- Summary of a spatial interaction model --
      
      * 12 origin locations and 12 destination locations (non-bipartite model).
      * Return to scale (alpha): 1.2, inverse cost scale (beta): 2.
      * Total flow: 13.14.
      * Mean cost of the trips: 0.46.
      * Diversity of the destination flows: 11.23 (effective number of destinations).
      * Terminals: 12 (Nystuen and Dacey), 12 (Rihll and Wilson).
      
      -- Main destinations 
       destination  flow share attractiveness
                d5 1.751 0.133          1.280
                d7 1.558 0.119          1.282
                d8 1.476 0.112          1.116
                d3 1.376 0.105          1.306

# summary.sim handles bipartite models without destination names

    Code
      result
    Output
      
      -- Summary of a spatial interaction model --
      
      * 10 origin locations and 6 destination locations (bipartite model).
      * Return to scale (alpha): 1.2, inverse cost scale (beta): 2.
      * Total flow: 10.4.
      * Mean cost of the trips: 0.9851.
      * Diversity of the destination flows: 5.337 (effective number of destinations).
      
      -- Main destinations 
       destination   flow  share attractiveness
                 5 3.4850 0.3350          1.513
                 2 2.1990 0.2110          2.026
                 3 1.4620 0.1410          1.583
                 6 1.2640 0.1220          1.358
                 1 1.0910 0.1050          2.188
                 4 0.8948 0.0861          1.728

# summary.sim checks its top argument

    Code
      summary(model, top = 0)
    Condition
      Error in `summary()`:
      ! `top` must be a positive integer
      x `top` is 0

---

    Code
      summary(model, top = NULL)
    Condition
      Error in `summary()`:
      ! `top` must be a positive integer
      x `top` is NULL

# summary.sim_blvim prints the equilibrium

    Code
      x
    Output
      
      -- Summary of a spatial interaction model --
      
      * 20 origin locations and 10 destination locations (bipartite model).
      * Return to scale (alpha): 1.5, inverse cost scale (beta): 2.
      * Total flow: 20.
      * Mean cost of the trips: 0.7654.
      * Diversity of the destination flows: 3.457 (effective number of destinations).
      
      -- Equilibrium 
      * The "gradient" algorithm converged after 42 iterations.
      * Active destinations: 4 out of 10.
      * Potential: -12.34568.
      * Best of 20 runs, with 3 distinct final configurations. The second best is
      0.00123 below the selected one in potential per unit of production, with 5
      active destinations and 12.3% of the attractiveness at other destinations (see
      `sim_configurations()`).
      
      -- Main destinations 
       destination flow share attractiveness
                 A    8  0.40              8
                 B    5  0.25              5
                 C    4  0.20              4

---

    Code
      single
    Output
      
      -- Summary of a spatial interaction model --
      
      * 20 origin locations and 10 destination locations (bipartite model).
      * Return to scale (alpha): 1.5, inverse cost scale (beta): 2.
      * Total flow: 20.
      * Mean cost of the trips: 0.7654.
      * Diversity of the destination flows: 3.457 (effective number of destinations).
      
      -- Equilibrium 
      * ! The "gradient" algorithm did not converge after 41 iterations.
      * Active destinations: 4 out of 10.
      * Potential: -12.34568.
      * Best of 20 runs, all with the same final configuration.
      
      -- Main destinations 
       destination flow share attractiveness
                 A    8  0.40              8
                 B    5  0.25              5
                 C    4  0.20              4

---

    Code
      no_runs
    Output
      
      -- Summary of a spatial interaction model --
      
      * 20 origin locations and 10 destination locations (bipartite model).
      * Return to scale (alpha): 1.5, inverse cost scale (beta): 2.
      * Total flow: 20.
      * Mean cost of the trips: 0.7654.
      * Diversity of the destination flows: 3.457 (effective number of destinations).
      
      -- Equilibrium 
      * ! The "gradient" algorithm did not converge after 41 iterations.
      * Active destinations: 4 out of 10.
      * Potential: -12.34568.
      
      -- Main destinations 
       destination flow share attractiveness
                 A    8  0.40              8
                 B    5  0.25              5
                 C    4  0.20              4

