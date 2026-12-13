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

- `blvim.active_tolerance`: default threshold on the rescaled
  attractivenesses above which a destination is considered active,
  `1e-5` when the option is not set. It is the default of the
  `active_tolerance` argument of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  and
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  and it is stored in the models (see the section "Tolerance of the
  active destinations" of
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)).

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

- `blvim.threads`: number of threads of the linear algebra library (BLAS
  and LAPACK) during the calculations of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  [`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
  and
  [`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
  (see the section "Threads of the linear algebra library" below). The
  possible values are:

  - `"auto"` (default): one thread for the models with less than 500
    destinations, the current setting otherwise;

  - a positive integer: this number of threads;

  - `NA`: the current setting, always.

  The previous setting is restored after each calculation.

## Threads of the linear algebra library

A multi-threaded linear algebra library, such as OpenBLAS or the Intel
MKL, spreads each matrix product over several threads. For models with
less than a few hundred destinations, this is slower than a single
thread: each matrix-vector product of the gradient ascent takes about a
microsecond, less than the synchronisation of the threads, and the
calculations can be several times slower. Threads pay off from about
1000 destinations, with at most one thread per physical core.

With the default `blvim.threads = "auto"`, the small models are
therefore computed with one thread. The number of threads is set through
the OpenMP runtime, which controls a BLAS built with OpenMP (such as the
OpenMP build of OpenBLAS), and through the RhpcBLASctl package, if it is
installed, for the other builds (OpenBLAS built with pthreads, MKL,
BLIS). When the threads of a multi-threaded BLAS cannot be set, a
message of class `blvim_thread_control` (given at most once every 8
hours) suggests to install RhpcBLASctl, or to set the environment
variable of the library (such as `OPENBLAS_NUM_THREADS=1`) before
starting R. The reference BLAS of R uses a single thread.

The parallel calculations of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
and
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
with future (see the section "Parallel computation" below) use a single
thread in each worker. When several models are computed in parallel by
other means (for instance with
[`parallel::mclapply()`](https://rdrr.io/r/parallel/mclapply.html)), use
`options(blvim.threads = 1)` (or the environment variable of the
library), so that the parallel processes do not compete with the threads
of the BLAS for the cores, whatever the size of the models.

## Parallel computation

[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
(its runs from several starting points) and
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
(its models) spread their calculations over the workers of the plan of
the future framework set with
[`future::plan()`](https://future.futureverse.org/reference/plan.html),
when the future.apply package is installed and the plan has several
workers: their sections "Parallel computation" describe what each one
computes in parallel. The following holds for all these calculations.

- The results do not depend on the plan: the random numbers are drawn
  before the parallel calculation, or from random streams created before
  it, so that the same seed gives the same results whatever the plan and
  the number of workers.

- Each worker uses a single thread of the linear algebra library,
  whatever the size of the models (see the section "Threads of the
  linear algebra library" above): for models with 500 destinations or
  more, the results can therefore differ from those of a sequential
  calculation with a multi-threaded library by rounding errors.

- A calculation run by a worker of a parallel calculation is sequential.
  For instance, when
  [`future.apply::future_lapply()`](https://future.apply.futureverse.org/reference/future_lapply.html)
  calls
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  for several cost matrices, each grid is computed by one worker, as
  future gives by default a single worker to the calculations nested in
  a worker (a nested plan, see
  [`future::plan()`](https://future.futureverse.org/reference/plan.html),
  changes this). In the same way, the runs of the starting points of a
  model of
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md)
  are computed by the worker of the model.

- With workers on other machines, such as a `cluster` plan on the nodes
  of a computing cluster, set `gc = FALSE` in the plan, for instance
  `future::plan(future::cluster, workers = cl, gc = FALSE)`. The
  calculations are split into about four futures per worker, and recent
  versions of future make each worker collect its garbage after each
  future by default, an exchange with the main process that can cost
  about a second per future with remote workers. The workers still
  collect their garbage when needed.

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
