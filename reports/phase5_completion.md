# SensorScope Phase 5 completion

Phase 5 tightens reliability, responsiveness, and the dashboard. The analytical views are the same ones Phase 4 shipped. The loaded file is unchanged, and `source_backup/` was not edited. Phase 6 has not been started.

The inspection before these changes is in `reports/phase5_initial_assessment.md`.

## 1. Reliability

- An invalid date leaves the date filter open and the status line says so. A reversed range is ordered so the earlier date is the start, and the status line says that it was ordered.
- An empty GGpairs, mosaic, or binned-column selection shows the request for a selection. Previously those panels went blank.
- An outlier fence built from fewer than four observed values is described as unstable. The fence rule itself is unchanged.
- GGpairs still omits missing values inside each panel. The sidebar says that once. The repeated ggplot2 "Removed N rows..." warnings from drawing that plot are muffled. Other warnings are not. A check of the server log after opening GGpairs showed none of those warnings.
- If GGpairs, the missingness grid, or the mosaic draw throws, that panel shows one sentence and the message is written to the log. The other tabs stay up, which they already did because each output is isolated.

## 2. Performance

Measurements are elapsed seconds on this machine, R 4.5.3, project library, construction plus drawing on a null PDF device, two repetitions. "Before" is the Phase 4 code. "After" is the same scripts with the shared plot theme loaded. These are single draws, not a slider drag.

| Operation | Before (min–max) | After (min–max) |
| --- | --- | --- |
| Pearson heatmap, 30 sensors | 0.37–1.22 s | 0.25–1.30 s |
| Boxplot, 30 sensors | 1.78–1.98 s | 1.79–2.25 s |
| Time plot, 4 sensors | 0.33–0.39 s | 0.38–0.42 s |
| Time plot, 30 sensors | 1.80–1.88 s | 2.33–2.51 s |
| Binned columns, six fields | 0.86–0.94 s | 1.03–1.11 s |
| Missingness grid | 0.23–0.30 s | 0.23–0.33 s |
| GGpairs, six sensors | 3.87–4.35 s | 4.00–4.13 s |
| Rising order, four sensors | 0.15–0.19 s | 0.15–0.21 s |

The filter stayed under 0.03 seconds. The slow work is drawing. GGpairs is still about four seconds, and it was not replaced. The 30-sensor time plot is a bit slower with the shared theme.

What changed is how often a slow draw is requested. The boxplot whisker slider and the two bin sliders wait 300 ms after the last movement before drawing again. One 30-sensor boxplot draw is about two seconds, and one binned-column draw is about one second, so a drag no longer starts that draw on every step. The histogram bin slider is in that 300 ms wait as well. Its build time was about 0.05 seconds, so the wait avoids a burst of small redraws. The missingness threshold was left alone because it only filters a small table.

No second copy of the filtered frame was added. Hidden tabs still wait until they are opened.

## 3. Dashboard

- Overview shows rows, columns, missing cells, the D count, the G count, and the date span for the current filter. The default reads 360 rows, 44 columns, 521 missing cells, D 63, G 297, dates 2018-01-12 through 2024-11-28.
- Chart controls appear only for the open chart. Overview shows the filters alone.
- The date fields are stacked and show the full dates.
- Tab labels no longer repeat the word "Plot".
- The page uses a light background, dark text (`#1b2430` on `#f4f7fb`), and a navy primary (`#1f4e79`). Help text is `#3d4c5c`. Plots share one theme. The page language is English.
- Each plot has a text alternative. The filter status is a polite live region.
- The time plot grows with the number of sensors. Four sensors draw at 680 pixels.

## 4. Files

New:

- `R/theme.R`
- `R/ui_safety.R`
- `tests/testthat/test-phase5.R`
- `reports/phase5_initial_assessment.md`

Updated:

- `app.R`
- `R/filters.R`
- `R/outliers.R`
- the plot files, so they use the shared theme when it is loaded
- the modules for overview, filters, mosaic, GGpairs, correlation, missingness, distributions, groups, relationships, time, boxplot, rising order, and binned columns
- `DESCRIPTION` (version 0.5.0)
- `README.md`

`source_backup/` hashes are unchanged: `F0CFA2BB7B9F9B76` (`global.R`), `145A96271DAAC86B` (`ui.R`), `E81AFC064179C6A3` (`server.R`), `A4F93784D52B2A7E` (`Ass1Data.csv`).

## 5. Tests and the running app

`testthat::test_dir("tests/testthat")` with the project library active:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 252 ]`

New checks cover an invalid date, a reversed date, the small-sample fence note, the shared theme, and the rule that only a warning beginning "Removed " is muffled.

In the browser: Overview shows the five counts and the full date span, and the chart controls are hidden. Boxplot shows only its own controls, draws, and reports 441 values outside the 1.5 fence. D only updates the status to 63 of 360 and the cards to 63 rows, 16 missing cells, D 63, G 0, dates 2018-04-05 through 2019-06-13. GGpairs draws the six-sensor matrix and the log stays clear of the omitted-row warnings. The time plot draws four panels at 680 pixels with its text alternative set.

## 6. Remaining limitations

- GGpairs is still the slow view. Six sensors take about four seconds to draw.
- A single chart was not made faster. The slider change avoids repeated draws while the handle is moving.
- The 30-sensor time plot takes about 2.4 seconds to draw with the shared theme, up from about 1.8 seconds.
- Data Table still wraps onto a second line of tabs.
- The Relationships tab can still narrow the prefix again after the sidebar filter.

## Stop

Phase 5 is complete. Waiting for approval before Phase 6.
