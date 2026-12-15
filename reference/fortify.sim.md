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
[`location_variables()`](https://fabrice-rossi.github.io/blvim/reference/location_variables.md),
and
[`vignette("graphics")`](https://fabrice-rossi.github.io/blvim/articles/graphics.md)
for an overview of the graphical representations of the package and of
the data behind them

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
#> 1            1               1 9.999897e-01
#> 2            2               1 2.511506e-09
#> 3            3               1 2.429948e-08
#> 4            4               1 6.896867e-08
#> 5            5               1 6.665114e-07
#> 6            6               1 2.791563e-06
#> 7            7               1 1.037013e-07
#> 8            8               1 6.875779e-06
#> 9            9               1 1.359485e-07
#> 10          10               1 4.287512e-08
#> 11           1               2 2.818714e-09
#> 12           2               2 9.398426e-01
#> 13           3               2 1.580620e-03
#> 14           4               2 7.336378e-02
#> 15           5               2 4.971234e-04
#> 16           6               2 3.663068e-04
#> 17           7               2 7.252159e-04
#> 18           8               2 4.719844e-04
#> 19           9               2 8.089879e-04
#> 20          10               2 2.934543e-04
#> 21           1               3 2.288194e-08
#> 22           2               3 1.326192e-03
#> 23           3               3 9.619849e-01
#> 24           4               3 8.830269e-04
#> 25           5               3 2.646388e-05
#> 26           6               3 1.404101e-03
#> 27           7               3 1.645798e-04
#> 28           8               3 1.717857e-04
#> 29           9               3 1.474725e-03
#> 30          10               3 1.535477e-04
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
#> 41           1               5 6.828804e-07
#> 42           2               5 4.538209e-04
#> 43           3               5 2.879352e-05
#> 44           4               5 2.613806e-02
#> 45           5               5 8.375949e-01
#> 46           6               5 2.091823e-03
#> 47           7               5 4.708013e-03
#> 48           8               5 7.778310e-02
#> 49           9               5 7.551028e-04
#> 50          10               5 7.428679e-04
#> 51           1               6 0.000000e+00
#> 52           2               6 0.000000e+00
#> 53           3               6 0.000000e+00
#> 54           4               6 0.000000e+00
#> 55           5               6 0.000000e+00
#> 56           6               6 0.000000e+00
#> 57           7               6 0.000000e+00
#> 58           8               6 0.000000e+00
#> 59           9               6 0.000000e+00
#> 60          10               6 0.000000e+00
#> 61           1               7 0.000000e+00
#> 62           2               7 0.000000e+00
#> 63           3               7 0.000000e+00
#> 64           4               7 0.000000e+00
#> 65           5               7 0.000000e+00
#> 66           6               7 0.000000e+00
#> 67           7               7 0.000000e+00
#> 68           8               7 0.000000e+00
#> 69           9               7 0.000000e+00
#> 70          10               7 0.000000e+00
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
#> 81           1               9 0.000000e+00
#> 82           2               9 0.000000e+00
#> 83           3               9 0.000000e+00
#> 84           4               9 0.000000e+00
#> 85           5               9 0.000000e+00
#> 86           6               9 0.000000e+00
#> 87           7               9 0.000000e+00
#> 88           8               9 0.000000e+00
#> 89           9               9 0.000000e+00
#> 90          10               9 0.000000e+00
#> 91           1              10 9.572521e-06
#> 92           2              10 5.837739e-02
#> 93           3              10 3.640563e-02
#> 94           4              10 8.996151e-01
#> 95           5              10 1.618809e-01
#> 96           6              10 9.961350e-01
#> 97           7              10 9.944021e-01
#> 98           8              10 9.215663e-01
#> 99           9              10 9.969610e-01
#> 100         10              10 9.988101e-01
ggplot2::fortify(flows, flows = "destination")
#>    destination_idx destination
#> 1                1   1.0000004
#> 2                2   1.0179501
#> 3                3   0.9675894
#> 4                4   0.0000000
#> 5                5   0.9502971
#> 6                6   0.0000000
#> 7                7   0.0000000
#> 8                8   0.0000000
#> 9                9   0.0000000
#> 10              10   6.0641630
ggplot2::fortify(flows, flows = "attractiveness")
#>    destination_idx attractiveness
#> 1                1      1.0000028
#> 2                2      1.0179506
#> 3                3      0.9675885
#> 4                4      0.0000000
#> 5                5      0.9502978
#> 6                6      0.0000000
#> 7                7      0.0000000
#> 8                8      0.0000000
#> 9                9      0.0000000
#> 10              10      6.0641603
## positions
ggplot2::fortify(flows, flows = "attractiveness", with_positions = TRUE)
#>            X          Y destination_idx attractiveness
#> 1 -2.0418817  1.5359251               1      1.0000028
#> 2  2.0537464 -1.2054431               2      1.0179506
#> 3  0.6148586 -1.9537152               3      0.9675885
#> 4  1.3445604  0.5390675               5      0.9502978
#> 5  0.9021957 -0.4745422              10      6.0641603
## names and positions
ggplot2::fortify(flows,
  flows = "destination", with_positions = TRUE,
  with_names = TRUE
)
#>            X          Y destination_idx destination name
#> 1 -2.0418817  1.5359251               1   1.0000004    A
#> 2  2.0537464 -1.2054431               2   1.0179501    B
#> 3  0.6148586 -1.9537152               3   0.9675894    C
#> 4  1.3445604  0.5390675               5   0.9502971    E
#> 5  0.9021957 -0.4745422              10   6.0641630    J
ggplot2::fortify(flows, with_positions = TRUE, cut_off = 0.1)
#>             X          Y       xend       yend origin_idx destination_idx
#> 1  -2.0418817  1.5359251 -2.0418817  1.5359251          1               1
#> 2   2.0537464 -1.2054431  2.0537464 -1.2054431          2               2
#> 3   0.6148586 -1.9537152  0.6148586 -1.9537152          3               3
#> 4   1.3445604  0.5390675  1.3445604  0.5390675          5               5
#> 5   1.7695558 -0.4299647  0.9021957 -0.4745422          4              10
#> 6   1.3445604  0.5390675  0.9021957 -0.4745422          5              10
#> 7   0.3283275 -0.4537239  0.9021957 -0.4745422          6              10
#> 8   1.0385746 -0.2836675  0.9021957 -0.4745422          7              10
#> 9   0.7168800  0.2646183  0.9021957 -0.4745422          8              10
#> 10  0.7314807 -0.7196819  0.9021957 -0.4745422          9              10
#> 11  0.9021957 -0.4745422  0.9021957 -0.4745422         10              10
#>         flow
#> 1  0.9999897
#> 2  0.9398426
#> 3  0.9619849
#> 4  0.8375949
#> 5  0.8996151
#> 6  0.1618809
#> 7  0.9961350
#> 8  0.9944021
#> 9  0.9215663
#> 10 0.9969610
#> 11 0.9988101
ggplot2::fortify(flows,
  with_positions = TRUE, with_names = TRUE,
  cut_off = 0.1
)
#>             X          Y       xend       yend origin_idx destination_idx
#> 1  -2.0418817  1.5359251 -2.0418817  1.5359251          1               1
#> 2   2.0537464 -1.2054431  2.0537464 -1.2054431          2               2
#> 3   0.6148586 -1.9537152  0.6148586 -1.9537152          3               3
#> 4   1.3445604  0.5390675  1.3445604  0.5390675          5               5
#> 5   1.7695558 -0.4299647  0.9021957 -0.4745422          4              10
#> 6   1.3445604  0.5390675  0.9021957 -0.4745422          5              10
#> 7   0.3283275 -0.4537239  0.9021957 -0.4745422          6              10
#> 8   1.0385746 -0.2836675  0.9021957 -0.4745422          7              10
#> 9   0.7168800  0.2646183  0.9021957 -0.4745422          8              10
#> 10  0.7314807 -0.7196819  0.9021957 -0.4745422          9              10
#> 11  0.9021957 -0.4745422  0.9021957 -0.4745422         10              10
#>         flow origin_name destination_name
#> 1  0.9999897           A                A
#> 2  0.9398426           B                B
#> 3  0.9619849           C                C
#> 4  0.8375949           E                E
#> 5  0.8996151           D                J
#> 6  0.1618809           E                J
#> 7  0.9961350           F                J
#> 8  0.9944021           G                J
#> 9  0.9215663           H                J
#> 10 0.9969610           I                J
#> 11 0.9988101           J                J
## variables
destination_variables(flows) <- data.frame(
  group = rep(c("a", "b"), each = 5),
  size = 1:10
)
ggplot2::fortify(flows, flows = "destination", with_variables = TRUE)
#>    destination_idx destination destination_group destination_size
#> 1                1   1.0000004                 a                1
#> 2                2   1.0179501                 a                2
#> 3                3   0.9675894                 a                3
#> 4                4   0.0000000                 a                4
#> 5                5   0.9502971                 a                5
#> 6                6   0.0000000                 b                6
#> 7                7   0.0000000                 b                7
#> 8                8   0.0000000                 b                8
#> 9                9   0.0000000                 b                9
#> 10              10   6.0641630                 b               10
ggplot2::fortify(flows, with_variables = TRUE)
#>     origin_idx destination_idx         flow destination_group destination_size
#> 1            1               1 9.999897e-01                 a                1
#> 2            2               1 2.511506e-09                 a                1
#> 3            3               1 2.429948e-08                 a                1
#> 4            4               1 6.896867e-08                 a                1
#> 5            5               1 6.665114e-07                 a                1
#> 6            6               1 2.791563e-06                 a                1
#> 7            7               1 1.037013e-07                 a                1
#> 8            8               1 6.875779e-06                 a                1
#> 9            9               1 1.359485e-07                 a                1
#> 10          10               1 4.287512e-08                 a                1
#> 11           1               2 2.818714e-09                 a                2
#> 12           2               2 9.398426e-01                 a                2
#> 13           3               2 1.580620e-03                 a                2
#> 14           4               2 7.336378e-02                 a                2
#> 15           5               2 4.971234e-04                 a                2
#> 16           6               2 3.663068e-04                 a                2
#> 17           7               2 7.252159e-04                 a                2
#> 18           8               2 4.719844e-04                 a                2
#> 19           9               2 8.089879e-04                 a                2
#> 20          10               2 2.934543e-04                 a                2
#> 21           1               3 2.288194e-08                 a                3
#> 22           2               3 1.326192e-03                 a                3
#> 23           3               3 9.619849e-01                 a                3
#> 24           4               3 8.830269e-04                 a                3
#> 25           5               3 2.646388e-05                 a                3
#> 26           6               3 1.404101e-03                 a                3
#> 27           7               3 1.645798e-04                 a                3
#> 28           8               3 1.717857e-04                 a                3
#> 29           9               3 1.474725e-03                 a                3
#> 30          10               3 1.535477e-04                 a                3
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
#> 41           1               5 6.828804e-07                 a                5
#> 42           2               5 4.538209e-04                 a                5
#> 43           3               5 2.879352e-05                 a                5
#> 44           4               5 2.613806e-02                 a                5
#> 45           5               5 8.375949e-01                 a                5
#> 46           6               5 2.091823e-03                 a                5
#> 47           7               5 4.708013e-03                 a                5
#> 48           8               5 7.778310e-02                 a                5
#> 49           9               5 7.551028e-04                 a                5
#> 50          10               5 7.428679e-04                 a                5
#> 51           1               6 0.000000e+00                 b                6
#> 52           2               6 0.000000e+00                 b                6
#> 53           3               6 0.000000e+00                 b                6
#> 54           4               6 0.000000e+00                 b                6
#> 55           5               6 0.000000e+00                 b                6
#> 56           6               6 0.000000e+00                 b                6
#> 57           7               6 0.000000e+00                 b                6
#> 58           8               6 0.000000e+00                 b                6
#> 59           9               6 0.000000e+00                 b                6
#> 60          10               6 0.000000e+00                 b                6
#> 61           1               7 0.000000e+00                 b                7
#> 62           2               7 0.000000e+00                 b                7
#> 63           3               7 0.000000e+00                 b                7
#> 64           4               7 0.000000e+00                 b                7
#> 65           5               7 0.000000e+00                 b                7
#> 66           6               7 0.000000e+00                 b                7
#> 67           7               7 0.000000e+00                 b                7
#> 68           8               7 0.000000e+00                 b                7
#> 69           9               7 0.000000e+00                 b                7
#> 70          10               7 0.000000e+00                 b                7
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
#> 81           1               9 0.000000e+00                 b                9
#> 82           2               9 0.000000e+00                 b                9
#> 83           3               9 0.000000e+00                 b                9
#> 84           4               9 0.000000e+00                 b                9
#> 85           5               9 0.000000e+00                 b                9
#> 86           6               9 0.000000e+00                 b                9
#> 87           7               9 0.000000e+00                 b                9
#> 88           8               9 0.000000e+00                 b                9
#> 89           9               9 0.000000e+00                 b                9
#> 90          10               9 0.000000e+00                 b                9
#> 91           1              10 9.572521e-06                 b               10
#> 92           2              10 5.837739e-02                 b               10
#> 93           3              10 3.640563e-02                 b               10
#> 94           4              10 8.996151e-01                 b               10
#> 95           5              10 1.618809e-01                 b               10
#> 96           6              10 9.961350e-01                 b               10
#> 97           7              10 9.944021e-01                 b               10
#> 98           8              10 9.215663e-01                 b               10
#> 99           9              10 9.969610e-01                 b               10
#> 100         10              10 9.988101e-01                 b               10
## main flows
ggplot2::fortify(flows, flows = "main", with_positions = TRUE)
#>             X          Y       xend       yend origin_idx destination_idx
#> 1  -2.0418817  1.5359251 -2.0418817  1.5359251          1               1
#> 2   2.0537464 -1.2054431  2.0537464 -1.2054431          2               2
#> 3   0.6148586 -1.9537152  0.6148586 -1.9537152          3               3
#> 4   1.3445604  0.5390675  1.3445604  0.5390675          5               5
#> 5   1.7695558 -0.4299647  0.9021957 -0.4745422          4              10
#> 6   0.3283275 -0.4537239  0.9021957 -0.4745422          6              10
#> 7   1.0385746 -0.2836675  0.9021957 -0.4745422          7              10
#> 8   0.7168800  0.2646183  0.9021957 -0.4745422          8              10
#> 9   0.7314807 -0.7196819  0.9021957 -0.4745422          9              10
#> 10  0.9021957 -0.4745422  0.9021957 -0.4745422         10              10
#>         flow
#> 1  0.9999897
#> 2  0.9398426
#> 3  0.9619849
#> 4  0.8375949
#> 5  0.8996151
#> 6  0.9961350
#> 7  0.9944021
#> 8  0.9215663
#> 9  0.9969610
#> 10 0.9988101
```
