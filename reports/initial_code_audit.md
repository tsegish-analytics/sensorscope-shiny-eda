# SensorScope — initial code audit

Audit date: 18 December 2026.

Scope: the original application in `source_backup/` (`global.R`, `ui.R`, `server.R`, `Ass1Data.csv`). Nothing in that folder was modified. The application was not rewritten.

The file was profiled by reading it the same way `global.R` does (`read.csv(..., header = TRUE, stringsAsFactors = TRUE)`, then `as.Date()` on `Date`), using R 4.5.3 and the package versions listed in `technical_recommendations.md`. Plot functions were executed against that data frame. A second, in-memory copy was given a constant column and an all-missing column so unguarded branches could be distinguished from behaviour on the supplied file.

Labels used below:

- **Confirmed on this file.** The supplied CSV and the current code produce the wrong result or an error.
- **Latent.** The supplied CSV does not contain the triggering data. The same code path failed when a copy was altered. These are real defects in the code, and they are not currently exercised.
- **Gap.** A project objective that the original application does not implement. Not a defect in an existing feature.

## 1. What the application is

A single-file Shiny app in the classic `global.R` / `ui.R` / `server.R` layout. `bslib::page_sidebar()` provides the page. One static data frame, `dat`, is loaded at startup and shared by every output. There is no data upload, no row filter, and no module.

Startup in `global.R`:

1. Attach `shiny`, `vcd`, `GGally`, `corrgram`, `visdat`, `DT`, `car`, `dplyr`, `ggplot2`, `tabplot`.
2. `read.csv("Ass1Data.csv", header = TRUE, stringsAsFactors = TRUE)`.
3. `dat$Date <- as.Date(dat$Date)`.
4. `num_vars`: names where `is.numeric` is true.
5. `fact_vars`: names where `is.factor` is true.

`dplyr` is attached and never called. `Date` becomes class `Date`, so it is in neither `num_vars` nor `fact_vars`.

On this file that classification is:

| Role the code actually uses | Columns |
| --- | --- |
| Numeric (correlation, boxplot, rising-order choices) | `Y`, `sensor1`–`sensor30` (31 columns) |
| Factor (mosaic choices, GGpairs colour choices) | `ID`, `Operator`, `Priority`, `Price`, `Speed`, `Duration`, `Temp`, `Location`, `Agreed`, `State`, `Class`, `Surface` |
| Neither | `Date` |
| Selectable in GGpairs and TabPlot | every column, including `ID` and `Date` |

There is no sensor-versus-metadata rule. A column is a "sensor" in the plots only when R considers it numeric. `Y` is therefore analysed with the sensors. `ID` is a categorical choice because `stringsAsFactors = TRUE` turned a record identifier into a 360-level factor.

## 2. Features to preserve

Every current view should remain available. The professional rebuild extends them; it does not remove them.

| View | What it does today | Preserve |
| --- | --- | --- |
| Data dimensions | `Rows: 360 \| Columns: 44` | Yes |
| Summary | `summary(dat)` | Yes |
| Mosaic plot | `vcd::mosaic` for 2 or 3 factors. Default `Price` and `Priority`. Guards for fewer than 2 and more than 3 variables | Yes, including the 2–3 variable guard |
| GGpairs | `GGally::ggpairs` on a user-selected column set. Default `sensor1`–`sensor6`. Optional colour from a factor, or `"None"` | Yes |
| Correlation plot | Pearson or Spearman via `cor(..., use = "pairwise.complete.obs")`, drawn with `corrgram(..., order = TRUE)` | Yes, including both methods and pairwise complete observations |
| Missingness | `visdat::vis_miss` | Yes. It renders on this file (`ggplot` object, printed successfully) |
| Boxplot | All numeric columns, optional `scale(center, scale)`, whisker coefficient from a slider (1 to 3, default 1.5), drawn with `car::Boxplot` | Yes, including center, scale, and the threshold |
| Rising-order plot | Selected numerics, each sorted independently, overlaid as lines. Optional center and scale. Default `sensor1`, `sensor4`, `sensor6`, `sensor11` | Yes |
| TabPlot | Selected columns (2 to 8), bin count 5 to 50 (default 20), sort variable (default `Date`). Default columns are the first six: `Y`, `ID`, `Operator`, `Date`, `Priority`, `Price` | Yes, including the 2–8 column guard |
| Data table | `DT::datatable` with 10 rows per page and horizontal scroll | Yes |

The sidebar controls that belong to those views stay: center, scale, outlier threshold, rising variables, correlation method, GGpairs variables and colour, TabPlot variables, sort, and bins, mosaic variables.

## 3. Confirmed defects on this file

### 3.1 Rising-order plot clips later series and does not share an x-axis

`server.R` sorts each selected column after `na.omit`, draws the first with `plot()`, and adds the rest with `lines()`. `plot()` fixes `ylim` and `xlim` from that first series only. Later points outside that rectangle are clipped. Because each column drops its own missing values, the x coordinate is "rank among non-missing values of this column", and the series have different lengths.

Default selection, measured on this file:

| Variable | Non-missing | Minimum | Maximum |
| --- | ---: | ---: | ---: |
| `sensor1` (draws the axes) | 349 | -13.84 | 48.43 |
| `sensor4` | 348 | -5.16 | 369.62 |
| `sensor6` | 256 | -9.10 | 47.82 |
| `sensor11` | 350 | 0.08 | 368.12 |

`sensor4` and `sensor11` are in the default selection and extend to about 370, against a y-axis that stops at 48.43. `sensor6` contributes 256 points against an x-axis of length 349, so its curve stops early and is not on the same rank scale. Across all 30 sensors there are 12 distinct non-missing lengths.

Colour is the base palette index (`col = i`). Indices repeat after 8, so a selection longer than 8 reuses colours. The default of 4 series does not hit that.

Turning center/scale on changes the values before sorting, so the clipping is worst at the default (both checkboxes off). The axis bug remains whenever the first series does not cover the range of the later series.

### 3.2 TabPlot sort control does not sort the plot

The server sorts with `dat[order(dat[[input$tab_sort]]), ]`, subsets the selected columns, then calls `tableplot(tab_data, nBins = input$tab_bins)`.

`tableplot()` (version 1.4.1) has its own sort: `sortCol = 1`, `decreasing = TRUE`. It bins the sorted result. An ascending pre-sort and a descending pre-sort of the same columns produced identical bin objects. The application path (order by `Date`, then drop `Date` from a selection that starts with `sensor1`) matched `sortCol = "sensor1", decreasing = TRUE`, and did not match a sort on the second selected column.

Consequence on the real default:

- The dropdown says the sort variable is `Date`.
- The selected columns start with `Y`.
- The plot the user sees is sorted by `Y`, descending.
- Changing "Sort tabplot observations by" does not change the bins.

`tableplot()` also refuses to sort on a `Date` column. Both of these calls fail with `no applicable method for 'as.hi' applied to an object of class "Date"`:

- `tableplot(..., sortCol = "Date")` when `Date` is one of the plotted columns.
- `tableplot()` with `Date` as the first column, because the default `sortCol` is column 1.

The shipped default does not crash, because column 1 is `Y`. Choosing `Date` first, which the sort control invites, crashes the panel. When `Date` is not the sort column, this version of `tableplot` coerces it and plots it as numeric (`isNumber` is true for `Date` in the returned object).

The default column list also includes `ID` (360 levels). `tableplot` accepted that selection with no warning. An identifier with one distinct value per row cannot form a meaningful stacked bar. The panel does not say so.

### 3.3 GGpairs rejects high-cardinality columns and does not limit how many columns are drawn

`GGally` 2.4.0 raises:

`Column "ID" has more levels (360) than the threshold (15) allowed.`

`ID` is in `choices = names(dat)`, so selecting it is a normal use of the control. The same threshold will reject any factor with more than 15 levels. None of the other factors on this file exceed 4 levels, so the failure is specific to `ID` (and to any future high-cardinality text column read as a factor).

A GGpairs of `sensor1`–`sensor6` builds successfully. A GGpairs that includes `Date` renders. There is no cap on the number of selected columns. GGpairs is quadratic in the number of columns; the control allows all 44.

Colouring: `aes(color = dat[[input$color_var]])` was compared with a proper column mapping (`aes(color = Price)` on a 40-row complete subset). The point colours matched in GGally 2.4.0. Colouring the six-sensor default by `Priority` also rendered. This is not a confirmed functional bug on the installed GGally. It is fragile: the colour vector is taken from the global `dat` rather than from a column of the plotted frame, and the aesthetic is a call rather than a column name, so the legend title is not the variable name. The supported form is to add the colour column to the plotted data and map it by name. Colouring by `ID` renders one level per row; that selection should not be offered.

### 3.4 Mosaic drops missing categories without saying so

`vcd::mosaic(~ Price + Priority, data = dat)` runs. `Priority` is complete. `Price` is missing on 14 rows. The structable is 3 by 3 (`Cheap`, `Expensive`, `Fair` by `High`, `Low`, `Medium`). The missing `Price` level is absent. The plot is based on 346 of 360 rows. The panel has no note.

The 2-variable and 3-variable guards work. `~ Class + Surface + Location` rendered. A mosaic that includes `ID` was not drawn: the `ID` × `Priority` table is 360 by 3 with 1,080 cells. `ID` is still offered in the mosaic picker. Column names on this file are syntactic, so `as.formula(paste("~", paste(..., collapse = "+")))` works. Names with spaces or hyphens would break that construction. That case is not present here.

Factor levels are alphabetical because `stringsAsFactors = TRUE` does not set an ordered factor. Mosaic axis order is therefore alphabetical: `Priority` is High, Low, Medium; `Duration` is Long, Short, Very Long; `Temp` is Cold, Hot, Warm. The application never records a domain order. This audit does not invent one.

### 3.5 Combined boxplot is dominated by scale, and every outlier is labelled

`car::Boxplot.matrix` forwards to `Boxplot.data.frame`, whose default is `id = TRUE`. Every point beyond the whiskers is labelled with its row number.

On this file the unscaled numeric columns do not share a scale. `sensor1` spans about -14 to 48. Seven columns reach about 370 (`sensor4`, `sensor8`, `sensor11`, `sensor16`, `sensor22`, `sensor24`, `sensor28`). With center and scale off (the default), the smaller boxes are compressed. The center and scale checkboxes do run: all four combinations of `scale(center, scale)` produced a plot on this file. They are off by default, and they apply to every numeric column at once, including `Y`. There is no column picker.

Those seven wide columns each have 63 Tukey outliers at the default 1.5 IQR, so the default plot attempts a large set of text labels. See `dataset_profile.md` for the row set those 63 points belong to.

`scale()` itself matches the checkboxes, with one statistical mismatch: `scale(x, center = FALSE, scale = TRUE)` divides by the root-mean-square of the raw column, not by the standard deviation. The checkbox label says "Scale". A z-score is what users get only when both Center and Scale are on.

### 3.6 The data file is found only when the working directory is `source_backup/`

`read.csv("Ass1Data.csv")` uses the process working directory. `Ass1Data.csv` is not in the project root (`file.exists` is false there and true in `source_backup/`). Launching the app from the project root fails before the UI appears. There is no `here`, no path relative to the script, and no application directory argument.

### 3.7 Personal name and student number are in the window title

`ui.R` sets the `page_sidebar` title to the assignment name plus a full personal name and a student number. That string is the browser title. It must be removed before any remote, public or private, that other people can see. The replacement title is the product title, SensorScope, not the assignment title. The student number is intentionally not repeated in these reports.

## 4. Latent defects (not triggered by this CSV)

This file has no all-missing column and no zero-variance numeric column. Every numeric column has a positive standard deviation, and within each column every non-missing value is unique. Pairwise Pearson and Spearman matrices of the 31 numeric columns have no missing entries. `corrgram(..., order = TRUE)` succeeds on that matrix.

The code does not test for those conditions. On a copy with one constant numeric column and one all-missing numeric column:

| Path | Result |
| --- | --- |
| `cor(..., use = "pairwise.complete.obs")` | Correlations involving either column are `NA`, including the diagonal. 128 missing cells in the expanded matrix |
| `corrgram(that matrix, order = TRUE)` | Error: `infinite or missing values in 'x'`. `order = TRUE` calls `eigen()` on the correlation matrix |
| `scale(center = TRUE, scale = TRUE)` | `NaN` in the constant column and the all-missing column |
| `car::Boxplot` on that scaled matrix | Returned a plot, with `min`/`max` warnings about no non-missing arguments |
| Rising-order plot of an all-missing first variable | Error: `need finite 'xlim' values'` |

`corrgram` does not recompute correlations when the matrix is symmetric and looks like a correlation matrix (`type` becomes `"corr"`, and `cmat <- x`). The Pearson/Spearman selector is honoured on the real file. The failure appears only when `eigen()` receives non-finite correlations. `order = TRUE` is the first two eigenvectors, ordered by angle. It is not a hierarchical clustering.

## 5. Plot-by-plot notes

### Correlation

- Numeric columns only, which on this file means `Y` and all 30 sensors. No selector. A 31-variable corrgram is crowded in the default 400px plot height, and variable order follows the PCA angle, so a named sensor is not in index order.
- `lower.panel = panel.shade`. `upper.panel` is left at the default, which is also `panel.shade`. `text.panel = panel.txt` prints names on the diagonal. The plot does not print the correlation coefficient.
- Pairwise complete observations is the right default on this file: only 201 of 360 rows are complete, while most sensor pairs still have about 330–350 overlapping rows. `sensor5` with `sensor6` is lower (n = 246) because `sensor6` is missing 104 values. The plot does not show n.

### GGpairs colour

Works for a low-cardinality factor in the installed GGally, including a factor that is not one of the plotted columns. Replace the global-vector aesthetic when the plot is rebuilt, and keep a column cap (the current default of six sensors is a sensible cap to enforce, with an explicit override).

### Rising-order

The chart type is worth keeping. The default variables are real columns. The drawing code needs a shared y-limit (the combined range) and a shared x-definition (quantile or index after a common missingness rule), plus a legend that can survive more than eight series.

### Boxplot

`range` on `car::Boxplot` is the standard whisker multiplier. The slider (1 to 3, step 0.1, default 1.5) matches that argument. `range = 0`, which would draw whiskers to the extremes, is outside the slider. That is acceptable.

### Mosaic

Guards for 2 and 3 variables are worth keeping. Add a cardinality cap and a line that reports how many rows were omitted for missingness.

### TabPlot

The 2-to-8 variable guard and the bin slider are worth keeping. The sort control has to be passed through as `sortCol`, and `Date` has to be converted to a type `tableplot` can sort, or the table-plot has to be replaced by an implementation that can sort on `Date`. See the dependency section: the package itself is not available from CRAN.

### Missingness

`vis_miss` on 360 by 44 draws successfully. `summary(dat)` is 88 lines and already shows per-column NA counts, so the Summary tab is a usable companion. Neither view gives a rate table, a sort by missingness, or a highlight of `sensor6`. Both views should stay; the rate table is new work.

### Data table

`DTOutput` + `DT::datatable` is paired correctly. Processing is client-side. At 360 by 44 that is fine. It will not stay fine if the series grows by orders of magnitude. There are no column filters beyond what DT provides by default.

## 6. Reactive model and performance

`dat`, `num_vars`, and `fact_vars` are globals computed once. Outputs close over `dat`. Shiny's dependency tracking is doing the right small thing: the correlation plot depends on `input$corr_method`, the boxplot on `center`, `scale`, and `outlier`, and so on. Changing one control does not invalidate the other plots. `suspendWhenHidden` remains at its default, so a tab that has not been opened is not drawn.

What is missing is any reactive data layer:

- No filtered frame, so every plot always sees all 360 rows.
- No shared preparation (numeric subset, pairwise correlation, scaled matrix). Each output repeats `dat[, sapply(dat, is.numeric)]`.
- No `validate` / `need` except the mosaic count check and the TabPlot 2-to-8 check. The rising plot, GGpairs, correlation plot, and boxplot surface raw errors.
- No debounce on the outlier slider or the bin slider. At this size a redraw is cheap. The cost appears when GGpairs is given many columns.
- Slider and select inputs for every tab are visible at once. Most of them do nothing for the tab in front of the user.

This file is small enough that `vis_miss`, `summary`, the 31-variable corrgram, and a 6-variable GGpairs all complete. Performance work is a guard and a structure problem, not a "the current CSV is too big" problem.

## 7. Objectives the original app does not meet

These are gaps. The existing views that partially cover them stay.

| Objective | Where it stands |
| --- | --- |
| Sensor measurement exploration | Partial. Numerics are plotted, but sensors are not separated from `Y`, and `ID` is offered as a category |
| Statistical summaries | `summary()` only. No grouped summary, no n, no user-selected columns |
| Sensor distributions | One combined boxplot and the rising-order plot. No histogram or density |
| Relationships | GGpairs, on user-selected columns |
| Correlation | Corrgram, all numeric columns, no coefficients printed |
| Missing measurements | `vis_miss` plus NA counts inside `summary()` |
| Outlier detection | Whiskers and text labels. No outlier table, no way to inspect the 63-row group as a group |
| Temporal patterns | `Date` is parsed and valid, and unused as a time axis. The rising plot sorts by value. TabPlot's date sort does not work |
| Interactive graphics | DT is interactive. Plots are static `renderPlot` images. No hover, brush, or zoom |
| Filtering | No date range, no category filter, no sensor filter |

## 8. What was checked and is not a defect

- `Date` parses with `as.Date` under the default `%Y-%m-%d` format. Zero dates become NA. Range 2018-01-12 to 2024-11-28.
- Default inputs `Price`, `Priority`, `sensor1`–`sensor6`, and the rising-order defaults all exist.
- `page_sidebar` argument structure is valid. The tab set is the main panel.
- The Pearson/Spearman matrix is passed through as a correlation matrix. `corrgram` does not square it by correlating it again.
- `read.csv(..., stringsAsFactors = TRUE)` is explicit, so the R 4.0 default change is not an accidental bug. It is still the wrong policy for `ID`.
- No duplicate column names, no duplicate rows, no identical numeric pairs, no blank strings, and no sentinel codes (`""`, `"NULL"`, `"-999"`, `9999`, and the usual variants) in this file.
