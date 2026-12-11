# blvim: Boltzmann–Lotka–Volterra Interaction Model

Estimates Boltzmann–Lotka–Volterra (BLV) interaction model efficiently.
Enables programmatic and graphical exploration of the solution space of
BLV models when parameters are varied. See Wilson, A. (2008)
[doi:10.1098/rsif.2007.1288](https://doi.org/10.1098/rsif.2007.1288) .
Equilibria are computed by a projected gradient ascent of the potential
introduced by Osawa, Akamatsu and Kogure (2025)
[doi:10.48550/arXiv.2011.06778](https://doi.org/10.48550/arXiv.2011.06778)
, with multiple starting points, convergence diagnostics and a stability
analysis of the equilibria.

## Package options

- `blvim.name_avoid_flows`: default value of the `name_avoid_flows`
  argument of the flow maps with names
  ([`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
  [`grid_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_autoplot.md),
  [`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
  and
  [`grid_var_autoplot()`](https://fabrice-rossi.github.io/blvim/reference/grid_var_autoplot.md)),
  0.25 when the option is not set: with ggrepel, the names avoid the
  drawn arrows whose flow is at least this fraction of the largest drawn
  flow. `options(blvim.name_avoid_flows = NA)` disables this repulsion.

- `blvim.name_avoid_size`: size of the zones avoided by the names along
  the arrows (the `point.size` of ggrepel), a non negative number, 1
  when the option is not set. Larger values keep the names further from
  the arrows, 0 lets them touch the arrows.

## See also

Useful links:

- <https://fabrice-rossi.github.io/blvim/>
  <https://fabrice-rossi.r-universe.dev/blvim>

- Report bugs at <https://github.com/fabrice-rossi/blvim/issues>

## Author

**Maintainer**: Fabrice Rossi <Fabrice.Rossi@apiacoa.org>
([ORCID](https://orcid.org/0000-0003-4638-1286)) \[copyright holder\]

Authors:

- Fabrice Rossi <Fabrice.Rossi@apiacoa.org>
  ([ORCID](https://orcid.org/0000-0003-4638-1286)) \[copyright holder\]

Other contributors:

- Cyprien Gout <cyprien.gout@gmail.com> \[contributor\]
