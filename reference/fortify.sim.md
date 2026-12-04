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
  flows = c("full", "destination", "attractiveness"),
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

  `"full"` (default), `"destination"` or `"attractiveness"`, see
  details.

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
[`fortify.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim_list.md)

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
#> 1        1           1 9.833098e-01
#> 2        2           1 6.848613e-01
#> 3        3           1 2.814699e-03
#> 4        4           1 1.124299e-01
#> 5        5           1 2.647899e-02
#> 6        6           1 6.331607e-02
#> 7        7           1 1.918375e-03
#> 8        8           1 8.898589e-01
#> 9        9           1 5.840840e-06
#> 10      10           1 1.445289e-02
#> 11       1           2 0.000000e+00
#> 12       2           2 0.000000e+00
#> 13       3           2 0.000000e+00
#> 14       4           2 0.000000e+00
#> 15       5           2 0.000000e+00
#> 16       6           2 0.000000e+00
#> 17       7           2 0.000000e+00
#> 18       8           2 0.000000e+00
#> 19       9           2 0.000000e+00
#> 20      10           2 0.000000e+00
#> 21       1           3 0.000000e+00
#> 22       2           3 0.000000e+00
#> 23       3           3 0.000000e+00
#> 24       4           3 0.000000e+00
#> 25       5           3 0.000000e+00
#> 26       6           3 0.000000e+00
#> 27       7           3 0.000000e+00
#> 28       8           3 0.000000e+00
#> 29       9           3 0.000000e+00
#> 30      10           3 0.000000e+00
#> 31       1           4 1.127024e-02
#> 32       2           4 2.493564e-01
#> 33       3           4 2.061740e-03
#> 34       4           4 8.638325e-01
#> 35       5           4 6.735292e-03
#> 36       6           4 2.751689e-03
#> 37       7           4 1.056509e-03
#> 38       8           4 6.763798e-02
#> 39       9           4 3.998546e-05
#> 40      10           4 3.183480e-02
#> 41       1           5 1.301619e-03
#> 42       2           5 2.496226e-03
#> 43       3           5 9.240079e-06
#> 44       4           5 3.302843e-03
#> 45       5           5 9.377851e-01
#> 46       6           5 8.437412e-05
#> 47       7           5 5.250886e-06
#> 48       8           5 2.725632e-02
#> 49       9           5 6.387185e-06
#> 50      10           5 2.995797e-02
#> 51       1           6 2.666690e-03
#> 52       2           6 2.119618e-02
#> 53       3           6 2.833819e-03
#> 54       4           6 1.156131e-03
#> 55       5           6 7.229118e-05
#> 56       6           6 9.090341e-01
#> 57       7           6 2.608772e-03
#> 58       8           6 2.424859e-03
#> 59       9           6 7.300893e-08
#> 60      10           6 5.778484e-05
#> 61       1           7 7.664936e-04
#> 62       2           7 3.712166e-02
#> 63       3           7 9.922373e-01
#> 64       4           7 4.211115e-03
#> 65       5           7 4.268005e-05
#> 66       6           7 2.474871e-02
#> 67       7           7 9.943906e-01
#> 68       8           7 1.119298e-03
#> 69       9           7 2.776786e-06
#> 70      10           7 1.701946e-04
#> 71       1           8 0.000000e+00
#> 72       2           8 0.000000e+00
#> 73       3           8 0.000000e+00
#> 74       4           8 0.000000e+00
#> 75       5           8 0.000000e+00
#> 76       6           8 0.000000e+00
#> 77       7           8 0.000000e+00
#> 78       8           8 0.000000e+00
#> 79       9           8 0.000000e+00
#> 80      10           8 0.000000e+00
#> 81       1           9 2.675201e-07
#> 82       2           9 6.355150e-06
#> 83       3           9 9.154669e-07
#> 84       4           9 1.826973e-05
#> 85       5           9 5.951248e-06
#> 86       6           9 7.939598e-08
#> 87       7           9 3.183087e-07
#> 88       8           9 3.000152e-06
#> 89       9           9 9.997810e-01
#> 90      10           9 1.584678e-04
#> 91       1          10 6.848857e-04
#> 92       2          10 4.961892e-03
#> 93       3          10 4.229089e-05
#> 94       4          10 1.504923e-02
#> 95       5          10 2.887973e-02
#> 96       6          10 6.501576e-05
#> 97       7          10 2.018525e-05
#> 98       8          10 1.169967e-02
#> 99       9          10 1.639545e-04
#> 100     10          10 9.233679e-01
ggplot2::fortify(flows, flows = "destination")
#>   destination      flow
#> A           1 2.7794467
#> B           2 0.0000000
#> C           3 0.0000000
#> D           4 1.2365771
#> E           5 1.0022053
#> F           6 0.9420507
#> G           7 2.0548108
#> H           8 0.0000000
#> I           9 0.9999746
#> J          10 0.9849348
ggplot2::fortify(flows, flows = "attractiveness")
#>   destination attractiveness
#> A           1      2.7794447
#> B           2      0.0000000
#> C           3      0.0000000
#> D           4      1.2365778
#> E           5      1.0022049
#> F           6      0.9420505
#> G           7      2.0548110
#> H           8      0.0000000
#> I           9      0.9999768
#> J          10      0.9849343
## positions
ggplot2::fortify(flows, flows = "attractiveness", with_positions = TRUE)
#>             X          Y attractiveness
#> 1  -0.9039935  0.1168062      2.7794447
#> 4  -0.5642493 -0.6223264      1.2365778
#> 5  -1.8742053 -0.7093635      1.0022049
#> 6  -0.1429047  0.8714454      0.9420505
#> 7   0.7719040  0.1051380      2.0548110
#> 9  -0.2379155 -3.2131885      0.9999768
#> 10 -1.2221933 -1.2756187      0.9849343
## names and positions
ggplot2::fortify(flows,
  flows = "destination", with_positions = TRUE,
  with_names = TRUE
)
#>             X          Y destination name
#> 1  -0.9039935  0.1168062   2.7794467    A
#> 4  -0.5642493 -0.6223264   1.2365771    D
#> 5  -1.8742053 -0.7093635   1.0022053    E
#> 6  -0.1429047  0.8714454   0.9420507    F
#> 7   0.7719040  0.1051380   2.0548108    G
#> 9  -0.2379155 -3.2131885   0.9999746    I
#> 10 -1.2221933 -1.2756187   0.9849348    J
ggplot2::fortify(flows, with_positions = TRUE, cut_off = 0.1)
#>              X       xend           Y       yend      flow
#> 1   -0.9039935 -0.9039935  0.11680621  0.1168062 0.9833098
#> 2   -0.3904184 -0.9039935 -0.13249963  0.1168062 0.6848613
#> 4   -0.5642493 -0.9039935 -0.62232642  0.1168062 0.1124299
#> 8   -1.1591179 -0.9039935 -0.18693527  0.1168062 0.8898589
#> 32  -0.3904184 -0.5642493 -0.13249963 -0.6223264 0.2493564
#> 34  -0.5642493 -0.5642493 -0.62232642 -0.6223264 0.8638325
#> 45  -1.8742053 -1.8742053 -0.70936346 -0.7093635 0.9377851
#> 56  -0.1429047 -0.1429047  0.87144541  0.8714454 0.9090341
#> 63   0.8140634  0.7719040 -0.03368478  0.1051380 0.9922373
#> 67   0.7719040  0.7719040  0.10513802  0.1051380 0.9943906
#> 89  -0.2379155 -0.2379155 -3.21318853 -3.2131885 0.9997810
#> 100 -1.2221933 -1.2221933 -1.27561870 -1.2756187 0.9233679
```
