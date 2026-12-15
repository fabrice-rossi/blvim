# Stability and Sensitivity of the Equilibria

The equilibria of the Harris and Wilson model are the critical points of
the potential introduced by Osawa, Akamatsu and Kogure (2025), and
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
computes them by maximising this potential (see
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)).
This vignette characterises the equilibria once they are found: whether
they are local maxima of the potential, whether they are stable for the
Boltzmann–Lotka–Volterra dynamics, how fast they attract the perturbed
configurations, and how they move when the parameters \\\alpha\\ and
\\\beta\\ change. These analyses are implemented by
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md),
[`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md)
and
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md).

## Notations

We use the notations of
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md).
With \\w\_{ij}=\exp(-\beta c\_{ij})\\,
\\S_i=\sum\_{k=1}^pZ_k^{\alpha}w\_{ik}\\ and the shares
\\P\_{ij}=Z_j^{\alpha}w\_{ij}/S_i\\, the flow received by destination
\\j\\ is \\D_j=\sum\_{i=1}^nX_iP\_{ij}\\ and the residual map is
\\G_j=D_j-\kappa_jZ_j\\. An equilibrium is a vector
\\\mathbf{Z}^\*\geq0\\ such that \\G(\mathbf{Z}^\*)=\mathbf{0}\\. As
\\\sum_jD_j=X\_{\rm tot}\\, where \\X\_{\rm tot}=\sum_iX_i\\ is the
total production, it satisfies \\\sum_j\kappa_jZ^\*\_j=X\_{\rm tot}\\.

The potential is

\\ f(\mathbf{Z},\alpha,\beta)=\frac{1}{\alpha}\sum\_{i=1}^n X_i\log S_i
-\sum\_{j=1}^p\kappa_jZ_j, \qquad \frac{\partial f}{\partial
Z_j}=\frac{D_j-\kappa_jZ_j}{Z_j}=\frac{G_j}{Z_j}, \\ where we denote
\\A\\ its first term. The equilibria are the critical points of \\f\\ on
the weighted simplex \\\\\mathbf{Z}\geq0 : \sum_j\kappa_jZ_j=X\_{\rm
tot}\\\\. On the unit simplex, in the rescaled attractivenesses
\\U_j=\kappa_jZ_j/X\_{\rm tot}\\, the potential becomes
\\\Phi(\mathbf{U})\\, up to a constant, with partial derivatives
\\g_j=\partial\Phi/\partial U_j=D_j/U_j\\. The KKT conditions of the
maximisation of \\\Phi\\ on the unit simplex read \\g_j=X\_{\rm tot}\\
for the active destinations (\\U_j\>0\\) and \\g_j\leq X\_{\rm tot}\\
for the inactive ones. For \\\alpha\>1\\, \\g_j=0\\ for an inactive
destination.

## Hessian of the Potential Function

The derivative of the shares \\P\_{ij}\\ (see the
[notations](#notations)) with respect to \\Z_k\\ is \\ \frac{\partial
P\_{ij}}{\partial Z_k} = \frac{\alpha}{Z_k}\\P\_{ik}\bigl(\delta\_{jk} -
P\_{ij}\bigr), \\ where \\\delta\_{jk}\\ is the Kronecker symbol.

Differentiating \\\partial f/\partial Z_j = G_j/Z_j\\ once more with
respect to \\Z_k\\ yields the full Hessian \\H = \bigl(\partial^2
f/\partial Z_j\\\partial Z_k\bigr)\\ at any interior point \\\mathbf{Z}
\gg 0\\:

\\ H\_{jk} = \begin{cases} \displaystyle -\frac{G_j}{Z_j^2}
+(\alpha-1)\\Z_j^{\alpha-2}\sum_i X_i\\\frac{w\_{ij}}{S_i}
-\alpha\\Z_j^{2(\alpha-1)}\sum_i X_i\\\frac{w\_{ij}^2}{S_i^2}, & j =
k,\\\[10pt\] \displaystyle -\alpha\\Z_j^{\alpha-1}Z_k^{\alpha-1} \sum_i
X_i\\\frac{w\_{ij}\\w\_{ik}}{S_i^2}, & j \neq k. \end{cases} \\

At a Harris–Wilson equilibrium \\G_j = 0\\ for every active destination,
the term \\-G_j/Z_j^2\\ vanishes on the diagonal and the Hessian reduces
to

\\ H\_{jk}\big\|\_{G=0} = \begin{cases} \displaystyle
(\alpha-1)\\Z_j^{\alpha-2}\sum_i X_i\\\frac{w\_{ij}}{S_i}
-\alpha\\Z_j^{2(\alpha-1)}\sum_i X_i\\\frac{w\_{ij}^2}{S_i^2}, & j =
k,\\\[10pt\] \displaystyle -\alpha\\Z_j^{\alpha-1}Z_k^{\alpha-1} \sum_i
X_i\\\frac{w\_{ij}\\w\_{ik}}{S_i^2}, & j \neq k. \end{cases} \\

## Strict Local Maxima

As the maximisation is constrained by \\\sum_j \kappa_j Z_j = X\_{\rm
tot}\\, the second-order analysis must be restricted to the directions
compatible with this constraint. An interior equilibrium is a strict
local maximum of \\f\\ on the weighted simplex if \\H\\ is negative
definite on the tangent space \\\\\mathbf{v} : \sum_j \kappa_j v_j =
0\\\\, i.e. if the largest eigenvalue of the restriction of \\H\\ to
this subspace is negative. The bifurcation threshold corresponds to this
largest eigenvalue reaching \\0\\.

The stability analysis below involves the eigenvalues of \\H\\ on the
whole space, not only on the tangent space. The two conditions are in
fact equivalent. The first term \\A\\ of the potential satisfies
\\A(s\mathbf{Z})=A(\mathbf{Z})+X\_{\rm tot}\log s\\, and differentiating
this identity shows that \\H\mathbf{Z}^\*=-\pmb{\kappa}\\ at an interior
equilibrium \\\mathbf{Z}^\*\\. As \\\pmb{\kappa}^T\mathbf{Z}^\*=X\_{\rm
tot}\neq0\\, every vector can be written uniquely
\\\mathbf{v}=\mathbf{t}+c\mathbf{Z}^\*\\ with \\\mathbf{t}\\ in the
tangent space, and \\ \mathbf{v}^TH\mathbf{v}
=\mathbf{t}^TH\mathbf{t}+2c\\\mathbf{Z}^{\*T}H\mathbf{t}
+c^2\\\mathbf{Z}^{\*T}H\mathbf{Z}^\* =\mathbf{t}^TH\mathbf{t}-c^2X\_{\rm
tot}, \\ because
\\\mathbf{Z}^{\*T}H\mathbf{t}=-\pmb{\kappa}^T\mathbf{t}=0\\. Hence \\H\\
is negative definite on the whole space if and only if it is negative
definite on the tangent space. More precisely, its inertia is that of
its restriction to the tangent space plus one negative eigenvalue.

An equilibrium on a face is handled by removing its inactive
destinations: for \\\alpha\>1\\, it is a strict local maximum of the
potential when it is a strict local maximum of the model restricted to
its active destinations, because moving mass to an inactive destination
decreases the potential at first order (\\g_j=0\<X\_{\rm tot}\\).

## Stability of the Dynamics

An equilibrium is stable when the attractivenesses come back to it after
a small perturbation. This notion requires a dynamics, that is, a rule
describing how \\\mathbf{Z}\\ evolves out of equilibrium. For a small
\\\epsilon\\, the Boltzmann–Lotka–Volterra updates are Euler
discretisations, with a time unit of \\1/\epsilon\\ iterations, of the
differential equations

\\ \dot Z_j=\frac{D_j-\kappa_jZ_j}{\kappa_j}
=\frac{Z_j}{\kappa_j}\\\frac{\partial f}{\partial Z_j}
\quad\text{("linear")}, \qquad \dot
Z_j=\frac{(D_j-\kappa_jZ_j)\\Z_j}{\kappa_j}
=\frac{Z_j^2}{\kappa_j}\\\frac{\partial f}{\partial Z_j}
\quad\text{("quadratic")}. \\ Osawa, Akamatsu and Kogure (2025) study
the stability of the equilibria under a third dynamics, \\\dot
Z_j=Z_j\pi_j(\mathbf{Z})\\, where \\\pi_j=D_j/Z_j-\kappa_j=\partial
f/\partial Z_j\\, which they interpret as the profit of a retailer
located at destination \\j\\. It is a replicator dynamics (Taylor and
Jonker, 1978) with a zero average payoff. The three dynamics have the
common form

\\ \dot{\mathbf{Z}}=M(\mathbf{Z})\\\nabla f(\mathbf{Z}), \qquad
M(\mathbf{Z})={\rm diag}(\mathbf{Z}/\pmb{\kappa}),\quad {\rm
diag}(\mathbf{Z}),\quad {\rm diag}(\mathbf{Z}^2/\pmb{\kappa}), \\ for
the linear, replicator and quadratic dynamics, respectively. As
\\M(\mathbf{Z})\\ is a positive diagonal matrix at interior points, they
are gradient flows of the potential for the Riemannian metric defined by
\\M(\mathbf{Z})^{-1}\\ (Mertikopoulos and Sandholm, 2018). In
particular, the potential increases along the trajectories,
\\\frac{d}{dt}f(\mathbf{Z})=\nabla f^TM\nabla f\geq0\\, with equality
only at the equilibria. The conversion factors \\\kappa_j\\ play two
distinct roles: through the potential, they define the equilibria, and
through \\M\\, they set the speed at which each destination moves. When
all the \\\kappa_j\\ are equal to \\\kappa\\, the replicator dynamics is
the linear one accelerated by a factor \\\kappa\\.

**Linearisation.** At an interior equilibrium, \\\nabla
f(\mathbf{Z}^\*)=0\\, so the derivatives of \\M\\ play no role and the
Jacobian of the dynamics is

\\ J=M(\mathbf{Z}^\*)\\H. \\ As \\M(\mathbf{Z}^\*)\\ is positive, \\J\\
is similar to the symmetric matrix \\M^{1/2}HM^{1/2}\\: its eigenvalues
are real, with the same signs as those of \\H\\ (Sylvester’s law of
inertia). With the analysis of [strict local
maxima](#strict-local-maxima), an interior equilibrium is therefore a
linearly stable equilibrium of each of the three dynamics if and only if
it is a strict local maximum of the potential. This is a particular case
of a general result on potential games (Sandholm, 2001). The maxima
computed by the gradient algorithms are thus the stable configurations
of the dynamic model.

The signs of the eigenvalues do not depend on the dynamics, but their
values do: they are the solutions of the generalised eigenvalue problem
\\H\mathbf{v}=\lambda M^{-1}\mathbf{v}\\, where \\M^{-1}\\ is the metric
of the dynamics. Whether an equilibrium is stable is thus an intrinsic
property, while how fast it attracts the perturbed configurations
depends on the chosen dynamics. In particular, the eigenvalues of \\H\\
itself are those of the Euclidean metric in \\\mathbf{Z}\\, which is not
the metric of any of these dynamics.

**The linear dynamics.** We use the linear dynamics, the original model
of Harris and Wilson, as the reference to measure the stability of an
equilibrium, because it handles the constraint
\\\sum_j\kappa_jZ_j=X\_{\rm tot}\\ in the simplest possible way. As
\\\sum_jD_j=X\_{\rm tot}\\,

\\ \frac{d}{dt}\sum\_{j=1}^p\kappa_jZ_j=X\_{\rm
tot}-\sum\_{j=1}^p\kappa_jZ_j \\ holds exactly, whatever the
configuration: the weighted sum \\\sum_j\kappa_jZ_j\\ relaxes towards
\\X\_{\rm tot}\\ at rate 1, independently of the way the attractiveness
is distributed between the destinations (this is the continuous version
of the property of the linear update shown in
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)).
The same decoupling holds for the linearised dynamics. As
\\H\mathbf{Z}^\*=-\pmb{\kappa}\\, we have

\\ J\mathbf{Z}^\*={\rm
diag}(\mathbf{Z}^\*/\pmb{\kappa})(-\pmb{\kappa})=-\mathbf{Z}^\*
\quad\text{and}\quad
\pmb{\kappa}^TJ\mathbf{v}=\mathbf{Z}^{\*T}H\mathbf{v}=-\pmb{\kappa}^T\mathbf{v},
\\ so the tangent space \\T=\\\mathbf{v} : \sum_j\kappa_jv_j=0\\\\,
i.e. the set of the perturbations that keep the configuration on the
weighted simplex, is invariant by \\J\\, and the spectrum of \\J\\
consists of \\-1\\, associated to \\\mathbf{Z}^\*\\, and of the \\p-1\\
eigenvalues of the restriction \\J_T\\ of \\J\\ to \\T\\. The eigenvalue
\\-1\\ says nothing about the equilibrium: a perturbation along
\\\mathbf{Z}^\*\\, which rescales all the attractivenesses, relaxes at
the same rate for every equilibrium. Restricting the analysis to the
tangent space is therefore not a restriction of the admissible
perturbations: any perturbation can be considered, and its component
along \\\mathbf{Z}^\*\\ decays independently of the rest. All the
information on the equilibrium lies in the eigenvalues of \\J_T\\.
Moreover, \\\mathbf{Z}^\*\\ is orthogonal to \\T\\ for the metric
\\M^{-1}\\
(\\\mathbf{Z}^{\*T}M^{-1}\mathbf{v}=\pmb{\kappa}^T\mathbf{v}\\), so if
the columns of \\Q\\ form an orthonormal basis of \\T\\, the eigenvalues
of \\J_T\\ are those of the symmetric generalised problem
\\Q^THQ\\\mathbf{y}=\lambda\\Q^TM^{-1}Q\\\mathbf{y}\\, which can be
computed reliably.

These eigenvalues are always larger than or equal to \\-1\\. Indeed,
\\J+I={\rm
diag}(1/\pmb{\kappa})\\\partial\mathbf{D}/\partial\mathbf{Z}\\ and, from
the derivative of the shares,
\\\partial\mathbf{D}/\partial\mathbf{Z}=\alpha C\\{\rm
diag}(1/\mathbf{Z})\\ with \\C=\sum_iX_i\left({\rm
diag}(\mathbf{P}\_i)-\mathbf{P}\_i\mathbf{P}\_i^T\right)\\, a positive
semi-definite matrix (\\\mathbf{P}\_i\\ is the vector of the shares of
origin \\i\\). The eigenvalues of \\J+I=\alpha\\{\rm
diag}(1/\pmb{\kappa})\\C\\{\rm diag}(1/\mathbf{Z})\\ are those of
\\\alpha\\{\rm diag}(1/(\pmb{\kappa}\odot\mathbf{Z}))\\C\\, which are
non-negative. In particular, the discrete linear update, whose Jacobian
is \\I+\epsilon J\\, never oscillates near an equilibrium when
\\\epsilon\leq1\\.

**Return to equilibrium.** Let
\\\lambda_1\geq\lambda_2\geq\cdots\geq\lambda\_{p-1}\\ be the
eigenvalues of \\J_T\\, all negative at a strict local maximum, and
\\\mathbf{v}\_1,\ldots,\mathbf{v}\_{p-1}\\ associated eigenvectors.
Consider a small perturbation that keeps the configuration on the
weighted simplex, \\\mathbf{Z}(0)=\mathbf{Z}^\*+\mathbf{v}\\ with
\\\sum_j\kappa_jv_j=0\\: some destinations gain attractiveness, and the
others lose the same amount, weighted by the conversion factors. Any
such \\\mathbf{v}\\ decomposes on the eigenvectors,
\\\mathbf{v}=\sum_kc_k\mathbf{v}\_k\\, and the linearised dynamics acts
on each term separately: \\
\mathbf{Z}(t)-\mathbf{Z}^\*\approx\sum\_{k=1}^{p-1}c_k\\e^{\lambda_kt}\\\mathbf{v}\_k.
\\ The eigenvectors are thus not particular perturbations, but a basis
in which the return to equilibrium of any perturbation is simple: each
term keeps its shape and decays at its own rate, \\-\lambda_k\\. The
terms with the most negative eigenvalues vanish first, and the deviation
from the equilibrium becomes dominated by the term of the largest
eigenvalue (unless \\c_1=0\\), all the more quickly as \\\lambda_1\\ is
separated from \\\lambda_2\\. After some time, whatever the initial
perturbation, the attractivenesses differ from the equilibrium in the
proportions given by \\\mathbf{v}\_1\\, and this difference shrinks at
the rate \\-\lambda_1\\. We call \\\mathbf{v}\_1\\ the *slowest
direction* of return to the equilibrium, and \\\lambda_1\\ its
*stability margin*: \\-1/\lambda_1\\ is the slowest relaxation time, in
units of \\1/\epsilon\\ iterations, as the discrete update multiplies
the \\k\\-th term by \\1+\epsilon\lambda_k\\ at each iteration. A
perturbation that changes \\\sum_j\kappa_jZ_j\\ has in addition a
component along \\\mathbf{Z}^\*\\, which decays at the rate 1,
independently of the rest. These quantities are computed by
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
and
[`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md).

An eigenvector is only defined up to a non-zero factor: what matters is
the ratios of its components, including their signs. As the components
of an eigenvector satisfy \\\sum_j\kappa_jv_j=0\\, they have both signs:
the eigenvector opposes the destinations with positive components, which
gain attractiveness, to the destinations with negative components, which
lose some, or the reverse when \\c_k\<0\\.
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
normalises the eigenvectors to a unit Euclidean norm, with a positive
largest component.

**Slow directions.** The linear dynamics \\\dot Z_j=D_j/\kappa_j-Z_j\\
moves each attractiveness towards \\D_j/\kappa_j\\, the level that its
incoming flow can sustain. If the incoming flows did not depend on the
attractivenesses, every deviation from the equilibrium would be
corrected at the rate 1. But a destination that gains attractiveness
captures customers from the destinations that share them with it,
i.e. that attract customers from the same origins. The customers of an
origin react when they split between several destinations, and hardly
when they almost all go to the same one. Along an eigenvector
\\\mathbf{v}\_k\\, the levels sustained by the incoming flows follow the
deviation, in the proportion \\1+\lambda_k\\ (as \\J+I={\rm
diag}(1/\pmb{\kappa})\\\partial\mathbf{D}/\partial\mathbf{Z}\\), which
partly sustains it and slows down its correction. The eigenvalues close
to \\-1\\ thus correspond to directions that oppose destinations without
shared customers, for which the incoming flows hardly react, and the
largest eigenvalues to directions that oppose interdependent
destinations, which share many customers. The equilibrium loses its
stability when a deviation is fully sustained by the incoming flows
(\\\lambda_1=0\\). Close to this point, the slowest direction is the
critical direction: when the equilibrium disappears (generically at a
fold), the attractivenesses start to move along it, the destinations of
one sign growing at the expense of the others.

For the other two dynamics, the evolution of \\\sum_j\kappa_jZ_j\\
depends on the configuration. For the replicator dynamics,
\\\frac{d}{dt}\sum_j\kappa_jZ_j=\sum_j\kappa_j(D_j-\kappa_jZ_j)\\ is not
a function of \\\sum_j\kappa_jZ_j\\ unless the \\\kappa_j\\ are equal,
and \\J\mathbf{Z}^\*=-\pmb{\kappa}\odot\mathbf{Z}^\*\\: the tangent
space is not invariant, and the \\p\\ eigenvalues of \\J\\ mix the
relaxation of \\\sum_j\kappa_jZ_j\\ towards \\X\_{\rm tot}\\ with the
return of the distribution of the attractiveness to the equilibrium. For
the quadratic dynamics, the iterates are on the weighted simplex only at
equilibrium (see
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)).

**Equilibria on a face.** Let \\\alpha\>1\\ and let \\\mathbf{Z}^\*\\ be
an equilibrium with some inactive destinations. For an inactive
destination \\j\\, \\Z_j\\ appears in the shares through \\Z_j^\alpha\\,
so the partial derivatives \\\partial D_k/\partial Z_j\\, of order
\\Z_j^{\alpha-1}\\, vanish at \\Z_j=0\\ for all \\k\\, as do the
derivatives of \\D_j\\, of order \\Z_j^\alpha\\, with respect to any
\\Z_k\\. For the linear dynamics, \\J\\ is therefore block diagonal: the
block of the active destinations is the Jacobian of the model restricted
to them, and the block of the inactive destinations is \\-I\\, as \\\dot
Z_j=D_j/\kappa_j-Z_j\approx-Z_j\\. The spectrum of \\J\\ consists of
\\-1\\ for the direction \\\mathbf{Z}^\*\\, \\-1\\ for each inactive
destination, and the eigenvalues of the restricted model on its own
tangent space, which carry all the information on the equilibrium. For
the replicator dynamics, an inactive destination decays at rate
\\\kappa_j\\. For the quadratic dynamics, \\\dot Z_j\approx-Z_j^2\\: the
corresponding eigenvalue is zero, and a vanishing destination decays
only as \\1/t\\.

For \\\alpha=1\\, \\\partial D_j/\partial Z_j\\ does not vanish at
\\Z_j=0\\, and the linearised linear dynamics gives \\\dot
Z_j\approx(g_j/X\_{\rm tot}-1)Z_j\\ for an inactive destination, where
\\g_j\\ is the partial derivative of \\\Phi\\ on the unit simplex. The
transverse rate is negative if and only if the KKT inequality \\g_j\leq
X\_{\rm tot}\\ is strict. For \\\alpha\<1\\, the potential is strictly
concave (Osawa, Akamatsu and Kogure, 2025), and its unique maximum is an
interior equilibrium. This equilibrium is stable: the eigenvalues of
\\J\\ are between \\-1\\ and \\\alpha-1\\, so that the stability margin
is at most \\\alpha-1\\. Some attractivenesses can however be
astronomically small (below \\10^{-50}\\ for \\\alpha=0.99\\ in some
configurations).
[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
treats the destinations below its activity threshold separately, with
the transverse rate \\\alpha D_j/(\kappa_j Z_j)-1\\, close to
\\\alpha-1\\ at the equilibrium.

**Stochastic stability.** Osawa, Akamatsu and Kogure (2025) also
consider a stochastic version of the model, in which each of \\N\\
retailers revises its location with a logit rule of noise level \\\eta\\
(in their Appendix B, with equal \\\kappa_j\\). In the limit of small
noise and large populations, the logarithm of the stationary
distribution of this process is approximately \\N(f(\mathbf{Z})-\max
f)/\eta\\ (Sandholm, 2010, §12.2). Around a strict local maximum, the
fluctuations of the configuration on the tangent space are then
approximately Gaussian, with a covariance proportional to
\\(\eta/N)(-H_T)^{-1}\\, where \\H_T\\ is the restriction of the
quadratic form \\H\\ to \\T\\. In this setting, the Euclidean Hessian of
the potential measures the amplitude of the random fluctuations around
an equilibrium rather than a speed of return.

## Sensitivity to the Parameters

A different question is how an equilibrium moves when the parameters
\\\alpha\\ and \\\beta\\ change. The answer depends only on the
equilibria, not on the dynamics. Let \\\theta\\ be \\\alpha\\ or
\\\beta\\, and let \\\mathbf{Z}^\*\\ be an interior strict local
maximum. As \\H\\ is then negative definite, the Jacobian \\J_G={\rm
diag}(\mathbf{Z}^\*)H\\ of the residual map, computed by
[`sim_residual_jacobian()`](https://fabrice-rossi.github.io/blvim/reference/sim_residual_jacobian.md),
is invertible. By the implicit function theorem applied to
\\G(\mathbf{Z}^\*(\theta),\theta)=\mathbf{0}\\, the equilibrium is a
smooth function of \\\theta\\, with

\\ \frac{d\mathbf{Z}^\*}{d\theta}
=-J_G^{-1}\\\frac{\partial\mathbf{D}}{\partial\theta}
=-J_T^{-1}\left(\frac{\partial\mathbf{D}}{\partial\theta}\oslash\pmb{\kappa}\right),
\\ where \\\oslash\\ is the component-wise division and the partial
derivatives of \\\mathbf{D}\\ are taken at fixed \\\mathbf{Z}\\. With
\\\bar c_i=\sum_kP\_{ik}c\_{ik}\\, the mean cost of the trips from
origin \\i\\, and \\\bar\ell_i=\sum_kP\_{ik}\log Z_k\\, they are

\\ \frac{\partial
D_j}{\partial\beta}=-\sum\_{i=1}^nX_iP\_{ij}\\(c\_{ij}-\bar c_i), \qquad
\frac{\partial D_j}{\partial\alpha}=\sum\_{i=1}^nX_iP\_{ij}\\(\log
Z_j-\bar\ell_i). \\ Increasing \\\beta\\ moves demand away from the
destinations that are further than average from their origins, and
increasing \\\alpha\\ moves it towards the destinations that are more
attractive than average. As \\\sum_jP\_{ij}=1\\, the partial derivatives
of \\\mathbf{D}\\ sum to zero: the vector
\\\partial\mathbf{D}/\partial\theta\oslash\pmb{\kappa}\\ belongs to the
tangent space \\T\\, on which \\J_T^{-1}\\ is defined. The derivative of
the equilibrium belongs to \\T\\ too, as \\\kappa_jZ^\*\_j=D_j\\ along
the equilibria. Equivalently, differentiating \\\nabla
f(\mathbf{Z}^\*(\theta),\theta)=\mathbf{0}\\ gives
\\H\\d\mathbf{Z}^\*/d\theta=-\partial\nabla f/\partial\theta\\. These
derivatives are computed by
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md).

For \\\alpha\>1\\, an equilibrium on a face keeps its inactive
destinations for small changes of the parameters, as \\Z_j=0\\ remains
an equilibrium value for them: their derivatives are zero, and the
formula applies to the model restricted to the active destinations.

The expression with \\J_T^{-1}\\ shows the link with stability:
\\J_T^{-1}\\ has the same eigenvectors as \\J_T\\, with the eigenvalues
\\1/\lambda_k\\. Close to a loss of stability, \\\lambda_1\\ is close to
zero and the equilibrium becomes very sensitive to the parameters:
generically (at a fold), the derivative diverges along the slowest
direction when \\\lambda_1\\ reaches zero. At a symmetry breaking
bifurcation, the component of
\\\partial\mathbf{D}/\partial\theta\oslash\pmb{\kappa}\\ along the
slowest direction can vanish by symmetry, and the derivative remains
bounded.

## In Practice

``` r

library(blvim)
## we use ggplot2 for graphical representations
library(ggplot2)
## the minimal theme of ggplot2 for all the figures
theme_set(theme_minimal())
```

We use the example of
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md):
the first 15 French cities of the `french_cities` data set, in a
non-bipartite setting with unit productions, and the best of 20 runs of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
from random starting points. The names and the positions of the cities
are used by the graphical representations.

``` r

distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- rep(1, 15)
set.seed(1)
model <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 20),
  bipartite = FALSE
)
destination_names(model) <- french_cities$name[1:15]
positions <- as.matrix(french_cities[1:15, c("th_longitude", "th_latitude")])
colnames(positions) <- c("longitude", "latitude")
destination_positions(model) <- positions
```

As in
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

### The Equilibrium

Before analysing its stability, we represent the equilibrium on a map:
the area of each disk is proportional to the attractiveness of the city,
and the width of each segment to the flow between two cities.

``` r

autoplot(model,
  flows = "full", with_positions = TRUE,
  show_attractiveness = TRUE, with_names = TRUE,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the equilibrium. Marseille and Saint-Étienne have the largest
disks and receive thick segments from the positions of Toulon and Lyon,
which have no disk. Thin segments join Nantes and Rennes, Paris and its
neighbours, and Marseille and its neighbours; the other links are barely
visible. The country borders are drawn in light grey under the
map.](stability_files/figure-html/unnamed-chunk-4-1.png)

Marseille and Saint-Étienne are the most attractive cities: they receive
almost all the customers of Toulon and Lyon, the two thick segments that
end without a disk, as these cities are inactive. Large flows do not
make cities interdependent, though. The customers of Lyon almost all go
to Saint-Étienne, and those of Marseille and Saint-Étienne stay there: a
small change of the attractivenesses would hardly change their choices.
The customers that can switch are those who split between several
cities. As the productions are equal to 1, the flows are the shares of
the destinations for each origin; the shares larger than 2% between
distinct cities are the following.

``` r

shares <- flows(model)
diag(shares) <- 0
links <- which(shares > 0.02, arr.ind = TRUE)
links <- data.frame(
  from = rownames(shares)[links[, 1]],
  to = colnames(shares)[links[, 2]],
  share = round(shares[links], 3)
)
links <- links[order(links$share, decreasing = TRUE), ]
rownames(links) <- NULL
links
#>          from            to share
#> 1        Lyon Saint-Étienne 0.990
#> 2      Toulon     Marseille 0.932
#> 3 Montpellier     Marseille 0.112
#> 4      Rennes        Nantes 0.105
#> 5      Nantes        Rennes 0.103
#> 6      Toulon          Nice 0.058
#> 7       Reims         Paris 0.053
#> 8        Nice     Marseille 0.052
#> 9       Paris         Reims 0.051
```

Nantes and Rennes are the most interdependent cities: each one sends
about 10% of its customers to the other. Paris and Reims exchange about
5% of their customers, and Montpellier sends 11% of its customers to
Marseille.

### Checking a Maximum

[`sim_stability()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability.md)
analyses the stability of the equilibrium under the linear dynamics, on
the model restricted to its active destinations.

``` r

stability <- sim_stability(model)
stability
#> 
#> ── Stability under the linear dynamics ──
#> 
#> • Status: stable (strict local maximum of the potential).
#> • Active destinations: 13 out of 15.
#> • Stability margin: -0.4347.
#> • Slowest relaxation time: 2.3.
#> • Largest eigenvalues: -0.4347, -0.63, -0.6396, -0.7985, -0.848 (and 7 more).
```

The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of the result shows all the rates in decreasing order: the
eigenvalues of the active destinations and the transverse rates of the
inactive ones, here \\-1\\ as \\\alpha\>1\\. They are all negative, and
the stability margin is the leftmost one.

``` r

autoplot(stability)
```

![Rates of the linear dynamics in decreasing order. The twelve
eigenvalues range from about -0.43 to -1 and the two transverse rates
are equal to -1, all well below the dashed zero
line.](stability_files/figure-html/unnamed-chunk-7-1.png)

Most eigenvalues are close to \\-1\\, the value they would all have if
the flows did not react to the attractivenesses: the corresponding
directions oppose cities that share almost no customers. Three
eigenvalues are noticeably larger, about \\-0.43\\, \\-0.63\\ and
\\-0.64\\.

The eigenvalues are those of the Jacobian of the linear dynamics,
obtained from the Jacobian of the residual map of the restricted model
by dividing its rows by the conversion factors, except the eigenvalue
\\-1\\ of the direction \\\mathbf{Z}^\*\\, along which
\\\sum_j\kappa_jZ_j\\ relaxes towards \\X\_{\rm tot}\\.

``` r

active <- stability$active
jacobian <- sim_residual_jacobian(model, active_only = TRUE) /
  sim_conversion(model)[active]
eigen(jacobian, only.values = TRUE)$values
#>  [1] -1.0000000 -0.9991713 -0.9966107 -0.9890369 -0.9864179 -0.9767000
#>  [7] -0.9399667 -0.9202801 -0.8480085 -0.7984520 -0.6395746 -0.6300409
#> [13] -0.4346903
```

The slowest direction \\\mathbf{v}\_1\\ is the eigenvector of the
largest eigenvalue. As the conversion factors are equal to 1, its
components sum to zero.

``` r

round(stability$slowest_direction, 3)
#>         Paris     Marseille          Lyon      Toulouse          Nice 
#>         0.000         0.000         0.000         0.000         0.000 
#>        Nantes   Montpellier    Strasbourg      Bordeaux         Lille 
#>        -0.702         0.000         0.000         0.003         0.000 
#>        Rennes        Toulon         Reims Saint-Étienne      Le Havre 
#>         0.712         0.000         0.000         0.000        -0.012
```

It can be represented on a map with
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html):
the area of each disk is proportional to the absolute value of the
component, while the colour gives its sign. Only the relative signs are
meaningful.

``` r

autoplot(stability, "eigenvector",
  with_positions = TRUE, with_names = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Map of the slowest direction. Two disks of similar sizes and opposite
signs, on Nantes and Rennes in western France, dominate the figure; Le
Havre has a tiny disk of the same sign as Nantes and the other cities
are not shown. The country borders are drawn in light grey under the
map.](stability_files/figure-html/unnamed-chunk-10-1.png)

The slowest direction opposes Nantes and Rennes, the two most
interdependent cities of the flow map, and not the most attractive ones.
Whatever the perturbation of the equilibrium, the deviations along the
other eigenvectors are corrected first, and the return to equilibrium
ends with Nantes above its equilibrium attractiveness and Rennes below
by the same amount, or the reverse. This last deviation is divided by
\\e\\ every \\-1/\lambda_1\approx2.3\\ time units, i.e. 230 iterations
of the linear update with \\\epsilon=0.01\\.

The next two eigenvectors also oppose interdependent cities: Paris and
Reims, and Marseille and its neighbours Montpellier and Nice. The
`which` argument of
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
selects them. Without positions, an eigenvector is shown as a bar plot,
here for the third one.

``` r

autoplot(stability, "eigenvector", which = 3, with_names = TRUE)
```

![Bar plot of the components of the third eigenvector, one bar per city,
with vertical names. Marseille has a large positive component,
Montpellier and Nice negative ones, Toulouse a small positive one; the
other cities have negligible
components.](stability_files/figure-html/unnamed-chunk-11-1.png)

### Computing the Sensitivity

[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
computes the derivatives of the attractivenesses with respect to
\\\alpha\\ and \\\beta\\, using the formulas of the [sensitivity
analysis](#sensitivity-to-the-parameters). Inactive destinations have
zero derivatives.

``` r

sensitivity <- sim_sensitivity(model)
```

The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of the result shows the derivatives with one panel per parameter,
here on a map. As the derivatives with respect to \\\alpha\\ and
\\\beta\\ have very different orders of magnitude, the area of each disk
is proportional to the absolute value of the derivative relative to the
largest one for the same parameter, while its colour gives the sign of
the derivative. Increasing \\\alpha\\ reinforces Marseille at the
expense of its neighbours Montpellier and Nice, while increasing
\\\beta\\ (shorter trips) has the opposite effect. The other cities are
much less affected.

``` r

autoplot(sensitivity,
  with_positions = TRUE, with_names = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Two maps of the derivatives of the attractivenesses, for alpha on the
left and beta on the right. For alpha, Marseille has a large positive
disk while Montpellier and Nice have large negative ones. For beta, the
signs are reversed: Marseille is negative, Montpellier and Nice are
positive. A few small disks appear elsewhere, mainly in the north for
beta. The country borders are drawn in light grey under the
maps.](stability_files/figure-html/unnamed-chunk-13-1.png)

[`summary()`](https://rdrr.io/r/base/summary.html) gives the same
picture in numbers: the destinations with the largest derivatives in
absolute value for each parameter, and the correlation of the
derivatives with respect to the two parameters over the destinations
with non-zero derivatives (the active ones), strongly negative here.

``` r

summary(sensitivity)
#> 
#> ── Sensitivity of the equilibrium to its parameters ──
#> 
#> • Derivatives of the attractivenesses with respect to alpha and beta.
#> • Destinations with a nonzero value: 13 out of 15.
#> • Correlation between alpha and beta: -0.984.
#> 
#> ── Most sensitive destinations to alpha 
#>    destination     alpha
#>      Marseille  0.277800
#>    Montpellier -0.167100
#>           Nice -0.119600
#>  Saint-Étienne  0.005907
#>       Toulouse  0.003530
#> 
#> ── Most sensitive destinations to beta 
#>    destination     beta
#>      Marseille -29.2500
#>    Montpellier  21.2500
#>           Nice   7.5840
#>          Paris  -1.5150
#>  Saint-Étienne   0.7458
```

We check the derivatives with respect to \\\beta\\ with centred finite
differences, starting the gradient ascent from the equilibrium for
slightly perturbed values of \\\beta\\.

``` r

h <- 1e-5
perturbed_equilibrium <- function(beta) {
  attractiveness(blvim(distances, production, 1.5, beta,
    attractiveness(model),
    bipartite = FALSE, precision = 1e-12
  ))
}
finite_difference <- (perturbed_equilibrium(1 / 50 + h) -
  perturbed_equilibrium(1 / 50 - h)) / (2 * h)
round(cbind(sensitivity, finite_difference), 3)
#>                alpha    beta finite_difference
#> Paris          0.001  -1.515            -1.516
#> Marseille      0.278 -29.253           -29.250
#> Lyon           0.000   0.000             0.000
#> Toulouse       0.004  -0.333            -0.332
#> Nice          -0.120   7.584             7.583
#> Nantes         0.002  -0.178            -0.179
#> Montpellier   -0.167  21.251            21.251
#> Strasbourg     0.000   0.026             0.026
#> Bordeaux       0.000   0.078             0.078
#> Lille          0.000   0.543             0.543
#> Rennes        -0.002   0.025             0.024
#> Toulon         0.000   0.000             0.000
#> Reims         -0.001   0.367             0.366
#> Saint-Étienne  0.006   0.746             0.745
#> Le Havre       0.000   0.661             0.660
```

### Elasticities and Other Parameters

The derivatives with respect to \\\alpha\\ and \\\beta\\ have different
units, which is why the maps above compare the destinations within each
parameter, not the parameters. With `elasticity = TRUE`,
[`sim_sensitivity()`](https://fabrice-rossi.github.io/blvim/reference/sim_sensitivity.md)
computes instead the elasticities
\\(dZ^\*\_j/d\theta)(\theta/Z^\*\_j)\\, the relative change of the
attractiveness per relative change of the parameter: a value of \\0.2\\
means that an increase of the parameter by 1% increases the
attractiveness by about 0.2%. They have no unit and are defined for the
active destinations only (those of the inactive destinations are zero).

``` r

elasticities <- sim_sensitivity(model, elasticity = TRUE)
active <- sim_active(model)
round(elasticities[active, ], 3)
#>                alpha   beta
#> Paris          0.002 -0.030
#> Marseille      0.199 -0.280
#> Toulouse       0.005 -0.007
#> Nice          -0.177  0.150
#> Nantes         0.003 -0.004
#> Montpellier   -0.278  0.470
#> Strasbourg     0.000  0.001
#> Bordeaux       0.000  0.002
#> Lille          0.000  0.011
#> Rennes        -0.003  0.000
#> Reims         -0.002  0.007
#> Saint-Étienne  0.004  0.007
#> Le Havre       0.000  0.013
cor(elasticities[active, "alpha"], elasticities[active, "beta"])
#> [1] -0.9718832
```

The elasticities with respect to \\\alpha\\ and \\\beta\\ are almost
opposite. This is not a coincidence: the probability of a trip from
\\i\\ to \\j\\ is proportional to \\(Z_j\exp(-\gamma c\_{ij}))^\alpha\\,
with \\\gamma=\beta/\alpha\\. The parameter \\\gamma\\ sets the weights
\\Z_j\exp(-\gamma c\_{ij})\\ of the destinations and \\\alpha\\ how
strongly the trips concentrate on the destinations of largest weight. An
increase of \\\alpha\\ at fixed \\\beta\\ therefore also decreases
\\\gamma\\, i.e. makes the costs matter less, which is what a decrease
of \\\beta\\ does. With `cost_parameter = "beta/alpha"`, the derivatives
are taken in the parameters \\\alpha\\ and \\\gamma\\: the one with
respect to \\\alpha\\ at fixed \\\gamma\\ isolates the effect of the
concentration of the trips. Its elasticity is the sum of the
elasticities with respect to \\\alpha\\ and \\\beta\\ above, the effect
of increasing both parameters by the same percentage.

``` r

by_ratio <- sim_sensitivity(model,
  cost_parameter = "beta/alpha",
  elasticity = TRUE
)
autoplot(by_ratio,
  with_positions = TRUE, with_names = TRUE, background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude)
```

![Two maps of the elasticities of the attractivenesses, for alpha at
fixed beta over alpha on the left and for beta over alpha on the right,
with disks on a common scale. On the right, Montpellier has the largest
positive disk and Marseille a large negative one, Nice a positive one.
On the left, the disks are smaller: Montpellier is positive, Marseille
and Nice negative. The country borders are drawn in light grey under the
maps.](stability_files/figure-html/unnamed-chunk-17-1.png)

The area of the disks is now proportional to the elasticities
themselves, on the same scale in both panels. At fixed \\\beta/\alpha\\,
a stronger return to scale moves the attractivenesses about 2.6 times
less than the same relative change of \\\beta/\alpha\\ (in the sum of
the absolute elasticities), and in a different way: it favours
Montpellier at the expense of Marseille, whereas at fixed \\\beta\\ it
seemed to favour Marseille. In this example, the map of the derivatives
with respect to \\\alpha\\ mostly mirrors the one of \\\beta\\. Finally,
`cost_parameter = "cost_scale"` gives the derivatives with respect to
the cost scale \\1/\beta\\ (here in units of attractiveness per km),
often easier to interpret than \\\beta\\ itself.

### The Stability Margin over a Parameter Grid

[`sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/sim_stability_margin.md)
gives the stability margin of a model, and
[`grid_sim_stability_margin()`](https://fabrice-rossi.github.io/blvim/reference/grid_sim_stability_margin.md)
those of the models of a collection. Combined with the
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
method of a `sim_df` (see
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)),
they show how the stability of the equilibria varies with the
parameters. We compute the models of an \\8\times 8\\ grid around the
running example, with \\\alpha\\ from 1.1 to 1.8 and a cost scale
\\1/\beta\\ from 25 to 200 km, each model being the best of 20 runs of
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
from random starting points. The title of the legend, the expression by
default, is changed with `labs(fill = )`.

``` r

set.seed(1)
models <- grid_blvim(distances, production,
  alphas = seq(1.1, 1.8, length.out = 8),
  betas = 1 / seq(25, 200, length.out = 8),
  Z = blvim_initialise(n = 20), bipartite = FALSE
)
models_df <- sim_df(models)
```

``` r

autoplot(models_df, grid_sim_stability_margin(sim)) +
  labs(fill = "margin")
```

![Heatmap of the stability margin of the 64 models, with 1/beta from 25
to 200 on the horizontal axis and alpha from 1.1 to 1.8 on the vertical
axis, from dark blue (-1) to light blue (close to 0). The light cells
form a diagonal band, from the long cost scales with alpha equal to 1.1
to a cost scale of about 100 with alpha equal to 1.7. The cells on the
left, with a cost scale of 25, and those of the upper right part are
darker, and the two cells at the top right corner are the
darkest.](stability_files/figure-html/unnamed-chunk-19-1.png)

All the equilibria are stable (negative margins), but they are close to
losing their stability (light cells, margins close to zero) in a
diagonal band, between the configurations with many active destinations
of the short cost scales and the configurations with two active
destinations, Paris and Marseille, of the upper right part. In this
band, the configuration of the best run changes quickly with the
parameters, from one equilibrium to another one with fewer active
destinations: a small change of the parameters can make an equilibrium
disappear. On both sides, the equilibria are more stable. In the two
cells at the top right corner, the best run keeps a single destination:
the only rates are the transverse rates of the inactive destinations,
equal to \\-1\\. Each cell shows the margin of a single equilibrium, the
best of the runs, while other stable equilibria can coexist with
different margins.

## References

Mertikopoulos, P., & Sandholm, W. H. (2018). “Riemannian game dynamics”,
Journal of Economic Theory, 177, 315–364.
<https://doi.org/10.1016/j.jet.2018.06.002>

Osawa, M., Akamatsu, T., & Kogure, Y. (2025). “Most likely retail
agglomeration patterns: Potential maximization and stochastic stability
of spatial equilibria”. <https://arxiv.org/abs/2011.06778v2>

Sandholm, W. H. (2001). “Potential games with continuous player sets”,
Journal of Economic Theory, 97(1), 81–108.
<https://doi.org/10.1006/jeth.2000.2696>

Sandholm, W. H. (2010). “Population Games and Evolutionary Dynamics”.
MIT Press.

Taylor, P. D., & Jonker, L. B. (1978). “Evolutionary stable strategies
and game dynamics”, Mathematical Biosciences, 40(1–2), 145–156.
<https://doi.org/10.1016/0025-5564(78)90077-9>
