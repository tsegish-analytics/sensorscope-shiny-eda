# SensorScope — technical recommendations

These recommendations follow the audit in `initial_code_audit.md` and the file profile in `dataset_profile.md`. They are the specification to approve before any application code is written. `source_backup/` stays untouched and remains the behaviour reference.

Constraints that apply to every later phase:

- Do not drop a current view. Dimensions, summary, mosaic, GGpairs, correlation, missingness, boxplot, rising-order plot, table plot, and the data table all remain.
- Do not add predictive models or any other machine-learning step.
- Do not label a column with a physical meaning the file does not state. `Y` stays an unnamed numeric field. The `D` / `G` split stays an identifier prefix.
- Do not invent ordered factor levels. Show the stored alphabetical order until a confirmed order is supplied.

## 1. Target shape

A small R project named for the repository `sensorscope-shiny-eda`, run as a Shiny app, with plot code in ordinary functions so it can be tested without a browser.

```
sensorscope-shiny-eda/
  app.R                      # wires modules only
  DESCRIPTION                # Imports with minimum versions
  renv.lock
  .gitignore
  README.md
  R/
    load_data.R              # path, types, no plot code
    roles.R                  # column roles
    prep.R                   # filters, scaling, correlation guards
    plot_mosaic.R
    plot_pairs.R
    plot_correlation.R
    plot_missing.R
    plot_boxplot.R
    plot_rising.R
    plot_tableplot.R
    plot_temporal.R
  modules/
    mod_filters.R
    mod_overview.R
    mod_missing.R
    mod_distribution.R
    mod_correlation.R
    mod_pairs.R
    mod_mosaic.R
    mod_tableplot.R
    mod_temporal.R
    mod_table.R
  data/
    Ass1Data.csv             # only if redistribution is allowed; see section 6
  tests/testthat/
  source_backup/             # frozen original, not imported by the app
  reports/
```

`global.R` should not return. Library attachment and the data load happen in one place. Each module owns the inputs for its tab. The sidebar stops showing every control on every tab.

Data flow:

1. `load_data()` reads the CSV from a path next to the app, not from the working directory.
2. `roles(data)` returns character vectors: `id`, `time`, `categorical`, `numeric_other`, `sensor`.
3. A filter module returns the current row subset. Every plot module receives that subset.
4. Plot functions are pure: data in, a plot or a structured error out. Modules call `validate` / `need` on that error before drawing.
5. Expensive objects (the pairwise correlation of the current sensor set) live in one `reactive`, not inside each `renderPlot`.

Role rules for this file, implemented as an explicit table the user can edit, not as `is.numeric`:

| Role | Columns | Default in sensor plots |
| --- | --- | --- |
| `id` | `ID` | Excluded. A derived prefix (`D` / `G`) may be used as a filter and a colour, labelled "ID prefix" |
| `time` | `Date` | Time axis only |
| `categorical` | the 11 text fields in the profile | Mosaic, colour, filters. Not GGpairs columns unless chosen and under the cardinality cap |
| `numeric_other` | `Y` | Off by default. Can be added by name. Never described as a target |
| `sensor` | `sensor1`–`sensor30` | On by default for correlation, boxplot, rising-order, distributions |

`ID` is read as character. Categorical fields are read as character and converted to factors only for plots that need levels. `Date` is read as `Date`. Sensors and `Y` are numeric. `stringsAsFactors = TRUE` goes away.

## 2. Fixes, in the order they change results

Each item names the current behaviour, the required behaviour, and how to know it worked. Implementation waits for approval.

### 2.1 Rising-order plot

Current: `ylim` and `xlim` come from the first selected column after its own NAs are dropped. Later series are clipped. The default selection clips `sensor4` and `sensor11` (maxima near 370) to `sensor1`'s range (about -14 to 48).

Required:

- One y-range: the minimum and maximum across all selected series after the chosen center/scale.
- One x-definition, documented on the axis. Prefer a shared quantile grid (for example 200 equally spaced probabilities) so columns with different missingness still span the same axis. Print n per series in the legend.
- Colours from a scale that does not repeat at 8 series.
- If every selected value is missing, a validation message, not `need finite 'xlim' values`.

Check: with the default four sensors and center/scale off, the axis reaches at least 369, and `sensor6` (256 non-missing values) is drawn across the full x-range rather than stopping at index 256.

### 2.2 Table plot sort, and the archived package

Current: the sort dropdown is ignored. `tableplot()` re-sorts by column 1, descending. The default view is sorted by `Y`, not by `Date`. Passing `Date` as the sort column, or leaving `Date` as the first column, errors with `no applicable method for 'as.hi' applied to an object of class "Date"`.

Required: the sort control changes the order of the bins, ascending and descending both work, and sorting by `Date` works on this file.

`tabplot` 1.4.1 on this machine came from GitHub (`mtennekes/tabplot`, sha `b3b876f`). CRAN archived `tabplot` on 19 February 2020; the last CRAN release is 1.3-3. It depends on `bit`, `ff`, and `ffbase`. `ffbase` was archived on 4 April 2022. `install.packages("tabplot")` does not succeed on a clean machine.

Recommendation: keep a table-plot view (binned columns, numeric bars, stacked categories, a sort column, a bin count, a 2-to-8 column guard) and stop importing `tabplot`. Implement that view with maintained packages (`ggplot2` plus `dplyr` is enough at 360 rows). Do not vendor `ff` / `ffbase` into a new project.

Check: default columns sorted by `Date` ascending match the file order (the file is already sorted by date). Sorting by `sensor1` descending matches an independent order of that column. `Date` as the sort column does not error.

### 2.3 GGpairs

Current: selecting `ID` errors because 360 levels exceed GGally's cardinality threshold of 15. There is no column cap. Colour is mapped as `aes(color = dat[[input$color_var]])`, which happened to colour points correctly in GGally 2.4.0 and does not name the legend after the column.

Required:

- Choices for the plotted columns are sensors, plus `Y` and categoricals under the cardinality cap. `ID` is not a choice. `Date` is allowed only as an explicit extra, not in the default.
- Hard cap at 8 columns, with the current default `sensor1`–`sensor6` left as the default. State the cap in the control.
- Put the colour column on the data frame and map it by symbol or `.data[[name]]`. Colour choices are the categorical fields, not `ID`.
- A validation message for any factor that would exceed the GGally threshold, before `ggpairs` is called.

Check: the default six-sensor plot still builds. Selecting `ID` is impossible from the control. Colouring by `Priority` produces a legend titled `Priority`.

### 2.4 Correlation

Current: all 31 numeric columns, shaded on both triangles, names on the diagonal, no coefficients, PCA order. Works on this file. `eigen()` throws `infinite or missing values in 'x'` if any correlation is NA.

Required:

- Default columns are `sensor1`–`sensor30`. `Y` is opt-in.
- Drop columns that are all missing or have fewer than two distinct non-missing values, and list them above the plot.
- Keep Pearson and Spearman and `use = "pairwise.complete.obs"`.
- Print the coefficient (or offer a table of the matrix next to the graphic). Show pairwise n, at least for the cell or as a downloadable table. `sensor5` with `sensor6` at n = 246 should be visible as a smaller overlap.
- Keep a reorder option. If the matrix contains a non-finite value, skip the reorder and say why, instead of calling `eigen`.
- A control to recompute after restricting to one `ID` prefix, so block A in the profile (r about 0.94 to 0.996) can be compared with the within-group correlation.

`corrgram` 1.14 can stay for the first rebuild if the guards are in place. A `ggplot2` tile or `corrplot` is the better long-term dependency because the coefficient and the n are easier to add. Either choice keeps the existing analysis.

### 2.5 Boxplot and outliers

Current: one unscaled panel of every numeric column, outliers labelled via `car::Boxplot` (`id = TRUE` after the matrix is coerced to a data frame). On this file the seven two-group sensors each contribute 63 labels, and the smaller sensors are compressed.

Required:

- Default the displayed columns to the sensors. `Y` opt-in.
- Keep center, scale, and the whisker slider.
- When scale is on and center is off, say that the divisor is the root-mean-square. When both are on, say that the values are z-scores. Default the combined panel to centered and scaled, and offer the raw scale as a switch, so the current raw view still exists.
- Prefer small multiples (`ggplot2`, free y scales) as the primary distribution view, and keep one combined boxplot for comparison. Free y scales make the raw combined-scale problem irrelevant for the primary view.
- Replace text labels on every outlier with an outlier table: row id, date, column, value, fence. `car` can then be dropped. The table is what makes the 63-row group inspectable.

Check: sensors with maxima near 48 and sensors with maxima near 370 are both readable in the small-multiple view. The outlier table, at the default 1.5 fence, contains the 63 `D` rows for each of `sensor4`, `sensor8`, `sensor11`, `sensor16`, `sensor22`, `sensor24`, and `sensor28`, and no `G` row for those columns.

### 2.6 Mosaic and categorical missingness

Current: 2–3 variable guard works. Missing `Price` (14 rows) disappears silently. `ID` is a choice.

Required: keep the 2–3 guard. Remove `ID` from the choices. After the plot, print rows used and rows dropped for missingness (346 used, 14 dropped, for the default `Price` × `Priority`). Cap each variable at a stated number of levels (12 is enough for this file; the largest real categorical has 4). Leave factor order alphabetical until an order is supplied.

### 2.7 Missingness

Keep `vis_miss`. Add a table: column, n missing, percent, and a flag when the rate exceeds 10% (`sensor6` at 28.9% is the only sensor that qualifies). Keep `summary()`.

### 2.8 Path, title, and load

- Resolve the CSV from the app directory (or an environment variable for tests), not from `getwd()`.
- Window title: `SensorScope`. Subtitle or header tagline: `Explore Sensor Data. Discover Patterns.` Remove the assignment title, the personal name, and the student number.
- `na.strings` stays at the default unless a real sentinel is later found. None was found in this file.

### 2.9 Filters and time (new, after the fixes)

These are the objective gaps. They sit on top of the preserved views.

- Date range. The series runs 2018-01-12 to 2024-11-28, one row per date, gaps of 6–8 days.
- Categorical filters for the 11 text fields.
- ID-prefix filter, labelled as a prefix, default "all".
- A time plot: selected sensors against `Date`, points or lines, missing values as gaps. This is the view the file is built for and the current app does not have.
- The filter reactive is the only data argument the other modules see, so a date filter changes the correlation, the boxplot, and the table together.

No forecasting, no smoothing sold as a model, no imputation presented as measured data. A plot may mark a gap; it should not fill one.

## 3. Dependency management

Audit machine: R 4.5.3 (2026-03-11). Packages actually loaded by the original app, and the versions present when the audit ran:

| Package | Version present | Used for | Recommendation |
| --- | --- | --- | --- |
| shiny | 1.13.0 | App | Keep |
| bslib | 0.10.0 | `page_sidebar` | Keep. Needs a current bslib; pin a minimum in DESCRIPTION |
| ggplot2 | 4.0.3 | Titles, and the future plots | Keep |
| dplyr | 1.2.0 | Attached, never called | Keep, and actually use it in filters and aggregates |
| GGally | 2.4.0 | GGpairs | Keep, with the column cap and the cardinality guard |
| corrgram | 1.14 | Corrgram | Keep only if section 2.4 is implemented with it. Otherwise replace with a maintained plot of the same matrix |
| visdat | 0.6.0 | `vis_miss` | Keep |
| DT | 0.34.0 | Data table | Keep. Client-side mode is acceptable at 360 rows |
| car | 3.1-5 | `Boxplot` only | Remove once the outlier table exists. `car` is a heavy dependency for text labels |
| vcd | 1.4-13 | Mosaic | Keep |
| tabplot | 1.4.1 (GitHub, not CRAN) | Table plot | Do not depend on it. Replace the view; see section 2.2 |
| bit, ff, ffbase | pulled in by tabplot | Not called directly | Do not take these as app dependencies |

Also present on the machine and not used by the app: `corrplot` 0.95, `naniar` 1.1.0, `scales` 1.4.0. None of them is required for the first rebuild. `naniar` is optional later if the missingness view grows past `vis_miss`.

Management:

- `DESCRIPTION` `Imports` lists every package the app calls, with a minimum version set to the version that was audited, except `tabplot`.
- `renv` is the lockfile. Initialise it when implementation starts, from a clean library, so the lockfile records the agreed set and not leftover packages.
- Do not commit `renv/library`.
- A one-command restore is part of the README: install R 4.5 or later, install `renv`, `renv::restore()`, then run the app.

Clean-machine install of the original app is not reproducible. The CRAN set is:

```r
install.packages(c(
  "shiny", "bslib", "ggplot2", "dplyr", "GGally",
  "corrgram", "visdat", "DT", "car", "vcd"
))
```

That set is missing a working `tabplot`. The rebuild should not document a GitHub install of an archived stack as the supported path.

## 4. Reactive and performance rules

- One reactive for the filtered data. Plots do not call `read.csv`.
- One reactive for the sensor-only numeric frame of that filter.
- Debounce the whisker slider and the bin slider (300 ms is enough).
- GGpairs is not called with more than 8 columns.
- `vis_miss` and `summary` stay uncached beyond Shiny's own output cache. At 360 × 44 they are cheap. Revisit if a future file exceeds about 50,000 rows; the first change then is server-side DT (`server = TRUE`) and a sampled or aggregated missingness plot.
- User-facing failures go through `validate`/`need` or `shiny::req`. A plot function returns a condition the module can show. Stack traces stay out of the panel.

## 5. Tests to add with the rebuild

Pure functions, no browser, in `testthat`:

- Loader: 360 rows, 44 columns, `Date` is `Date`, `ID` is character, `sensor1` is numeric, zero extra NAs introduced in `Date`.
- Roles: 30 sensors, `Y` in `numeric_other`, `ID` not in `categorical`.
- Rising-order axis: default four columns produce a y-maximum of at least 369.
- Correlation guard: a constant column is excluded and reported; the real 30 sensors produce a finite matrix.
- Table-plot sort: `Date` ascending reproduces file order; the sort column is the one requested.
- ID prefix: 63 rows `D`, 297 rows `G`; all 63 `D` rows exceed 200 on `sensor4`.
- Mosaic omission: `Price` × `Priority` reports 14 rows dropped.

Browser checks, once the UI exists: open each preserved tab, change the control that tab owns, confirm the others do not reset, and confirm the title contains no student number.

## 6. Privacy and GitHub

The workspace is not a git repository yet. The intended remote name is `sensorscope-shiny-eda`. Do this before the first push, including a private push.

1. Replace the `ui.R` title. It currently contains a full name and a student number. Those must not appear in the UI, the README, commit messages, or these reports. The reports cite the line (`source_backup/ui.R` title argument) and do not repeat the number.
2. Treat `source_backup/Ass1Data.csv` as course data until the owner confirms it may be redistributed. Prefer a private repository until that confirmation. A public repository should ship code plus a data note, and the CSV only with permission.
3. `ID` is a record key, unique per row. `Operator` is a two-letter code (HN, IK, OL, TX), not a full name. It can still identify a person in a small group. Do not describe the file as anonymous.
4. No email addresses, phone numbers, or free-text names were found in the CSV.
5. `.gitignore` before the first commit: `.Rproj.user/`, `.Rhistory`, `.RData`, `.Ruserdata`, `renv/library/`, `rsconnect/`, `*.tar.gz`. Do not commit a workspace image. An `.RData` in the project root would publish every object in memory, including the frame.
6. Put a short data statement in the README: source file name, row count, that the columns are exploratory measurements and categories, and that the app does not interpret them.
7. Academic rules may restrict publishing the assignment itself. That decision belongs to the author, not to the scaffold. The safe default is a private repo and no student identifiers anywhere in the tree.

## 7. Decisions that need a yes before implementation

1. Replace `tabplot` with a ggplot table-plot that preserves sort, bins, and the 2–8 column limit.
2. Default sensor plots exclude `Y` and exclude `ID`, with both available where they make sense (`Y` as an extra numeric, `ID` prefix as a filter).
3. Add the date-range filter, the prefix filter, and one time-axis plot in the same rebuild as the bug fixes.
4. Keep the repository private until the CSV's redistribution is confirmed.
