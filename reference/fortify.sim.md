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
  flows = c("full", "destination", "attractiveness", "nodal", "main"),
  with_names = FALSE,
  with_positions = FALSE,
  cut_off = 100 * .Machine$double.eps^0.5,
  with_variables = FALSE,
  main_tolerance = 0.1,
  ...
)
```

## Arguments

- model:

  a spatial interaction model object

- data:

  not used

- flows:

  `"full"` (default), `"destination"`, `"attractiveness"`, `"nodal"`
  (non bipartite models only) or `"main"`, see details.

- with_names:

  specifies whether the extracted data frame includes location names
  (`FALSE` by default): the names of the destination locations for
  `"destination"` and `"attractiveness"`, the names of the origin and of
  the destination locations for `"full"`, `"nodal"` and `"main"`

- with_positions:

  specifies whether the extracted data frame is based on location
  positions (`FALSE` by default)

- cut_off:

  cut-off limit for inclusion of a flow row in the final data frame,
  absolute, in the unit of the extracted values. The default value,
  `100 * sqrt(.Machine$double.eps)` (about 1.5e-6), only removes the
  numerical zeros, such as the inactive destinations.

- with_variables:

  specifies whether the extracted data frame includes the variables of
  the locations (`FALSE` by default), see details

- main_tolerance:

  the relative tolerance of the main flows (`flows = "main"`), a single
  number in \\\[0, 1)\\ (0.1 by default): the main flows of an origin
  are its flows that are at least `1 - main_tolerance` times its largest
  flow, see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md).
  A warning is issued when it is given for another representation.

- ...:

  not used, must be empty (an error is raised otherwise, e.g. for a
  misspelled argument name)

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
  extracted, with one row per pair of locations (including the flows of
  the locations to themselves in non bipartite models), in the order of
  the flow matrix (origins varying first). The data frame has three or
  five columns, as the data frame produced by
  [`flows_df()`](https://fabrice-rossi.github.io/blvim/reference/flows_df.md):

  - `origin_idx`: identifies the origin location by its index from 1 to
    the number of origin locations

  - `destination_idx`: identifies the destination location by its index
    from 1 to the number of destination locations

  - `flow`: the flow between the corresponding locations

  - `origin_name` and `destination_name`: the names of the origin and of
    the destination locations if `with_names` is `TRUE` (their indexes
    when the locations have no names)

  [`flows_df()`](https://fabrice-rossi.github.io/blvim/reference/flows_df.md)
  gives more control over the extraction outside of simple graphical
  representations.

- `"destination"`: the data frame has one row per destination location,
  in their order, and two or three columns:

  - `destination_idx`: identifies the destination location by its index
    from 1 to the number of destination locations

  - `destination`: the incoming flows (see
    [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md))

  - `name`: the name of the destination location if `with_names` is
    `TRUE` (its index when the locations have no names)

- `"attractiveness"`: the data frame also has two or three columns,
  `destination_idx` and `name` as in the previous case and
  `attractiveness` which contains the attractivenesses of the
  destinations (see
  [`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)).

- `"nodal"`: the data frame has the same structure as for `"full"`, but
  only the nodal flows are kept, the other flows being set to zero. The
  nodal flows are the largest flows of the locations that are not
  terminals, according to Nystuen and Dacey's definition (see
  [`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md)
  and
  [`terminals()`](https://fabrice-rossi.github.io/blvim/reference/terminals.md)).
  They are only defined for non bipartite models.

- `"main"`: the data frame has the same structure as for `"full"`, but
  only the main flows are kept, the other flows being set to zero. The
  main flows of an origin are its flows that are at least
  `1 - main_tolerance` times its largest flow (see
  [`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md)),
  including the flow of a location to itself in non bipartite models.
  They are defined for all the models.

When the `with_positions` parameter is `TRUE`, the location positions
([`location_positions()`](https://fabrice-rossi.github.io/blvim/reference/location_positions.md))
are used to produce more "geographically informed" extractions. Note
that if no positions are known for the locations, using
`with_positions = TRUE` is an error. Depending on `flows` we have the
following representations:

- `"full"`: this is the default case for which the full flow matrix is
  extracted. Positions for both origin and destination locations are
  needed. The data frame contains the coordinates of the locations
  followed by the columns of the case without positions, in seven or
  nine columns:

  - the first two columns are the coordinates of the origin locations.
    Their names are the names of the columns of the positions
    (`colnames(origin_positions(model))`) or `"x"` and `"y"`, when such
    names are not specified

  - `xend` and `yend` are the coordinates of the destination locations

  - `origin_idx`, `destination_idx`, `flow` and, if `with_names` is
    `TRUE`, `origin_name` and `destination_name`, as without positions

  The flows of the locations to themselves are kept (as zero length
  segments) in non bipartite models, while
  [`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md)
  does not draw them.

- `"nodal"` and `"main"`: the data frame has the same structure as for
  `"full"`, but contains only the nodal or main flows (see above). As
  the other flows are zero, they are excluded by the `cut_off`. The main
  flows of the locations to themselves are kept (as zero length
  segments), as for `"full"`.

- `"destination"` and `"attractiveness"` both produce a data frame with
  four or five columns: the first two columns are the coordinates of the
  destination locations, named after the columns of their positions
  (`colnames(destination_positions(model))`) or `"x"` and `"y"`, when
  such names are not specified, followed by the columns of the case
  without positions: `destination_idx`, the values (`destination` for
  the incoming flows, `attractiveness` for the attractivenesses) and, if
  `with_names` is `TRUE`, `name`.

In the position-based data frames, rows are excluded from the returned
data frames when the flows they represent are small, i.e. when they are
smaller than the `cut_off` value. All the data frames have plain row
names (from 1 to the number of rows), with and without positions: the
locations are identified by `origin_idx` and `destination_idx`.

When `with_variables` is `TRUE`, the variables of the locations (see
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md))
are added as the last columns of the data frame, named after the
variables prefixed by `origin_` or `destination_`: for `"full"`,
`"nodal"` and `"main"`, the variables of the origin and of the
destination of each flow (e.g. `origin_region` and `destination_region`
for a `region` variable), for `"destination"` and `"attractiveness"`,
the variables of the destination (e.g. `destination_region`). The
function aborts when the locations have no variables (for the individual
flows, when neither the origins nor the destinations have variables),
and when the column of a variable would replace another column, for
instance a `name` variable with `with_names = TRUE` for `"full"`
(`origin_name` and `destination_name`), or an `idx` variable
(`origin_idx` and `destination_idx`).

## See also

[`autoplot.sim()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim.md),
[`flows_df()`](https://fabrice-rossi.github.io/blvim/reference/flows_df.md),
[`fortify.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_list.md),
[`nd_graph()`](https://fabrice-rossi.github.io/blvim/reference/nd_graph.md),
[`main_flows()`](https://fabrice-rossi.github.io/blvim/reference/main_flows.md),
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md)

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
#>     origin_idx destination_idx         flow
#> 1            1               1 9.961026e-01
#> 2            2               1 1.021382e-04
#> 3            3               1 1.671913e-06
#> 4            4               1 7.573225e-06
#> 5            5               1 1.301418e-03
#> 6            6               1 2.220324e-04
#> 7            7               1 1.217942e-08
#> 8            8               1 8.520726e-04
#> 9            9               1 6.301210e-05
#> 10          10               1 2.123998e-04
#> 11           1               2 3.802754e-05
#> 12           2               2 5.375232e-01
#> 13           3               2 5.530497e-03
#> 14           4               2 1.365181e-02
#> 15           5               2 5.646188e-03
#> 16           6               2 4.926802e-03
#> 17           7               2 5.441572e-05
#> 18           8               2 3.646666e-05
#> 19           9               2 8.398088e-03
#> 20          10               2 9.218589e-03
#> 21           1               3 1.687447e-06
#> 22           2               3 1.499238e-02
#> 23           3               3 9.592154e-01
#> 24           4               3 4.403925e-03
#> 25           5               3 1.577651e-04
#> 26           6               3 1.414841e-04
#> 27           7               3 6.651759e-03
#> 28           8               3 1.246147e-05
#> 29           9               3 1.867868e-03
#> 30          10               3 1.979053e-03
#> 31           1               4 7.876593e-06
#> 32           2               4 3.813622e-02
#> 33           3               4 4.538172e-03
#> 34           4               4 9.429248e-01
#> 35           5               4 3.316764e-03
#> 36           6               4 3.284633e-03
#> 37           7               4 2.184302e-04
#> 38           8               4 2.678592e-06
#> 39           9               4 6.036823e-04
#> 40          10               4 6.540930e-04
#> 41           1               5 0.000000e+00
#> 42           2               5 0.000000e+00
#> 43           3               5 0.000000e+00
#> 44           4               5 0.000000e+00
#> 45           5               5 0.000000e+00
#> 46           6               5 0.000000e+00
#> 47           7               5 0.000000e+00
#> 48           8               5 0.000000e+00
#> 49           9               5 0.000000e+00
#> 50          10               5 0.000000e+00
#> 51           1               6 2.227989e-03
#> 52           2               6 1.327858e-01
#> 53           3               6 1.406656e-03
#> 54           4               6 3.169027e-02
#> 55           5               6 9.739283e-01
#> 56           6               6 9.822328e-01
#> 57           7               6 1.754944e-05
#> 58           8               6 1.757133e-04
#> 59           9               6 7.516759e-03
#> 60          10               6 1.243219e-02
#> 61           1               7 1.225761e-08
#> 62           2               7 1.470935e-04
#> 63           3               7 6.632836e-03
#> 64           4               7 2.113656e-04
#> 65           5               7 1.810267e-06
#> 66           6               7 1.760134e-06
#> 67           7               7 9.929005e-01
#> 68           8               7 1.129189e-07
#> 69           9               7 1.292386e-05
#> 70          10               7 1.379576e-05
#> 71           1               8 8.501556e-04
#> 72           2               8 9.772548e-05
#> 73           3               8 1.231898e-05
#> 74           4               8 2.569632e-06
#> 75           5               8 5.831144e-05
#> 76           6               8 1.747149e-05
#> 77           7               8 1.119462e-07
#> 78           8               8 9.953092e-01
#> 79           9               8 2.942475e-04
#> 80          10               8 1.207173e-03
#> 81           1               9 7.716165e-04
#> 82           2               9 2.762154e-01
#> 83           3               9 2.266247e-02
#> 84           4               9 7.107689e-03
#> 85           5               9 1.558941e-02
#> 86           6               9 9.173003e-03
#> 87           7               9 1.572500e-04
#> 88           8               9 3.611342e-03
#> 89           9               9 9.812434e-01
#> 90          10               9 9.742827e-01
#> 91           1              10 0.000000e+00
#> 92           2              10 0.000000e+00
#> 93           3              10 0.000000e+00
#> 94           4              10 0.000000e+00
#> 95           5              10 0.000000e+00
#> 96           6              10 0.000000e+00
#> 97           7              10 0.000000e+00
#> 98           8              10 0.000000e+00
#> 99           9              10 0.000000e+00
#> 100         10              10 0.000000e+00
ggplot2::fortify(flows, flows = "destination")
#>    destination_idx destination
#> 1                1   0.9988650
#> 2                2   0.5850241
#> 3                3   0.9894238
#> 4                4   0.9936874
#> 5                5   0.0000000
#> 6                6   2.1444141
#> 7                7   0.9999222
#> 8                8   0.9978492
#> 9                9   2.2908143
#> 10              10   0.0000000
ggplot2::fortify(flows, flows = "attractiveness")
#>    destination_idx attractiveness
#> 1                1      0.9988639
#> 2                2      0.5850245
#> 3                3      0.9894242
#> 4                4      0.9936875
#> 5                5      0.0000000
#> 6                6      2.1444141
#> 7                7      0.9999232
#> 8                8      0.9978492
#> 9                9      2.2908135
#> 10              10      0.0000000
## positions
ggplot2::fortify(flows, flows = "attractiveness", with_positions = TRUE)
#>            X           Y destination_idx attractiveness
#> 1  0.2833136  1.76887362               1      0.9988639
#> 2  0.3845437 -0.57165015               2      0.5850245
#> 3  1.0048043 -1.47028289               3      0.9894242
#> 4 -0.2859658 -1.11036644               4      0.9936875
#> 5 -0.2036744  0.02334468               6      2.1444141
#> 6  1.0724720 -2.71592529               7      0.9999232
#> 7  1.9502778  1.18528925               8      0.9978492
#> 8  0.9644541 -0.21975520               9      2.2908135
## names and positions
ggplot2::fortify(flows,
  flows = "destination", with_positions = TRUE,
  with_names = TRUE
)
#>            X           Y destination_idx destination name
#> 1  0.2833136  1.76887362               1   0.9988650    A
#> 2  0.3845437 -0.57165015               2   0.5850241    B
#> 3  1.0048043 -1.47028289               3   0.9894238    C
#> 4 -0.2859658 -1.11036644               4   0.9936874    D
#> 5 -0.2036744  0.02334468               6   2.1444141    F
#> 6  1.0724720 -2.71592529               7   0.9999222    G
#> 7  1.9502778  1.18528925               8   0.9978492    H
#> 8  0.9644541 -0.21975520               9   2.2908143    I
ggplot2::fortify(flows, with_positions = TRUE, cut_off = 0.1)
#>             X           Y       xend        yend origin_idx destination_idx
#> 1   0.2833136  1.76887362  0.2833136  1.76887362          1               1
#> 2   0.3845437 -0.57165015  0.3845437 -0.57165015          2               2
#> 3   1.0048043 -1.47028289  1.0048043 -1.47028289          3               3
#> 4  -0.2859658 -1.11036644 -0.2859658 -1.11036644          4               4
#> 5   0.3845437 -0.57165015 -0.2036744  0.02334468          2               6
#> 6  -0.2373399  0.25440339 -0.2036744  0.02334468          5               6
#> 7  -0.2036744  0.02334468 -0.2036744  0.02334468          6               6
#> 8   1.0724720 -2.71592529  1.0724720 -2.71592529          7               7
#> 9   1.9502778  1.18528925  1.9502778  1.18528925          8               8
#> 10  0.3845437 -0.57165015  0.9644541 -0.21975520          2               9
#> 11  0.9644541 -0.21975520  0.9644541 -0.21975520          9               9
#> 12  1.0384046 -0.05667276  0.9644541 -0.21975520         10               9
#>         flow
#> 1  0.9961026
#> 2  0.5375232
#> 3  0.9592154
#> 4  0.9429248
#> 5  0.1327858
#> 6  0.9739283
#> 7  0.9822328
#> 8  0.9929005
#> 9  0.9953092
#> 10 0.2762154
#> 11 0.9812434
#> 12 0.9742827
ggplot2::fortify(flows,
  with_positions = TRUE, with_names = TRUE,
  cut_off = 0.1
)
#>             X           Y       xend        yend origin_idx destination_idx
#> 1   0.2833136  1.76887362  0.2833136  1.76887362          1               1
#> 2   0.3845437 -0.57165015  0.3845437 -0.57165015          2               2
#> 3   1.0048043 -1.47028289  1.0048043 -1.47028289          3               3
#> 4  -0.2859658 -1.11036644 -0.2859658 -1.11036644          4               4
#> 5   0.3845437 -0.57165015 -0.2036744  0.02334468          2               6
#> 6  -0.2373399  0.25440339 -0.2036744  0.02334468          5               6
#> 7  -0.2036744  0.02334468 -0.2036744  0.02334468          6               6
#> 8   1.0724720 -2.71592529  1.0724720 -2.71592529          7               7
#> 9   1.9502778  1.18528925  1.9502778  1.18528925          8               8
#> 10  0.3845437 -0.57165015  0.9644541 -0.21975520          2               9
#> 11  0.9644541 -0.21975520  0.9644541 -0.21975520          9               9
#> 12  1.0384046 -0.05667276  0.9644541 -0.21975520         10               9
#>         flow origin_name destination_name
#> 1  0.9961026           A                A
#> 2  0.5375232           B                B
#> 3  0.9592154           C                C
#> 4  0.9429248           D                D
#> 5  0.1327858           B                F
#> 6  0.9739283           E                F
#> 7  0.9822328           F                F
#> 8  0.9929005           G                G
#> 9  0.9953092           H                H
#> 10 0.2762154           B                I
#> 11 0.9812434           I                I
#> 12 0.9742827           J                I
## variables
destination_variables(flows) <- data.frame(
  group = rep(c("a", "b"), each = 5),
  size = 1:10
)
ggplot2::fortify(flows, flows = "destination", with_variables = TRUE)
#>    destination_idx destination destination_group destination_size
#> 1                1   0.9988650                 a                1
#> 2                2   0.5850241                 a                2
#> 3                3   0.9894238                 a                3
#> 4                4   0.9936874                 a                4
#> 5                5   0.0000000                 a                5
#> 6                6   2.1444141                 b                6
#> 7                7   0.9999222                 b                7
#> 8                8   0.9978492                 b                8
#> 9                9   2.2908143                 b                9
#> 10              10   0.0000000                 b               10
ggplot2::fortify(flows, with_variables = TRUE)
#>     origin_idx destination_idx         flow destination_group destination_size
#> 1            1               1 9.961026e-01                 a                1
#> 2            2               1 1.021382e-04                 a                1
#> 3            3               1 1.671913e-06                 a                1
#> 4            4               1 7.573225e-06                 a                1
#> 5            5               1 1.301418e-03                 a                1
#> 6            6               1 2.220324e-04                 a                1
#> 7            7               1 1.217942e-08                 a                1
#> 8            8               1 8.520726e-04                 a                1
#> 9            9               1 6.301210e-05                 a                1
#> 10          10               1 2.123998e-04                 a                1
#> 11           1               2 3.802754e-05                 a                2
#> 12           2               2 5.375232e-01                 a                2
#> 13           3               2 5.530497e-03                 a                2
#> 14           4               2 1.365181e-02                 a                2
#> 15           5               2 5.646188e-03                 a                2
#> 16           6               2 4.926802e-03                 a                2
#> 17           7               2 5.441572e-05                 a                2
#> 18           8               2 3.646666e-05                 a                2
#> 19           9               2 8.398088e-03                 a                2
#> 20          10               2 9.218589e-03                 a                2
#> 21           1               3 1.687447e-06                 a                3
#> 22           2               3 1.499238e-02                 a                3
#> 23           3               3 9.592154e-01                 a                3
#> 24           4               3 4.403925e-03                 a                3
#> 25           5               3 1.577651e-04                 a                3
#> 26           6               3 1.414841e-04                 a                3
#> 27           7               3 6.651759e-03                 a                3
#> 28           8               3 1.246147e-05                 a                3
#> 29           9               3 1.867868e-03                 a                3
#> 30          10               3 1.979053e-03                 a                3
#> 31           1               4 7.876593e-06                 a                4
#> 32           2               4 3.813622e-02                 a                4
#> 33           3               4 4.538172e-03                 a                4
#> 34           4               4 9.429248e-01                 a                4
#> 35           5               4 3.316764e-03                 a                4
#> 36           6               4 3.284633e-03                 a                4
#> 37           7               4 2.184302e-04                 a                4
#> 38           8               4 2.678592e-06                 a                4
#> 39           9               4 6.036823e-04                 a                4
#> 40          10               4 6.540930e-04                 a                4
#> 41           1               5 0.000000e+00                 a                5
#> 42           2               5 0.000000e+00                 a                5
#> 43           3               5 0.000000e+00                 a                5
#> 44           4               5 0.000000e+00                 a                5
#> 45           5               5 0.000000e+00                 a                5
#> 46           6               5 0.000000e+00                 a                5
#> 47           7               5 0.000000e+00                 a                5
#> 48           8               5 0.000000e+00                 a                5
#> 49           9               5 0.000000e+00                 a                5
#> 50          10               5 0.000000e+00                 a                5
#> 51           1               6 2.227989e-03                 b                6
#> 52           2               6 1.327858e-01                 b                6
#> 53           3               6 1.406656e-03                 b                6
#> 54           4               6 3.169027e-02                 b                6
#> 55           5               6 9.739283e-01                 b                6
#> 56           6               6 9.822328e-01                 b                6
#> 57           7               6 1.754944e-05                 b                6
#> 58           8               6 1.757133e-04                 b                6
#> 59           9               6 7.516759e-03                 b                6
#> 60          10               6 1.243219e-02                 b                6
#> 61           1               7 1.225761e-08                 b                7
#> 62           2               7 1.470935e-04                 b                7
#> 63           3               7 6.632836e-03                 b                7
#> 64           4               7 2.113656e-04                 b                7
#> 65           5               7 1.810267e-06                 b                7
#> 66           6               7 1.760134e-06                 b                7
#> 67           7               7 9.929005e-01                 b                7
#> 68           8               7 1.129189e-07                 b                7
#> 69           9               7 1.292386e-05                 b                7
#> 70          10               7 1.379576e-05                 b                7
#> 71           1               8 8.501556e-04                 b                8
#> 72           2               8 9.772548e-05                 b                8
#> 73           3               8 1.231898e-05                 b                8
#> 74           4               8 2.569632e-06                 b                8
#> 75           5               8 5.831144e-05                 b                8
#> 76           6               8 1.747149e-05                 b                8
#> 77           7               8 1.119462e-07                 b                8
#> 78           8               8 9.953092e-01                 b                8
#> 79           9               8 2.942475e-04                 b                8
#> 80          10               8 1.207173e-03                 b                8
#> 81           1               9 7.716165e-04                 b                9
#> 82           2               9 2.762154e-01                 b                9
#> 83           3               9 2.266247e-02                 b                9
#> 84           4               9 7.107689e-03                 b                9
#> 85           5               9 1.558941e-02                 b                9
#> 86           6               9 9.173003e-03                 b                9
#> 87           7               9 1.572500e-04                 b                9
#> 88           8               9 3.611342e-03                 b                9
#> 89           9               9 9.812434e-01                 b                9
#> 90          10               9 9.742827e-01                 b                9
#> 91           1              10 0.000000e+00                 b               10
#> 92           2              10 0.000000e+00                 b               10
#> 93           3              10 0.000000e+00                 b               10
#> 94           4              10 0.000000e+00                 b               10
#> 95           5              10 0.000000e+00                 b               10
#> 96           6              10 0.000000e+00                 b               10
#> 97           7              10 0.000000e+00                 b               10
#> 98           8              10 0.000000e+00                 b               10
#> 99           9              10 0.000000e+00                 b               10
#> 100         10              10 0.000000e+00                 b               10
## main flows
ggplot2::fortify(flows, flows = "main", with_positions = TRUE)
#>             X           Y       xend        yend origin_idx destination_idx
#> 1   0.2833136  1.76887362  0.2833136  1.76887362          1               1
#> 2   0.3845437 -0.57165015  0.3845437 -0.57165015          2               2
#> 3   1.0048043 -1.47028289  1.0048043 -1.47028289          3               3
#> 4  -0.2859658 -1.11036644 -0.2859658 -1.11036644          4               4
#> 5  -0.2373399  0.25440339 -0.2036744  0.02334468          5               6
#> 6  -0.2036744  0.02334468 -0.2036744  0.02334468          6               6
#> 7   1.0724720 -2.71592529  1.0724720 -2.71592529          7               7
#> 8   1.9502778  1.18528925  1.9502778  1.18528925          8               8
#> 9   0.9644541 -0.21975520  0.9644541 -0.21975520          9               9
#> 10  1.0384046 -0.05667276  0.9644541 -0.21975520         10               9
#>         flow
#> 1  0.9961026
#> 2  0.5375232
#> 3  0.9592154
#> 4  0.9429248
#> 5  0.9739283
#> 6  0.9822328
#> 7  0.9929005
#> 8  0.9953092
#> 9  0.9812434
#> 10 0.9742827
```
