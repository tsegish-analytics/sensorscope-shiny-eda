# Data dictionary

SensorScope reads one of two files, chosen by `SENSORSCOPE_DATA_MODE`.

Local mode is the default. It is also the mode used when that variable is unset or set to `assignment`. It reads `data/Ass1Data.csv`. The repository does not contain that file. The column notes below describe it: 360 rows, 44 columns, read with `read.csv(..., stringsAsFactors = TRUE)` and `Date` converted with `as.Date`.

Demo mode is set with `SENSORSCOPE_DATA_MODE=demo`. It reads `data/demo/Ass1Data_demo.csv`. That public demonstration dataset is synthetic and independent of the original university assignment dataset.

No physical meaning is assigned to a sensor column. Levels are stored in alphabetical order because the file does not encode another order.

## Roles

| Role | Columns | How the role is assigned |
| --- | --- | --- |
| Identifier | `ID` | The column name |
| Time | `Date` | The column name |
| Other numeric | `Y` | Numeric, and not named as a sensor |
| Sensor | `sensor1`–`sensor30` | Name starts with `sensor` and is numeric |
| Categorical | `Operator`, `Priority`, `Price`, `Speed`, `Duration`, `Temp`, `Location`, `Agreed`, `State`, `Class`, `Surface` | Stored as factors |

`Y` is complete. It is optional in the charts. It is not treated as a target.

## Identifier and time

| Column | Storage after load | Missing | Notes |
| --- | --- | ---: | --- |
| `ID` | factor, 360 levels | 0 | Unique on every row. The prefix is the leading letters: `D` (63 rows) or `G` (297 rows). |
| `Date` | Date | 0 | One row per date, from 2018-01-12 through 2024-11-28. Successive dates are 6–8 days apart. |

`D` rows fall on 2018-04-05 through 2019-06-13 and on no later date. They are mixed with `G` rows in that window.

## Categorical fields

| Column | Missing | Levels, alphabetical |
| --- | ---: | --- |
| `Operator` | 0 | HN, IK, OL, TX |
| `Priority` | 0 | High, Low, Medium |
| `Price` | 14 | Cheap, Expensive, Fair |
| `Speed` | 16 | Fast, Medium, Slow |
| `Duration` | 15 | Long, Short, Very Long |
| `Temp` | 10 | Cold, Hot, Warm |
| `Location` | 7 | Control room, Steam plant, Storage tanks |
| `Agreed` | 0 | No, Yes |
| `State` | 8 | Checked, Uncertain, Under review |
| `Class` | 13 | Ceramic, Metal, Plastic, Wooden |
| `Surface` | 10 | Rough, Smooth, Textured |

Names such as Price and Temp are labels in the file. SensorScope does not convert them into prices or temperatures.

## Sensors

Every sensor is numeric. None is entirely missing. `sensor6` has 104 missing values (28.9% of 360). The other sensors have between 7 and 18 missing values. The full counts are in `reports/dataset_profile.md`.

On `sensor4`, `sensor8`, `sensor11`, `sensor16`, `sensor22`, `sensor24`, and `sensor28`, every `D` value sits in a band near 320–370. No `G` value on `sensor4` reaches 200. That split is a property of this file. It is not a unit conversion and it is not a fault label.

## Missing values overall

The file has 521 missing cells. 201 rows are complete across all columns. Nothing in the file is a sentinel such as `-999`. Missing stays missing.

## Limitations

- A different CSV with the same column names can be loaded, and the counts above will change.
- A file with new columns is accepted only as far as the role rules recognise them.
- The dictionary does not add units, instruments, or a recommended order for the categories.

## Demonstration file

`data/demo/Ass1Data_demo.csv` is a separate file produced by `scripts/generate_demo_data.R` with seed `20261219`. It uses the same column names and order. Its rows are generated from scripted distributions. They are not the assignment rows, and the counts in this dictionary do not describe them. The sensors still have no physical meaning. `Y` is still optional and is not a target. The app loads this file only when `SENSORSCOPE_DATA_MODE=demo`.
