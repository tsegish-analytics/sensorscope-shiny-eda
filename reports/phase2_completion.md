# SensorScope Phase 2 completion

Phase 2 corrects the analytical views from the code audit. The module layout is unchanged. The dataset values are unchanged. Phase 3 has not been started.

## 1. Problems corrected

- The archived `tabplot` view ignored the chosen sort, and sorting by `Date` failed. A ggplot2 binned view now sorts first, including by `Date`, then splits the rows into equal bins.
- The rising-order plot took its axis limits from the first series and plotted each series against its own index. A missing value shifted the later points, and `sensor4` and `sensor11` (maxima 369.62 and 368.12) were clipped by `sensor1` (maximum 48.43). Each series is now placed on a shared quantile axis, and the y-axis covers every plotted value.
- GGpairs accepted `ID`, which has one level per row, and coloured from a vector outside the data. The control now starts at `sensor1`–`sensor6`, rejects `ID` and `Date`, stops above 8 variables, and colours from a categorical column.
- Correlation used every numeric column, including `Y`, and `corrgram(..., order = TRUE)` called an eigen decomposition that fails when a coefficient is not finite. The chart now uses the 30 sensor columns, offers Pearson and Spearman, drops constant and all-missing columns, and does not call `eigen`.
- The mosaic plot used whatever factor was chosen and dropped rows with a missing `Price` without saying so. It now lists categorical columns only, draws missing values as their own level, and states how many rows were drawn.
- Sensor charts no longer start from every numeric column. `Y` stays optional and is not given a meaning.
- Boxplots no longer call `car::Boxplot` on a single scaled matrix. Each sensor keeps its own scale unless centering or scaling is requested. The IQR fence is still configurable. Flagged values are counted and kept.

## 2. Files modified

New plot code:

- `R/transform_numeric.R`
- `R/plot_rising.R`
- `R/plot_tableplot.R`
- `R/plot_pairs.R`
- `R/plot_correlation.R`
- `R/plot_mosaic.R`
- `R/plot_boxplot.R`

Updated application files:

- `app.R`
- `R/roles.R`
- `modules/mod_distribution.R`
- `modules/mod_tableplot.R`
- `modules/mod_pairs.R`
- `modules/mod_correlation.R`
- `modules/mod_mosaic.R`
- `DESCRIPTION`
- `renv.lock`
- `.renvignore`
- `README.md`

New tests:

- `tests/testthat/test-rising.R`
- `tests/testthat/test-tableplot.R`
- `tests/testthat/test-pairs.R`
- `tests/testthat/test-correlation.R`
- `tests/testthat/test-mosaic.R`
- `tests/testthat/test-boxplot.R`
- `tests/testthat/test-dependencies.R`

`source_backup/` was not edited. SHA-256 prefixes are still `F0CFA2BB7B9F9B76` (`global.R`), `145A96271DAAC86B` (`ui.R`), `E81AFC064179C6A3` (`server.R`), and `A4F93784D52B2A7E` (`Ass1Data.csv`).

## 3. Dependencies removed

Removed from `DESCRIPTION` and `renv.lock`:

- `tabplot` (GitHub `mtennekes/tabplot`)
- `ffbase` (GitHub `edwindj/ffbase`)
- `ff` and `fastmatch`, which were only needed by that stack
- `corrgram`, replaced by a ggplot2 heatmap that does not reorder with `eigen`
- `car`, replaced by ggplot2 boxplots, along with the packages that were only present for `car` (`lme4`, `quantreg`, `forecast`, `pbkrtest`, and the rest of that tree)

`patchwork` was added so numeric, date, and categorical bins can share one figure.

`.renvignore` excludes `source_backup/` from `renv` dependency discovery. The frozen original still calls `tabplot`, but the running app does not, so those packages are not locked.

`bit` and `bit64` remain in `renv.lock`. The application does not call them. Other locked packages suggest `bit64`, and `bit64` depends on `bit`.

## 4. New visualization behaviour

- **Binned columns.** Two to eight variables. The sort column and direction are applied before binning, including `Date` ascending by default. Numeric panels are means of observed values. Date panels are mean dates. Categorical panels are stacked shares, with a `Missing` level when that bin has missing values. Facet labels show the missing count. `ID` is not offered.
- **Rising order.** The default is all 30 sensors. The x-axis is the quantile of each series' own observed values, so different missingness patterns still meet at 0 and 1. The y-axis is the combined range. Centering subtracts the mean of observed values. Scaling divides by their standard deviation and skips a constant column instead of producing `NaN`. An all-missing column is skipped. `Y` can be added and is off by default.
- **GGpairs.** Default `sensor1`–`sensor6`. At most 8 columns. `ID` and `Date` are not choices. Colour choices are the low-cardinality categorical columns. Nine or more columns produce the message "Select at most 8 variables."
- **Correlation.** Default is the 30 sensors, Pearson. Spearman is available. `Y` is optional and off. Pairwise complete observations are used. Constant and all-missing columns are named and dropped. A matrix that is still not finite is not drawn. The title includes the method. Matrices larger than 12 columns use colour rather than printing every coefficient.
- **Mosaic.** Categorical columns only, two or three, at most 12 levels. `ID` is rejected. Missing values stay visible. The default `Price` and `Priority` chart draws all 360 rows and reports the 14 rows with a missing value.
- **Boxplots.** Default is all 30 sensors, each on its own scale, fence 1.5 IQR. Centering or scaling switches to one shared axis. Missing values are omitted from the boxes and are not filled in. `outlier_summary()` returns the row, column, value, and fences for a later table. The tab currently shows the count only. At fence 1.5, `sensor4` contributes 63 values and the full sensor set contributes 441. None are deleted. The data frame stays 360 rows, including the 63 `D`-prefix rows.

Checked in the running app: the window title is SensorScope, the dimensions read "Rows: 360 | Columns: 44", the default rising plot reaches the values near 370, the binned view sorts by date from 2018 to 2024, the correlation title reads "Correlation (pearson)", GGpairs colours by `Priority`, and the mosaic subtitle reports 360 observations.

## 5. Test results

`testthat::test_dir("tests/testthat")` with the project library active:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 120 ]`

The new tests cover rising-order quantiles and the unclipped `sensor4` / `sensor11` range, different missing-value patterns, constant and all-missing columns, GGpairs limits, date sorting and missing counts in the binned view, Pearson and Spearman correlations, mosaic observation counts, boxplot fences without deleting rows, and the absence of `tabplot` and `ffbase` from `DESCRIPTION`, `app.R`, and `renv.lock`. The Phase 1 loader, role, and title tests still pass.

## 6. Remaining limitations

- The outlier table is not on screen yet. The count and `outlier_summary()` are the preparation for that table.
- There is still no shared filter and no separate time-series tab.
- The binned view uses one row of panels per data type (numeric, date, categorical), rather than a single stacked column for every variable.
- Date summaries are the mean of the bin, rounded to a day for the axis.
- A 30-sensor rising plot is correct and crowded. The legend lists every series.
- A 30-sensor correlation chart encodes the coefficient by colour and does not print all 900 numbers.
- GGpairs stops at 8 variables. Mosaic stops at 3 variables and 12 levels.
- `Y` is still only an optional numeric column. No meaning is assigned to it or to the sensors.

## 7. Examples

These are drawn from `data/Ass1Data.csv`. The four-sensor rising plot is the clear view of the old clipping bug. The app's default rising plot uses all 30 sensors and the same axis rule, so those maxima remain visible.

![Rising-order plot for sensor1, sensor4, sensor6, and sensor11](phase2_examples/rising_four_sensors.png)

![Binned columns sorted by Date](phase2_examples/binned_by_date.png)

![Spearman correlation for four sensors](phase2_examples/correlation_spearman.png)

![Boxplots for four sensors, outliers kept](phase2_examples/boxplots_four_sensors.png)

## Stop

Phase 2 is complete. Waiting for review before Phase 3.
