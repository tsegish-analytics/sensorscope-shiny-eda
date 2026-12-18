# Development history

The notes under `reports/` are the record of each phase. This page is the short version. The dataset file was not edited, and `source_backup/` was not edited, in any phase.

## Phase 1 — Project foundation

The first pass audited the original three-file Shiny assignment and wrote `reports/initial_code_audit.md`, `reports/dataset_profile.md`, `reports/technical_recommendations.md`, and `reports/implementation_roadmap.md`.

The application was then rebuilt as a project: `app.R`, modules, a loader that finds `data/Ass1Data.csv` from the project root, renv, and testthat. The running window title is SensorScope. The original interface, scripts, and local CSV stay in `source_backup/` on the machine that has them. That directory is not part of this repository.

## Phase 2 — Analytical corrections and dependency cleanup

The archived table-plot package and its dependency were removed from the application and from the lockfile. A ggplot2 binned view sorts first, including by `Date`, then bins the rows.

The rising-order plot uses a shared quantile axis and a vertical scale that covers every drawn value. GGpairs starts from six sensors, refuses the identifier and the date, and stops above eight columns. Correlation offers Pearson and Spearman on the sensor columns and does not reorder them with an eigen decomposition. The mosaic plot lists categorical columns only and keeps missing values as their own level. Boxplots keep a separate scale for each sensor. `Y` is optional.

## Phase 3 — Sensor intelligence and data quality

Five views were added.

- Outliers, with the boxplot IQR fence, a multiplier, and a table of flagged rows that stay in the data.
- D and G, using the prefix of `ID`, with group sizes, summaries, boxplots, and violins.
- Missingness counts by sensor, year, and prefix, plus the patterns of sensors missing together.
- Distributions: histogram, density, boxplot, and violin, with optional centering and scaling.
- Relationships: ranked sensor pairs, both coefficients, and a scatter plot.

## Phase 4 — Interactive filters and temporal analysis

One sidebar filter feeds every tab: a date range, a prefix choice of both, D, or G, and the eleven categorical fields. The loaded frame is not edited. An empty category selection keeps every level. A narrowed date range counts any undated rows it drops. An invalid date leaves the date filter open.

The Time tab plots the selected sensors against `Date`. A missing measurement ends the line. Nothing is filled in and nothing is forecast.

## Phase 5 — Testing, performance, and dashboard design

Empty chart selections show a request instead of a blank panel. A reversed date range is ordered and the status line says so. A fence built from fewer than four observed values is described as unstable. The repeated “Removed N rows” warnings from drawing GGpairs are muffled. Other warnings are not.

The whisker slider and the bin sliders wait 300 ms after the last movement before redrawing. GGpairs is still about four seconds and was left as it is. The 30-sensor time plot is slightly slower with the shared theme. Those timings are in `reports/phase5_completion.md`.

Overview shows the filtered row count, column count, missing cells, both prefix counts, and the date span. Chart controls appear only for the open chart. Plots share one theme, and each plot has a text alternative.

The suite at the end of Phase 5, and again during Phase 6, was:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 252 ]`

## Phase 6 — Documentation and repository preparation

Phase 6 adds this documentation, screenshots from the running application, a security review, and a proposed commit plan. It does not commit, push, or create a remote. Deployment is not part of this phase.
