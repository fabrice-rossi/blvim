# Turn a spatial interaction model into a data frame

This function extracts from a spatial interaction model different types
of data frames that can be used to produce graphical representations.
[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)
leverages this function to produce its graphical representations.

## Usage

``` r
# S3 method for class 'sim'
fortify(
  model,
  data,
  flows = c("full", "destination", "attractiveness", "nodal"),
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 100 * .Machine$double.eps^0.5,
  ...
)
```

## Arguments

- model:

  a spatial interaction model object

- data:

  not used

- flows:

  `"full"` (default), `"destination"`, `"attractiveness"` or `"nodal"`,
  see details.

- with_names:

  specifies whether the extracted data frame includes location names
  (`FALSE` by default)

- with_positions:

  specifies whether the extracted data frame is based on location
  positions (`FALSE` by default)

- cut_off:

  cut-off limit for inclusion of a flow row in the final data frame.

- ...:

  additional parameters, not used currently

## Value

a data frame, see details

## Details

The data frame produced by the method depends on the values of `flows`
and `with_positions`. The general principle is to have one row per flow,
either a single flow from an origin location to a destination location,
or an aggregated flow to a destination location. Flows are stored in one
column of the data frame, while the other columns are used to identify
origin and destination.

If `with_positions` is `FALSE` (default value), data frames are simple.
Depending on `flows`, the function extracts different data frames:

- `"full"`: this is the default case for which the full flow matrix is
  extracted. The data frame has three variables:

  - `origin`: identifies the origin location by its index from 1 to the
    number of origin locations

  - `destination`: identifies the destination location by its index from
    1 to the number of destination locations

  - `flow`: the flow between the corresponding locations It is
    recommended to use
    [`flows_df()`](https://fabrice-rossi.github.io/blvim/reference/flows_df.md)
    for more control over the extraction outside of simple graphical
    representations.

- `"destination"`: the data frame has only two or three columns:

  - `destination`: identifies the destination location by its index from
    1 to the number of destination locations

  - `flow`: the incoming flows (see
    [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md))

  - `name`: the name of the destination location if `with_names` is
    `TRUE`

- `"attractiveness"`: the data frame also has two or three columns,
  `destination` and `name` as in the previous case and `attractiveness`
  which contains the attractivenesses of the destinations (see
  [`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)).

- `"nodal"`: the data frame has the same structure as for `"full"`, but
  only the nodal flows are kept, the other flows being set to zero. The
  nodal flows are the largest flows of the locations that are not
  terminals, according to Nystuen and Dacey's definition (see
  [`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
  and
  [`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)).
  They are only defined for non bipartite models.

When the `with_positions` parameter is `TRUE`, the location positions
([`location_positions()`](https://fabrice-rossi.github.io/blvim/reference/location_positions.md))
are used to produce more "geographically informed" extractions. Note
that if no positions are known for the locations, using
`with_positions = TRUE` is an error. Depending on `flows` we have the
following representations:

- `"full"`: this is the default case for which the full flow matrix is
  extracted. Positions for both origin and destination locations are
  needed. The data frame contains five columns:

  - the first two columns are used for the coordinates of the origin
    locations (see below for the names of the columns)

  - `xend` and `yend` are used for the coordinates of the destination
    locations

  - `flow` is used for the flows

- `"nodal"`: the data frame has the same structure as for `"full"`, but
  contains only the nodal flows (see above). As the other flows are
  zero, they are excluded by the `cut_off`.

- `"destination"` and `"attractiveness"` both produce a data frame with
  three or four columns. As when `with_positions` is `FALSE`, one column
  is dedicated either to the incoming flows
  ([`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md))
  for `flows="destination"` (the name of the column is `destination`) or
  to the attractivenesses
  ([`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)),
  in which case its name is `attractiveness`. The other two columns are
  used for the positions of the destination locations. Their names are
  the names of the columns of the positions
  (`colnames(destination_positions(model))`) or `"x"` and `"y"`, when
  such names are not specified. If `with_names` is `TRUE`, a `name`
  column is included and contains the names of the destination
  locations.

In the position-based data frames, rows are excluded from the returned
data frames when the flows they represent are small, i.e. when they are
smaller than the `cut_off` value.

## See also

[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
[`flows_df()`](https://fabrice-rossi.github.io/blvim/reference/flows_df.md),
[`fortify.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_list.md),
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)

## Examples

``` r
positions <- matrix(rnorm(10 * 2), ncol = 2)
colnames(positions) <- c("X", "Y")
distances <- as.matrix(dist(positions))
production <- rep(1, 10)
attractiveness <- c(2, rep(1, 9))
flows <- blvim(distances, production, 1.5, 4, attractiveness,
  origin_data =
    list(names = LETTERS[1:10], positions = positions),
  destination_data =
    list(names = LETTERS[1:10], positions = positions)
)
ggplot2::fortify(flows)
#>     origin destination         flow
#> 1        1           1 9.994826e-01
#> 2        2           1 1.719379e-04
#> 3        3           1 3.805744e-08
#> 4        4           1 1.519297e-05
#> 5        5           1 3.034234e-04
#> 6        6           1 2.411928e-06
#> 7        7           1 2.731885e-06
#> 8        8           1 7.790997e-06
#> 9        9           1 3.062059e-07
#> 10      10           1 6.121226e-09
#> 11       1           2 1.468825e-04
#> 12       2           2 8.978040e-01
#> 13       3           2 1.662109e-05
#> 14       4           2 3.817159e-03
#> 15       5           2 7.201686e-03
#> 16       6           2 2.521923e-03
#> 17       7           2 3.770900e-03
#> 18       8           2 1.112045e-04
#> 19       9           2 1.132828e-04
#> 20      10           2 5.936344e-06
#> 21       1           3 3.484169e-07
#> 22       2           3 1.781232e-04
#> 23       3           3 9.817430e-01
#> 24       4           3 2.880961e-02
#> 25       5           3 1.060473e-03
#> 26       6           3 1.872562e-03
#> 27       7           3 2.929378e-03
#> 28       8           3 7.950507e-03
#> 29       9           3 9.375432e-01
#> 30      10           3 1.173957e-01
#> 31       1           4 0.000000e+00
#> 32       2           4 0.000000e+00
#> 33       3           4 0.000000e+00
#> 34       4           4 0.000000e+00
#> 35       5           4 0.000000e+00
#> 36       6           4 0.000000e+00
#> 37       7           4 0.000000e+00
#> 38       8           4 0.000000e+00
#> 39       9           4 0.000000e+00
#> 40      10           4 0.000000e+00
#> 41       1           5 2.852793e-04
#> 42       2           5 7.926050e-03
#> 43       3           5 1.089083e-04
#> 44       4           5 4.108585e-02
#> 45       5           5 8.694131e-01
#> 46       6           5 3.319859e-03
#> 47       7           5 3.364260e-03
#> 48       8           5 8.762102e-03
#> 49       9           5 8.767190e-04
#> 50      10           5 1.655769e-05
#> 51       1           6 7.661709e-05
#> 52       2           6 9.377665e-02
#> 53       3           6 6.497373e-03
#> 54       4           6 9.052400e-01
#> 55       5           6 1.121656e-01
#> 56       6           6 9.917820e-01
#> 57       7           6 9.893608e-01
#> 58       8           6 1.359697e-02
#> 59       9           6 4.447743e-02
#> 60      10           6 1.872093e-03
#> 61       1           7 0.000000e+00
#> 62       2           7 0.000000e+00
#> 63       3           7 0.000000e+00
#> 64       4           7 0.000000e+00
#> 65       5           7 0.000000e+00
#> 66       6           7 0.000000e+00
#> 67       7           7 0.000000e+00
#> 68       8           7 0.000000e+00
#> 69       9           7 0.000000e+00
#> 70      10           7 0.000000e+00
#> 71       1           8 8.227078e-06
#> 72       2           8 1.374601e-04
#> 73       3           8 9.170390e-04
#> 74       4           8 2.059198e-02
#> 75       5           8 9.841011e-03
#> 76       6           8 4.519947e-04
#> 77       7           8 4.828758e-04
#> 78       8           8 9.694824e-01
#> 79       9           8 5.989578e-03
#> 80      10           8 1.125323e-04
#> 81       1           9 0.000000e+00
#> 82       2           9 0.000000e+00
#> 83       3           9 0.000000e+00
#> 84       4           9 0.000000e+00
#> 85       5           9 0.000000e+00
#> 86       6           9 0.000000e+00
#> 87       7           9 0.000000e+00
#> 88       8           9 0.000000e+00
#> 89       9           9 0.000000e+00
#> 90      10           9 0.000000e+00
#> 91       1          10 5.115858e-09
#> 92       2          10 5.807652e-06
#> 93       3          10 1.071699e-02
#> 94       4          10 4.402564e-04
#> 95       5          10 1.471834e-05
#> 96       6          10 4.925454e-05
#> 97       7          10 8.908299e-05
#> 98       8          10 8.906452e-05
#> 99       9          10 1.099945e-02
#> 100     10          10 8.805972e-01
ggplot2::fortify(flows, flows = "destination")
#>   destination      flow
#> A           1 0.9999865
#> B           2 0.9155096
#> C           3 2.0794830
#> D           4 0.0000000
#> E           5 0.9351586
#> F           6 3.1588455
#> G           7 0.0000000
#> H           8 1.0080151
#> I           9 0.0000000
#> J          10 0.9030018
ggplot2::fortify(flows, flows = "attractiveness")
#>   destination attractiveness
#> A           1      0.9999873
#> B           2      0.9155092
#> C           3      2.0794821
#> D           4      0.0000000
#> E           5      0.9351583
#> F           6      3.1588468
#> G           7      0.0000000
#> H           8      1.0080147
#> I           9      0.0000000
#> J          10      0.9030016
## positions
ggplot2::fortify(flows, flows = "attractiveness", with_positions = TRUE)
#>              X          Y attractiveness
#> 1  -0.23791553 -3.2131885      0.9999873
#> 2  -1.22219333 -1.2756187      0.9155092
#> 3   0.11680621  0.7629063      2.0794821
#> 5  -0.03368478 -1.2083178      0.9351583
#> 6  -0.62232642 -0.4393227      3.1588468
#> 8   0.87144541 -0.5014424      1.0080147
#> 10 -0.18693527  1.5208809      0.9030016
## names and positions
ggplot2::fortify(flows,
  flows = "destination", with_positions = TRUE,
  with_names = TRUE
)
#>              X          Y destination name
#> 1  -0.23791553 -3.2131885   0.9999865    A
#> 2  -1.22219333 -1.2756187   0.9155096    B
#> 3   0.11680621  0.7629063   2.0794830    C
#> 5  -0.03368478 -1.2083178   0.9351586    E
#> 6  -0.62232642 -0.4393227   3.1588455    F
#> 8   0.87144541 -0.5014424   1.0080151    H
#> 10 -0.18693527  1.5208809   0.9030018    J
ggplot2::fortify(flows, with_positions = TRUE, cut_off = 0.1)
#>               X        xend          Y       yend      flow
#> 1   -0.23791553 -0.23791553 -3.2131885 -3.2131885 0.9994826
#> 12  -1.22219333 -1.22219333 -1.2756187 -1.2756187 0.8978040
#> 23   0.11680621  0.11680621  0.7629063  0.7629063 0.9817430
#> 29   0.10513802  0.11680621  0.4966126  0.7629063 0.9375432
#> 30  -0.18693527  0.11680621  1.5208809  0.7629063 0.1173957
#> 45  -0.03368478 -0.03368478 -1.2083178 -1.2083178 0.8694131
#> 54  -0.13249963 -0.62232642 -0.4068151 -0.4393227 0.9052400
#> 55  -0.03368478 -0.62232642 -1.2083178 -0.4393227 0.1121656
#> 56  -0.62232642 -0.62232642 -0.4393227 -0.4393227 0.9917820
#> 57  -0.70936346 -0.62232642 -0.3755807 -0.4393227 0.9893608
#> 78   0.87144541  0.87144541 -0.5014424 -0.5014424 0.9694824
#> 100 -0.18693527 -0.18693527  1.5208809  1.5208809 0.8805972
```
