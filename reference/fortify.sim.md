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
#> 1            1               1 9.991091e-01
#> 2            2               1 1.055957e-03
#> 3            3               1 6.424445e-05
#> 4            4               1 9.859611e-01
#> 5            5               1 9.991025e-01
#> 6            6               1 9.990481e-06
#> 7            7               1 2.293711e-02
#> 8            8               1 5.363064e-06
#> 9            9               1 2.351815e-06
#> 10          10               1 1.978407e-06
#> 11           1               2 4.112242e-05
#> 12           2               2 9.450281e-01
#> 13           3               2 4.332681e-02
#> 14           4               2 1.290202e-03
#> 15           5               2 4.686367e-05
#> 16           6               2 1.268839e-03
#> 17           7               2 8.166970e-03
#> 18           8               2 2.187993e-04
#> 19           9               2 1.031095e-05
#> 20          10               2 1.527376e-03
#> 21           1               3 2.490934e-06
#> 22           2               3 4.313709e-02
#> 23           3               3 9.469742e-01
#> 24           4               3 7.091182e-05
#> 25           5               3 2.698960e-06
#> 26           6               3 6.871422e-04
#> 27           7               3 1.213960e-03
#> 28           8               3 7.891551e-05
#> 29           9               3 1.998254e-06
#> 30          10               3 7.978445e-03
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
#> 51           1               6 4.095502e-07
#> 52           2               6 1.335656e-03
#> 53           3               6 7.265085e-04
#> 54           4               6 1.415070e-05
#> 55           5               6 6.131328e-07
#> 56           6               6 8.950803e-01
#> 57           7               6 1.445307e-05
#> 58           8               6 9.312180e-02
#> 59           9               6 1.641923e-03
#> 60          10               6 7.996192e-03
#> 61           1               7 8.464635e-04
#> 62           2               7 7.739234e-03
#> 63           3               7 1.155440e-03
#> 64           4               7 1.265179e-02
#> 65           5               7 8.466479e-04
#> 66           6               7 1.301095e-05
#> 67           7               7 9.676488e-01
#> 68           8               7 3.063003e-06
#> 69           9               7 3.035536e-07
#> 70          10               7 1.483598e-05
#> 71           1               8 2.223674e-07
#> 72           2               8 2.329548e-04
#> 73           3               8 8.439058e-05
#> 74           4               8 7.168970e-06
#> 75           5               8 3.772114e-07
#> 76           6               8 9.418655e-02
#> 77           7               8 3.441408e-06
#> 78           8               8 8.924276e-01
#> 79           9               8 1.484810e-02
#> 80          10               8 9.452897e-04
#> 81           1               9 8.731334e-08
#> 82           2               9 9.829774e-06
#> 83           3               9 1.913381e-06
#> 84           4               9 2.203125e-06
#> 85           5               9 1.893140e-07
#> 86           6               9 1.486995e-03
#> 87           7               9 3.053819e-07
#> 88           8               9 1.329505e-02
#> 89           9               9 9.834809e-01
#> 90          10               9 1.408675e-05
#> 91           1              10 7.370896e-08
#> 92           2              10 1.461228e-03
#> 93           3              10 7.666483e-03
#> 94           4              10 2.491896e-06
#> 95           5              10 8.980201e-08
#> 96           6              10 7.267199e-03
#> 97           7              10 1.497792e-05
#> 98           8              10 8.493981e-04
#> 99           9              10 1.413638e-05
#> 100         10              10 9.815218e-01
ggplot2::fortify(flows, flows = "destination")
#>    destination_idx destination
#> 1                1   3.0082497
#> 2                2   1.0009253
#> 3                3   1.0001479
#> 4                4   0.0000000
#> 5                5   0.0000000
#> 6                6   0.9999320
#> 7                7   0.9909196
#> 8                8   1.0027361
#> 9                9   0.9982915
#> 10              10   0.9987979
ggplot2::fortify(flows, flows = "attractiveness")
#>    destination_idx attractiveness
#> 1                1      3.0082490
#> 2                2      1.0009258
#> 3                3      1.0001483
#> 4                4      0.0000000
#> 5                5      0.0000000
#> 6                6      0.9999318
#> 7                7      0.9909200
#> 8                8      1.0027359
#> 9                9      0.9982912
#> 10              10      0.9987980
## positions
ggplot2::fortify(flows, flows = "attractiveness", with_positions = TRUE)
#>            X          Y destination_idx attractiveness
#> 1 -1.6792916  1.2041775               1      3.0082490
#> 2  0.3601695  0.6559750               2      1.0009258
#> 3  1.1094797  0.8393260               3      1.0001483
#> 4  0.7937032 -0.9257632               6      0.9999318
#> 5 -0.3846382  1.5936172               7      0.9909200
#> 6  0.5148660 -1.4159669               8      1.0027359
#> 7 -0.2373850 -2.1484700               9      0.9982912
#> 8  1.7415105 -0.1849701              10      0.9987980
## names and positions
ggplot2::fortify(flows,
  flows = "destination", with_positions = TRUE,
  with_names = TRUE
)
#>            X          Y destination_idx destination name
#> 1 -1.6792916  1.2041775               1   3.0082497    A
#> 2  0.3601695  0.6559750               2   1.0009253    B
#> 3  1.1094797  0.8393260               3   1.0001479    C
#> 4  0.7937032 -0.9257632               6   0.9999320    F
#> 5 -0.3846382  1.5936172               7   0.9909196    G
#> 6  0.5148660 -1.4159669               8   1.0027361    H
#> 7 -0.2373850 -2.1484700               9   0.9982915    I
#> 8  1.7415105 -0.1849701              10   0.9987979    J
ggplot2::fortify(flows, with_positions = TRUE, cut_off = 0.1)
#>             X          Y       xend       yend origin_idx destination_idx
#> 1  -1.6792916  1.2041775 -1.6792916  1.2041775          1               1
#> 2  -1.3062149  0.9586681 -1.6792916  1.2041775          4               1
#> 3  -1.8880233  1.1357996 -1.6792916  1.2041775          5               1
#> 4   0.3601695  0.6559750  0.3601695  0.6559750          2               2
#> 5   1.1094797  0.8393260  1.1094797  0.8393260          3               3
#> 6   0.7937032 -0.9257632  0.7937032 -0.9257632          6               6
#> 7  -0.3846382  1.5936172 -0.3846382  1.5936172          7               7
#> 8   0.5148660 -1.4159669  0.5148660 -1.4159669          8               8
#> 9  -0.2373850 -2.1484700 -0.2373850 -2.1484700          9               9
#> 10  1.7415105 -0.1849701  1.7415105 -0.1849701         10              10
#>         flow
#> 1  0.9991091
#> 2  0.9859611
#> 3  0.9991025
#> 4  0.9450281
#> 5  0.9469742
#> 6  0.8950803
#> 7  0.9676488
#> 8  0.8924276
#> 9  0.9834809
#> 10 0.9815218
ggplot2::fortify(flows,
  with_positions = TRUE, with_names = TRUE,
  cut_off = 0.1
)
#>             X          Y       xend       yend origin_idx destination_idx
#> 1  -1.6792916  1.2041775 -1.6792916  1.2041775          1               1
#> 2  -1.3062149  0.9586681 -1.6792916  1.2041775          4               1
#> 3  -1.8880233  1.1357996 -1.6792916  1.2041775          5               1
#> 4   0.3601695  0.6559750  0.3601695  0.6559750          2               2
#> 5   1.1094797  0.8393260  1.1094797  0.8393260          3               3
#> 6   0.7937032 -0.9257632  0.7937032 -0.9257632          6               6
#> 7  -0.3846382  1.5936172 -0.3846382  1.5936172          7               7
#> 8   0.5148660 -1.4159669  0.5148660 -1.4159669          8               8
#> 9  -0.2373850 -2.1484700 -0.2373850 -2.1484700          9               9
#> 10  1.7415105 -0.1849701  1.7415105 -0.1849701         10              10
#>         flow origin_name destination_name
#> 1  0.9991091           A                A
#> 2  0.9859611           D                A
#> 3  0.9991025           E                A
#> 4  0.9450281           B                B
#> 5  0.9469742           C                C
#> 6  0.8950803           F                F
#> 7  0.9676488           G                G
#> 8  0.8924276           H                H
#> 9  0.9834809           I                I
#> 10 0.9815218           J                J
## variables
destination_variables(flows) <- data.frame(
  group = rep(c("a", "b"), each = 5),
  size = 1:10
)
ggplot2::fortify(flows, flows = "destination", with_variables = TRUE)
#>    destination_idx destination destination_group destination_size
#> 1                1   3.0082497                 a                1
#> 2                2   1.0009253                 a                2
#> 3                3   1.0001479                 a                3
#> 4                4   0.0000000                 a                4
#> 5                5   0.0000000                 a                5
#> 6                6   0.9999320                 b                6
#> 7                7   0.9909196                 b                7
#> 8                8   1.0027361                 b                8
#> 9                9   0.9982915                 b                9
#> 10              10   0.9987979                 b               10
ggplot2::fortify(flows, with_variables = TRUE)
#>     origin_idx destination_idx         flow destination_group destination_size
#> 1            1               1 9.991091e-01                 a                1
#> 2            2               1 1.055957e-03                 a                1
#> 3            3               1 6.424445e-05                 a                1
#> 4            4               1 9.859611e-01                 a                1
#> 5            5               1 9.991025e-01                 a                1
#> 6            6               1 9.990481e-06                 a                1
#> 7            7               1 2.293711e-02                 a                1
#> 8            8               1 5.363064e-06                 a                1
#> 9            9               1 2.351815e-06                 a                1
#> 10          10               1 1.978407e-06                 a                1
#> 11           1               2 4.112242e-05                 a                2
#> 12           2               2 9.450281e-01                 a                2
#> 13           3               2 4.332681e-02                 a                2
#> 14           4               2 1.290202e-03                 a                2
#> 15           5               2 4.686367e-05                 a                2
#> 16           6               2 1.268839e-03                 a                2
#> 17           7               2 8.166970e-03                 a                2
#> 18           8               2 2.187993e-04                 a                2
#> 19           9               2 1.031095e-05                 a                2
#> 20          10               2 1.527376e-03                 a                2
#> 21           1               3 2.490934e-06                 a                3
#> 22           2               3 4.313709e-02                 a                3
#> 23           3               3 9.469742e-01                 a                3
#> 24           4               3 7.091182e-05                 a                3
#> 25           5               3 2.698960e-06                 a                3
#> 26           6               3 6.871422e-04                 a                3
#> 27           7               3 1.213960e-03                 a                3
#> 28           8               3 7.891551e-05                 a                3
#> 29           9               3 1.998254e-06                 a                3
#> 30          10               3 7.978445e-03                 a                3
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
#> 51           1               6 4.095502e-07                 b                6
#> 52           2               6 1.335656e-03                 b                6
#> 53           3               6 7.265085e-04                 b                6
#> 54           4               6 1.415070e-05                 b                6
#> 55           5               6 6.131328e-07                 b                6
#> 56           6               6 8.950803e-01                 b                6
#> 57           7               6 1.445307e-05                 b                6
#> 58           8               6 9.312180e-02                 b                6
#> 59           9               6 1.641923e-03                 b                6
#> 60          10               6 7.996192e-03                 b                6
#> 61           1               7 8.464635e-04                 b                7
#> 62           2               7 7.739234e-03                 b                7
#> 63           3               7 1.155440e-03                 b                7
#> 64           4               7 1.265179e-02                 b                7
#> 65           5               7 8.466479e-04                 b                7
#> 66           6               7 1.301095e-05                 b                7
#> 67           7               7 9.676488e-01                 b                7
#> 68           8               7 3.063003e-06                 b                7
#> 69           9               7 3.035536e-07                 b                7
#> 70          10               7 1.483598e-05                 b                7
#> 71           1               8 2.223674e-07                 b                8
#> 72           2               8 2.329548e-04                 b                8
#> 73           3               8 8.439058e-05                 b                8
#> 74           4               8 7.168970e-06                 b                8
#> 75           5               8 3.772114e-07                 b                8
#> 76           6               8 9.418655e-02                 b                8
#> 77           7               8 3.441408e-06                 b                8
#> 78           8               8 8.924276e-01                 b                8
#> 79           9               8 1.484810e-02                 b                8
#> 80          10               8 9.452897e-04                 b                8
#> 81           1               9 8.731334e-08                 b                9
#> 82           2               9 9.829774e-06                 b                9
#> 83           3               9 1.913381e-06                 b                9
#> 84           4               9 2.203125e-06                 b                9
#> 85           5               9 1.893140e-07                 b                9
#> 86           6               9 1.486995e-03                 b                9
#> 87           7               9 3.053819e-07                 b                9
#> 88           8               9 1.329505e-02                 b                9
#> 89           9               9 9.834809e-01                 b                9
#> 90          10               9 1.408675e-05                 b                9
#> 91           1              10 7.370896e-08                 b               10
#> 92           2              10 1.461228e-03                 b               10
#> 93           3              10 7.666483e-03                 b               10
#> 94           4              10 2.491896e-06                 b               10
#> 95           5              10 8.980201e-08                 b               10
#> 96           6              10 7.267199e-03                 b               10
#> 97           7              10 1.497792e-05                 b               10
#> 98           8              10 8.493981e-04                 b               10
#> 99           9              10 1.413638e-05                 b               10
#> 100         10              10 9.815218e-01                 b               10
## main flows
ggplot2::fortify(flows, flows = "main", with_positions = TRUE)
#>             X          Y       xend       yend origin_idx destination_idx
#> 1  -1.6792916  1.2041775 -1.6792916  1.2041775          1               1
#> 2  -1.3062149  0.9586681 -1.6792916  1.2041775          4               1
#> 3  -1.8880233  1.1357996 -1.6792916  1.2041775          5               1
#> 4   0.3601695  0.6559750  0.3601695  0.6559750          2               2
#> 5   1.1094797  0.8393260  1.1094797  0.8393260          3               3
#> 6   0.7937032 -0.9257632  0.7937032 -0.9257632          6               6
#> 7  -0.3846382  1.5936172 -0.3846382  1.5936172          7               7
#> 8   0.5148660 -1.4159669  0.5148660 -1.4159669          8               8
#> 9  -0.2373850 -2.1484700 -0.2373850 -2.1484700          9               9
#> 10  1.7415105 -0.1849701  1.7415105 -0.1849701         10              10
#>         flow
#> 1  0.9991091
#> 2  0.9859611
#> 3  0.9991025
#> 4  0.9450281
#> 5  0.9469742
#> 6  0.8950803
#> 7  0.9676488
#> 8  0.8924276
#> 9  0.9834809
#> 10 0.9815218
```
