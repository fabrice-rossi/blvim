# Compute the diversity of the destination locations in a spatial interaction model

This function computes the diversity of the destination locations
according to different definitions that all aim at estimating a number
of active destinations, i.e., the number of destination locations that
receive a "significant fraction" of the total flow or that are
attractive enough. The function applies also to a collection of spatial
interaction models as represented by a `sim_list`.

## Usage

``` r
diversity(
  sim,
  definition = c("shannon", "renyi", "ND", "RW"),
  order = 1L,
  activity = c("destination", "attractiveness"),
  ...
)

# S3 method for class 'sim'
diversity(
  sim,
  definition = c("shannon", "renyi", "ND", "RW"),
  order = 1L,
  activity = c("destination", "attractiveness"),
  ...
)

# S3 method for class 'sim_list'
diversity(
  sim,
  definition = c("shannon", "renyi", "ND", "RW"),
  order = 1L,
  activity = c("destination", "attractiveness"),
  ...
)
```

## Arguments

- sim:

  a spatial interaction model object (an object of class `sim`) or a
  collection of spatial interaction models (an object of class
  `sim_list`)

- definition:

  diversity definition `"shannon"` (default), `"renyi"` (see details) or
  a definition supported by
  [`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)

- order:

  order of the Rényi entropy, used only when `definition="renyi"`

- activity:

  specifies whether the diversity is computed based on the destination
  flows (for `activity="destination"`, the default case) or on the
  attractivenesses (for `activity="attractiveness"`).

- ...:

  additional parameters

## Value

the diversity of the destination activities (destination flows or
attractivenesses). In the case of a `sim_list`, the function returns a
numeric vector with one value per spatial interaction model.

## Details

In general, the activity of a destination location is measured by its
incoming flow a.k.a. its destination flow. If \\Y\\ is a flow matrix,
the destination flows are computed as follows

\$\$\forall j,\quad D_j=\sum\_{i=1}^{n}Y\_{ij},\$\$

for each destination \\j\\ (see
[`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md)).
This is the default calculation mode in this function (when the
parameter `activity` is set to `"destination"`).

For dynamic models produced by
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
the destination attractivenesses can also be considered as activity
measures. At equilibrium, the destination flow of each destination is
its attractiveness multiplied by its conversion factor, \\D_j = \kappa_j
Z_j\\ (see
[`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)):
the two measures give the same diversity when all the conversion factors
are equal (the normalisation below removes their common value), but not
otherwise. Prior to convergence they can be quite different. When
`activity` is set to `"attractiveness"`, the diversity measures are
computed using the formulas below but with \\D_j\\ replaced by \\Z_j\\
(as given by
[`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)).

To compute their diversity using entropy-based definitions, the
activities are first normalised so that they can be interpreted as a
probability distribution over the \\p\\ destination locations. For
instance, for destination flows, we use

\$\$\forall j,\quad p_j=\frac{D_j}{\sum\_{k=1}^p D_k}.\$\$

The most classical diversity index is given by the exponential of
Shannon's entropy (parameter `definition="shannon"`). This gives

\$\$\text{diversity}(p, \text{Shannon})=\exp\left(-\sum\_{k=1}^p p_k\ln
p_k\right).\$\$

Rényi's generalised entropy can be used to define a collection of other
diversity metrics. The Rényi diversity of order \\\gamma\\ is the
exponential of the Rényi entropy of order \\\gamma\\ of the distribution
\\(p_j)\_{1\leq j\leq p}\\, that is

\$\$\text{diversity}(p, \text{Rényi},
\gamma)=\exp\left(\frac{1}{1-\gamma}\ln
\left(\sum\_{k=1}^pp_k^\gamma\right)\right).\$\$

This is defined directly only for \\\gamma\in\]0,1\[\cup \]1,\infty\[\\,
but extensions to the limit cases are straightforward:

- \\\gamma=1\\ is Shannon's entropy/diversity

- \\\gamma=0\\ is the max-entropy (or Hartley entropy), the logarithm of
  the number of positive \\p_k\\, and thus the corresponding diversity
  is the number of destination locations with a positive activity (all
  the destination locations when all \\p_k\\ are positive)

- \\\gamma=\infty\\ is the min-entropy, here \\-\ln \max\_{k}p_k\\ and
  the corresponding diversity is \\\frac{1}{\max\_{k}p_k}\\

The `definition` parameter specifies the diversity used for calculation.
The default value is `shannon` for Shannon's entropy (in this case the
`order` parameter is not used). Using `renyi` gives access to all Rényi
diversities as specified by the `order` parameter. Large values of
`order` tend to generate underflows in the calculation that will trigger
the use of the min-entropy instead of the exact Rényi entropy.

In addition to these entropy-based definitions, terminal-based
calculations are also provided. Using any definition supported by the
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)
function, the diversity is the number of terminals identified. Note that
this applies only to interaction models in which origin and destination
locations are identical, i.e. when the model is not bipartite. In
addition, the notion of terminals is based on destination flows and
cannot be used with activities based on attractivenesses. `definition`
can be:

- `"ND"` for the original Nystuen and Dacey definition

- `"RW"` for the variant by Rihll and Wilson

See
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)
for details.

When applied to a collection of spatial interaction models (an object of
class `sim_list`) the function uses the same parameters (`definition`
and `order`) for all models and returns a vector of diversities. This is
completely equivalent to
[`grid_diversity()`](https://fabrice-rossi.github.io/blvim/reference/grid_diversity.md).

## References

Jost, L. (2006), "Entropy and diversity", Oikos, 113: 363-375.
[doi:10.1111/j.2006.0030-1299.14714.x](https://doi.org/10.1111/j.2006.0030-1299.14714.x)

## See also

[`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md),
[`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md),
[`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md),
[`sim_is_bipartite()`](https://fabrice-rossi.github.io/blvim/reference/sim_is_bipartite.md),
[`grid_diversity()`](https://fabrice-rossi.github.io/blvim/reference/grid_diversity.md)

## Examples

``` r
distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
production <- log(french_cities$population[1:15])
attractiveness <- rep(1, 15)
flows <- blvim(distances, production, 1.5, 1 / 100, attractiveness,
  bipartite = FALSE
)
diversity(flows)
#> [1] 1.993986
sim_converged(flows)
#> [1] TRUE
## should be identical because of convergence
diversity(flows, activity = "attractiveness")
#> [1] 1.993986
diversity(flows, "renyi", 2)
#> [1] 1.988037
diversity(flows, "RW")
#> [1] 2
```
