# SensorScope — implementation roadmap

Status: audit complete. No application code has been changed. `source_backup/` is frozen.

The next step is approval of `technical_recommendations.md`, in particular the four decisions at the end of that document. Implementation starts only after that approval.

Each phase has an exit check. A phase is done when its check passes, not when the files exist.

## Priority

| Order | Item | Why it is this high |
| --- | --- | --- |
| 1 | Approval, and no public remote until the title and the data decision are settled | The window title contains a name and a student number. The CSV is course data until redistribution is confirmed |
| 2 | Project skeleton: paths, roles, `DESCRIPTION`, `renv`, private git | The app currently loads `Ass1Data.csv` from the working directory and classifies columns only with `is.numeric` / `is.factor` |
| 3 | Rising-order axes, table-plot sort, GGpairs cardinality, correlation guards | These change what a user believes about the file. The rising-order default and the table-plot default are wrong on this CSV |
| 4 | Boxplot small multiples, outlier table, mosaic row count, missingness rates | The 63-row `D` prefix group is invisible as a group in the current plots |
| 5 | Filters and a time-axis plot | Required by the product objectives, and absent today. They consume the same filtered frame as the repaired plots |
| 6 | Tests and a pass through every tab | Locks the repairs to this CSV |

Nothing in this list removes a current tab.

## Phase 0 — Approval

Exit: written confirmation of the four decisions in `technical_recommendations.md` section 7.

- Replace the archived `tabplot` stack with a maintained table-plot.
- Sensor plots default to `sensor1`–`sensor30`. `Y` is opt-in. `ID` is not a plot variable. An ID-prefix filter is allowed.
- Date filter, prefix filter, and one time plot ship with the bug fixes.
- The repository stays private until the CSV may be published.

If a decision comes back differently, the phase that depends on it changes. The audit files stay as they are.

## Phase 1 — Skeleton, still the same analysis

Create the layout in `technical_recommendations.md` section 1. Move a faithful copy of the current behaviour into modules, pointed at a loader that finds the CSV beside the app.

Include in this phase, because they are not analysis changes:

- Title becomes SensorScope, with the tagline `Explore Sensor Data. Discover Patterns.`
- `.gitignore` as specified.
- `DESCRIPTION` and `renv` for the packages that remain. `tabplot` is not added.
- `dplyr` stays and is used; it is currently an unused attachment.

Exit:

- The app starts from the project root, not only from `source_backup/`.
- The window title has no personal name and no student number.
- A fresh session can restore packages from `renv.lock` and open the app.
- `source_backup/` is byte-for-byte unchanged.

The old plot bugs are still present at the end of this phase. That is deliberate: the skeleton should not mix path work with statistical fixes.

## Phase 2 — Correct the plots that mislead

Implement sections 2.1 through 2.4 and 2.6 of the technical recommendations.

- Rising-order plot: shared y-range and a shared quantile x-axis. Default four sensors visible out to about 370.
- Table plot: sort column honoured, including `Date`, without `tabplot`.
- GGpairs: cap of 8 columns, `ID` removed from choices, colour column mapped by name.
- Correlation: sensors by default, non-finite columns dropped with a message, coefficients and pairwise n available, prefix filter can recompute the matrix.
- Mosaic: `ID` removed, rows dropped for missingness reported. Default `Price` × `Priority` reports 14 rows dropped.

Exit, on this CSV:

- Rising-order default axis maximum is at least 369.
- Table plot sorted by `Date` ascending follows the file. Sorted by `sensor1` descending follows that column. `Date` does not throw `as.hi`.
- GGpairs default still draws `sensor1`–`sensor6`. `ID` cannot be selected.
- Correlation of the 30 sensors is finite. Adding a constant column in a test fixture does not call `eigen` on NA.
- Mosaic message shows 346 rows used and 14 dropped.

## Phase 3 — Distributions, outliers, missingness

Implement sections 2.5 and 2.7.

- Small-multiple boxplots with free y scales, plus the combined boxplot still available.
- Center, scale, and the 1–3 whisker slider kept. Combined panel defaults to centered and scaled; raw scale remains a switch.
- Outlier table instead of `car::Boxplot` labels. Then drop `car`.
- Missingness rate table beside `vis_miss`. `sensor6` is flagged (104 of 360, 28.9%).

Exit: the outlier table at fence 1.5 lists all 63 `D` rows and no `G` row for `sensor4`, `sensor8`, `sensor11`, `sensor16`, `sensor22`, `sensor24`, and `sensor28`. Both distribution views are still reachable.

## Phase 4 — Filters and time

Implement section 2.9.

- One filter module: date range, the 11 categorical fields, ID prefix.
- Every existing plot reads the filtered frame.
- A time tab plots chosen sensors against `Date` and leaves gaps where values are missing. No imputation and no forecast.

Exit: restricting the prefix to `G` removes the band near 320–370 from `sensor4` on the time plot and on the boxplot. Restricting to `D` leaves 63 rows, dated 2018-04-05 through 2019-06-13. Clearing the filter restores 360 rows.

## Phase 5 — Lock it

- `testthat` cases listed in `technical_recommendations.md` section 5.
- Walk every tab in the browser: default state, one control change, empty selection, and the `D` / `G` filter.
- README: how to restore, how to run, the data statement, and a one-line description of each tab.
- Confirm the tree has no student number before any push.

Exit: testthat passes, and the browser pass has been done on the repaired tabs rather than inferred from the code.

## Out of scope until a later request

- Predictive models, classification, clustering sold as a result, or imputation of sensor values.
- Renaming sensors or writing instrument interpretations.
- Setting `Priority`, `Duration`, `Temp`, `Speed`, or `Price` as ordered factors. The stored order stays alphabetical until an order is provided.
- Publishing the CSV. Phase 1 can proceed in a private repository with the file present locally.
- Deleting `source_backup/`.

## Suggested build order inside a phase

Phase 2 is the risky one. Inside it, the order that keeps the app runnable is: loader and roles, rising-order axes, correlation guards, GGpairs guards, mosaic message, table-plot replacement last (it is the only feature that changes package). Each of those can be checked against the exit numbers before the next starts.
