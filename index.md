# blvim: Boltzmann–Lotka–Volterra Interaction Model

`blvim` implements A. Wilson’s **Boltzmann–Lotka–Volterra (BLV)
interaction model**. The model is described in [Wilson, A. (2008),
“Boltzmann, Lotka and Volterra and spatial structural evolution: an
integrated methodology for some dynamical systems”, J. R. Soc.
Interface, 5:865–871](https://doi.org/10.1098/rsif.2007.1288).

The package’s primary goal is to provide a fast implementation of the
BLV model, complete with a collection of tools designed to explore the
results through statistical summaries and graphical representations. The
secondary goal is to facilitate the systematic assessment of how model
parameters impact the results, again using summaries and graphical
representations (see
[`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
for details on this aspect).

The examples below introduce the main functions.
[`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md)
walks through a complete analysis on real data (see also [Where to go
next](#where-to-go-next)).

## Installation

You can install `blvim` from CRAN with:

``` r

install.packages('blvim')
```

You can install the development version from
[R-universe](https://r-universe.dev/) with:

``` r

install.packages('blvim', repos = c('https://fabrice-rossi.r-universe.dev'))
```

## Spatial interaction models

**Spatial interaction models** aim to estimate flows between locations,
such as workers commuting from residential zones to employment zones.
The `blvim` package focuses on the maximum entropy models developed by
Alan Wilson. See
[`vignette("theory")`](https://fabrice-rossi.github.io/blvim/articles/theory.md)
for the theoretical background.

In practice, if we have \\n\\ origin locations and \\p\\ destination
locations, the goal is to compute a flow matrix \\(Y\_{ij})\_{1\leq
i\leq n, 1\leq j\leq p}\\, where \\Y\_{ij}\\ is the flow from origin
\\i\\ to destination \\j\\. This computation relies on characteristics
of the origin and destination locations, along with a matrix of exchange
difficulties, known as a **cost matrix**, \\(c\_{ij})\_{1\leq i\leq n,
1\leq j\leq p}\\. For example, \\c\_{ij}\\ can represent the distance
between origin \\i\\ and destination \\j\\.

## Usage

The package is loaded in a standard way.

``` r

library(blvim)
```

### Input data

To compute a spatial interaction model with `blvim`, you need at least a
cost matrix. The package comes with distance data for a selection of
large French cities. We use the 30 largest ones as origin locations and
the 20 smallest ones as destination locations. The cost matrix is the
distance between the cities (in metres).

``` r

## 30 largest cities
origins <- french_cities[1:30, c("th_longitude", "th_latitude")]
## 20 smallest cities
destinations <- french_cities[
  (nrow(french_cities) - 19):nrow(french_cities),
  c("th_longitude", "th_latitude")
]
colnames(origins) <- c("longitude", "latitude")
colnames(destinations) <- c("longitude", "latitude")
## cost matrix
cost_matrix <-
  french_cities_distances[
    1:30,
    (nrow(french_cities) - 19):nrow(french_cities)
  ]
rownames(cost_matrix) <- french_cities[1:30, "name"]
colnames(cost_matrix) <-
  french_cities[(nrow(french_cities) - 19):nrow(french_cities), "name"]
```

Additionally, since we focus on **production-constrained models**, we
must specify the production for each origin location (a vector of
positive values \\(X_i)\_{1\leq i\leq n}\\). Here, we assume a common
unitary production.

``` r

X <- rep(1, nrow(origins))
```

Finally, the simple **static** model requires an attractiveness value
for each destination location, a vector of positive values
\\(Z_j)\_{1\leq j\leq p}\\. We again assume a common unitary
attractiveness.

``` r

Z <- rep(1, nrow(destinations))
```

We could use the population of the cities as production constraints for
instance.

### Static models

In Wilson’s production-constrained maximum entropy model, the flows are
given by

\\Y\_{ij} = \frac{X_iZ_j^{\alpha}\exp(-\beta
c\_{ij})}{\sum\_{k=1}^pZ_k^{\alpha}\exp(-\beta c\_{ik})},\\

where \\\alpha\\ is a return-to-scale parameter and \\\beta\\ is the
inverse of a cost scale parameter. Note that the flow matrix is
**production-constrained**, meaning that the total outgoing flow from
any origin location equals the production of that location:

\\\forall i,\quad X_i=\sum\_{j=1}^{p}Y\_{ij}.\\

The model is obtained using the
[`static_blvim()`](https://fabrice-rossi.github.io/blvim/reference/static_blvim.md)
function:

``` r

a_model <- static_blvim(cost_matrix, X, alpha = 1.1, beta = 1 / 500000, Z)
a_model
#> Spatial interaction model with 30 origin locations and 20 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.1 and inverse cost scale (beta) =
#> 2e-06
```

Several functions are provided to extract parts of the result. In
particular
[`flows()`](https://fabrice-rossi.github.io/blvim/reference/flows.md)
returns the flow matrix \\Y\\.

``` r

a_model_flows <- flows(a_model)
```

which can be displayed using, for instance, the
[`image()`](https://rdrr.io/r/graphics/image.html) function.

``` r

par(mar = rep(0.1, 4))
image(t(a_model_flows)[, 30:1],
  col = gray.colors(20, start = 1, end = 0),
  axes = FALSE,
  frame = TRUE
)
```

![A matrix representation of the flows. It shows no particular structure
in the flow apart from a dominating flow from Nice to
Cagnes-sur-Mer.](reference/figures/README-a_flow-1.png)

In this representation, each row shows the flows from one origin
location to all destination locations. The package also provides a
[`ggplot2::autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
function, which can be used as follows:

``` r

library(ggplot2)
## the minimal theme of ggplot2 for all the figures
theme_set(theme_minimal())
autoplot(a_model, "full") +
  scale_fill_gradient(low = "white", high = "black") +
  coord_fixed()
```

![A matrix representation of the flows. The color scheme is more
contrasted than in the previous figure, but does not show much more
structure. The dominating flow is Nice to Cagnes-sur-Mer, but the figure
shows that there are additional important
flows.](reference/figures/README-a_flow_ggplot2-1.png)

``` r

b_model <- static_blvim(cost_matrix, X, alpha = 1.1, beta = 1 / 100000, Z)
b_model
#> Spatial interaction model with 30 origin locations and 20 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.1 and inverse cost scale (beta) =
#> 1e-05
```

``` r

autoplot(b_model) +
  scale_fill_gradient(low = "white", high = "black") +
  coord_fixed()
```

![A matrix representation of the flows. The flows are much more
concentrated than with the previous choice of parameters. Many
destination locations do not receive any flow. Most of the flow goes to
Vaulx-en-Velin, Arles, Albi and
Cagnes-sur-Mer.](reference/figures/README-b_flow-1.png)

As the two figures above exemplify, different values of the parameters
\\\alpha\\ and \\\beta\\ result in more or less concentrated flows.

### Dynamic models

A. Wilson’s **Boltzmann–Lotka–Volterra (BLV) interaction model** builds
upon the production-constrained maximum entropy model. The core idea is
to update the attractiveness of the destination locations based on their
incoming flows.

Ideally, we aim for the following condition to hold in the limit:

\\Z_j =\sum\_{i=1}^{n}Y\_{ij}, \\

where the flows are given by the equations above (more generally, the
incoming flow is \\\kappa_j Z_j\\, with conversion factors \\\kappa_j\\
equal to 1 by default, see
[`sim_conversion()`](https://fabrice-rossi.github.io/blvim/reference/sim_conversion.md)).
The model is estimated using the
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
function as follows. By default,
[`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md)
computes the equilibrium by maximising a potential function, with a
projected gradient ascent for \\\alpha\>1\\, a sequential quadratic
programming method for \\\alpha=1\\ and a Newton method for
\\\alpha\<1\\ (see
[`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)).
The historical update rules of the BLV model are also available
(`algorithm = "linear"` and `algorithm = "quadratic"`).

``` r

a_blv_model <- blvim(cost_matrix, X, alpha = 1.1, beta = 1 / 500000, Z)
a_blv_model
#> Spatial interaction model with 30 origin locations and 20 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.1 and inverse cost scale (beta) =
#> 2e-06
#> ℹ The BLV model converged after 2 iterations.
```

Note that we start with some initial values of the attractiveness, but
the final values are different. These final values can be obtained using
the
[`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)
function (and visualised here using a bar plot).

``` r

par(mar = c(0.1, 4, 1, 0))
a_final_Z <- attractiveness(a_blv_model)
barplot(a_final_Z)
```

![A bar plot representation of the attractivenesses of the destination
locations. Only one bar is visible: Vaulx-en-Velin dominates the
destination locations.](reference/figures/README-a_blv_Z-1.png) In this
particular example, one destination location acts as a global attractor
of all the flows. This pattern is also visible in the final flow matrix.

``` r

autoplot(a_blv_model) +
  scale_fill_gradient(low = "white", high = "black")
```

![A matrix representation of the flows. The matrix has only one black
column, showing that all the flow goes to
Vaulx-en-Velin.](reference/figures/README-a_blv_flow-1.png)

The
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
function can also be used to show the destination flows or the
attractiveness values:

``` r

autoplot(a_blv_model, "attractiveness", with_names = TRUE)
```

![A bar plot representation of the attractivenesses of the destination
locations. Only one bar is visible: Vaulx-en-Velin dominates the
destination locations.](reference/figures/README-a_blv_Z_ggplot2-1.png)

Naturally, the results are strongly influenced by the parameters, as
shown in this second example.

``` r

b_blv_model <- blvim(cost_matrix, X, alpha = 1.1, beta = 1 / 50000, Z)
b_blv_model
#> Spatial interaction model with 30 origin locations and 20 destination locations
#> • Model: Wilson's production constrained
#> • Parameters: return to scale (alpha) = 1.1 and inverse cost scale (beta) =
#> 2e-05
#> ℹ The BLV model converged after 42 iterations.
```

``` r

autoplot(b_blv_model, "attractiveness", with_names = TRUE)
```

![A bar plot representation of the attractivenesses of the destination
locations. Eight out of the twenty destination locations remain
attractive. Vaulx-en-Velin is still the most attractive location, but
Cholet and Arles are quite attractive also. They are closely followed by
Saint-Ouen-sur-Seine and Saint-Quentin. Then the graph shows a set of
three remaining attractive destinations but with small values (about
1.3, compared to more than 3.5 for the other locations). The cities are
Albi, Cagnes-sur-Mer and
Vannes.](reference/figures/README-b_blv_Z-1.png)

``` r

autoplot(b_blv_model, with_names = TRUE) +
  scale_fill_gradient(low = "white", high = "black")
```

![A matrix representation of the flows. The figure shows essentially the
same things as the previous bar plot. In most of the cases, the flow
outgoing from an origin location goes to a unique destination location.
The main exception is the pair Saint-Ouen-sur-Seine and Saint-Quentin
who share incoming flows.](reference/figures/README-b_blv_flow-1.png)

`blvim` offers a collection of graphical representations that can
leverage the data associated with the origin and destination locations.
For instance, we can display the full flows using geographical
coordinates of the cities, over the country borders of [Natural
Earth](https://www.naturalearthdata.com/) given by the rnaturalearth and
rnaturalearthdata packages (when they are installed), drawn below the
flows without changing the limits of the map, which the limits of
[`coord_sf()`](https://ggplot2.tidyverse.org/reference/ggsf.html) extend
to the whole of mainland France (without Corsica, where the data have no
city).

``` r

origin_positions(b_blv_model) <- as.matrix(origins)
destination_positions(b_blv_model) <- as.matrix(destinations)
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
autoplot(b_blv_model,
  with_positions = TRUE,
  show_destination = TRUE,
  show_production = TRUE,
  cut_off = 0,
  background = country_borders
) +
  coord_sf(crs = "epsg:4326", xlim = france$longitude, ylim = france$latitude) +
  scale_fill_discrete(type = c("darkorange", "blueviolet"))
```

![A geographical representation of the flows with dots showing the
locations and arrows between them representing the flows, over the
country borders drawn in light grey. The figure tells the same story as
the previous ones. It shows in particular star patterns with a central
destination location that receives flows from all the surrounding origin
locations. The figure confirms that flows are organised in a
geographical way as most of the flow goes from one origin to its closest
destination. However, the figure also shows destination locations that
do not receive any flow, emphasising the concentration effects
associated with the return to scale
parameter.](reference/figures/README-b_blv_france-1.png)

## Where to go next

- [`vignette("tutorial")`](https://fabrice-rossi.github.io/blvim/articles/tutorial.md)
  walks through a complete analysis of the retail centres of
  Île-de-France, from the preparation of the data to the interpretation
  of the equilibria.
- [`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
  presents the graphical representations of the models (flow matrices,
  maps of the flows, attractivenesses, nodal structures) and their
  options.
- [`vignette("grid")`](https://fabrice-rossi.github.io/blvim/articles/grid.md)
  explores the parameter space systematically, with collections of
  models computed by
  [`grid_blvim()`](https://fabrice-rossi.github.io/blvim/reference/grid_blvim.md),
  variability plots and clustering.
- [`vignette("theory")`](https://fabrice-rossi.github.io/blvim/articles/theory.md),
  [`vignette("potential")`](https://fabrice-rossi.github.io/blvim/articles/potential.md)
  and
  [`vignette("stability")`](https://fabrice-rossi.github.io/blvim/articles/stability.md)
  present the model, its potential and the algorithms of
  [`blvim()`](https://fabrice-rossi.github.io/blvim/reference/blvim.md),
  and the stability of the equilibria.
- The [case study of the French
  cities](https://fabrice-rossi.github.io/blvim/articles/french-cities.html)
  on the package website applies the exploration tools to a bipartite
  model.
- The [case study of the Khabur
  Triangle](https://fabrice-rossi.github.io/blvim/articles/khabur.html)
  on the package website explores archaeological settlement data, with
  the greedy search and parallel computation on hundreds of sites.
