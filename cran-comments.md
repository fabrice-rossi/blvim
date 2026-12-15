## Submission

This is a new release (0.2.0) of blvim; version 0.1.1 is on CRAN. The main
changes, detailed in NEWS.md, are:

* new algorithms for the equilibria of the Boltzmann–Lotka–Volterra model,
  based on the potential of Osawa, Akamatsu and Kogure: a projected gradient
  ascent (the new default for `alpha > 1`), a sequential quadratic programming
  method for `alpha = 1` and a Newton method for `alpha < 1`, with multiple
  starting points, a local search, a greedy search of the global maximum over
  parameter grids and convergence diagnostics;
* stability and sensitivity analyses of the equilibria;
* new graphical representations, `summary()` methods and location data
  (variables attached to the origins and destinations);
* new data sets on the archaeological sites of the Khabur Triangle, from
  Davies et al. (2014), distributed under CC-BY by their authors (see their
  help pages);
* four new vignettes (`tutorial`, `potential`, `stability` and `graphics`).

Some changes break the previous interface (the `quadratic` parameter of
`blvim()` is replaced by `algorithm`, the default algorithm and some
columns of the `fortify()` methods changed); they are listed in NEWS.md.
There are no reverse dependencies.

## Test environments

* local: Ubuntu 24.04, R 4.6.2 (`R CMD check --as-cran`, `NOT_CRAN` unset)
* GitHub Actions: Ubuntu (R-devel, R-release, R-oldrel-1), macOS arm64
  (R-release), Windows (R-release)
* R-hub: Windows (R-devel), macOS arm64 (R-devel)
* win-builder: R-devel

## R CMD check results

0 errors | 0 warnings | 1 note

* Possibly misspelled words in DESCRIPTION: Osawa, Akamatsu and Kogure are
  the names of the authors of the cited paper, and "equilibria" is the
  plural of "equilibrium".

On win-builder (R-devel), the whole check takes about 6.5 minutes: examples
38 s (none above 5 s), tests 133 s and vignettes 110 s.

* The tests run sequentially on CRAN: parallel testthat is only enabled when
  `NOT_CRAN` is `"true"`. The examples and the tests use a single core (their
  CPU time equals their elapsed time on win-builder).

## Reverse dependencies

There are currently no reverse dependencies.
