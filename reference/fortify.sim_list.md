# Turn a collection of spatial interaction models into a data frame

This function extracts from a collection of spatial interaction models
(represented by a `sim_list`) a data frame in a long format, with one
flow per row. This can be seen as a collection-oriented version of
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md).
The resulting data frame is used by
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
to produce summary graphics.

## Usage

``` r
# S3 method for class 'sim_list'
fortify(
  model,
  data,
  flows = c("full", "destination", "attractiveness", "nodal", "main"),
  with_names = FALSE,
  normalisation = c("none", "origin", "full"),
  with_variables = FALSE,
  main_tolerance = 0.1,
  ...
)
```

## Arguments

- model:

  a collection of spatial interaction models, a `sim_list`

- data:

  not used

- flows:

  `"full"` (default), `"destination"`, `"attractiveness"`, `"nodal"`
  (non bipartite models only) or `"main"`, see details.

- with_names:

  specifies whether the extracted data frame includes location names
  (`FALSE` by default), see details.

- normalisation:

  when `flows="full"`, the flows can be reported without normalisation
  (`normalisation="none"`, the default value) or they can be normalised,
  either to sum to one for each origin location
  (`normalisation="origin"`) or to sum to one globally
  (`normalisation="full"`).

- with_variables:

  specifies whether the extracted data frame includes the variables of
  the locations (`FALSE` by default), see details.

- main_tolerance:

  the relative tolerance of the main flows (`flows = "main"`), a single
  number in \\\[0, 1)\\ (0.1 by default), see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md).
  A warning is issued when it is given for another value of `flows`.

- ...:

  not used, must be empty (an error is raised otherwise, e.g. for a
  misspelled argument name)

## Value

a data frame, see details

## Details

The data frame produced by the method depends on the values of `flows`
and to a lesser extent on the value of `with_names`. In all cases, the
data frame has a `configuration` column that identifies from which
spatial interaction model the other values have been extracted: this is
the index of the model in the original `sim_list`. Depending on `flows`
we have the following representations:

- if `flows="full"`: this is the default case for which the full flow
  matrix of each spatial interaction model is extracted. The data frame
  contains 4 columns:

  - `origin_idx`: identifies the origin location by its index from 1 to
    the number of origin locations

  - `destination_idx`: identifies the destination location by its index
    from 1 to the number of destination locations

  - `flow`: the flow between the corresponding locations. By default
    (`normalisation="none"`), flows are not normalised. If
    `normalisation="origin"`, flows are normalised by origin location:
    the total flow originating from each origin location is normalised
    to 1. If `normalisation="full"`, this normalisation is global: the
    sum of all flows in each model is normalised to 1.

  - `configuration`: the spatial interaction model index

- if `flows="nodal"` or `flows="main"`: the data frame has the same
  structure as for `flows="full"`, but only the nodal flows (see
  [`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md),
  non bipartite models only) or the main flows (see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md),
  with the tolerance `main_tolerance`) of each model are kept, the other
  flows being set to zero, as in
  [`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md).
  The flows are not normalised. The share of the models in which each
  flow is nodal or main, represented by
  [`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md),
  is the mean of `flow > 0` over the configurations (for models with
  positive productions), e.g. with
  `stats::aggregate(flow > 0 ~ origin_idx + destination_idx, data, mean)`.

- if `flows="destination"` or `flows="attractiveness"`, the data frame
  contains 3 or 4 columns:

  - `destination_idx`: identifies the destination location by its index
    from 1 to the number of destination locations

  - `destination` or `attractiveness` depending on the value of `flows`:
    this contains either the incoming flow
    ([`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md))
    or the
    [`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)
    of the destination location, as in
    [`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)

  - `configuration`: the spatial interaction model index

  - `name`: the destination location names if `with_names=TRUE` (their
    indexes when the locations have no names; the column is not present
    if `with_names=FALSE`)

The normalisation applied when `flows="full"` can improve the
readability of the graphical representation proposed in
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
when the production constraints differ significantly from one origin
location to another.

When `with_variables` is `TRUE`, the variables of the locations (see
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md))
are added as the last columns of the data frame, as in
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md):
the variables of the origin and of the destination of each flow,
prefixed by `origin_` and `destination_`, for `flows="full"`,
`flows="nodal"` and `flows="main"`, the variables of the destination,
prefixed by `destination_`, for `flows="destination"` and
`flows="attractiveness"`.

## See also

[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md),
[`quantile.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/quantile.sim_list.md),
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md),
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md),
[`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)

## Examples

``` r
positions <- matrix(rnorm(10 * 2), ncol = 2)
distances <- as.matrix(dist(positions))
production <- rep(1, 10)
attractiveness <- c(2, rep(1, 9))
flows_1 <- blvim(distances, production, 1.5, 1, attractiveness)
flows_2 <- blvim(distances, production, 1.25, 2, attractiveness)
all_flows <- sim_list(list(flows_1, flows_2))
ggplot2::fortify(all_flows) ## somewhat similar to row-binding flows_df() results
#>     origin_idx destination_idx         flow configuration
#> 1            1               1 0.0000000000             1
#> 2            2               1 0.0000000000             1
#> 3            3               1 0.0000000000             1
#> 4            4               1 0.0000000000             1
#> 5            5               1 0.0000000000             1
#> 6            6               1 0.0000000000             1
#> 7            7               1 0.0000000000             1
#> 8            8               1 0.0000000000             1
#> 9            9               1 0.0000000000             1
#> 10          10               1 0.0000000000             1
#> 11           1               2 0.0000000000             1
#> 12           2               2 0.0000000000             1
#> 13           3               2 0.0000000000             1
#> 14           4               2 0.0000000000             1
#> 15           5               2 0.0000000000             1
#> 16           6               2 0.0000000000             1
#> 17           7               2 0.0000000000             1
#> 18           8               2 0.0000000000             1
#> 19           9               2 0.0000000000             1
#> 20          10               2 0.0000000000             1
#> 21           1               3 0.0000000000             1
#> 22           2               3 0.0000000000             1
#> 23           3               3 0.0000000000             1
#> 24           4               3 0.0000000000             1
#> 25           5               3 0.0000000000             1
#> 26           6               3 0.0000000000             1
#> 27           7               3 0.0000000000             1
#> 28           8               3 0.0000000000             1
#> 29           9               3 0.0000000000             1
#> 30          10               3 0.0000000000             1
#> 31           1               4 0.0000000000             1
#> 32           2               4 0.0000000000             1
#> 33           3               4 0.0000000000             1
#> 34           4               4 0.0000000000             1
#> 35           5               4 0.0000000000             1
#> 36           6               4 0.0000000000             1
#> 37           7               4 0.0000000000             1
#> 38           8               4 0.0000000000             1
#> 39           9               4 0.0000000000             1
#> 40          10               4 0.0000000000             1
#> 41           1               5 1.0000000000             1
#> 42           2               5 1.0000000000             1
#> 43           3               5 1.0000000000             1
#> 44           4               5 1.0000000000             1
#> 45           5               5 1.0000000000             1
#> 46           6               5 1.0000000000             1
#> 47           7               5 1.0000000000             1
#> 48           8               5 1.0000000000             1
#> 49           9               5 1.0000000000             1
#> 50          10               5 1.0000000000             1
#> 51           1               6 0.0000000000             1
#> 52           2               6 0.0000000000             1
#> 53           3               6 0.0000000000             1
#> 54           4               6 0.0000000000             1
#> 55           5               6 0.0000000000             1
#> 56           6               6 0.0000000000             1
#> 57           7               6 0.0000000000             1
#> 58           8               6 0.0000000000             1
#> 59           9               6 0.0000000000             1
#> 60          10               6 0.0000000000             1
#> 61           1               7 0.0000000000             1
#> 62           2               7 0.0000000000             1
#> 63           3               7 0.0000000000             1
#> 64           4               7 0.0000000000             1
#> 65           5               7 0.0000000000             1
#> 66           6               7 0.0000000000             1
#> 67           7               7 0.0000000000             1
#> 68           8               7 0.0000000000             1
#> 69           9               7 0.0000000000             1
#> 70          10               7 0.0000000000             1
#> 71           1               8 0.0000000000             1
#> 72           2               8 0.0000000000             1
#> 73           3               8 0.0000000000             1
#> 74           4               8 0.0000000000             1
#> 75           5               8 0.0000000000             1
#> 76           6               8 0.0000000000             1
#> 77           7               8 0.0000000000             1
#> 78           8               8 0.0000000000             1
#> 79           9               8 0.0000000000             1
#> 80          10               8 0.0000000000             1
#> 81           1               9 0.0000000000             1
#> 82           2               9 0.0000000000             1
#> 83           3               9 0.0000000000             1
#> 84           4               9 0.0000000000             1
#> 85           5               9 0.0000000000             1
#> 86           6               9 0.0000000000             1
#> 87           7               9 0.0000000000             1
#> 88           8               9 0.0000000000             1
#> 89           9               9 0.0000000000             1
#> 90          10               9 0.0000000000             1
#> 91           1              10 0.0000000000             1
#> 92           2              10 0.0000000000             1
#> 93           3              10 0.0000000000             1
#> 94           4              10 0.0000000000             1
#> 95           5              10 0.0000000000             1
#> 96           6              10 0.0000000000             1
#> 97           7              10 0.0000000000             1
#> 98           8              10 0.0000000000             1
#> 99           9              10 0.0000000000             1
#> 100         10              10 0.0000000000             1
#> 101          1               1 0.8005042130             2
#> 102          2               1 0.1095109438             2
#> 103          3               1 0.0036133019             2
#> 104          4               1 0.0013005757             2
#> 105          5               1 0.0046354458             2
#> 106          6               1 0.0059253256             2
#> 107          7               1 0.2944925184             2
#> 108          8               1 0.0047544624             2
#> 109          9               1 0.0091254780             2
#> 110         10               1 0.2489926645             2
#> 111          1               2 0.1178994125             2
#> 112          2               2 0.7237853915             2
#> 113          3               2 0.0227694550             2
#> 114          4               2 0.0017876483             2
#> 115          5               2 0.0212780598             2
#> 116          6               2 0.0322203166             2
#> 117          7               2 0.2056614324             2
#> 118          8               2 0.0126401036             2
#> 119          9               2 0.0175494638             2
#> 120         10               2 0.3113695684             2
#> 121          1               3 0.0005775977             2
#> 122          2               3 0.0033808020             2
#> 123          3               3 0.5347424197             2
#> 124          4               3 0.0005563693             2
#> 125          5               3 0.0110048127             2
#> 126          6               3 0.0419460519             2
#> 127          7               3 0.0012302433             2
#> 128          8               3 0.0042676399             2
#> 129          9               3 0.0040263982             2
#> 130         10               3 0.0043048809             2
#> 131          1               4 0.0004099015             2
#> 132          2               4 0.0005233254             2
#> 133          3               4 0.0010969474             2
#> 134          4               4 0.9012784503             2
#> 135          5               4 0.0014308501             2
#> 136          6               4 0.0015587759             2
#> 137          7               4 0.0002065546             2
#> 138          8               4 0.0111741830             2
#> 139          9               4 0.0571016687             2
#> 140         10               4 0.0049657325             2
#> 141          1               5 0.0258661249             2
#> 142          2               5 0.1102853341             2
#> 143          3               5 0.3841504066             2
#> 144          4               5 0.0253332044             2
#> 145          5               5 0.8705492864             2
#> 146          6               5 0.8236350683             2
#> 147          7               5 0.0314187009             2
#> 148          8               5 0.2563325189             2
#> 149          9               5 0.2464470393             2
#> 150         10               5 0.2761722023             2
#> 151          1               6 0.0000000000             2
#> 152          2               6 0.0000000000             2
#> 153          3               6 0.0000000000             2
#> 154          4               6 0.0000000000             2
#> 155          5               6 0.0000000000             2
#> 156          6               6 0.0000000000             2
#> 157          7               6 0.0000000000             2
#> 158          8               6 0.0000000000             2
#> 159          9               6 0.0000000000             2
#> 160         10               6 0.0000000000             2
#> 161          1               7 0.0454036476             2
#> 162          2               7 0.0294520287             2
#> 163          3               7 0.0011865506             2
#> 164          4               7 0.0001010433             2
#> 165          5               7 0.0008680902             2
#> 166          6               7 0.0013815998             2
#> 167          7               7 0.4598849167             2
#> 168          8               7 0.0005577192             2
#> 169          9               7 0.0008696117             2
#> 170         10               7 0.0226613969             2
#> 171          1               8 0.0093391028             2
#> 172          2               8 0.0230621745             2
#> 173          3               8 0.0524409187             2
#> 174          4               8 0.0696427086             2
#> 175          5               8 0.0902334551             2
#> 176          6               8 0.0933328619             2
#> 177          7               8 0.0071056338             2
#> 178          8               8 0.7102733731             2
#> 179          9               8 0.6648803403             2
#> 180         10               8 0.1315335544             2
#> 181          1               9 0.0000000000             2
#> 182          2               9 0.0000000000             2
#> 183          3               9 0.0000000000             2
#> 184          4               9 0.0000000000             2
#> 185          5               9 0.0000000000             2
#> 186          6               9 0.0000000000             2
#> 187          7               9 0.0000000000             2
#> 188          8               9 0.0000000000             2
#> 189          9               9 0.0000000000             2
#> 190         10               9 0.0000000000             2
#> 191          1              10 0.0000000000             2
#> 192          2              10 0.0000000000             2
#> 193          3              10 0.0000000000             2
#> 194          4              10 0.0000000000             2
#> 195          5              10 0.0000000000             2
#> 196          6              10 0.0000000000             2
#> 197          7              10 0.0000000000             2
#> 198          8              10 0.0000000000             2
#> 199          9              10 0.0000000000             2
#> 200         10              10 0.0000000000             2
ggplot2::fortify(all_flows, flows = "destination")
#>    destination_idx destination configuration
#> 1                1   0.0000000             1
#> 2                1   1.4828549             2
#> 3                2   0.0000000             1
#> 4                2   1.4669609             2
#> 5                3   0.0000000             1
#> 6                3   0.6060372             2
#> 7                4   0.0000000             1
#> 8                4   0.9797464             2
#> 9                5  10.0000000             1
#> 10               5   3.0501899             2
#> 11               6   0.0000000             1
#> 12               6   0.0000000             2
#> 13               7   0.0000000             1
#> 14               7   0.5623666             2
#> 15               8   0.0000000             1
#> 16               8   1.8518441             2
#> 17               9   0.0000000             1
#> 18               9   0.0000000             2
#> 19              10   0.0000000             1
#> 20              10   0.0000000             2
destination_names(all_flows) <- letters[1:10]
ggplot2::fortify(all_flows, flows = "attractiveness", with_names = TRUE)
#>    destination_idx attractiveness configuration name
#> 1                1      0.0000000             1    a
#> 2                1      1.4828546             2    a
#> 3                2      0.0000000             1    b
#> 4                2      1.4669614             2    b
#> 5                3      0.0000000             1    c
#> 6                3      0.6060374             2    c
#> 7                4      0.0000000             1    d
#> 8                4      0.9797477             2    d
#> 9                5     10.0000000             1    e
#> 10               5      3.0501866             2    e
#> 11               6      0.0000000             1    f
#> 12               6      0.0000000             2    f
#> 13               7      0.0000000             1    g
#> 14               7      0.5623664             2    g
#> 15               8      0.0000000             1    h
#> 16               8      1.8518458             2    h
#> 17               9      0.0000000             1    i
#> 18               9      0.0000000             2    i
#> 19              10      0.0000000             1    j
#> 20              10      0.0000000             2    j
destination_variables(all_flows) <- data.frame(group = rep(1:2, each = 5))
ggplot2::fortify(all_flows, flows = "destination", with_variables = TRUE)
#>    destination_idx destination configuration destination_group
#> 1                1   0.0000000             1                 1
#> 2                1   1.4828549             2                 1
#> 3                2   0.0000000             1                 1
#> 4                2   1.4669609             2                 1
#> 5                3   0.0000000             1                 1
#> 6                3   0.6060372             2                 1
#> 7                4   0.0000000             1                 1
#> 8                4   0.9797464             2                 1
#> 9                5  10.0000000             1                 1
#> 10               5   3.0501899             2                 1
#> 11               6   0.0000000             1                 2
#> 12               6   0.0000000             2                 2
#> 13               7   0.0000000             1                 2
#> 14               7   0.5623666             2                 2
#> 15               8   0.0000000             1                 2
#> 16               8   1.8518441             2                 2
#> 17               9   0.0000000             1                 2
#> 18               9   0.0000000             2                 2
#> 19              10   0.0000000             1                 2
#> 20              10   0.0000000             2                 2
## main flows of each model
main <- ggplot2::fortify(all_flows, flows = "main")
main[main$flow > 0, ]
#>     origin_idx destination_idx      flow configuration
#> 41           1               5 1.0000000             1
#> 42           2               5 1.0000000             1
#> 43           3               5 1.0000000             1
#> 44           4               5 1.0000000             1
#> 45           5               5 1.0000000             1
#> 46           6               5 1.0000000             1
#> 47           7               5 1.0000000             1
#> 48           8               5 1.0000000             1
#> 49           9               5 1.0000000             1
#> 50          10               5 1.0000000             1
#> 101          1               1 0.8005042             2
#> 112          2               2 0.7237854             2
#> 120         10               2 0.3113696             2
#> 123          3               3 0.5347424             2
#> 134          4               4 0.9012785             2
#> 145          5               5 0.8705493             2
#> 146          6               5 0.8236351             2
#> 167          7               7 0.4598849             2
#> 178          8               8 0.7102734             2
#> 179          9               8 0.6648803             2
```
