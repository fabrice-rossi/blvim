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
  flows = c("full", "destination", "attractiveness"),
  with_names = FALSE,
  normalisation = c("none", "origin", "full"),
  ...
)
```

## Arguments

- model:

  a collection of spatial interaction models, a `sim_list`

- data:

  not used

- flows:

  `"full"` (default), `"destination"` or `"attractiveness"`, see
  details.

- with_names:

  specifies whether the extracted data frame includes location names
  (`FALSE` by default), see details.

- normalisation:

  when `flows="full"`, the flows can be reported without normalisation
  (`normalisation="none"`, the default value) or they can be normalised,
  either to sum to one for each origin location
  (`normalisation="origin"`) or to sum to one globally
  (`normalisation="full"`).

- ...:

  additional parameters, not used currently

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

- if `flows="destination"` or `flows="attractiveness"`, the data frame
  contains 3 or 4 columns:

  - `destination`: identifies the destination location by its index from
    1 to the number of destination locations

  - `flow` or `attractiveness` depending on the value of `flows`: this
    contains either the
    [`destination_flow()`](https://fabrice-rossi.github.io/blvim/reference/destination_flow.md)
    or the
    [`attractiveness()`](https://fabrice-rossi.github.io/blvim/reference/attractiveness.md)
    of the destination location

  - `configuration`: the spatial interaction model index

  - `name`: the destination location names if `with_names=TRUE` (the
    column is not present if `with_names=FALSE`)

The normalisation applied when `flows="full"` can improve the
readability of the graphical representation proposed in
[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md)
when the production constraints differ significantly from one origin
location to another.

## See also

[`autoplot.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/autoplot.sim_list.md),
[`quantile.sim_list()`](https://fabrice-rossi.github.io/blvim/reference/quantile.sim_list.md),
[`fortify.sim()`](https://fabrice-rossi.github.io/blvim/reference/fortify.sim.md)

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
#> 1            1               1 1.0000000000             1
#> 2            2               1 1.0000000000             1
#> 3            3               1 1.0000000000             1
#> 4            4               1 1.0000000000             1
#> 5            5               1 1.0000000000             1
#> 6            6               1 1.0000000000             1
#> 7            7               1 1.0000000000             1
#> 8            8               1 1.0000000000             1
#> 9            9               1 1.0000000000             1
#> 10          10               1 1.0000000000             1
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
#> 41           1               5 0.0000000000             1
#> 42           2               5 0.0000000000             1
#> 43           3               5 0.0000000000             1
#> 44           4               5 0.0000000000             1
#> 45           5               5 0.0000000000             1
#> 46           6               5 0.0000000000             1
#> 47           7               5 0.0000000000             1
#> 48           8               5 0.0000000000             1
#> 49           9               5 0.0000000000             1
#> 50          10               5 0.0000000000             1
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
#> 101          1               1 0.9207626393             2
#> 102          2               1 0.1424280700             2
#> 103          3               1 0.1316637169             2
#> 104          4               1 0.0924223583             2
#> 105          5               1 0.0185753112             2
#> 106          6               1 0.0607473422             2
#> 107          7               1 0.8023003956             2
#> 108          8               1 0.9176098638             2
#> 109          9               1 0.6518805610             2
#> 110         10               1 0.0312428396             2
#> 111          1               2 0.0000000000             2
#> 112          2               2 0.0000000000             2
#> 113          3               2 0.0000000000             2
#> 114          4               2 0.0000000000             2
#> 115          5               2 0.0000000000             2
#> 116          6               2 0.0000000000             2
#> 117          7               2 0.0000000000             2
#> 118          8               2 0.0000000000             2
#> 119          9               2 0.0000000000             2
#> 120         10               2 0.0000000000             2
#> 121          1               3 0.0000000000             2
#> 122          2               3 0.0000000000             2
#> 123          3               3 0.0000000000             2
#> 124          4               3 0.0000000000             2
#> 125          5               3 0.0000000000             2
#> 126          6               3 0.0000000000             2
#> 127          7               3 0.0000000000             2
#> 128          8               3 0.0000000000             2
#> 129          9               3 0.0000000000             2
#> 130         10               3 0.0000000000             2
#> 131          1               4 0.0000000000             2
#> 132          2               4 0.0000000000             2
#> 133          3               4 0.0000000000             2
#> 134          4               4 0.0000000000             2
#> 135          5               4 0.0000000000             2
#> 136          6               4 0.0000000000             2
#> 137          7               4 0.0000000000             2
#> 138          8               4 0.0000000000             2
#> 139          9               4 0.0000000000             2
#> 140         10               4 0.0000000000             2
#> 141          1               5 0.0006972621             2
#> 142          2               5 0.0507484241             2
#> 143          3               5 0.0022705638             2
#> 144          4               5 0.0019077675             2
#> 145          5               5 0.8799689866             2
#> 146          6               5 0.0019080923             2
#> 147          7               5 0.0013236272             2
#> 148          8               5 0.0010444521             2
#> 149          9               5 0.0229824340             2
#> 150         10               5 0.0330387550             2
#> 151          1               6 0.0772328044             2
#> 152          2               6 0.7943401327             2
#> 153          3               6 0.8654255549             2
#> 154          4               6 0.9048867970             2
#> 155          5               6 0.0646269892             2
#> 156          6               6 0.9366537233             2
#> 157          7               6 0.1945871729             2
#> 158          8               6 0.0772011191             2
#> 159          9               6 0.2421860769             2
#> 160         10               6 0.0209908762             2
#> 161          1               7 0.0000000000             2
#> 162          2               7 0.0000000000             2
#> 163          3               7 0.0000000000             2
#> 164          4               7 0.0000000000             2
#> 165          5               7 0.0000000000             2
#> 166          6               7 0.0000000000             2
#> 167          7               7 0.0000000000             2
#> 168          8               7 0.0000000000             2
#> 169          9               7 0.0000000000             2
#> 170         10               7 0.0000000000             2
#> 171          1               8 0.0000000000             2
#> 172          2               8 0.0000000000             2
#> 173          3               8 0.0000000000             2
#> 174          4               8 0.0000000000             2
#> 175          5               8 0.0000000000             2
#> 176          6               8 0.0000000000             2
#> 177          7               8 0.0000000000             2
#> 178          8               8 0.0000000000             2
#> 179          9               8 0.0000000000             2
#> 180         10               8 0.0000000000             2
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
#> 191          1              10 0.0013072942             2
#> 192          2              10 0.0124833732             2
#> 193          3              10 0.0006401644             2
#> 194          4              10 0.0007830772             2
#> 195          5              10 0.0368287129             2
#> 196          6              10 0.0006908422             2
#> 197          7              10 0.0017888043             2
#> 198          8              10 0.0041445649             2
#> 199          9              10 0.0829509281             2
#> 200         10              10 0.9147275292             2
ggplot2::fortify(all_flows, flows = "destination")
#>    destination       flow configuration
#> 1            1 10.0000000             1
#> 2            1  3.7696331             2
#> 3            2  0.0000000             1
#> 4            2  0.0000000             2
#> 5            3  0.0000000             1
#> 6            3  0.0000000             2
#> 7            4  0.0000000             1
#> 8            4  0.0000000             2
#> 9            5  0.0000000             1
#> 10           5  0.9958904             2
#> 11           6  0.0000000             1
#> 12           6  4.1781312             2
#> 13           7  0.0000000             1
#> 14           7  0.0000000             2
#> 15           8  0.0000000             1
#> 16           8  0.0000000             2
#> 17           9  0.0000000             1
#> 18           9  0.0000000             2
#> 19          10  0.0000000             1
#> 20          10  1.0563453             2
destination_names(all_flows) <- letters[1:10]
ggplot2::fortify(all_flows, flows = "attractiveness", with_names = TRUE)
#>    destination attractiveness configuration name
#> 1            1     10.0000000             1    a
#> 2            1      3.7696360             2    a
#> 3            2      0.0000000             1    b
#> 4            2      0.0000000             2    b
#> 5            3      0.0000000             1    c
#> 6            3      0.0000000             2    c
#> 7            4      0.0000000             1    d
#> 8            4      0.0000000             2    d
#> 9            5      0.0000000             1    e
#> 10           5      0.9958898             2    e
#> 11           6      0.0000000             1    f
#> 12           6      4.1781283             2    f
#> 13           7      0.0000000             1    g
#> 14           7      0.0000000             2    g
#> 15           8      0.0000000             1    h
#> 16           8      0.0000000             2    h
#> 17           9      0.0000000             1    i
#> 18           9      0.0000000             2    i
#> 19          10      0.0000000             1    j
#> 20          10      1.0563459             2    j
```
