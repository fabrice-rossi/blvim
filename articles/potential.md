# Potential Maximisation and Gradient Ascent

This vignette describes the potential function of the Harris and Wilson
model introduced by Osawa, Akamatsu and Kogure (2025), and the
algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
that maximise it: the projected gradient ascent of the default
`algorithm = "automatic"` for \\\alpha\>1\\ and
`algorithm = "gradient_z"`, the sequential quadratic programming method
used by `"automatic"` for \\\alpha=1\\ and the Newton method used by
`"automatic"` for \\\alpha\<1\\. The potential also gives the
convergence criterion of all the algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
including the Boltzmann–Lotka–Volterra ones. The model itself and the
Boltzmann–Lotka–Volterra algorithms are presented in
[`vignette("theory")`](https://fabrice-rossi.github.io/blvim/articles/theory.md).

## Notations

We use a simplified notation for the Harris–Wilson (HW) model:

\\ w\_{ij}=w\_{ij}(\beta)=\exp(-\beta c\_{ij}) \qquad
S_i=S_i(\mathbf{Z},\alpha,\beta)=\sum\_{k=1}^pZ_k^{\alpha}w\_{ik} \qquad
P\_{ij}=\frac{Z_j^{\alpha}w\_{ij}}{S_i} \\ so that \\P\_{ij}\\ is the
share of origin \\i\\’s demand attracted to destination \\j\\. The total
flow received by destination \\j\\ is

\\ D_j(\mathbf{Z},\alpha,\beta) = \sum\_{i=1}^n X_i P\_{ij}, \\ and the
Harris–Wilson residual map is

\\ G_j(\mathbf{Z},\alpha,\beta) = D_j(\mathbf{Z},\alpha,\beta) -
\kappa_j Z_j, \\ where \\\kappa_j \> 0\\ is the conversion factor at
destination \\j\\. A **Harris–Wilson equilibrium** is a vector
\\\mathbf{Z}^\* \geq 0\\ satisfying \\G(\mathbf{Z}^\*) = \mathbf{0}\\.
We denote \\X\_{\rm tot}=\sum\_{i=1}^n X_i\\ the total production. As
\\\sum_j P\_{ij}=1\\, we have \\\sum_j D_j = X\_{\rm tot}\\, so every
equilibrium satisfies the constraint \\\sum_j \kappa_j Z_j = X\_{\rm
tot}\\: the attractivenesses, converted into incoming flows by the
conversion factors, sum to the total production.

We also use the following terms, shared with the documentation of the
functions of the package.

- A destination is **active** when its attractiveness is positive
  (\\Z_j\>0\\), and **inactive** (or vanished) when \\Z_j=0\\. In the
  numerical results, the inactive destinations can have tiny positive
  attractivenesses:
  [`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
  identifies the active destinations with a small tolerance on their
  rescaled attractivenesses \\U_j\\ (defined
  [below](#reduction-to-the-unit-simplex)).
- A **run** of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  is one execution of an algorithm from a **starting point** (a vector
  of initial attractivenesses). Its final attractivenesses,
  characterised by their active destinations, form the **configuration**
  reached by the run: several runs can reach the same configuration (see
  [`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)).
  With several starting points,
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
  returns the **selected run**, the one with the largest potential.
- In a non-bipartite model, a **terminal** is a locally dominant
  location, which receives at least as much flow as the location to
  which it sends its largest flow, in the nodal structure of Nystuen and
  Dacey (see
  [`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)
  for this definition and its variants).

## The Potential Function

In 2025, Osawa, Akamatsu and Kogure introduced a new interpretation of
the HW model. It can be seen as a large-population potential game. This
concept, which comes from game theory, allows us to see the HW model as
a single maximisation problem characterised by a potential function
defined as:

\\
f(\mathbf{Z},\alpha,\beta)=A(\mathbf{Z},\alpha,\beta)-\sum\_{j=1}^p\kappa_jZ_j
\\ \\ A(\mathbf{Z},\alpha,\beta)=\frac{1}{\alpha}\sum\_{i=1}^nX_i\log
S_i=\frac{1}{\alpha}\sum\_{i=1}^n X_i \log\\\left(\sum\_{j=1}^p
Z_j^{\alpha}\\\exp(-\beta c\_{ij})\right) \\

The authors look for vectors \\\mathbf{Z}\\ that maximise \\f\\ subject
to the constraint \\\sum_j \kappa_j Z_j = X\_{\rm tot}\\ and the
non-negativity constraint \\Z_j \geq 0\\ for all \\j\\. By the
stochastic-stability result of Sandholm (2010, §12.2), the global
maximiser(s) of \\f\\ correspond to the most likely spatial patterns
when small random perturbations can occur.

The potential of a model computed by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) is
given by
[`sim_potential()`](https://fabrice-rossi.github.io/blvim/reference/sim_potential.md).
When
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) is
run from several starting points, it keeps the solution with the largest
potential.

### Gradient of the Potential Function

We now show why the potential is linked to the Harris–Wilson equilibria.
Differentiating \\A\\ with respect to \\Z_j\\ gives

\\ \frac{\partial A}{\partial Z_j} = \frac{1}{\alpha}\sum\_{i=1}^n X_i
\cdot \frac{\alpha Z_j^{\alpha-1}\\w\_{ij}}{S_i} = \sum\_{i=1}^n
X_i\\\frac{Z_j^{\alpha-1}\\w\_{ij}}{S_i}. \\

Recognising that \\Z_j^{\alpha-1} w\_{ij} / S_i = P\_{ij} / Z_j\\, this
becomes

\\ \frac{\partial A}{\partial Z_j} = \frac{1}{Z_j}\sum\_{i=1}^n X_i
P\_{ij} = \frac{D_j}{Z_j} \\ Adding the derivative of the linear term
\\-\kappa_j Z_j\\, we obtain

\\ \frac{\partial f}{\partial Z_j}(\mathbf{Z},\alpha,\beta) =
\frac{D_j - \kappa_j Z_j}{Z_j} =
\frac{G_j(\mathbf{Z},\alpha,\beta)}{Z_j} \\ In other words, \\\nabla f =
{\rm diag}(\mathbf{Z})^{-1}G\\: the residual map is the gradient of the
potential up to a positive rescaling of each coordinate.

Let us first consider the simple case of interior points (\\Z_j \> 0\\
for all \\j\\). There, \\\nabla f\\ vanishes if and only if
\\G(\mathbf{Z}) = \mathbf{0}\\: the critical points of \\f\\ in the
interior are exactly the Harris–Wilson equilibria with no inactive
destination. The constraint \\\sum_j \kappa_j Z_j = X\_{\rm tot}\\ plays
no role in this simple case, as every equilibrium satisfies it
automatically.

This is not the whole picture, as the potential is maximised on a
constraint set whose boundary contains configurations in which some
destinations have vanished (\\Z_j = 0\\). At such points, \\\partial
f/\partial Z_j = G_j/Z_j\\ is not defined and the vanishing of the
gradient is not the right optimality condition. The general case is
handled by the Karush–Kuhn–Tucker (KKT) conditions of the constrained
problem, which we analyse now. They lead to the same conclusion: for
\\\alpha \> 1\\, the KKT points are exactly the Harris–Wilson
equilibria, with or without inactive destinations. In particular, every
local maximum of \\f\\, interior or on the boundary, is an equilibrium.
Conversely, an equilibrium is a critical point of the potential, but not
necessarily a maximum: telling maxima apart from other equilibria is a
second-order question, addressed in the section on [local maxima and
stability](#local-maxima-and-stability).

### KKT Conditions and Equilibrium Structure

The Lagrangian of the constrained maximisation problem (\\\max f\\
subject to \\\sum_j \kappa_j Z_j = X\_{\rm tot}\\, \\Z_j \geq 0\\) is

\\ \mathcal{L}(\mathbf{Z},\mu,\pmb{\lambda}) =
-f(\mathbf{Z},\alpha,\beta) - \sum\_{j=1}^p \lambda_j Z_j +
\mu\\\left(X\_{\rm tot} - \sum\_{j=1}^p \kappa_j Z_j\right). \\

The first-order KKT conditions are, for each \\j\\:

\\ \frac{\partial \mathcal{L}}{\partial Z_j} = -\sum\_{i=1}^n
X_i\\\frac{Z_j^{\alpha-1}\\w\_{ij}}{S_i} + \kappa_j - \lambda_j -
\mu\kappa_j = 0, \qquad \lambda_j \geq 0, \quad \lambda_j Z_j = 0. \\
Note that we use here the expression of the derivative of \\A\\ obtained
above, before the simplification into \\D_j/Z_j\\: it remains defined
when \\Z_j = 0\\ (for \\\alpha \> 1\\), in which case the sum vanishes.

**KKT points are equilibria.** Multiplying the condition by \\Z_j\\
gives \\-D_j + (1-\mu)\kappa_j Z_j - \lambda_j Z_j = 0\\. Using
complementary slackness (\\\lambda_j Z_j = 0\\), summing over \\j\\ and
using \\\sum_j D_j = X\_{\rm tot} = \sum_j \kappa_j Z_j\\, one finds
\\\mu = 0\\. Then, for each \\j\\, \\\kappa_j Z_j = D_j\\, i.e. \\G_j =
0\\: this holds for active destinations (\\Z_j \> 0\\) as well as for
inactive ones, for which both sides vanish.

**Equilibria are KKT points.** Conversely, let \\\mathbf{Z}^\*\\ be a
Harris–Wilson equilibrium and set \\\mu^\* = 0\\.

- If \\Z^\*\_j \> 0\\, then \\\sum_i X_i Z_j^{\*\alpha-1} w\_{ij}/S_i =
  D_j/Z^\*\_j = \kappa_j\\ and \\\lambda^\*\_j = 0\\ cancels the partial
  derivative while satisfying \\\lambda^\*\_j Z^\*\_j = 0\\.
- If \\Z^\*\_j = 0\\, the partial derivative reduces to \\\kappa_j -
  \lambda_j\\: setting \\\lambda^\*\_j = \kappa_j \> 0\\ cancels it, and
  obviously \\\lambda^\*\_j Z^\*\_j = 0\\.

Hence, for \\\alpha\>1\\, the KKT points of the constrained problem are
exactly the Harris–Wilson equilibria (possibly with inactive
destinations). As the constraints are linear, the KKT conditions are
necessary conditions for a local maximum: every local maximum of the
potential is thus an equilibrium, whether it lies in the interior of the
constraint set or on its boundary. Inactive destinations are therefore a
normal feature of the solutions: a local maximum of the potential can
lie on a face of the constraint set, where some destinations have
vanished.

For \\\alpha\leq 1\\, the partial derivative of \\A\\ does not vanish
when \\Z_j\to0\\ (it tends to a positive value for \\\alpha=1\\ and to
\\+\infty\\ for \\\alpha\<1\\), and an equilibrium with inactive
destinations is in general not a KKT point. Local maxima remain
equilibria, though. For \\\alpha=1\\, \\f\\ is still continuously
differentiable and the first part of the argument applies unchanged. For
\\\alpha\<1\\, moving a small amount \\\varepsilon\\ of attractiveness
to an inactive destination increases \\A\\ by a term of order
\\\varepsilon^\alpha \gg \varepsilon\\, so a local maximum has no
inactive destination and is an interior equilibrium.

## Reduction to the Unit Simplex

The gradient algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md) do
not work directly with \\\mathbf{Z}\\. They use the rescaled
attractivenesses

\\ U_j=\frac{\kappa_j Z_j}{X\_{\rm tot}},\qquad Z_j=\frac{X\_{\rm
tot}}{\kappa_j}U_j, \\ which map the weighted simplex
\\\\\mathbf{Z}\geq0 : \sum_j \kappa_j Z_j = X\_{\rm tot}\\\\ to the unit
simplex \\\Delta=\\\mathbf{U}\geq0 : \sum_j U_j = 1\\\\. Substituting
\\Z_j=X\_{\rm tot}U_j/\kappa_j\\ in \\f\\ and using
\\\sum_j\kappa_jZ_j=X\_{\rm tot}\\ gives, for every
\\\mathbf{U}\in\Delta\\,

\\ f(\mathbf{Z},\alpha,\beta)=\Phi(\mathbf{U})+X\_{\rm tot}\log X\_{\rm
tot}-X\_{\rm tot}, \qquad \Phi(\mathbf{U})=\frac{1}{\alpha}\sum\_{i=1}^n
X_i \log\left(\sum\_{j=1}^p \left(\frac{U_j}{\kappa_j}\right)^\alpha
w\_{ij}\right). \\ The constant does not depend on \\\mathbf{U}\\:
maximising \\f\\ on the weighted simplex is equivalent to maximising
\\\Phi\\ on \\\Delta\\. The shares \\P\_{ij}\\, and therefore the flows,
are unchanged by the change of variables, and the partial derivatives of
\\\Phi\\ at interior points are

\\ g_j(\mathbf{U})=\frac{\partial \Phi}{\partial U_j}=\frac{D_j}{U_j}.
\\ For \\\alpha\>1\\, \\D_j\\ is of order \\U_j^{\alpha}\\ when
\\U_j\to0\\, so \\g_j\\ extends continuously by \\g_j=0\\ to the faces
of the simplex.

On the unit simplex, the KKT conditions take a simple form. A point
\\\mathbf{U}\in\Delta\\ is a KKT point if there is a \\\mu\\ such that
\\g_j=\mu\\ for the active destinations (\\U_j\>0\\) and \\g_j\leq\mu\\
for the inactive ones. As \\U_jg_j=D_j\\, we have

\\ \sum\_{j=1}^p U_j g_j(\mathbf{U}) = \sum\_{j=1}^p D_j = X\_{\rm tot}
\\ for every \\\mathbf{U}\in\Delta\\, so the multiplier is always
\\\mu=X\_{\rm tot}\\, and the condition \\g_j=X\_{\rm tot}\\ is exactly
\\D_j=\kappa_jZ_j\\. For \\\alpha\>1\\, inactive destinations have
\\g_j=0\<X\_{\rm tot}\\, with a large margin.

## Projected Gradient Ascent

### The Iteration

Projected gradient ascent alternates a gradient step, which may leave
the simplex, and a projection back onto it. Starting from
\\\mathbf{U}^0\in\Delta\\ (the projection of the initial
attractivenesses), the iteration is

\\ \mathbf{U}^{t+1}=\Pi\_\Delta\left(\mathbf{U}^t+\frac{\rho_t}{X\_{\rm
tot}}\left(\mathbf{g}(\mathbf{U}^t)-X\_{\rm
tot}\mathbf{1}\right)\right), \\ where \\\rho_t\>0\\ is a step size
chosen by a line search and \\\Pi\_\Delta\\ is the Euclidean projection
onto \\\Delta\\. The ascent follows the gradient of the potential per
unit of production, \\\Phi/X\_{\rm tot}\\: as the \\g_j\\ are
proportional to \\X\_{\rm tot}\\, the path in \\\mathbf{U}\\, and
therefore the local maximum reached for \\\alpha\>1\\, does not depend
on the scale of the productions, which leaves the model unchanged. The
shift of the gradient by \\X\_{\rm
tot}\mathbf{1}=(\mathbf{g}^T\mathbf{U}^t)\mathbf{1}\\ does not change
the projected point, because
\\\Pi\_\Delta(\mathbf{y}+c\mathbf{1})=\Pi\_\Delta(\mathbf{y})\\ for all
\\c\\, but it keeps the trial points close to the simplex. The shifted
gradient \\g_j/X\_{\rm tot}-1=D_j/(\kappa_jZ_j)-1\\ is positive for
destinations that receive more flow than their attractiveness supports
(\\D_j\>\kappa_jZ_j\\), and negative for the others.

The projection is given by

\\ \Pi\_\Delta(\mathbf{y})\_j=\max(y_j-\tau,0), \\ where the threshold
\\\tau\\ is the unique solution of \\\sum_j\max(y_j-\tau,0)=1\\. This
piecewise linear equation is solved exactly by a Newton type method in a
few iterations (see Condat, 2016, for a review of projection
algorithms).

### Line Search

The step size is chosen by backtracking. A trial step \\\rho\\ is
accepted when the Armijo sufficient increase condition

\\ \Phi(\mathbf{U}(\rho))-\Phi(\mathbf{U}^t)\geq
c\\\mathbf{g}(\mathbf{U}^t)^T\left(\mathbf{U}(\rho)-\mathbf{U}^t\right)
\\ holds, where \\\mathbf{U}(\rho)\\ is the projected trial point and
\\c\\ is a small constant. Otherwise, \\\rho\\ is multiplied by a shrink
factor and the test is repeated, at most a given number of times. The
right hand side is positive for every \\\rho\>0\\ unless
\\\mathbf{U}^t\\ is a KKT point, which guarantees that the line search
succeeds for small enough steps. To avoid a long line search at each
iteration, the first trial step of iteration \\t+1\\ is \\\rho_t\\ when
the line search of iteration \\t\\ needed reductions, and
\\\min(\rho\_{\rm init}, 1.25\\\rho_t)\\ otherwise.

The parameters of the line search are set with
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md):
`rho_init` is \\\rho\_{\rm init}\\, `shrink` is the shrink factor,
`sufficient_increase` is \\c\\ and `ls_iter_max` is the maximal number
of reductions. As the step applies to the \\U_j\\, which sum to one,
along the gradient per unit of production, `rho_init` does not depend on
the scale of the productions or of the attractivenesses.

### Stopping Criterion

The algorithms stop when the duality gap

\\
\gamma(\mathbf{U})=\max\_{j}g_j(\mathbf{U})-\mathbf{g}(\mathbf{U})^T\mathbf{U}
=\max\_{\mathbf{V}\in\Delta}\mathbf{g}(\mathbf{U})^T(\mathbf{V}-\mathbf{U})
\\ is small. It is nonnegative and vanishes exactly at KKT points: as
\\\mathbf{g}^T\mathbf{U}\\ is a weighted mean of the \\g_j\\ of the
active destinations, \\\gamma=0\\ means that they are all equal to their
maximum. As \\\mathbf{g}^T\mathbf{U}=X\_{\rm tot}\\, the gap has a
direct interpretation:

\\ \frac{\gamma(\mathbf{U})}{X\_{\rm
tot}}=\max_j\frac{D_j}{\kappa_jZ_j}-1 \\ is the largest relative excess
of the flow received by a destination over its attractiveness. Were
\\\Phi\\ concave, \\\gamma\\ would bound the distance to the maximal
potential (this is the Frank–Wolfe gap). The potential is not concave in
general, and \\\gamma\\ is only a measure of stationarity. It is concave
for \\\alpha\leq1\\ (see below): for \\\alpha=1\\, \\\gamma\\ is a
certificate of global optimality.

The ascent stops when \\\gamma\leq\delta\\\max(X\_{\rm
tot},\max_j\|g_j\|)\\, where \\\delta\\ is the `precision` argument of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md):
the test is relative, as \\\gamma\\ and the right hand side are
proportional to \\X\_{\rm tot}\\; near an equilibrium, the largest
relative excess must be smaller than about \\\delta\\. It also stops
after `iter_max` iterations, when the steps become negligible (status
`"stalled"`), and when the line search fails. The status and the final
gap are reported by
[`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md).

The same criterion is used by the Boltzmann–Lotka–Volterra algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
(see the [relation with these
algorithms](#relation-with-the-boltzmannlotkavolterra-updates) below).

### Vanishing Destinations

The projection sets coordinates exactly to zero: destinations can vanish
in a finite number of iterations, as opposed to the
Boltzmann–Lotka–Volterra updates, in which an attractiveness only tends
to zero. For \\\alpha\>1\\, a vanished destination has \\g_j-X\_{\rm
tot}=-X\_{\rm tot}\\, a strongly negative component of the ascent
direction, so it normally stays at zero in the next iterations. Under
strict complementarity, which holds here as the margin \\X\_{\rm
tot}-g_j\\ of inactive destinations is positive, projected gradient
methods identify the set of active destinations of the limit point in a
finite number of iterations (Calamai and Moré, 1987; Burke and Moré,
1988). The number of active destinations at each iteration is recorded
in the history of the algorithm (see below).

For \\\alpha\leq1\\, the faces of the simplex are not traps: \\g_j\\
does not vanish when \\U_j\to0\\, and a vanished destination can be
reactivated. For \\\alpha\<1\\, \\g_j\\ is even infinite on the faces,
where the projection puts the iterates: the projected ascent is not used
in this case (see the [Newton method](#newton-method-for-alpha1) below).

## Geometry of the Ascent

### Diagonal Metrics

The direction \\\mathbf{g}-X\_{\rm tot}\mathbf{1}\\ is the (shifted)
gradient for the Euclidean geometry of the \\U_j\\. More generally, for
a positive vector \\\mathbf{d}\\, the gradient of \\\Phi\\ for the inner
product \\\langle\mathbf{u},\mathbf{v}\rangle\_{\mathbf{d}}=\sum_j
u_jv_j/d_j\\ is \\\mathbf{d}\odot\mathbf{g}\\, and the projection onto
\\\Delta\\ for the associated norm is

\\ \Pi^{\mathbf{d}}\_\Delta(\mathbf{y})\_j=\max(y_j-\tau d_j,0),
\qquad\textstyle\sum_j\max(y_j-\tau d_j,0)=1. \\ The projected ascent
with this metric uses the direction \\\mathbf{d}\odot(\mathbf{g}-X\_{\rm
tot}\mathbf{1})/X\_{\rm tot}\\ and the projection
\\\Pi^{\mathbf{d}}\_\Delta\\. The metric is rescaled so that the \\d_j\\
have a unit mean, which keeps the meaning of `rho_init`.

The two gradient algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
differ only by their metric:

- the projected ascent of the default `"automatic"` algorithm (reported
  as `"gradient"` by
  [`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md))
  uses the Euclidean geometry of the \\U_j\\, \\d_j=1\\;
- `"gradient_z"` uses the Euclidean geometry of the attractivenesses
  \\Z_j\\. As \\Z_j=X\_{\rm tot}U_j/\kappa_j\\, the squared Euclidean
  norm of a variation of \\\mathbf{Z}\\ is \\X\_{\rm tot}^2\sum_j
  (\Delta U_j)^2/\kappa_j^2\\, which corresponds to
  \\d_j\propto\kappa_j^2\\.

When all the \\\kappa_j\\ are equal, the two algorithms are identical.
An additional diagonal preconditioner can be specified with the
`preconditioner` parameter of
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md):
it multiplies \\\mathbf{d}\\ component-wise.

The metric changes neither the KKT points nor the duality gap, which
does not depend on \\\mathbf{d}\\. But it changes the path followed by
the algorithm, and as the potential is not concave in general, it can
change the local maximum reached from a given starting point. It also
changes the speed of convergence, as illustrated below.

### Relation with the Boltzmann–Lotka–Volterra Updates

Using \\D_j-\kappa_jZ_j=Z_j\\\partial f/\partial Z_j\\, the two update
rules of
[`vignette("theory")`](https://fabrice-rossi.github.io/blvim/articles/theory.md)
can be written

\\ Z_j^{t+1}=Z_j^t+\epsilon\\\frac{Z_j^t}{\kappa_j}\\\frac{\partial
f}{\partial Z_j}(\mathbf{Z}^t) \quad\text{("linear")}, \qquad
Z_j^{t+1}=Z_j^t+\epsilon\\\frac{(Z_j^t)^2}{\kappa_j}\\\frac{\partial
f}{\partial Z_j}(\mathbf{Z}^t) \quad\text{("quadratic")}. \\ They are
therefore gradient steps on the potential with a fixed step \\\epsilon\\
and a state dependent diagonal metric, without projection and without
line search. In particular, they are not guaranteed to increase the
potential at each step. The linear update can be written
\\Z_j^{t+1}=(1-\epsilon)Z_j^t+\epsilon D_j(\mathbf{Z}^t)/\kappa_j\\ and,
as \\\sum_j D_j=X\_{\rm tot}\\, it gives
\\\sum_j\kappa_jZ_j^{t+1}=(1-\epsilon)\sum_j\kappa_jZ_j^t+\epsilon
X\_{\rm tot}\\: an admissible starting point (non-negative and
satisfying \\\sum_j\kappa_jZ_j=X\_{\rm tot}\\) remains admissible for
\\\epsilon\leq1\\, and the iterates stay on the weighted simplex. This
does not hold for the quadratic update, whose iterates are on the
weighted simplex only at equilibrium. Finally, as the metric is
proportional to \\Z_j\\ (or to \\Z_j^2\\), a vanishing destination slows
down as it approaches zero. Because of the different metrics, the
algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
can converge to different equilibria from the same starting point.

The Boltzmann–Lotka–Volterra algorithms use the stopping criterion of
the projected ascent. As their iterates are not necessarily on the unit
simplex, the duality gap is evaluated at
\\U_j=\kappa_jZ_j/\sum_k\kappa_kZ_k\\: the flows, hence the \\D_j\\, do
not change when all the attractivenesses are multiplied by the same
factor, and \\\gamma(\mathbf{U})=0\\ characterises the equilibria up to
this normalisation. For the quadratic update, the relative residual of
the constraint, \\\|\sum_j\kappa_jZ_j-X\_{\rm tot}\|/X\_{\rm tot}\\,
must also be smaller than \\\delta\\. The criterion does not depend on
\\\epsilon\\ and has the same meaning for all the algorithms.

These updates converge linearly at best: near a strict local maximum,
the error is multiplied at each iteration by the spectral radius of
\\I+\epsilon\\{\rm diag}(\mathbf{Z}^\*/\pmb{\kappa})H\\, where \\H\\ is
the Hessian of the potential (see
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)),
which is close to one for a small \\\epsilon\\ or close to a
bifurcation. Worse, a vanishing destination decreases geometrically with
the linear update, but only as \\1/(\epsilon t)\\ with the quadratic
one, as \\Z_j^{t+1}\approx Z_j^t-\epsilon (Z_j^t)^2\\. A small step
\\\mathbf{Z}^{t+1}-\mathbf{Z}^t\\ is therefore not a sign of
convergence.
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
estimates the convergence rate of the criterion over windows of 100
iterations, reports it in
[`sim_diagnostic()`](https://fabrice-rossi.github.io/blvim/reference/sim_diagnostic.md)
and stops the iterations with the status `"slow convergence"` when this
rate shows that the precision cannot be reached within `iter_max`
iterations.

## Newton Method for \\\alpha\<1\\

For \\\alpha\leq1\\, the functions \\U_j\mapsto(U_j/\kappa_j)^\alpha
w\_{ij}\\ are concave, and so is \\\Phi\\, as a positive combination of
logarithms of sums of concave functions. For \\\alpha\<1\\, \\\Phi\\ is
strictly concave (Osawa, Akamatsu and Kogure, 2025): it has a unique
maximum, in the interior of the simplex (see above), which is reached
from any starting point. The projected ascent is not suited to this
case: \\g_j\\ is infinite on the faces of the simplex, and the maximum
can have astronomically small coordinates (below \\10^{-50}\\ for
\\\alpha=0.99\\ in some configurations).

The default `"automatic"` algorithm uses instead, for \\\alpha\<1\\, a
Newton method on the equilibrium equations written with the logarithms
\\v_j=\log U_j\\, which represent such small values accurately:

\\ F_j(\mathbf{v})=\log\frac{X\_{\rm tot}U_j}{D_j}=0, \qquad
U_j=\frac{e^{v_j}}{\sum_k e^{v_k}}. \\ All the computations are done in
logarithms. The Jacobian matrix of \\\mathbf{F}\\ is

\\ J_F=(1-\alpha)I+\alpha Q, \qquad
Q\_{jk}=\sum\_{i=1}^n\frac{X_iP\_{ij}}{D_j}P\_{ik}. \\ \\Q\\ is row
stochastic and similar to the symmetric positive semidefinite matrix of
entries \\\sum_iX_iP\_{ij}P\_{ik}/\sqrt{D_jD_k}\\, whose eigenvalues are
between 0 and 1. The eigenvalues of \\J_F\\ are therefore between
\\1-\alpha\\ and 1: \\J_F\\ is invertible, and the Newton direction
\\\Delta\mathbf{v}=-J_F^{-1}\mathbf{F}\\ is a descent direction for
\\\\\mathbf{F}\\^2\\. The step along \\\Delta\mathbf{v}\\ is chosen by
backtracking, with a sufficient decrease condition on
\\\\\mathbf{F}\\\\. When the line search fails, the algorithm takes the
fixed-point step \\U_j\leftarrow D_j/X\_{\rm tot}\\, the linear update
with \\\epsilon=1\\. This step is a minorisation–maximisation step: by
Jensen’s inequality, \\\log\sum_j(U_j/\kappa_j)^\alpha w\_{ij}\geq
\sum_jP\_{ij}\log\left((U_j/\kappa_j)^\alpha w\_{ij}/P\_{ij}\right)\\,
with equality at the current point, and the fixed-point step maximises
the resulting lower bound of \\\Phi\\, so that it never decreases the
potential.

The method stops with the duality gap criterion of the other algorithms,
computed in logarithms. It converges in a few iterations, more when
\\\alpha\\ is very close to one, for which \\J_F\\ is close to singular.
For \\\alpha=1\\, \\J_F=Q\\ can indeed be singular: the potential is
concave, but its maximum is not unique in general (for instance in
bipartite models with more destinations than origins), and it can lie on
a face of the simplex. The `"automatic"` algorithm therefore uses
another method for \\\alpha=1\\ (see the next section).

The Boltzmann–Lotka–Volterra updates can be used for \\\alpha\<1\\,
unless \\\alpha\\ is close to one. Near the maximum, the linear update
multiplies the error at each iteration by about \\1+\epsilon m\\, where
\\m\\ is the stability margin of the maximum (see
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)).
At the maximum, the linearised dynamics is similar to \\-J_F\\, so that,
when all the destinations are active, \\m=\alpha-1-\alpha s\\, where
\\s\geq0\\ is the smallest eigenvalue of \\Q\\. The factor is therefore
at most \\1-\epsilon(1-\alpha)\\, and the linear update needs up to
about \\\log\delta/\log(1-\epsilon(1-\alpha))\\ iterations, more than
100,000 for \\\alpha=0.99\\ with the default values of \\\epsilon\\ and
\\\delta\\. This upper estimate is close to the actual number of
iterations when \\Q\\ is close to singular: when the rows of \\P\\ are
similar, i.e. for a long range of interaction compared to the distances
between the destinations, or when two of its columns are almost
proportional, i.e. for two destinations close to each other. With a
short range of interaction, \\s\\ can be close to one and the
convergence much faster. The quadratic update multiplies the corrections
by the attractivenesses: its speed depends on their scale, and it is
much slower when some of them are small, as is common for \\\alpha\\
close to one. The convergence of both updates can be arbitrarily slow
for \\\alpha=1\\. The linear update is also slow for \\\alpha\\ slightly
above one, where the destinations that vanish at the equilibrium first
decay very slowly. For \\\|1-\alpha\|\<0.1\\,
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
warns when the estimated number of iterations is larger than `iter_max`
(with \\\|1-\alpha\|\\ instead of \\1-\alpha\\ for the linear update
above one, a rough heuristic rather than a bound, and always for
\\\alpha=1\\). Moreover, with both updates, a destination with a zero
attractiveness keeps it: started on a face of the simplex, the updates
cannot reach the maximum, and they stop with the status
`"stuck on a face"`.

## Sequential Quadratic Programming for \\\alpha=1\\

For \\\alpha=1\\, with \\W\_{ij}=w\_{ij}/\kappa_j\\, the potential
becomes

\\ \Phi(\mathbf{U})=\sum\_{i=1}^nX_i\log A_i(\mathbf{U}), \qquad
A_i(\mathbf{U})=\sum\_{j=1}^pW\_{ij}U_j, \\ the log-likelihood of the
proportions \\U_j\\ of a mixture with known components, the columns of
\\W\\, for weighted observations, the origins. This problem has a long
history in statistics, as well as in information theory, where the
maximisation of the potential in the flows is a rate–distortion problem.
Its EM algorithm is the fixed-point step \\U_j\leftarrow D_j/X\_{\rm
tot}=U_jg_j/X\_{\rm tot}\\, i.e. the linear update with \\\epsilon=1\\.
The maximum is often on a face of the simplex, which makes the
convergence of the EM algorithm sublinear, and it is often
ill-conditioned: the columns of \\W\\ of nearby destinations are almost
proportional, so that the Hessian matrix of \\\Phi\\,

\\ -H=-\sum\_{i=1}^n\frac{X_i}{A_i^2}W\_{i\cdot}^TW\_{i\cdot}, \\ is
close to singular, and some inactive destinations are close to their
activation, with \\g_j\\ slightly below \\X\_{\rm tot}\\. Both features
slow down the projected gradient ascent as well.

The constraint \\\sum_jU_j=1\\ can be removed: the function
\\\Phi(\mathbf{U})-X\_{\rm tot}\sum_jU_j\\, which is equal to \\\Phi\\
on the simplex, is concave on \\\\\mathbf{U}\geq0\\\\, and its maximum
along a ray \\\\c\mathbf{U}, c\>0\\\\ is at \\c=1/\sum_jU_j\\, so that
its maximum over \\\\\mathbf{U}\geq0\\\\ is on the simplex. The default
`"automatic"` algorithm maximises it with a sequential quadratic
programming method, as in Kim et al. (2020). At each iteration, it
maximises the quadratic approximation of the function at the current
point subject to \\\mathbf{U}\geq0\\, a bound constrained quadratic
problem solved with an active set method, which adds or removes one
destination at a time from the set of zero coordinates. It then performs
a backtracking line search on the segment between the current point and
the solution of the quadratic problem, which lies in
\\\\\mathbf{U}\geq0\\\\, and rescales the new point onto the simplex,
which can only increase the function. When the line search fails, the
algorithm takes the fixed-point step instead. The quadratic subproblems
use the second derivatives: unlike the gradient ascent, the method is
not slowed down by the ill-conditioning of the maximum, and it
identifies its active destinations in a few iterations, including those
whose starting attractiveness is zero. Each iteration needs
\\O(np^2+p^3)\\ operations, which is affordable up to a few thousand
destinations.

The algorithm stops with the duality gap criterion of the other
algorithms. As the potential is concave, the gap bounds the distance to
the maximum potential: the result is a certified global maximum. The gap
bounds the potential, not the attractivenesses: when the potential is
almost flat between the maximum and a point where a destination that
vanishes at the maximum keeps a small attractiveness, this point can
reach the precision. For instance, with the 121 cities of
`french_cities_distances`, unit productions, \\\alpha=1\\ and a range of
780 km (\\\beta=1/780\\), the point reached after 4 iterations from
equal attractivenesses keeps about 1% of the attractiveness on a second
city, with a gap within the default precision, while the maximum has a
single city. Close to the maximum, the quadratic subproblem identifies
its active destinations: the algorithm stops only when the solution of
the next subproblem keeps the active destinations of the current point
(see
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)),
and takes its step otherwise, which costs one more iteration here. As
the maximum potential does not depend on the starting point,
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
uses a single starting point, as for \\\alpha\<1\\.

## Local Maxima and Stability

The first-order conditions do not tell maxima apart from other
equilibria. This second-order question is addressed in
[`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md),
which shows that the strict local maxima of the potential are exactly
the equilibria that are stable for the Boltzmann–Lotka–Volterra
dynamics, and analyses how fast they attract the perturbed
configurations and how they move when \\\alpha\\ and \\\beta\\ change
(see
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
and
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)).
The maxima computed by the gradient algorithms are thus the stable
configurations of the dynamic model.

## In Practice

``` r

library(blvim)
## we use ggplot2 for graphical representations
library(ggplot2)
## the minimal theme of ggplot2 for all the figures
theme_set(theme_minimal())
```

We use the first 15 French cities of the `french_cities` data set in a
non-bipartite setting, with unit productions.

``` r

distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
attractiveness <- rep(1, 15)
```

### Comparing the Algorithms

We run the four algorithms of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
from the same starting point.

``` r

algorithms <- c("automatic", "gradient_z", "linear", "quadratic")
compare_algorithms <- function(kappa = 1) {
  models <- lapply(algorithms, function(algorithm) {
    blvim(distances, production, 1.5, 1 / 50, attractiveness,
      kappa = kappa, bipartite = FALSE, algorithm = algorithm
    )
  })
  data.frame(
    algorithm = algorithms,
    potential = sapply(models, sim_potential),
    iterations = sapply(models, sim_iterations),
    status = sapply(models, function(model) sim_diagnostic(model)$cd$status),
    active = sapply(models, function(model) sum(sim_active(model))),
    diversity = sapply(models, diversity)
  )
}
compare_algorithms()
#>    algorithm potential iterations           status active diversity
#> 1  automatic -13.42567         40        converged     13  12.41430
#> 2 gradient_z -13.42567         40        converged     13  12.41430
#> 3     linear -13.42568       7595        converged     13  12.41430
#> 4  quadratic -13.43387      33701 slow convergence     15  12.42027
```

The `active` column gives the number of active destinations, as
identified by
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md)
(see the [notations](#notations)): a destination is active when its
rescaled attractiveness \\U_j\\ is larger than a small tolerance
(\\10^{-5}\\ by default). As all the \\\kappa_j\\ are equal, the two
gradient algorithms are identical. They converge in a few dozen
iterations to a configuration where two destinations have vanished, with
exact zeros. The Boltzmann–Lotka–Volterra updates need many more
iterations: the attractivenesses of the vanishing destinations only tend
to zero. The linear update reaches the same equilibrium, with the same
active destinations: its two vanishing attractivenesses are small but
positive, far below the tolerance (counting the positive
attractivenesses would give all the destinations). The quadratic update
is stopped for slow convergence, far from the requested precision: its
two vanishing destinations are still above the tolerance, and thus
active.

With conversion factors that vary between destinations, the geometry of
the gradient steps matters.

``` r

compare_algorithms(kappa = seq(0.5, 2, length.out = 15))
#>    algorithm potential iterations           status active diversity
#> 1  automatic -12.63416         24        converged      7  6.196056
#> 2 gradient_z -11.31982        126        converged      8  6.789843
#> 3     linear -11.31983       3741        converged      8  6.789844
#> 4  quadratic -11.36752      29401 slow convergence     15  6.810038
```

From the same starting point, the two gradient algorithms reach
different local maxima: the metric changes the path of the ascent, and
thus the maximum it reaches. The `"automatic"` algorithm, whose metric
does not depend on the \\\kappa_j\\, converges much faster than the
`"gradient_z"` algorithm in this example, but to a lower maximum than
the one reached by the `"gradient_z"` algorithm and by the linear
update. This depends on the problem and should not be taken as a general
rule.

### Monitoring the Ascent

With `history = TRUE` in
[`blvim_gradient_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_gradient_control.md),
the algorithms record their iterations, which can be retrieved with
[`sim_history()`](https://fabrice-rossi.github.io/blvim/reference/sim_history.md).

``` r

model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
  bipartite = FALSE,
  control = blvim_gradient_control(history = TRUE)
)
summary(sim_history(model))
#> 
#> ── Iteration history of a blvim run ──
#> 
#> • 40 iterations, potential from -13.88252 to -13.42567.
#> • Final duality gap: 1.377e-06.
#> • Convergence rate of the duality gap: 0.4739 per iteration.
#> • Line search: 12 step reductions, smallest accepted step 0.07276.
#> • Active destinations: from 15 to 13, 2 face changes, the last one at iteration
#> 25.
#> • The final configuration is on a face of the simplex.
```

The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method shows the evolution of the duality gap, of the distance to the
final potential, of the step size and of the number of active
destinations.

``` r

autoplot(sim_history(model))
```

![Four panels showing, as functions of the iteration, the duality gap,
the distance to the final potential, the step size and the number of
active destinations of the gradient
ascent.](potential_files/figure-html/unnamed-chunk-6-1.png)

The duality gap is not monotone: it increases while two destinations are
vanishing, and then decreases quickly once the final set of active
destinations has been identified.

The Boltzmann–Lotka–Volterra algorithms record the same history. Their
diagnostic includes the estimated convergence rate of the duality gap.

``` r

linear_model <- blvim(distances, production, 1.5, 1 / 50, attractiveness,
  bipartite = FALSE, algorithm = "linear",
  control = blvim_gradient_control(history = TRUE)
)
sim_diagnostic(linear_model)
#> BLV model obtained with the "linear" algorithm.
#> ℹ The algorithm converged after 7595 iterations:
#> • Number of flow evaluations: 7595.
#> • Duality gap: 1.491646e-05.
#> • Estimated convergence rate: 0.9901937.
#> • Return status: "converged".
#> • Iteration history (7595 rows) available via `sim_history()`.
```

``` r

autoplot(sim_history(linear_model), c("gap", "n_active"))
```

![Two panels showing, as functions of the iteration, the duality gap and
the number of active destinations of the linear Boltzmann–Lotka–Volterra
update. The gap first drops, then increases slowly for about 6000
iterations, and finally decreases geometrically by four orders of
magnitude. The number of active destinations stays at 15 until about
iteration 6400, then drops to 14 and to 13 around iteration
7100.](potential_files/figure-html/unnamed-chunk-8-1.png)

During the first 6000 iterations, the gap increases slowly while two
destinations are vanishing: the attractivenesses barely change from one
iteration to the next, but the algorithm is far from an equilibrium. A
test based on the size of the steps would stop here. The gap decreases
geometrically only once the two destinations have (almost) vanished,
below the activity threshold of \\10^{-5}\\ in rescaled attractiveness.
As the estimated rate is larger than one during the slow phase, the
algorithm does not stop early for slow convergence.

### Multiple Local Maxima

As the potential is not concave, the result of the ascent depends on its
starting point.
[`blvim_initialise()`](https://fabrice-rossi.github.io/blvim/reference/blvim_initialise.md)
specifies several starting points, and
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
keeps the solution with the largest potential.
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)
summarises all the runs.

``` r

set.seed(1)
model <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 20),
  bipartite = FALSE, keep_runs = TRUE
)
summary(sim_logs(model))
#> 
#> ── Summary of 20 runs of blvim ──
#> 
#> • 20 of 20 runs converged.
#> • Status: converged (20).
#> • Iterations: median 21, range [16, 68].
#> • Evaluations: median 28, range [22, 87].
#> • Largest duality gap of the converged runs: 1.304e-05.
#> 
#> ── Final configurations 
#> 16 distinct configurations. The best one (potential -13.42567, 13 active
#> destinations) was reached by 3 of 20 runs.
#> The second best potential is -13.42744 (difference 0.001761).
#>  configuration potential        loss n_active runs share converged
#>              1  -13.4257 0.000000000       13    3  0.15         3
#>              2  -13.4274 0.000117425       13    1  0.05         1
#>              3  -13.4328 0.000476909       13    2  0.10         2
#>              4  -13.4334 0.000514774       13    1  0.05         1
#>              5  -13.6183 0.012842869       12    1  0.05         1
#> ... and 11 more.
```

In this example, the 20 starting points lead to 16 distinct final
configurations, several of them with a potential very close to the best
one.
[`sim_configurations()`](https://fabrice-rossi.github.io/blvim/reference/sim_configurations.md)
compares each of them with the best one: the potential it loses per unit
of production (`loss`, which does not depend on the scale of the
productions), the share of the attractiveness at other destinations
(`moved`) and the destinations it loses and gains.

``` r

destination_names(model) <- french_cities$name[1:15]
head(sim_configurations(model))
#>   configuration potential         loss n_active runs     moved
#> 1             1 -13.42567 0.0000000000       13    3 0.0000000
#> 2             2 -13.42744 0.0001174248       13    1 0.1488958
#> 3             3 -13.43283 0.0004769091       13    2 0.1334492
#> 4             4 -13.43340 0.0005147737       13    1 0.2819480
#> 5             5 -13.61832 0.0128428695       12    1 0.2001096
#> 6             6 -13.61889 0.0128807348       12    1 0.3486066
#>                               lost       gained
#> 1                                              
#> 2                        Marseille       Toulon
#> 3                    Saint-Étienne         Lyon
#> 4         Marseille, Saint-Étienne Lyon, Toulon
#> 5            Rennes, Saint-Étienne         Lyon
#> 6 Marseille, Rennes, Saint-Étienne Lyon, Toulon
```

The three best competitors are almost as good as the selected
configuration (a loss of the order of \\10^{-4}\\ per unit of
production, against more than \\10^{-2}\\ for the next ones), although
they move between 13% and 28% of the attractiveness: they exchange
Marseille for Toulon, Saint-Étienne for Lyon, or both.

We can extract the corresponding models to display them all at once. As
the flows are concentrated on a few destinations, the widths of the
lines are made proportional to the square root of the flows
(`flow_transform = "sqrt"`) to reveal the smaller ones. As in
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md),
the maps are drawn over the country borders of [Natural
Earth](https://www.naturalearthdata.com/) (public domain data), given by
the rnaturalearth and rnaturalearthdata packages when they are installed
(`background` argument), and show the whole of mainland France, without
Corsica where the data have no city (limits of
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html)).

``` r

has_borders <- requireNamespace("rnaturalearth", quietly = TRUE) &&
  requireNamespace("rnaturalearthdata", quietly = TRUE)
country_borders <- if (has_borders) {
  geom_sf(
    data = rnaturalearth::ne_countries(
      scale = "medium", continent = "Europe", returnclass = "sf"
    ),
    fill = "grey95", colour = "grey70", linewidth = 0.2,
    inherit.aes = FALSE
  )
}
## the limits of the maps (in degrees): mainland France, with the margins
## added by coord_sf(), leaving out Corsica, where the data have no city
france <- list(longitude = c(-5.2, 7.8), latitude = c(42.3, 51.1))
```

``` r

positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
destination_positions(model) <- positions
grid_autoplot(sim_df_runs(model, unique = TRUE), round(potential, 4),
  with_positions = TRUE, flow_transform = "sqrt", background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  theme(axis.text = element_blank(), axis.ticks = element_blank())
```

![A grid of maps of the 15 French cities, one panel per distinct final
configuration labelled by its potential, showing the flows between the
cities with line widths proportional to their square roots. The country
borders are drawn in light grey under the
maps.](potential_files/figure-html/unnamed-chunk-12-1.png)

The figure shows small variations in flows between the different
solutions. Those differences are not massive, but they show that
different but close configurations can lead to quite different
interpretations, for instance when the exchange flow between two
locations reverses. This manifests in the two best models where the flow
from Toulon to Marseille (best configuration) turns into a flow from
Marseille to Toulon (second best configuration).

Maxima this close cannot be grouped with a larger
`configuration_tolerance`: two runs reach the same final configuration
only when they have the same active destinations (see
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md)),
and the configurations of this example all differ by their active
destinations. The `top` and `max_loss` arguments of
[`sim_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)
and
[`sim_df_runs()`](https://fabrice-rossi.github.io/blvim/reference/sim_df_runs.md)
select instead the best runs, or the best configurations with
`unique = TRUE`, by their potential. Here, four configurations lose less
than \\10^{-3}\\ per unit of production relative to the best one (with
`loss_type = "relative"`, `max_loss` is instead a loss relative to the
best potential, see
[`?sim_runs`](https://fabrice-rossi.github.io/blvim/reference/sim_runs.md)).

``` r

near_optimal <- sim_df_runs(model, unique = TRUE, max_loss = 1e-3)
near_optimal[c("potential", "configuration", "n_runs", "n_active")]
#>   potential configuration n_runs n_active
#> 1 -13.42567             1      3       13
#> 2 -13.42744             2      1       13
#> 3 -13.43283             3      2       13
#> 4 -13.43340             4      1       13
active <- grid_sim_active(sim_column(near_optimal))
colnames(active) <- french_cities$name[1:15]
## Marseille, Toulon, Lyon and Saint-Étienne
active[, c(2, 12, 3, 14)]
#>      Marseille Toulon  Lyon Saint-Étienne
#> [1,]      TRUE  FALSE FALSE          TRUE
#> [2,]     FALSE   TRUE FALSE          TRUE
#> [3,]      TRUE  FALSE  TRUE         FALSE
#> [4,]     FALSE   TRUE  TRUE         FALSE
```

The four configurations have 13 active destinations and combine two
choices, Marseille or Toulon and Saint-Étienne or Lyon: the two best
ones keep Saint-Étienne, with Marseille (best configuration) or Toulon
(second best configuration), the next two keep Lyon instead.

Random starting points give no guarantee of reaching the global maximum.
With `search = "local"` (see the Local search section of
[`?blvim`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)),
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
improves the best run with the local search of the greedy search of
[`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md):
it restarts the ascent after killing an active destination, reactivating
an inactive one or swapping an active destination and an inactive one,
and accepts the moves that increase the potential. Here, none of the
moves tried from the best of the 20 runs improves it. Starting instead
from the worst final configuration of the 20 runs, the local search
reaches the best configuration in three moves, each reactivating a
destination. The search can draw some candidate moves at random, hence
the seed.

``` r

worst <- which.min(sim_logs(model)$potential)
set.seed(2)
local_model <- blvim(distances, production, 1.5, 1 / 50,
  attractiveness(sim_runs(model)[[worst]]),
  bipartite = FALSE, search = "local"
)
local_logs <- sim_logs(local_model)
local_logs[
  local_logs$move == "start" | local_logs$accepted,
  c("potential", "move", "destinations", "n_active")
]
#>    potential     move destinations n_active
#> 1  -15.67719    start         <NA>       10
#> 12 -14.10531 activate            4       11
#> 13 -13.61116 activate            1       12
#> 14 -13.42567 activate           11       13
```

The local search is tuned by
[`blvim_greedy_control()`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md),
given in the `greedy_control` argument. By default, it accepts the first
move that increases the potential. With `improvement = "best"`, it tries
all the moves of a round and accepts the best one, at the price of more
ascents. Two kinds of restarts can follow the local search, to escape
the maximum it reaches: `random_restarts` ascents from random faces of
the simplex with about as many active destinations as this maximum, and
`perturbation_restarts` ascents from the maximum after removing a few of
its active destinations and adding a few inactive ones at random (at
most `perturbation_size` of each). They are recorded in the logs with
the moves `"random"` and `"perturbation"` (the `destinations` column of
a perturbation lists the removed destinations with a minus sign and the
added ones with a plus sign).

``` r

set.seed(2)
restarted_model <- blvim(distances, production, 1.5, 1 / 50,
  attractiveness(sim_runs(model)[[worst]]),
  bipartite = FALSE, search = "local",
  greedy_control = blvim_greedy_control(
    improvement = "best", random_restarts = 10, perturbation_restarts = 10
  )
)
restarted_logs <- sim_logs(restarted_model)
table(restarted_logs$move, restarted_logs$accepted)
#>               
#>                FALSE TRUE
#>   activate        11    3
#>   kill            46    0
#>   perturbation    10    0
#>   random          10    0
#>   start            1    0
#>   swap            20    0
```

The best improvement accepts the same three reactivations as the first
improvement, but tries all the moves of each round. None of the restarts
improves the maximum, as expected since the search already reached the
best configuration of the 20 random runs. The restarts are meant for
larger models, where a maximum that no single move improves can remain
far from the global one (see
[`?blvim_greedy_control`](https://fabrice-rossi.github.io/blvim/reference/blvim_greedy_control.md)).

### Unique Maximum for \\\alpha\<1\\

For \\\alpha\<1\\,
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
uses the Newton method, which reaches the unique maximum of the
potential in a few iterations, whatever the starting point. We use here
\\\alpha=0.99\\ and a longer range of interaction.

``` r

newton_model <- blvim(distances, production, 0.99, 1 / 500, attractiveness,
  bipartite = FALSE
)
sim_diagnostic(newton_model)
#> BLV model obtained with the "newton" algorithm.
#> ℹ The algorithm converged after 15 iterations:
#> • Number of flow evaluations: 101.
#> • Duality gap: 3.610445e-10.
#> • Return status: "converged".
```

Starting for instance from a vertex of the simplex, where the first city
attracts all the production, gives the same equilibrium (up to the
precision of the algorithm).

``` r

vertex_model <- blvim(distances, production, 0.99, 1 / 500,
  c(15, rep(0, 14)),
  bipartite = FALSE
)
max(abs(attractiveness(vertex_model) / attractiveness(newton_model) - 1))
#> [1] 1.166718e-09
```

Multiple starting points are therefore useless:
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
uses only the first one and says so in a message (the same holds for
\\\alpha=1\\).

``` r

set.seed(2)
newton_runs <- blvim(distances, production, 0.99, 1 / 500,
  blvim_initialise(n = 20),
  bipartite = FALSE
)
#> For `alpha <= 1`, the maximum of the potential does not depend on the starting
#> point.
#> ℹ Only the first of the 20 starting points is used (for `alpha = 0.99`).
nrow(sim_logs(newton_runs))
#> [1] 1
```

All the attractivenesses are positive, but some of them are very small:
the destinations below the activity threshold of \\10^{-5}\\ in rescaled
attractiveness are not active according to
[`sim_active()`](https://fabrice-rossi.github.io/blvim/reference/sim_active.md),
which is also the definition used by
[`sim_logs()`](https://fabrice-rossi.github.io/blvim/reference/sim_logs.md).

``` r

signif(sort(attractiveness(newton_model)), 3)
#>    67482    59350    06088    76351    35238    33063    44109    51454 
#> 2.28e-14 6.74e-10 4.49e-08 4.19e-06 1.63e-04 1.36e-03 1.40e-03 2.48e-03 
#>    31555    83137    42218    13055    34172    69123    75056 
#> 3.51e-03 5.26e-03 2.93e-01 9.80e-01 1.78e+00 5.29e+00 6.64e+00
sum(sim_active(newton_model))
#> [1] 11
```

### Maximum for \\\alpha=1\\

For \\\alpha=1\\,
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
uses the sequential quadratic programming method. It reaches the maximum
in a few iterations, while the projected gradient ascent, used here
through `"gradient_z"` (identical to the projected ascent in
\\\mathbf{U}\\ with unit conversion factors), needs many more. The
difference grows with the number of destinations: on the 259 sites of
`khabur_mba_costs`, the gradient ascent needs thousands of iterations.

``` r

sqp_model <- blvim(distances, production, 1, 1 / 150, attractiveness,
  bipartite = FALSE
)
gradient_model <- blvim(distances, production, 1, 1 / 150, attractiveness,
  bipartite = FALSE, algorithm = "gradient_z"
)
data.frame(
  algorithm = c("automatic", "gradient_z"),
  potential = c(sim_potential(sqp_model), sim_potential(gradient_model)),
  iterations = c(sim_iterations(sqp_model), sim_iterations(gradient_model)),
  active = c(sum(sim_active(sqp_model)), sum(sim_active(gradient_model)))
)
#>    algorithm potential iterations active
#> 1  automatic -4.948724          5     14
#> 2 gradient_z -4.948724        188     14
```

## References

Burke, J. V., & Moré, J. J. (1988). “On the Identification of Active
Constraints”, SIAM Journal on Numerical Analysis, 25(5), 1197–1211.
<https://doi.org/10.1137/0725068>

Calamai, P. H., & Moré, J. J. (1987). “Projected gradient methods for
linearly constrained problems”, Mathematical Programming, 39(1), 93–116.
<https://doi.org/10.1007/BF02592073>

Condat, L. (2016). “Fast projection onto the simplex and the \\\ell_1\\
ball”, Mathematical Programming, 158(1), 575–585.
<https://doi.org/10.1007/s10107-015-0946-6>

Kim, Y., Carbonetto, P., Stephens, M., & Anitescu, M. (2020). “A Fast
Algorithm for Maximum Likelihood Estimation of Mixture Proportions Using
Sequential Quadratic Programming”, Journal of Computational and
Graphical Statistics, 29(2), 261–273.
<https://doi.org/10.1080/10618600.2019.1689985>

Osawa, M., Akamatsu, T., & Kogure, Y. (2025). “Most likely retail
agglomeration patterns: Potential maximization and stochastic stability
of spatial equilibria”. <https://arxiv.org/abs/2011.06778v2>

Sandholm, W. H. (2010). “Population Games and Evolutionary Dynamics”.
MIT Press.
