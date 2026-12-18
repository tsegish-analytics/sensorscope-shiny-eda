# SensorScope Phase 5 initial assessment

Inspection was done before any Phase 5 change. The loaded file and `source_backup/` were not modified. The running app was the Phase 4 build, opened at `http://127.0.0.1:5768/`.

## 1. What is already solid

- One filter reactive feeds every analytical tab. The filter itself is cheap: 10 calls on the full file had a median under 0.03 seconds, and a D-only call was under 0.01 seconds.
- Hidden tabs stay suspended until they are opened, so a filter change redraws the visible tab.
- Most charts already return `ok = FALSE` with a sentence for an empty selection, fewer than two rows, a constant column, or too many GGpairs columns. A one-row correlation and a nine-column GGpairs selection both return a message rather than an error.
- Tukey fences are undefined below two observed values. Correlation drops constant and all-missing columns before `cor()` runs.
- Shiny isolates outputs, so one chart error does not tear down the other tabs.
- The test suite at the start of this phase is the Phase 4 suite: 238 passing tests.

## 2. Reliability gaps

- An invalid date (`NA`) does not filter, and it does not say so. A probe with a missing start date kept all 360 rows.
- A reversed date range is swapped silently. The probe from 2019-01-01 back to 2018-06-01 kept 31 rows and started at 2018-06-01, with no note.
- Several controls use `req()` on an empty selection (`GGpairs`, mosaic, binned columns). The panel then goes blank instead of showing the sentence the plot function already knows how to write.
- An outlier report on three rows returns `ok = TRUE` and an empty message. A fence from two or three points is a weak description of a tail, and the panel does not say that.
- Printing a four-column GGpairs object signalled 16 warnings, 11 of them distinct. They are ggplot2 notices that missing values were omitted from a density or a point layer (`Removed N rows containing missing values`). `pairs_plot()` already wraps the constructor in `suppressWarnings()`, but the warnings fire again when the plot is drawn. The panel never says that those points were omitted.
- `vis_miss` and the mosaic plot call other packages directly. A failure there becomes the package text in that panel. The rest of the app stays up.

## 3. Performance

Timings are elapsed seconds on this machine, R 4.5.3, project library, `reports/_phase5_probe.R` for object construction and `reports/_phase5_draw.R` for construction plus drawing on a null PDF device. Two or three repetitions. These are the draws a tab actually waits on.

| Operation | Construct (median) | Construct and draw (min–max) |
| --- | --- | --- |
| Shared filter, full range | < 0.03 s | not a plot |
| Pearson heatmap, 30 sensors | 0.06 s (first call 1.26 s) | 0.37–1.22 s |
| Boxplot, 30 sensors | 0.10 s | 1.78–1.98 s |
| Time plot, 4 sensors | 0.05 s | 0.33–0.39 s |
| Time plot, 30 sensors | 0.08 s | 1.80–1.88 s |
| Binned columns, default six fields | 0.37 s | 0.86–0.94 s |
| `vis_miss`, 360 by 44 | 0.12 s | 0.23–0.30 s |
| GGpairs, six sensors | 0.06 s | 3.87–4.35 s |
| Rising order, four sensors | not separated | 0.15–0.19 s |
| Outlier report, 30 sensors | 0.02 s | table, not a plot |
| Histogram, four sensors | 0.05 s | not drawn in the probe |

The expensive work is drawing, not filtering and not a second copy of the data frame. GGpairs at the allowed maximum of eight columns would be slower than the six-column timing; the cap is already in place. There is no second correlation computed for a hidden tab.

The boxplot whisker slider and the bin sliders send a new value on every step. One 30-sensor boxplot draw is about 1.9 seconds, and one binned-column draw is about 0.9 seconds. A drag therefore repeats a slow draw. The histogram build is about 0.05 seconds, so that slider is a burst of small redraws rather than a slow chart. The outlier table for 30 sensors is about 0.02 seconds to compute. Caching another copy of the filtered frame would not move these numbers. GGpairs is slow because of the amount of drawing, and replacing it would remove a view this phase is not meant to remove.

## 4. Design and usability, from the running app

The first screen shows the line `Rows: 360 | Columns: 44` and a large empty panel. The date span, the 521 missing cells, and the D and G counts are not on that screen.

The sidebar always shows the boxplot, rising-order, correlation, GGpairs, binned-column, and mosaic controls, including while Overview is selected. Those controls belong to other tabs. The audit already noted that most of them do nothing for the tab in front of the user. Phase 3 put its controls inside the tab. Phase 2 left its controls in the sidebar.

The date fields are clipped (`2018-01-` and `2024-11-`) because the two inputs share one narrow row.

The tab strip wraps. Several labels repeat the word "Plot" (`Mosaic Plot`, `GGpairs Plot`, `Correlation Plot`, `Rising Order Plot`).

Plots use `theme_minimal` with ad hoc sizes. The page is the default Bootstrap skin. Help text is the muted grey Bootstrap uses, which is lighter than the body text. Plot images have no text alternative. The filter status is not announced as a live region.

The time plot is fixed at 760 pixels. Thirty sensors were drawn in about 1.8 seconds and would be squeezed into that height. The default of four sensors is fine at that height.

## 5. Changes this phase will make

- Say when a date is invalid, and say when a reversed range was ordered.
- Replace silent `req()` stops with the messages the plot functions already return.
- Note when an outlier fence is based on fewer than four observed values, without changing the fence rule.
- On GGpairs, muffle only the repeated "removed rows" draw warnings and state once that missing values are omitted. Any other warning still surfaces.
- Catch a failure inside GGpairs, `vis_miss`, and the mosaic draw, write it to the log, and show one sentence in that panel.
- Debounce the boxplot whisker slider and the two bin sliders by 300 ms. Leave the cheap threshold control alone.
- Give the first tab the counts a reader needs, show chart controls only for the open chart, stack the date fields, shorten the redundant tab labels, and apply one readable theme and one plot theme.
- Add a text alternative on each plot and a polite live region on the filter status.
- Let the time plot grow with the number of sensors.

No new analytical method, no change to the loaded file, and no edit to `source_backup/`.
