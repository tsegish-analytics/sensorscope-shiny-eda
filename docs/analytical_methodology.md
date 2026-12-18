# Analytical methodology

The methods below are the ones the application runs. They describe the rows currently in view. They do not impute, forecast, or delete.

## Shared filtering

One function, `apply_shared_filters()`, subsets rows. The loaded data frame is not edited.

- The date control opens on the full span of observed dates. While the selection still covers that span, a row with a missing date stays in. A narrower range drops undated rows and the status line counts them. An invalid date leaves the date filter open and says so. A reversed range is ordered so the earlier date is the start.
- The prefix control keeps both prefixes, `D` only, or `G` only.
- Each categorical field starts with an empty selection, which means every level, including missing. A non-empty selection keeps the chosen levels. A checkbox, on by default, also keeps missing values in a field that has been limited.

Every analytical tab reads that one filtered frame.

## Correlation

Pearson and Spearman correlations use pairwise complete observations. A column with fewer than two finite values, or with only one distinct finite value, is dropped and named. The heatmap does not reorder the columns with an eigen decomposition. At most the cell colour is drawn when more than 12 columns are selected, so a 30-sensor matrix stays readable.

The Relationships tab ranks unordered sensor pairs on the filtered rows, then can take a further slice of `D` or `G`. Both coefficients and the pair count are shown. A large coefficient on all rows can shrink inside one prefix. That is reported as a description of the rows, not as a cause.

## IQR outliers

Fences use the same hinges as the boxplots (`stats::fivenum`). The lower fence is the lower hinge minus the multiplier times the hinge IQR. The upper fence is the upper hinge plus that product. A value is flagged only when it falls strictly outside. The default multiplier is 1.5 and the control runs from 1 to 3.

The percentage is the flagged count divided by the number of finite values, not by the number of rows. Fewer than two finite values leaves the fence undefined. Fewer than four finite values is called out as an unstable description. Flagged rows stay in the data. The Outliers tab lists them.

On this file, at 1.5, the seven high-band sensors each flag the same 63 `D` rows and no `G` row.

## Missing data

A missing measurement is a non-finite value. The app counts missing values by sensor, by year, and by ID prefix, and it lists the combinations of sensors that are missing together. `visdat::vis_miss` draws the row image. No missing value is filled in. `sensor6` is the only sensor above a 10% rate on the full file (104 of 360).

## D and G

The group is the prefix of `ID`. For the selected sensors the app reports, in each prefix, the count, the missing count, and the mean, median, standard deviation, and IQR of the finite values. Boxplots and violins use a separate scale for each sensor. The prefix is a row label. It is not a faulty class or a normal class.

## Distributions

Histograms, densities, boxplots, and violins omit missing values. Centering subtracts the mean of the finite values. Scaling divides by their standard deviation and does not divide a constant column. A density is drawn only when a column has at least two distinct finite values. The rising-order plot sorts each sensor by its own values. It is not a time plot.

## Time

Selected sensors are plotted against `Date`, one panel each, with its own vertical scale. A run of observed values shares a line. A missing value ends that run, so the line stops and starts again at the next observation. A line between two observed dates is those two measurements. Filtering out the other prefix does not insert a break at the removed dates. Nothing is smoothed or forecast.

`Y` can be added from a checkbox on the sensor views. It is off by default.
