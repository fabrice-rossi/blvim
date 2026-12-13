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
#> 1            1               1 7.380585e-01
#> 2            2               1 9.293595e-03
#> 3            3               1 2.332081e-02
#> 4            4               1 9.691150e-03
#> 5            5               1 8.452907e-03
#> 6            6               1 9.166364e-05
#> 7            7               1 5.891434e-05
#> 8            8               1 3.014290e-02
#> 9            9               1 8.255502e-03
#> 10          10               1 8.448086e-04
#> 11           1               2 1.235186e-02
#> 12           2               2 9.671721e-01
#> 13           3               2 4.514000e-03
#> 14           4               2 1.624797e-04
#> 15           5               2 1.456521e-04
#> 16           6               2 6.723220e-03
#> 17           7               2 1.207988e-05
#> 18           8               2 4.022712e-03
#> 19           9               2 1.063419e-03
#> 20          10               2 2.962371e-04
#> 21           1               3 3.045649e-02
#> 22           2               3 4.435567e-03
#> 23           3               3 9.368698e-01
#> 24           4               3 3.311183e-03
#> 25           5               3 3.277755e-03
#> 26           6               3 2.140100e-04
#> 27           7               3 2.516983e-06
#> 28           8               3 1.260264e-03
#> 29           9               3 3.406961e-04
#> 30          10               3 3.501324e-05
#> 31           1               4 0.000000e+00
#> 32           2               4 0.000000e+00
#> 33           3               4 0.000000e+00
#> 34           4               4 0.000000e+00
#> 35           5               4 0.000000e+00
#> 36           6               4 0.000000e+00
#> 37           7               4 0.000000e+00
#> 38           8               4 0.000000e+00
#> 39           9               4 0.000000e+00
#> 40          10               4 0.000000e+00
#> 41           1               5 1.061375e-01
#> 42           2               5 1.376040e-03
#> 43           3               5 3.151396e-02
#> 44           4               5 9.731293e-01
#> 45           5               5 9.810226e-01
#> 46           6               5 1.720915e-05
#> 47           7               5 1.652545e-04
#> 48           8               5 1.570575e-02
#> 49           9               5 6.481121e-03
#> 50          10               5 9.815054e-04
#> 51           1               6 1.198957e-04
#> 52           2               6 6.616604e-03
#> 53           3               6 2.143405e-04
#> 54           4               6 1.844501e-06
#> 55           5               6 1.792682e-06
#> 56           6               6 9.928754e-01
#> 57           7               6 1.082949e-07
#> 58           8               6 2.753679e-05
#> 59           9               6 7.334002e-06
#> 60          10               6 2.732232e-06
#> 61           1               7 8.005244e-05
#> 62           2               7 1.235001e-05
#> 63           3               7 2.618772e-06
#> 64           4               7 5.970999e-05
#> 65           5               7 1.788315e-05
#> 66           6               7 1.125007e-07
#> 67           7               7 9.593040e-01
#> 68           8               7 6.300727e-04
#> 69           9               7 6.449437e-04
#> 70          10               7 4.035600e-02
#> 71           1               8 0.000000e+00
#> 72           2               8 0.000000e+00
#> 73           3               8 0.000000e+00
#> 74           4               8 0.000000e+00
#> 75           5               8 0.000000e+00
#> 76           6               8 0.000000e+00
#> 77           7               8 0.000000e+00
#> 78           8               8 0.000000e+00
#> 79           9               8 0.000000e+00
#> 80          10               8 0.000000e+00
#> 81           1               9 1.118278e-01
#> 82           2               9 1.083833e-02
#> 83           3               9 3.533762e-03
#> 84           4               9 1.342054e-02
#> 85           5               9 6.991876e-03
#> 86           6               9 7.595229e-05
#> 87           7               9 6.429461e-03
#> 88           8               9 9.393207e-01
#> 89           9               9 9.748434e-01
#> 90          10               9 9.888259e-02
#> 91           1              10 9.679130e-04
#> 92           2              10 2.553693e-04
#> 93           3              10 3.071666e-05
#> 94           4              10 2.237706e-04
#> 95           5              10 8.955874e-05
#> 96           6              10 2.393256e-06
#> 97           7              10 3.402770e-02
#> 98           8              10 8.890075e-03
#> 99           9              10 8.363567e-03
#> 100         10              10 8.586011e-01
ggplot2::fortify(flows, flows = "destination")
#>    destination_idx destination
#> 1                1   0.8282107
#> 2                2   0.9964638
#> 3                3   0.9802033
#> 4                4   0.0000000
#> 5                5   2.1165302
#> 6                6   0.9998676
#> 7                7   1.0011077
#> 8                8   0.0000000
#> 9                9   2.1661644
#> 10              10   0.9114522
ggplot2::fortify(flows, flows = "attractiveness")
#>    destination_idx attractiveness
#> 1                1      0.8282107
#> 2                2      0.9964635
#> 3                3      0.9802024
#> 4                4      0.0000000
#> 5                5      2.1165304
#> 6                6      0.9998718
#> 7                7      1.0011071
#> 8                8      0.0000000
#> 9                9      2.1661622
#> 10              10      0.9114519
## positions
ggplot2::fortify(flows, flows = "attractiveness", with_positions = TRUE)
#>            X           Y destination_idx attractiveness
#> 1  0.3845437 -0.57165015               1      0.8282107
#> 2  1.0048043 -1.47028289               2      0.9964635
#> 3 -0.2859658 -1.11036644               3      0.9802024
#> 4 -0.2036744  0.02334468               5      2.1165304
#> 5  1.0724720 -2.71592529               6      0.9998718
#> 6  1.9502778  1.18528925               7      1.0011071
#> 7  1.0384046 -0.05667276               9      2.1661622
#> 8  1.7688736  0.40656451              10      0.9114519
## names and positions
ggplot2::fortify(flows,
  flows = "destination", with_positions = TRUE,
  with_names = TRUE
)
#>            X           Y destination_idx destination name
#> 1  0.3845437 -0.57165015               1   0.8282107    A
#> 2  1.0048043 -1.47028289               2   0.9964638    B
#> 3 -0.2859658 -1.11036644               3   0.9802033    C
#> 4 -0.2036744  0.02334468               5   2.1165302    E
#> 5  1.0724720 -2.71592529               6   0.9998676    F
#> 6  1.9502778  1.18528925               7   1.0011077    G
#> 7  1.0384046 -0.05667276               9   2.1661644    I
#> 8  1.7688736  0.40656451              10   0.9114522    J
ggplot2::fortify(flows, with_positions = TRUE, cut_off = 0.1)
#>             X           Y       xend        yend origin_idx destination_idx
#> 1   0.3845437 -0.57165015  0.3845437 -0.57165015          1               1
#> 2   1.0048043 -1.47028289  1.0048043 -1.47028289          2               2
#> 3  -0.2859658 -1.11036644 -0.2859658 -1.11036644          3               3
#> 4   0.3845437 -0.57165015 -0.2036744  0.02334468          1               5
#> 5  -0.2373399  0.25440339 -0.2036744  0.02334468          4               5
#> 6  -0.2036744  0.02334468 -0.2036744  0.02334468          5               5
#> 7   1.0724720 -2.71592529  1.0724720 -2.71592529          6               6
#> 8   1.9502778  1.18528925  1.9502778  1.18528925          7               7
#> 9   0.3845437 -0.57165015  1.0384046 -0.05667276          1               9
#> 10  0.9644541 -0.21975520  1.0384046 -0.05667276          8               9
#> 11  1.0384046 -0.05667276  1.0384046 -0.05667276          9               9
#> 12  1.7688736  0.40656451  1.7688736  0.40656451         10              10
#>         flow
#> 1  0.7380585
#> 2  0.9671721
#> 3  0.9368698
#> 4  0.1061375
#> 5  0.9731293
#> 6  0.9810226
#> 7  0.9928754
#> 8  0.9593040
#> 9  0.1118278
#> 10 0.9393207
#> 11 0.9748434
#> 12 0.8586011
ggplot2::fortify(flows,
  with_positions = TRUE, with_names = TRUE,
  cut_off = 0.1
)
#>             X           Y       xend        yend origin_idx destination_idx
#> 1   0.3845437 -0.57165015  0.3845437 -0.57165015          1               1
#> 2   1.0048043 -1.47028289  1.0048043 -1.47028289          2               2
#> 3  -0.2859658 -1.11036644 -0.2859658 -1.11036644          3               3
#> 4   0.3845437 -0.57165015 -0.2036744  0.02334468          1               5
#> 5  -0.2373399  0.25440339 -0.2036744  0.02334468          4               5
#> 6  -0.2036744  0.02334468 -0.2036744  0.02334468          5               5
#> 7   1.0724720 -2.71592529  1.0724720 -2.71592529          6               6
#> 8   1.9502778  1.18528925  1.9502778  1.18528925          7               7
#> 9   0.3845437 -0.57165015  1.0384046 -0.05667276          1               9
#> 10  0.9644541 -0.21975520  1.0384046 -0.05667276          8               9
#> 11  1.0384046 -0.05667276  1.0384046 -0.05667276          9               9
#> 12  1.7688736  0.40656451  1.7688736  0.40656451         10              10
#>         flow origin_name destination_name
#> 1  0.7380585           A                A
#> 2  0.9671721           B                B
#> 3  0.9368698           C                C
#> 4  0.1061375           A                E
#> 5  0.9731293           D                E
#> 6  0.9810226           E                E
#> 7  0.9928754           F                F
#> 8  0.9593040           G                G
#> 9  0.1118278           A                I
#> 10 0.9393207           H                I
#> 11 0.9748434           I                I
#> 12 0.8586011           J                J
## variables
destination_variables(flows) <- data.frame(
  group = rep(c("a", "b"), each = 5),
  size = 1:10
)
ggplot2::fortify(flows, flows = "destination", with_variables = TRUE)
#>    destination_idx destination destination_group destination_size
#> 1                1   0.8282107                 a                1
#> 2                2   0.9964638                 a                2
#> 3                3   0.9802033                 a                3
#> 4                4   0.0000000                 a                4
#> 5                5   2.1165302                 a                5
#> 6                6   0.9998676                 b                6
#> 7                7   1.0011077                 b                7
#> 8                8   0.0000000                 b                8
#> 9                9   2.1661644                 b                9
#> 10              10   0.9114522                 b               10
ggplot2::fortify(flows, with_variables = TRUE)
#>     origin_idx destination_idx         flow destination_group destination_size
#> 1            1               1 7.380585e-01                 a                1
#> 2            2               1 9.293595e-03                 a                1
#> 3            3               1 2.332081e-02                 a                1
#> 4            4               1 9.691150e-03                 a                1
#> 5            5               1 8.452907e-03                 a                1
#> 6            6               1 9.166364e-05                 a                1
#> 7            7               1 5.891434e-05                 a                1
#> 8            8               1 3.014290e-02                 a                1
#> 9            9               1 8.255502e-03                 a                1
#> 10          10               1 8.448086e-04                 a                1
#> 11           1               2 1.235186e-02                 a                2
#> 12           2               2 9.671721e-01                 a                2
#> 13           3               2 4.514000e-03                 a                2
#> 14           4               2 1.624797e-04                 a                2
#> 15           5               2 1.456521e-04                 a                2
#> 16           6               2 6.723220e-03                 a                2
#> 17           7               2 1.207988e-05                 a                2
#> 18           8               2 4.022712e-03                 a                2
#> 19           9               2 1.063419e-03                 a                2
#> 20          10               2 2.962371e-04                 a                2
#> 21           1               3 3.045649e-02                 a                3
#> 22           2               3 4.435567e-03                 a                3
#> 23           3               3 9.368698e-01                 a                3
#> 24           4               3 3.311183e-03                 a                3
#> 25           5               3 3.277755e-03                 a                3
#> 26           6               3 2.140100e-04                 a                3
#> 27           7               3 2.516983e-06                 a                3
#> 28           8               3 1.260264e-03                 a                3
#> 29           9               3 3.406961e-04                 a                3
#> 30          10               3 3.501324e-05                 a                3
#> 31           1               4 0.000000e+00                 a                4
#> 32           2               4 0.000000e+00                 a                4
#> 33           3               4 0.000000e+00                 a                4
#> 34           4               4 0.000000e+00                 a                4
#> 35           5               4 0.000000e+00                 a                4
#> 36           6               4 0.000000e+00                 a                4
#> 37           7               4 0.000000e+00                 a                4
#> 38           8               4 0.000000e+00                 a                4
#> 39           9               4 0.000000e+00                 a                4
#> 40          10               4 0.000000e+00                 a                4
#> 41           1               5 1.061375e-01                 a                5
#> 42           2               5 1.376040e-03                 a                5
#> 43           3               5 3.151396e-02                 a                5
#> 44           4               5 9.731293e-01                 a                5
#> 45           5               5 9.810226e-01                 a                5
#> 46           6               5 1.720915e-05                 a                5
#> 47           7               5 1.652545e-04                 a                5
#> 48           8               5 1.570575e-02                 a                5
#> 49           9               5 6.481121e-03                 a                5
#> 50          10               5 9.815054e-04                 a                5
#> 51           1               6 1.198957e-04                 b                6
#> 52           2               6 6.616604e-03                 b                6
#> 53           3               6 2.143405e-04                 b                6
#> 54           4               6 1.844501e-06                 b                6
#> 55           5               6 1.792682e-06                 b                6
#> 56           6               6 9.928754e-01                 b                6
#> 57           7               6 1.082949e-07                 b                6
#> 58           8               6 2.753679e-05                 b                6
#> 59           9               6 7.334002e-06                 b                6
#> 60          10               6 2.732232e-06                 b                6
#> 61           1               7 8.005244e-05                 b                7
#> 62           2               7 1.235001e-05                 b                7
#> 63           3               7 2.618772e-06                 b                7
#> 64           4               7 5.970999e-05                 b                7
#> 65           5               7 1.788315e-05                 b                7
#> 66           6               7 1.125007e-07                 b                7
#> 67           7               7 9.593040e-01                 b                7
#> 68           8               7 6.300727e-04                 b                7
#> 69           9               7 6.449437e-04                 b                7
#> 70          10               7 4.035600e-02                 b                7
#> 71           1               8 0.000000e+00                 b                8
#> 72           2               8 0.000000e+00                 b                8
#> 73           3               8 0.000000e+00                 b                8
#> 74           4               8 0.000000e+00                 b                8
#> 75           5               8 0.000000e+00                 b                8
#> 76           6               8 0.000000e+00                 b                8
#> 77           7               8 0.000000e+00                 b                8
#> 78           8               8 0.000000e+00                 b                8
#> 79           9               8 0.000000e+00                 b                8
#> 80          10               8 0.000000e+00                 b                8
#> 81           1               9 1.118278e-01                 b                9
#> 82           2               9 1.083833e-02                 b                9
#> 83           3               9 3.533762e-03                 b                9
#> 84           4               9 1.342054e-02                 b                9
#> 85           5               9 6.991876e-03                 b                9
#> 86           6               9 7.595229e-05                 b                9
#> 87           7               9 6.429461e-03                 b                9
#> 88           8               9 9.393207e-01                 b                9
#> 89           9               9 9.748434e-01                 b                9
#> 90          10               9 9.888259e-02                 b                9
#> 91           1              10 9.679130e-04                 b               10
#> 92           2              10 2.553693e-04                 b               10
#> 93           3              10 3.071666e-05                 b               10
#> 94           4              10 2.237706e-04                 b               10
#> 95           5              10 8.955874e-05                 b               10
#> 96           6              10 2.393256e-06                 b               10
#> 97           7              10 3.402770e-02                 b               10
#> 98           8              10 8.890075e-03                 b               10
#> 99           9              10 8.363567e-03                 b               10
#> 100         10              10 8.586011e-01                 b               10
## main flows
ggplot2::fortify(flows, flows = "main", with_positions = TRUE)
#>             X           Y       xend        yend origin_idx destination_idx
#> 1   0.3845437 -0.57165015  0.3845437 -0.57165015          1               1
#> 2   1.0048043 -1.47028289  1.0048043 -1.47028289          2               2
#> 3  -0.2859658 -1.11036644 -0.2859658 -1.11036644          3               3
#> 4  -0.2373399  0.25440339 -0.2036744  0.02334468          4               5
#> 5  -0.2036744  0.02334468 -0.2036744  0.02334468          5               5
#> 6   1.0724720 -2.71592529  1.0724720 -2.71592529          6               6
#> 7   1.9502778  1.18528925  1.9502778  1.18528925          7               7
#> 8   0.9644541 -0.21975520  1.0384046 -0.05667276          8               9
#> 9   1.0384046 -0.05667276  1.0384046 -0.05667276          9               9
#> 10  1.7688736  0.40656451  1.7688736  0.40656451         10              10
#>         flow
#> 1  0.7380585
#> 2  0.9671721
#> 3  0.9368698
#> 4  0.9731293
#> 5  0.9810226
#> 6  0.9928754
#> 7  0.9593040
#> 8  0.9393207
#> 9  0.9748434
#> 10 0.8586011
```
