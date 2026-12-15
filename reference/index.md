# Package index

## Creating spatial interaction models

Functions for creating spatial interaction models and extracting their
parameters.

- [`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
  : Compute flows between origin and destination locations

- [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  : Compute an equilibrium solution of the Harris and Wilson model

- [`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md)
  : Control parameters for the blvim algorithms

- [`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)
  :

  Options of the greedy search of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)

- [`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
  : Specify how initial attractivenesses are generated

- [`blvim_simplex_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_simplex_initialise.md)
  : Generate initial attractivenesses from the weighted simplex

- [`costs()`](https://fabrice-rossi.github.io/blvim/reference/costs.md)
  : Extract the cost matrix used to compute a model

- [`inverse_cost()`](https://fabrice-rossi.github.io/blvim/reference/inverse_cost.md)
  : Extract the inverse cost scale parameter used to compute a model

- [`calibrate_beta()`](https://fabrice-rossi.github.io/blvim/reference/calibrate_beta.md)
  : Calibrate the inverse cost scale of a spatial interaction model

- [`return_to_scale()`](https://fabrice-rossi.github.io/blvim/reference/return_to_scale.md)
  : Extract the return to scale parameter used to compute a model

- [`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)
  : Return the conversion factors between attractivenesses and incoming
  flows

- [`sim_is_bipartite()`](https://fabrice-rossi.github.io/blvim/reference/sim_is_bipartite.md)
  : Report whether a spatial interaction model is bipartite

- [`location_data()`](https://fabrice-rossi.github.io/blvim/reference/location_data.md)
  : Build the location data of a spatial interaction model

- [`location_names()`](https://fabrice-rossi.github.io/blvim/reference/location_names.md)
  [`` `location_names<-`() ``](https://fabrice-rossi.github.io/blvim/reference/location_names.md)
  : Names of origin and destination locations in a spatial interaction
  model

- [`location_positions()`](https://fabrice-rossi.github.io/blvim/reference/location_positions.md)
  [`` `location_positions<-`() ``](https://fabrice-rossi.github.io/blvim/reference/location_positions.md)
  : Positions of origin and destination locations in a spatial
  interaction model

- [`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)
  [`` `location_variables<-`() ``](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)
  : Variables of origin and destination locations in a spatial
  interaction model

- [`destination_names()`](https://fabrice-rossi.github.io/blvim/reference/destination_names.md)
  [`` `destination_names<-`() ``](https://fabrice-rossi.github.io/blvim/reference/destination_names.md)
  : Names of destination locations in a spatial interaction model

- [`destination_positions()`](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)
  [`` `destination_positions<-`() ``](https://fabrice-rossi.github.io/blvim/reference/destination_positions.md)
  : Positions of destination locations in a spatial interaction model

- [`destination_variables()`](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md)
  [`` `destination_variables<-`() ``](https://fabrice-rossi.github.io/blvim/reference/destination_variables.md)
  : Variables of destination locations in a spatial interaction model

- [`origin_names()`](https://fabrice-rossi.github.io/blvim/reference/origin_names.md)
  [`` `origin_names<-`() ``](https://fabrice-rossi.github.io/blvim/reference/origin_names.md)
  : Names of origin locations in a spatial interaction model

- [`origin_positions()`](https://fabrice-rossi.github.io/blvim/reference/origin_positions.md)
  [`` `origin_positions<-`() ``](https://fabrice-rossi.github.io/blvim/reference/origin_positions.md)
  : Positions of origin locations in a spatial interaction model

- [`origin_variables()`](https://fabrice-rossi.github.io/blvim/reference/origin_variables.md)
  [`` `origin_variables<-`() ``](https://fabrice-rossi.github.io/blvim/reference/origin_variables.md)
  : Variables of origin locations in a spatial interaction model

## Using spatial interaction models

Functions for getting properties of spatial interaction models.

- [`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)
  : Extract the attractivenesses from a spatial interaction model object
- [`initial_attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/initial_attractiveness.md)
  : Extract the initial attractivenesses from a spatial interaction
  model object
- [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md)
  : Compute the incoming flow at each destination location
- [`diversity()`](https://fabrice-rossi.github.io/blvim/reference/diversity.md)
  : Compute the diversity of the destination locations in a spatial
  interaction model
- [`mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/mean_cost.md)
  : Compute the mean cost of the trips of a spatial interaction model
- [`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md)
  : Extract the flow matrix from a spatial interaction model object
- [`flows_df()`](https://fabrice-rossi.github.io/blvim/reference/flows_df.md)
  : Extract the flow matrix from a spatial interaction model object in
  data frame format
- [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)
  : Compute the main flows of a spatial interaction model
- [`production()`](https://fabrice-rossi.github.io/blvim/reference/production.md)
  : Extract the production constraints from a spatial interaction model
  object
- [`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md)
  : Compute the potential of a spatial interaction model
- [`summary(`*`<sim>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim.md)
  [`summary(`*`<sim_wpc>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim.md)
  [`summary(`*`<sim_blvim>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim.md)
  [`print(`*`<summary_sim>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim.md)
  : Summary of a spatial interaction model

## Stability and sensitivity of equilibria

Functions for analysing the active destinations, the stability and the
sensitivity to the parameters of the equilibria computed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md).

- [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
  : Identify the active destinations of a spatial interaction model
- [`grid_sim_active()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_active.md)
  : Identify the active destinations of a collection of spatial
  interaction models
- [`grid_sim_coactivation()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_coactivation.md)
  : Co-activation of the destinations of a collection of spatial
  interaction models
- [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  [`summary(`*`<sim_stability>`*`)`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  : Stability of an equilibrium of the Harris and Wilson model
- [`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md)
  : Stability margin of an equilibrium of the Harris and Wilson model
- [`grid_sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_stability_margin.md)
  : Compute the stability margins of a collection of spatial interaction
  models
- [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  : Sensitivity of an equilibrium of the Harris and Wilson model to its
  parameters
- [`summary(`*`<sim_sensitivity>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_sensitivity.md)
  [`print(`*`<summary_sim_sensitivity>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_sensitivity.md)
  : Summary of the sensitivity of an equilibrium to its parameters
- [`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md)
  : Compute the Jacobian of the residual map G

## Monitoring the construction of spatial interaction models

Functions for getting diagnostics of the algorithms used to build the
models.

- [`sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/sim_converged.md)
  : Report whether the construction of a spatial interaction model
  converged
- [`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
  [`summary(`*`<sim_diagnostic>`*`)`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
  : Return a full diagnostic of the algorithm used to build a spatial
  interaction model
- [`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md)
  : Return the iteration history of the algorithm used to build a
  spatial interaction model
- [`summary(`*`<blvim_history>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_history.md)
  [`print(`*`<summary_blvim_history>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_history.md)
  : Summary of the iteration history of blvim
- [`sim_iterations()`](https://fabrice-rossi.github.io/blvim/reference/sim_iterations.md)
  : Return the number of iterations used to produce a spatial
  interaction model
- [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
  : Extract summaries of individual algorithm runs
- [`summary(`*`<blvim_logs>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_logs.md)
  [`print(`*`<summary_blvim_logs>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.blvim_logs.md)
  : Summary of the runs of a multiple start blvim
- [`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)
  : Compare the final configurations of the runs of a model with the
  selected one
- [`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
  : Extract spatial interaction models produced by individual runs
- [`sim_df_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_df_runs.md)
  : Data frame of the individual runs of a multiple start blvim

## Non-bipartite models

Functions that apply only to non-bipartite models.

- [`is_terminal()`](https://fabrice-rossi.github.io/blvim/reference/is_terminal.md)
  : Report whether locations are terminals
- [`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
  : Compute the Nystuen and Dacey graph for a spatial interaction model
- [`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)
  : Compute terminals for a spatial interaction model

## Multiple models

Functions to create and use multiple spatial interaction models using a
grid of parameters.

- [`costs(`*`<sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/costs.sim_list.md)
  : Extract the common cost matrix from a collection of spatial
  interaction models
- [`grid_attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/grid_attractiveness.md)
  : Extract all the attractivenesses from a collection of spatial
  interaction models
- [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  : Compute a collection of Boltzmann-Lotka-Volterra model solutions
- [`grid_destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/grid_destination_flow.md)
  : Extract all the destination flows from a collection of spatial
  interaction models
- [`grid_diversity()`](https://fabrice-rossi.github.io/blvim/reference/grid_diversity.md)
  : Compute diversities for a collection of spatial interaction models
- [`grid_is_terminal()`](https://fabrice-rossi.github.io/blvim/reference/grid_is_terminal.md)
  : Extract all terminal statuses from a collection of spatial
  interaction models
- [`grid_mean_cost()`](https://fabrice-rossi.github.io/blvim/reference/grid_mean_cost.md)
  : Compute the mean costs of the trips of a collection of spatial
  interaction models
- [`grid_sim_converged()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_converged.md)
  : Report the convergence statuses of a collection of spatial
  interaction models
- [`grid_sim_history()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_history.md)
  : Return the iteration histories of a collection of spatial
  interaction models
- [`grid_sim_iterations()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_iterations.md)
  : Return the numbers of iterations used to produce a collection of
  spatial interaction models
- [`grid_sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_potential.md)
  : Compute the potentials of a collection of spatial interaction models
- [`median(`*`<sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/median.sim_list.md)
  : Compute the "median" of a collection of spatial interaction models
- [`quantile(`*`<sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/quantile.sim_list.md)
  : Compute quantiles of the flows in a collection of spatial
  interaction models
- [`sim_df()`](https://fabrice-rossi.github.io/blvim/reference/sim_df.md)
  : Create a spatial interaction models data frame from a collection of
  interaction models
- [`` `$<-`( ``*`<sim_df>`*`)`](https://fabrice-rossi.github.io/blvim/reference/sim_df_extract.md)
  [`` `[[<-`( ``*`<sim_df>`*`)`](https://fabrice-rossi.github.io/blvim/reference/sim_df_extract.md)
  [`` `[`( ``*`<sim_df>`*`)`](https://fabrice-rossi.github.io/blvim/reference/sim_df_extract.md)
  [`` `[<-`( ``*`<sim_df>`*`)`](https://fabrice-rossi.github.io/blvim/reference/sim_df_extract.md)
  : Extract or replace parts of a SIM data frame
- [`summary(`*`<sim_df>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_df.md)
  [`print(`*`<summary_sim_df>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_df.md)
  : Summary of a SIM data frame
- [`` `names<-`( ``*`<sim_df>`*`)`](https://fabrice-rossi.github.io/blvim/reference/names-set-.sim_df.md)
  : Set the column names of a SIM data frame
- [`sim_column()`](https://fabrice-rossi.github.io/blvim/reference/sim_column.md)
  : Get the collection of spatial interaction models from a SIM data
  frame
- [`sim_distance()`](https://fabrice-rossi.github.io/blvim/reference/sim_distance.md)
  : Compute all pairwise distances between the spatial interaction
  models in a collection
- [`sim_list()`](https://fabrice-rossi.github.io/blvim/reference/sim_list.md)
  : Create a sim_list object from a list of spatial interaction models
- [`c(`*`<sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/c.sim_list.md)
  : Combine multiple sim_list objects into a single one
- [`as.data.frame(`*`<sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/as.data.frame.sim_list.md)
  : Coerce a collection of spatial interaction models to a data frame
- [`summary(`*`<sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_list.md)
  [`print(`*`<summary_sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/summary.sim_list.md)
  : Summary of a collection of spatial interaction models

## Graphical representations

Functions that provide graphical representations of spatial interaction
models.

- [`autoplot(`*`<blvim_history>`*`)`](https://fabrice-rossi.github.io/blvim/reference/autoplot.blvim_history.md)
  : Plot the iteration history of blvim
- [`autoplot(`*`<blvim_logs>`*`)`](https://fabrice-rossi.github.io/blvim/reference/autoplot.blvim_logs.md)
  : Plot the runs of a multiple start blvim
- [`autoplot(`*`<sim>`*`)`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)
  : Create a complete ggplot for a spatial interaction model
- [`autoplot(`*`<sim_df>`*`)`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_df.md)
  : Create a complete ggplot for a spatial interaction models data frame
- [`autoplot(`*`<sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
  : Create a complete variability plot for a collection of spatial
  interaction models
- [`autoplot(`*`<sim_sensitivity>`*`)`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_sensitivity.md)
  : Create a complete ggplot for the sensitivity of an equilibrium
- [`autoplot(`*`<sim_stability>`*`)`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_stability.md)
  : Create a complete ggplot for the stability analysis of an
  equilibrium
- [`fortify(`*`<sim>`*`)`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)
  : Turn a spatial interaction model into a data frame
- [`fortify(`*`<sim_list>`*`)`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_list.md)
  : Turn a collection of spatial interaction models into a data frame
- [`fortify(`*`<sim_sensitivity>`*`)`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_sensitivity.md)
  : Turn the sensitivity of an equilibrium into a data frame
- [`fortify(`*`<sim_stability>`*`)`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_stability.md)
  : Turn the stability analysis of an equilibrium into a data frame
- [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md)
  : Create a complete ggplot for spatial interaction models in a data
  frame
- [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)
  : Create a complete variability plot for spatial interaction models in
  a data frame
- [`location_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/location_autoplot.md)
  : Create a complete ggplot of values attached to the locations

## Helper functions

- [`sample_weighted_simplex()`](https://fabrice-rossi.github.io/blvim/reference/sample_weighted_simplex.md)
  : Sample points from a weighted simplex

## Package options

- [`blvim-package`](https://fabrice-rossi.github.io/blvim/reference/blvim-package.md)
  : blvim: Boltzmann–Lotka–Volterra Interaction Model

## Data sets

- [`french_cities`](https://fabrice-rossi.github.io/blvim/reference/french_cities.md)
  : French cities
- [`french_cities_distances`](https://fabrice-rossi.github.io/blvim/reference/french_cities_distances.md)
  [`french_cities_times`](https://fabrice-rossi.github.io/blvim/reference/french_cities_distances.md)
  : Distances and travel times between French cities
- [`french_departments`](https://fabrice-rossi.github.io/blvim/reference/french_departments.md)
  : French departments
- [`french_regions`](https://fabrice-rossi.github.io/blvim/reference/french_regions.md)
  : French regions
- [`khabur_mba_costs`](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_costs.md)
  [`khabur_ia_costs`](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_costs.md)
  : Travel costs between the sites of the Khabur Triangle
- [`khabur_mba_sites`](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md)
  [`khabur_ia_sites`](https://fabrice-rossi.github.io/blvim/reference/khabur_mba_sites.md)
  : Sites of the Khabur Triangle
- [`khabur_rivers`](https://fabrice-rossi.github.io/blvim/reference/khabur_rivers.md)
  : Waterways of the Khabur Triangle
