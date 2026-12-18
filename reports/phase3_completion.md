# SensorScope Phase 3 completion

Phase 3 adds outlier investigation, a D and G comparison, missingness summaries, distribution charts, and relationship ranking. The Phase 2 tabs are still present. The dataset values are unchanged, and `source_backup/` was not edited. Phase 4 has not been started.

## 1. New features

- **Outliers.** One or more sensors, or all 30. Adjustable IQR multiplier, default 1.5. The summary gives the lower fence, upper fence, outlier count, and percentage of observed values. The detail table lists ID, Date, ID prefix, sensor, value, and both fences. The table can be filtered and sorted. Flagged rows stay in the data.
- **D and G.** Groups are the ID prefix. The tab states the group sizes and, for the selected sensors, the mean, median, standard deviation, IQR, missing count, and missing percentage in each group. Boxplots and violin plots use a separate scale for each sensor.
- **Missingness.** The existing row image remains. Added: counts and percentages by sensor, a bar chart, a year-by-sensor heatmap, counts by ID prefix, the observed missingness patterns, and a list of sensors at or above a percentage threshold (default 10).
- **Distributions.** Histograms with a bin control, density plots, boxplots, and violin plots for the selected sensors. Centering and scaling are optional. A summary table reports the count, missing count, mean, median, standard deviation, IQR, minimum, and maximum.
- **Relationships.** Pearson ranking of sensor pairs, the strongest positive and negative coefficients, a Pearson-versus-Spearman table, and a scatterplot coloured by ID prefix. The row set can be all rows, the D prefix, or the G prefix.

`Y` can be added from a checkbox on the new sensor views. It is off by default.

## 2. Analytical methodology

Outlier fences use the same hinges as the boxplots: the lower fence is the lower hinge minus the multiplier times the hinge IQR, and the upper fence is the upper hinge plus that product. A value is flagged only when it falls strictly outside the fences. The percentage divides the flagged count by the number of finite values, not by the number of rows. An all-missing column has no fence. A constant column has an IQR of zero, so equal values are not flagged.

Group statistics are computed on the finite values inside each prefix. The mean, median, standard deviation, and IQR describe those observed values. Missing counts are reported beside them and are not filled in. The prefix is only a label taken from `ID`.

Missingness is the count of non-finite measurements. A pattern is the set of sensors missing on the same row. Rows with no missing sensor measurement are labelled complete. No row is dropped.

Distribution charts omit missing values. Centering subtracts the mean of the observed values. Scaling divides by their standard deviation and does not divide a constant column. A density is drawn only when a column has at least two distinct observed values. Histograms, boxplots, and violins still show a constant column.

Relationships use pairwise complete observations. Each unordered pair is ranked once. Pearson and Spearman are both reported. The scatterplot states both coefficients and the number of complete pairs, and it says that correlation is not causation. Restricting the rows to one prefix recomputes the coefficients on that prefix only.

## 3. Files created and modified

New analysis code:

- `R/prefixes.R`
- `R/outliers.R`
- `R/groups.R`
- `R/missingness.R`
- `R/distributions.R`
- `R/relationships.R`

New modules:

- `modules/mod_outliers.R`
- `modules/mod_groups.R`
- `modules/mod_sensor_distribution.R`
- `modules/mod_relationships.R`

Updated:

- `app.R`
- `R/plot_boxplot.R` (shared fence function; the boxplot behaviour is unchanged)
- `modules/mod_missing.R`
- `modules/mod_distribution.R` (the outlier note now points at the Outliers tab)
- `DESCRIPTION` (version 0.3.0)
- `README.md`

New tests:

- `tests/testthat/test-outliers.R`
- `tests/testthat/test-groups.R`
- `tests/testthat/test-missingness.R`
- `tests/testthat/test-distributions.R`
- `tests/testthat/test-relationships.R`

`source_backup/` hashes are unchanged: `F0CFA2BB7B9F9B76` (`global.R`), `145A96271DAAC86B` (`ui.R`), `E81AFC064179C6A3` (`server.R`), `A4F93784D52B2A7E` (`Ass1Data.csv`).

## 4. Validation results

At an IQR multiplier of 1.5, each of `sensor4`, `sensor8`, `sensor11`, `sensor16`, `sensor22`, `sensor24`, and `sensor28` has 63 outliers. Those 63 rows are the same IDs on every one of those sensors, and every flagged row has prefix D. That is 441 flagged values and no G row. The data frame remains 360 rows.

At a multiplier of 3 the same hinges give 63, 63, 63, and 63 for `sensor4`, `sensor8`, `sensor11`, and `sensor16`; 16 for `sensor22`; 10 for `sensor28`; and 0 for `sensor24`. This matches the Phase 0 audit.

Prefix counts are D = 63 and G = 297.

`sensor6` has 104 missing values out of 360 (256 available, 28.89%). Of those, 16 are in the D prefix and 88 are in the G prefix. The year counts for `sensor6` sum to 104.

`sensor4` and `sensor8` have Pearson 0.996 and Spearman 0.934 on 340 complete pairs from all rows. Inside the D prefix the same pair is Pearson -0.129 and Spearman -0.125 on all 63 rows. Inside the G prefix it is Pearson 0.879 on 277 complete pairs. The large all-rows coefficient is not a within-D relationship, and it is not evidence that one sensor causes the other.

## 5. Test results

`testthat::test_dir("tests/testthat")` with the project library active:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 203 ]`

The new tests cover both IQR multipliers, the shared 63 D-prefix IDs, empty selections, constant and all-missing columns, D and G counts, group summaries, `sensor6` missingness by sensor, year, and prefix, distribution statistics, density handling of a constant column, correlation ranking, the D-prefix pair, and Pearson versus Spearman. The Phase 1 and Phase 2 tests still pass.

The running app was checked on these points: the outlier summary shows 63 for each of the seven sensors at 1.5 and the audit counts at 3; the detail table has 441 entries with ID, Date, prefix, sensor, value, and fences; the group line reads "D = 63 observations. G = 297 observations"; the missingness table shows `sensor6` at 104 of 360; the relationship table lists `sensor4` and `sensor8` at 0.996 on all rows and -0.129 on the D prefix; the distribution and rising-order plots still draw; the dimensions remain "Rows: 360 | Columns: 44".

## 6. Screenshots

![D and G distributions for four sensors](phase3_examples/group_comparison.png)

![sensor4 and sensor8 on all rows, coloured by ID prefix](phase3_examples/scatter_all.png)

![sensor4 and sensor8 inside the D prefix](phase3_examples/scatter_d.png)

![Histograms for sensor1, sensor4, and sensor6](phase3_examples/histograms.png)

![Percent missing by sensor](phase3_examples/missing_by_sensor.png)

![Percent missing by sensor and year](phase3_examples/missing_by_year.png)

## 7. Remaining limitations

- There is still no shared filter and no separate time-series view.
- The outlier table lists flagged values. It does not export a file, and it does not remove or replace those values.
- A density is omitted for a column with no variation. The histogram and the summary still include that column.
- The year heatmap is readable for 30 sensors and becomes dense if more columns are added later.
- Pair ranking reports co-variation. It does not identify a cause, and the within-D coefficients for the seven high-range sensors are small.

## Stop

Phase 3 is complete. Waiting for approval before Phase 4.
