# SensorScope — dataset profile

Source: `source_backup/Ass1Data.csv`.

File size: 226,022 bytes. 360 data rows, 44 columns, plus a header. The profile uses the same read as the application: `read.csv(..., header = TRUE, stringsAsFactors = TRUE)`, then `as.Date` on `Date`. Numeric summaries use non-missing values. Rates use 360 as the denominator unless a pairwise n is stated.

No physical meaning is assigned to any column. Groups below are empirical (shared range, shared rows, shared correlation). They are not sensor types, units, or fault classes.

## 1. Column roles

The file does not declare roles. This split is by name and storage type, so the application can stop using `is.numeric` and `is.factor` as the only rules.

| Role | Columns | Basis |
| --- | --- | --- |
| Record identifier | `ID` | Unique on every row |
| Time | `Date` | One calendar date per row |
| Categorical fields | `Operator`, `Priority`, `Price`, `Speed`, `Duration`, `Temp`, `Location`, `Agreed`, `State`, `Class`, `Surface` | Text, 2–4 levels |
| Numeric, not named as a sensor | `Y` | Numeric and complete. The file does not define it. Do not call it a sensor, and do not call it a prediction target |
| Sensor columns | `sensor1`–`sensor30` | Name prefix `sensor`, numeric storage |

`stringsAsFactors = TRUE` stores `ID` as a factor with 360 levels. That is an import setting, not a feature of the identifier.

## 2. Identifier and the two numeric regimes

`ID` has no duplicates. Prefixes:

| Prefix | Rows | Share |
| --- | ---: | ---: |
| `D` | 63 | 17.5% |
| `G` | 297 | 82.5% |

`D` rows fall on dates from 2018-04-05 through 2019-06-13, and on no later date. They are mixed with `G` rows in that window. The first dates in the file are `G`. Share of rows with prefix `D`: 39 of 51 in 2018 (76.5%), 24 of 52 in 2019 (46.2%), and 0 after 2019-06-13. 39 + 24 = 63.

On seven sensor columns, the 63 Tukey outliers at 1.5 IQR are exactly these 63 `D` rows, and no `G` row. Every `D` value on those columns is above 200, and in a band from about 320 to about 370. `G` medians on the same columns sit with the rest of that column's bulk.

| Column | `D` median | `G` median | `D` rows above 200 | Smallest `D` value above 200 | Column maximum |
| --- | ---: | ---: | ---: | ---: | ---: |
| `sensor4` | 337.88 | 20.83 | 63 | 320.1 | 369.62 |
| `sensor8` | 345.33 | 19.04 | 63 | 322.9 | 367.80 |
| `sensor11` | 343.27 | 62.36 | 63 | 321.4 | 368.12 |
| `sensor16` | 346.43 | 64.99 | 63 | 320.3 | 369.09 |
| `sensor22` | 345.28 | 23.75 | 63 | 320.1 | 369.16 |
| `sensor24` | 342.71 | 21.29 | 63 | 320.6 | 368.91 |
| `sensor28` | 347.93 | 24.56 | 63 | 320.1 | 369.52 |

The same 63 rows are the outliers on all seven columns. No other row is an outlier on any of them. No other sensor has any value above 200 (`sensor26` reaches 146.29 and is the next highest maximum).

This is a property of the file, visible only if `ID` prefix and those columns are looked at together. The current plots never do that. A correlation or a combined boxplot that pools the rows will be pulled by the gap between the two groups. The audit does not treat the gap as a unit error, a broken sensor, or a bad identifier. It is a split the explorer must be able to see and filter on, labelled as an identifier prefix.

The 3-IQR rule does not flag the same set. At 1.5 IQR all seven columns flag all 63 `D` rows. At 3 IQR, `sensor4`, `sensor8`, `sensor11`, and `sensor16` still flag all 63, while `sensor22` flags 16, `sensor28` flags 10, and `sensor24` flags 0. The wider IQR on those three columns, caused by the two groups sharing one column, hides the high group from a stricter fence.

## 3. Time

| Property | Value |
| --- | --- |
| Missing dates | 0 |
| Distinct dates | 360 (one row per date) |
| Order in the file | Non-decreasing |
| First date | 2018-01-12 |
| Last date | 2024-11-28 |
| Gap between successive distinct dates | Minimum 6 days, median 7, maximum 8 |
| Weekdays present | Thursday 179, Friday 181 |
| Other weekdays | None |
| Time of day | None stored |

The series is a weekly record with a 6–8 day spacing. There is no hole longer than 8 days, so there is no missing week to impute. The application has no time-axis plot. The rising-order plot sorts values, not dates.

## 4. Missingness

521 missing cells out of 15,840 (3.29%). 428 of those are in numeric columns. 201 rows are complete. 159 rows have at least one missing cell.

No column is entirely missing. No numeric column has variance zero. No blank strings. No sentinel codes of the usual kinds (`""`, `"NA"` as text beyond real NA, `"NULL"`, `"-999"`, `999`, `9999`).

Columns with no missing values: `Y`, `ID`, `Operator`, `Date`, `Priority`, `Agreed`.

### Categorical

| Column | Missing | % | Levels, in stored alphabetical order | Counts excluding missing |
| --- | ---: | ---: | --- | --- |
| `Operator` | 0 | 0 | HN, IK, OL, TX | 53, 217, 27, 63 |
| `Priority` | 0 | 0 | High, Low, Medium | 110, 102, 148 |
| `Price` | 14 | 3.89 | Cheap, Expensive, Fair | 110, 197, 39 |
| `Speed` | 16 | 4.44 | Fast, Medium, Slow | 153, 156, 35 |
| `Duration` | 15 | 4.17 | Long, Short, Very Long | 128, 161, 56 |
| `Temp` | 10 | 2.78 | Cold, Hot, Warm | 30, 137, 183 |
| `Location` | 7 | 1.94 | Control room, Steam plant, Storage tanks | 108, 128, 117 |
| `Agreed` | 0 | 0 | No, Yes | 173, 187 |
| `State` | 8 | 2.22 | Checked, Uncertain, Under review | 138, 88, 126 |
| `Class` | 13 | 3.61 | Ceramic, Metal, Plastic, Wooden | 103, 32, 60, 152 |
| `Surface` | 10 | 2.78 | Rough, Smooth, Textured | 151, 88, 111 |

The smallest observed level is `Operator` = OL (27 rows). `Price` = Fair (39), `Speed` = Slow (35), `Temp` = Cold (30), and `Class` = Metal (32) are the other smaller levels. A mosaic of these fields is not sparse at two variables. A three-way mosaic of `Class` × `Surface` × `Location` has 4 × 3 × 3 = 36 cells and did render.

Alphabetical level order is what the current factors will display. `Priority`, `Duration`, `Temp`, `Speed`, and `Price` read as though a domain order might exist. The file does not encode one, and this profile does not invent one.

`vcd::mosaic(~ Price + Priority)` drops the 14 rows with missing `Price` and draws 346 rows. See the code audit.

### Sensors

| Column | Missing | % |
| --- | ---: | ---: |
| `sensor6` | 104 | 28.89 |
| `sensor21` | 18 | 5.00 |
| `sensor16`, `sensor19` | 16 | 4.44 |
| `sensor5` | 15 | 4.17 |
| `sensor23` | 14 | 3.89 |
| `sensor9`, `sensor24`, `sensor26` | 13 | 3.61 |
| `sensor4`, `sensor10`, `sensor29`, `sensor30` | 12 | 3.33 |
| `sensor1`, `sensor13`, `sensor15`, `sensor22`, `sensor28` | 11 | 3.06 |
| `sensor2`, `sensor3`, `sensor11`, `sensor20` | 10 | 2.78 |
| `sensor8`, `sensor17`, `sensor25` | 9 | 2.50 |
| `sensor27` | 8 | 2.22 |
| `sensor7`, `sensor12`, `sensor14`, `sensor18` | 7 | 1.94 |

`sensor6` is the only sensor with a large gap. The gap is in every year, not one outage:

| Year | Missing `sensor6` | Rows | % |
| --- | ---: | ---: | ---: |
| 2018 | 15 | 51 | 29 |
| 2019 | 15 | 52 | 29 |
| 2020 | 16 | 52 | 31 |
| 2021 | 14 | 53 | 26 |
| 2022 | 12 | 52 | 23 |
| 2023 | 21 | 52 | 40 |
| 2024 | 11 | 48 | 23 |

15+15+16+14+12+21+11 = 104, and the year row counts sum to 360. Missing `sensor6` by prefix: 16 of 63 `D` rows (25%) and 88 of 297 `G` rows (30%). The `sensor6` gap is not the `D`/`G` split.

Other sensors miss about 2–5% of rows. Pairwise correlations stay defined because the overlaps are still large. Listwise deletion would keep only the 201 complete rows (55.8%) and is a poor default.

## 5. Numeric distributions

Rounded from the R summary. `Out 1.5` and `Out 3` are counts beyond Q1 − k·IQR and Q3 + k·IQR. `Neg` is the count of negative values. No numeric column contains a zero.

| Column | n | Miss | Mean | SD | Min | Q1 | Median | Q3 | Max | Out 1.5 | Out 3 | Neg |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `Y` | 360 | 0 | 19.88 | 7.98 | -5.71 | 14.85 | 20.17 | 25.76 | 39.39 | 1 | 0 | 6 |
| `sensor1` | 349 | 11 | 20.48 | 13.16 | -13.84 | 9.75 | 20.71 | 31.46 | 48.43 | 0 | 0 | 20 |
| `sensor2` | 350 | 10 | 20.15 | 13.27 | -11.37 | 9.51 | 19.79 | 30.44 | 49.95 | 0 | 0 | 23 |
| `sensor3` | 350 | 10 | 20.13 | 12.73 | -12.48 | 9.68 | 20.39 | 29.45 | 46.33 | 0 | 0 | 15 |
| `sensor4` | 348 | 12 | 78.55 | 125.03 | -5.16 | 11.13 | 25.54 | 38.08 | 369.62 | 63 | 63 | 12 |
| `sensor5` | 345 | 15 | 20.24 | 12.93 | -8.39 | 10.18 | 20.33 | 31.07 | 46.57 | 0 | 0 | 21 |
| `sensor6` | 256 | 104 | 19.92 | 14.78 | -9.10 | 7.96 | 14.14 | 33.13 | 47.82 | 0 | 0 | 21 |
| `sensor7` | 353 | 7 | 19.83 | 12.56 | -10.87 | 9.29 | 19.92 | 30.23 | 50.30 | 0 | 0 | 14 |
| `sensor8` | 351 | 9 | 77.90 | 125.35 | -9.61 | 12.31 | 23.77 | 38.61 | 367.80 | 63 | 63 | 19 |
| `sensor9` | 347 | 13 | 19.66 | 12.66 | -8.54 | 9.07 | 19.84 | 30.31 | 45.35 | 0 | 0 | 14 |
| `sensor10` | 348 | 12 | 20.41 | 12.52 | -11.30 | 10.65 | 21.14 | 30.20 | 46.32 | 0 | 0 | 18 |
| `sensor11` | 350 | 10 | 113.93 | 110.04 | 0.08 | 49.56 | 69.90 | 95.80 | 368.12 | 63 | 63 | 0 |
| `sensor12` | 353 | 7 | 64.85 | 22.83 | 13.63 | 46.96 | 64.03 | 83.05 | 120.84 | 0 | 0 | 0 |
| `sensor13` | 349 | 11 | 65.40 | 22.51 | 10.58 | 47.29 | 64.74 | 83.40 | 116.05 | 0 | 0 | 0 |
| `sensor14` | 353 | 7 | 64.53 | 22.26 | 19.08 | 45.78 | 64.54 | 82.48 | 119.84 | 0 | 0 | 0 |
| `sensor15` | 349 | 11 | 64.16 | 21.79 | 16.38 | 46.92 | 63.50 | 82.92 | 119.87 | 0 | 0 | 0 |
| `sensor16` | 344 | 16 | 115.69 | 110.77 | 16.47 | 51.29 | 71.61 | 94.16 | 369.09 | 63 | 63 | 0 |
| `sensor17` | 351 | 9 | 65.09 | 22.25 | 11.77 | 48.19 | 64.16 | 84.43 | 116.27 | 0 | 0 | 0 |
| `sensor18` | 353 | 7 | 64.08 | 22.25 | 14.09 | 46.41 | 62.45 | 82.11 | 110.51 | 0 | 0 | 0 |
| `sensor19` | 344 | 16 | 64.82 | 22.77 | 1.69 | 48.01 | 65.56 | 83.64 | 114.00 | 0 | 0 | 0 |
| `sensor20` | 350 | 10 | 64.74 | 22.66 | 9.07 | 45.93 | 63.69 | 83.75 | 119.02 | 0 | 0 | 0 |
| `sensor21` | 342 | 18 | 22.69 | 45.34 | -77.22 | -16.87 | 21.02 | 62.94 | 125.18 | 0 | 0 | 124 |
| `sensor22` | 349 | 11 | 81.63 | 131.10 | -56.24 | -8.85 | 39.80 | 83.36 | 369.16 | 63 | 16 | 98 |
| `sensor23` | 346 | 14 | 24.05 | 43.39 | -69.07 | -12.50 | 24.42 | 62.53 | 119.09 | 0 | 0 | 124 |
| `sensor24` | 347 | 13 | 81.40 | 130.32 | -62.88 | -6.11 | 39.96 | 88.46 | 368.91 | 63 | 0 | 97 |
| `sensor25` | 351 | 9 | 21.83 | 44.22 | -71.84 | -14.75 | 18.76 | 59.08 | 119.51 | 0 | 0 | 128 |
| `sensor26` | 347 | 13 | 24.38 | 44.95 | -63.56 | -12.16 | 24.57 | 59.75 | 146.29 | 0 | 0 | 122 |
| `sensor27` | 352 | 8 | 22.48 | 45.22 | -88.91 | -15.78 | 20.63 | 60.78 | 118.16 | 0 | 0 | 130 |
| `sensor28` | 349 | 11 | 80.79 | 131.60 | -72.43 | -8.66 | 39.58 | 84.57 | 369.52 | 63 | 10 | 108 |
| `sensor29` | 348 | 12 | 23.83 | 44.54 | -69.84 | -12.77 | 20.64 | 62.62 | 117.02 | 0 | 0 | 126 |
| `sensor30` | 348 | 12 | 23.93 | 43.65 | -70.51 | -13.02 | 21.28 | 60.00 | 123.98 | 0 | 0 | 124 |

Within every numeric column, the number of distinct non-missing values equals n. There are no repeated values inside a column, no duplicate rows, and no two numeric columns that are identical.

Empirical scale families, from the margins above. These are descriptions of the numbers, not instrument classes:

| Family | Columns | What the numbers do |
| --- | --- | --- |
| Compact, center near 20 | `sensor1`, `sensor2`, `sensor3`, `sensor5`, `sensor6`, `sensor7`, `sensor9`, `sensor10` | SD about 13–15, maxima about 45–50, a minority of negatives, no 1.5-IQR outliers. `Y` has a similar center and a smaller SD; it is not in this family by name |
| Positive, center near 65 | `sensor12`–`sensor15`, `sensor17`–`sensor20` | SD about 22, all values positive, maxima about 110–120, no 1.5-IQR outliers |
| Wide, center near 20 | `sensor21`, `sensor23`, `sensor25`, `sensor26`, `sensor27`, `sensor29`, `sensor30` | SD about 44–45, minima about -60 to -89, roughly 120–130 negatives each, no 1.5-IQR outliers because the IQR is already wide |
| Two-group | `sensor4`, `sensor8`, `sensor11`, `sensor16`, `sensor22`, `sensor24`, `sensor28` | Bulk consistent with a much lower median (`G`) plus the 63-row high band (`D`). Means and SDs are inflated by that band |

`sensor11` and `sensor16` have a higher `G` median (about 62–65) than `sensor4` and `sensor8` (about 19–21). They still share the `D` high band and the strong correlations in the next section.

## 6. Correlation

Pearson and Spearman matrices of the 31 numeric columns (`Y` plus 30 sensors), pairwise complete, contain no missing entries on this file. That is why the current corrgram runs. It will not survive a constant or all-missing column (see the code audit).

43 sensor pairs have |Pearson r| above 0.90. They fall in two blocks, plus one pair.

**Block A**, the two-group columns. Strongest pairs:

| Pair | Pearson r | Pairwise n |
| --- | ---: | ---: |
| `sensor4`, `sensor8` | 0.996 | 340 |
| `sensor11`, `sensor16` | 0.992 | 337 |
| `sensor22`, `sensor24` | 0.992 | 338 |
| `sensor22`, `sensor28` | 0.992 | 339 |
| `sensor24`, `sensor28` | 0.991 | 337 |

The rest of `{sensor4, sensor8, sensor11, sensor16, sensor22, sensor24, sensor28}` sits between about 0.94 and 0.98. These coefficients mix within-group association and the gap between the `D` band and the `G` bulk. A single corrgram cell cannot show that. The rebuild should let the user recompute the matrix after including or excluding an `ID` prefix, and should show n.

**Block B**, the wide columns. Pairs among `{sensor21, sensor23, sensor25, sensor26, sensor27, sensor29, sensor30}` with |r| above 0.90, all between 0.916 and 0.936. Largest: `sensor21` with `sensor29` at 0.936 (n = 332).

**One further pair:** `sensor5` with `sensor6`, r = 0.901, n = 246. The smaller n is the `sensor6` missingness.

55 further pairs fall between 0.70 and 0.90 exclusive. They are not listed here.

`Y` against the sensors, Pearson, strongest and weakest:

| Sensor | r |
| --- | ---: |
| `sensor10` | 0.416 |
| `sensor3` | 0.412 |
| `sensor6` | 0.408 |
| `sensor2` | 0.398 |
| `sensor9` | 0.391 |
| `sensor5` | 0.389 |
| `sensor7` | 0.383 |
| `sensor1` | 0.362 |
| `sensor26` | 0.026 |
| `sensor25` | 0.021 |
| `sensor30` | 0.018 |

`Y` moves moderately with the compact sensors near 20 and is nearly uncorrelated with the wide sensors at the bottom of the list. That is a description of the coefficients, not a model, and not a reason to put `Y` on the sensor list by default.

## 7. Facts the quality checks did not find

- No all-missing column.
- No zero-variance numeric column.
- No duplicate rows, no duplicate `ID`, no identical numeric column pair.
- No non-ISO dates. `as.Date` produced zero new missing values.
- No multi-week time gap. The longest step is 8 days.
- No value of exactly zero in any numeric column.
- No evidence, in the cells that were scanned, of a sentinel standing in for missing (`-999`, `9999`, blank text).

## 8. What the application currently does with this file

- Correlation, the combined boxplot, and the rising-order choices include `Y` because it is numeric.
- Mosaic and GGpairs colour choices include `ID` because it is a factor.
- The default rising-order plot asks to draw `sensor4` and `sensor11` on an axis fixed by `sensor1` (about -14 to 48). Those two series reach about 370.
- The default TabPlot lists `Y`, `ID`, `Operator`, `Date`, `Priority`, `Price` and claims to sort by `Date`. The plot is sorted by `Y` descending. See the code audit.
- Nothing in the UI can separate the 63 `D` rows from the 297 `G` rows.
