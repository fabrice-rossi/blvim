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

# summary.sim_df summarises the columns and the collection

    Code
      result
    Output
      
      -- Summary of a SIM data frame of 3 models -------------------------------------
      
      -- Columns other than model --
      
           alpha          beta         diversity       mean_cost       potential     
       Min.   :1.2   Min.   :1.000   Min.   :9.141   Min.   :0.08792   Mode:logical  
       1st Qu.:1.2   1st Qu.:1.500   1st Qu.:9.279   1st Qu.:0.19236   NAs :3        
       Median :1.2   Median :2.000   Median :9.417   Median :0.29680                 
       Mean   :1.2   Mean   :2.333   Mean   :9.423   Mean   :0.38160                 
       3rd Qu.:1.2   3rd Qu.:3.000   3rd Qu.:9.563   3rd Qu.:0.52844                 
       Max.   :1.2   Max.   :4.000   Max.   :9.710   Max.   :0.76009                 
         iterations converged            label  
       Min.   :1    Mode:logical   Length   :3  
       1st Qu.:1    NAs :3         N.unique :3  
       Median :1                   N.blank  :0  
       Mean   :1                   Min.nchar:4  
       3rd Qu.:1                   Max.nchar:6  
       Max.   :1                                
      
      -- Summary of a collection of 3 spatial interaction models --
      
      All models have 10 origin locations and 10 destination locations.
      
      -- Median representation --
      
      -- Median spatial interaction model 
      Spatial interaction model with 10 origin locations and 10 destination locations
      * Model: Wilson's production constrained
      * Parameters: return to scale (alpha) = 1.2 and inverse cost scale (beta) = 2
      
      -- Homogeneity 
      distortion: 0.779
      within variance: 4.593
      
      -- Terminals --
      
      The list has 1 different terminal configuration

# summary.sim_sensitivity finds the most sensitive destinations

    Code
      result
    Output
      
      -- Sensitivity of the equilibrium to its parameters --
      
      * Derivatives of the attractivenesses with respect to alpha and beta.
      * Destinations with a nonzero value: 4 out of 5.
      * Correlation between alpha and beta: -0.998.
      
      -- Most sensitive destinations to alpha 
       destination alpha
                 A   0.5
                 E  -0.4
                 B  -0.2
      
      -- Most sensitive destinations to beta 
       destination beta
                 A -3.0
                 E  2.5
                 B  1.0

---

    Code
      result
    Output
      
      -- Sensitivity of the equilibrium to its parameters --
      
      * Elasticities of the attractivenesses with respect to alpha and beta/alpha.
      * Destinations with a nonzero value: 4 out of 5.
      * Correlation between alpha and beta/alpha: -0.998.
      
      -- Most sensitive destinations to alpha 
       destination alpha
                 1   0.5
                 5  -0.4
      
      -- Most sensitive destinations to beta/alpha 
       destination beta/alpha
                 1       -3.0
                 5        2.5

# summary.sim_sensitivity handles degenerate cases

    Code
      result
    Output
      
      -- Sensitivity of the equilibrium to its parameters --
      
      * Derivatives of the attractivenesses with respect to alpha and beta.
      * ! The derivatives are not defined (singular Jacobian).

---

    Code
      summary(synthetic_sensitivity(values), top = 0)
    Condition
      Error in `summary()`:
      ! `top` must be a positive integer
      x `top` is 0

