# SensorScope Phase 4 completion

Phase 4 adds one shared filter and a time view. Every analytical tab reads the filtered rows. The loaded file is not changed, and `source_backup/` was not edited. Phase 5 has not been started.

## 1. New features

- **Date range.** The selector uses the `Date` column. It opens on the full observed span, 2018-01-12 through 2024-11-28. Dates are parsed and kept in chronological order. When the selected span is the full observed span, rows with a missing date stay in the data. When the span is narrowed, those undated rows fall outside it, and the status line says how many were excluded. This file has no missing dates. The rule is covered with a constructed missing date.
- **ID prefix.** Both, D only, or G only. The default is Both. D is 63 rows and G is 297. The choice combines with the date range and the category limits.
- **Categories.** Operator, Priority, Price, Speed, Duration, Temp, Location, Agreed, State, Class, and Surface. Each is a multi-select inside a collapsed Categories section. An empty list means every level, including missing values. `ID` is not a category filter. When a list is narrowed, a checkbox keeps that column's missing values. It is on by default.
- **One filtered dataset.** The loaded frame stays as it was. A single filter step produces the rows used by Overview, Mosaic, GGpairs, Correlation, Missingness, Distributions, Boxplot, Rising order, Binned columns, the data table, Outliers, D and G, Relationships, and Time.
- **Time.** Selected sensors are plotted against `Date`, one panel each, with its own vertical scale. The default sensors are `sensor1`, `sensor4`, `sensor6`, and `sensor11`. A missing measurement is a break in the line. The value is not filled in, and nothing is forecast. `Y` can be added from a checkbox. It is off by default.

The Relationships tab still has its own row choice (all rows, D, or G). That choice is a further slice of the rows the sidebar has already kept. If the sidebar is G only and the tab asks for D, the result is empty.

## 2. Analytical methodology

Filters subset rows. They do not edit values, impute dates, or drop the D prefix from the loaded file. The status line reports how many of the original 360 rows are showing.

A missing date is retained while the date control still covers every observed date, so an undated row is not removed by a filter the user has not narrowed. A narrowed range excludes it and counts it.

An empty category selection applies no restriction. A non-empty selection keeps the chosen levels. With the checkbox on, missing entries in that column are kept as well. With it off, they are dropped.

The time series is built in long form and keeps missing measurements. For each sensor, a run of observed values shares a line group. A missing value ends that run, so the line stops and starts again at the next observation. A line drawn between two observed dates is those two measurements. It is not a filled gap. Facets use a free vertical scale so a sensor near 370 and a sensor near 50 are both readable.

## 3. Files created and modified

New code:

- `R/filters.R`
- `R/plot_temporal.R`
- `modules/mod_filters.R`
- `modules/mod_temporal.R`

Updated so each view reads the shared rows:

- `app.R`
- `modules/mod_overview.R`
- `modules/mod_mosaic.R`
- `modules/mod_pairs.R`
- `modules/mod_correlation.R`
- `modules/mod_missing.R`
- `modules/mod_outliers.R`
- `modules/mod_groups.R`
- `modules/mod_sensor_distribution.R`
- `modules/mod_relationships.R`
- `modules/mod_distribution.R`
- `modules/mod_tableplot.R`
- `modules/mod_table.R`
- `R/missingness.R` (an empty filtered set returns an empty pattern table)

Also updated: `DESCRIPTION` (version 0.4.0) and `README.md`.

New tests:

- `tests/testthat/test-filters.R`
- `tests/testthat/test-temporal.R`

`source_backup/` hashes are unchanged: `F0CFA2BB7B9F9B76` (`global.R`), `145A96271DAAC86B` (`ui.R`), `E81AFC064179C6A3` (`server.R`), `A4F93784D52B2A7E` (`Ass1Data.csv`).

## 4. Validation results

The default filters return all 360 rows. The source frame remains 360 rows and 521 missing cells.

D only returns 63 rows, dated 2018-04-05 through 2019-06-13, in date order. On that set, `sensor4` stays in the band near 320–370. The four-sensor time plot draws 236 points and leaves 16 missing, which is the D share of the missing `sensor6` values.

G only returns 297 rows. The maximum of `sensor4` on those rows is about 47.7, under 200. The time-plot axis for `sensor4` runs to 50, and the boxplots no longer show a band near 320–370. At the 1.5 IQR fence the boxplot note reports 0 values outside the fence. Returning to Both restores 360 rows, and the same note returns to 441.

Setting the end date to 2018-12-31 leaves 51 rows, and the data table reports 51 entries. Restoring 2024-11-28 returns 360 rows and 360 table entries.

A constructed missing date is kept when the range is the full observed span, and it is excluded, with a count of 1, when the range is narrowed to the earliest observed date. Limiting Price to Cheap drops every other level. With the missing-value checkbox on, the 14 missing Price values stay. An empty prefix selection returns 0 rows.

The `sensor6` time series still contains 104 missing values in the same positions. A series with a missing value between two numbers is drawn as two separate line groups.

## 5. Test results

`testthat::test_dir("tests/testthat")` with the project library active:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 238 ]`

The new tests cover the full-range identity, the untouched source data, the D date span, the G `sensor4` maximum, a constructed missing date, the Price missing-value checkbox, an empty category selection, an empty prefix, retention of the 104 missing `sensor6` values, and the break in the line at a gap. The Phase 1, Phase 2, and Phase 3 tests still pass.

The running app was checked on these points: the status line opens at "Showing 360 of 360 rows" and the dimensions read "Rows: 360 | Columns: 44"; D only updates both to 63 and the summary dates run from 2018-04-05 to 2019-06-13; the Time tab then shows `sensor4` between about 320 and 370, with breaks in `sensor6`; G only updates the status to 297, moves `sensor4` onto a scale that ends at 50, and the boxplots report 0 values outside the 1.5 IQR fence; Both restores 360 rows and the fence note returns to 441; the data table follows the same counts, including 51 rows when the end date is 2018-12-31 and 360 again when that date is restored. The Categories section opens and lists the 11 fields. The server log recorded no errors during these checks.

## 6. Screenshots

![Four sensors over the full date range](phase4_examples/time_default.png)

![sensor4 on the D prefix, in the high band](phase4_examples/time_d_sensor4.png)

![sensor1 and sensor4 on the G prefix](phase4_examples/time_g_prefix.png)

## 7. Remaining limitations

- A line connects successive observed values. It stops only where a measurement is missing. Filtering out the other prefix does not insert a break at the removed dates.
- The category lists start empty on purpose. Empty means every level. A user who wants one level has to select it.
- The Relationships tab can narrow the prefix again after the sidebar filter. The other tabs do not have a second prefix control.
- The time view does not smooth, impute, or forecast.
- Outliers, missing values, and the D prefix stay in the loaded file.

## Stop

Phase 4 is complete. Waiting for approval before Phase 5.
