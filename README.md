# SensorScope

*Explore Sensor Data. Discover Patterns.*

SensorScope is an interactive R Shiny platform for sensor-focused exploratory data analysis, visualisation, and data-quality investigation.

The problem it addresses is a wide sensor file that is awkward to inspect one column at a time. Rows carry an identifier, a date, a group prefix, categorical fields, and thirty numeric sensor columns. Missing values, unusual measurements, and associations between sensors are easy to miss in a static script, and they change when the row set changes.

SensorScope keeps one loaded file and one shared row filter. Each view answers a different question about those rows: how complete they are, how the sensors move together, which values sit outside a fence, how the two ID prefixes differ, and how the sensors look across the dates.

The assignment dataset is not in this repository. Results depend on the CSV you place locally.

## Main features

- **Interactive dataset overview.** Counts the rows in view, the columns, the missing cells, and the two ID prefixes, and shows the date span of the filtered rows.
- **Shared date, group, and categorical filters.** One sidebar limits every tab by date, by the D or G prefix of `ID`, and by the eleven categorical fields. The loaded file is left as it was.
- **Correlation analysis.** A Pearson or Spearman heatmap of the selected sensors, using pairwise complete observations and keeping the selected column order.
- **GGpairs.** A scatterplot matrix for up to eight columns, starting from six sensors.
- **Missingness investigation.** Missing rates by sensor, year, and prefix, the combinations of sensors missing together, and a row-level image of the gaps.
- **Distribution analysis.** Histograms, densities, boxplots, and violins, with optional centering and scaling of the finite values.
- **Boxplots and outlier investigation.** Each sensor keeps its own scale. The outlier tab lists values outside an adjustable IQR fence and leaves those rows in the data.
- **D/G group comparison.** Summaries, boxplots, and violins for the two prefixes of `ID`.
- **Sensor relationship analysis.** Ranked sensor pairs, both correlation coefficients, and a scatter plot of a chosen pair.
- **Temporal sensor visualisation.** Selected sensors against `Date`. A missing measurement is a break in the line.
- **Interactive data table.** The filtered rows, with column filters and paging.

## Technology stack

Developed with R 4.5.3. The project asks for R 4.5.0 or newer.

| Piece | Role | Version used |
| --- | --- | --- |
| Shiny | Application | 1.13.0 |
| bslib | Page, sidebar, and theme | 0.10.0 |
| ggplot2 | Charts | 4.0.3 |
| dplyr | Row and column work | 1.2.0 |
| GGally | GGpairs | 2.4.0 |
| visdat | Missingness image | 0.6.0 |
| DT | Data table | 0.34.0 |
| vcd | Mosaic plot | 1.4-13 |
| patchwork | Combined charts | 1.3.2 |
| testthat | Tests (edition 3) | 3.3.2 |
| renv | Locked library | 1.3.1 |

Exact versions for these packages and the packages they depend on are in `renv.lock`. The lockfile was taken from CRAN at `https://cloud.r-project.org`.

The binned-column view is ggplot2. The archived table-plot package and its file-backed dependency are not used.

## Application screenshots

These were captured from the running application with the local dataset loaded and the filters at their defaults: all 360 rows, both prefixes, dates 2018-01-12 through 2024-11-28.

The overview includes the shared filter sidebar.

![Overview, with the shared filters and the five summary cards](docs/images/overview.png)

![Pearson correlation of the thirty sensors](docs/images/correlation.png)

![Percent of rows missing, by sensor](docs/images/missingness.png)

![D and G comparison for four sensors](docs/images/groups.png)

![Four sensors across the observed dates](docs/images/time.png)

The outlier view is in the application. Its screenshot lists individual rows, so that image stays on the local machine and is not part of the repository.

## Installation and setup

You need:

- R 4.5.0 or newer. The lockfile was built with R 4.5.3.
- RStudio, or another way to run R with the project directory as the working directory. On Windows, `Rscript.exe` is enough. A typical install path is `C:\Program Files\R\R-4.5.3\bin\Rscript.exe`. R is not always on `PATH`.
- Git, once you are cloning the repository.

From the project directory:

```r
renv::restore()
```

`renv` installs the locked packages into the project library. The first restore needs a network connection to CRAN.

### Local dataset

The original assignment file is not included and is not available as a public download. Obtain it from an authorised source and save it at this path, relative to the project root:

```text
data/Ass1Data.csv
```

The application looks for that filename when `SENSORSCOPE_DATA_MODE` is unset or set to `assignment`. It walks upward until it finds `app.R` and `DESCRIPTION`, then reads `data/Ass1Data.csv`. If that file is missing, startup stops. The synthetic file is not used as a substitute.

A fresh clone will not contain the assignment CSV. `.gitignore` excludes `data/*.csv` and the whole `source_backup/` directory, and it keeps `data/demo/Ass1Data_demo.csv` available to Git. A machine that already has a local copy can keep using `data/Ass1Data.csv`.

### Synthetic demonstration data

`data/demo/Ass1Data_demo.csv` is a generated file of 360 rows. `scripts/generate_demo_data.R` builds it from seed `20261219` and does not read the assignment file. The sensors have no physical meaning. `Y` is optional and is not a target. Missing values are left missing, and unusual values are left in the file for the outlier view.

To start on the synthetic file:

```r
Sys.setenv(SENSORSCOPE_DATA_MODE = "demo")
shiny::runApp()
```

From PowerShell, set `$env:SENSORSCOPE_DATA_MODE = "demo"` in that terminal before launching R. Demo mode reads only `data/demo/Ass1Data_demo.csv`. If that file is missing, startup stops. The sidebar then states that the rows are synthetic. Unset the variable, or set it to `assignment`, to return to the local assignment file.

## Running the application

In R, with the working directory set to the project root:

```r
shiny::runApp()
```

From PowerShell, if you prefer `Rscript`:

```powershell
& "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" -e "shiny::runApp(host = '127.0.0.1', launch.browser = TRUE)"
```

Adjust the `Rscript.exe` path if your R install lives somewhere else.

To stop the application, press Escape in the R console, use the Stop button in RStudio, or press Ctrl+C in the terminal that launched it.

## Project structure

```text
app.R                 starts the application
DESCRIPTION           package name and direct dependencies
renv.lock             exact package versions
.Rprofile             activates renv
.gitignore            excludes the CSV, the library, and local session files
.renvignore           keeps source_backup out of dependency discovery
R/                    loading, filters, and analytical functions
modules/              one Shiny module per view
tests/testthat/       the test suite
reports/              phase notes and the dataset profile
data/                 local assignment CSV, not committed
data/demo/            synthetic CSV for public demonstration
scripts/              generator for the synthetic CSV
renv/                 activation script, settings, and the local library
source_backup/        local original scripts, ignored by git
docs/                 dictionary, methods, architecture, and history
docs/images/          screenshots from the running application
```

- `app.R` loads the packages, sources `R/` and `modules/`, builds the page, and starts Shiny.
- `R/` holds the functions the tests call: the loader, column roles, the shared filter, and each analysis.
- `modules/` connects those functions to the sidebar and the tabs.
- `tests/` checks the analytical results, the filters, the title, and the dependency files.
- `reports/` keeps the audit and the phase completion notes.
- `data/` is where the local assignment CSV belongs. That file is not tracked. `data/demo/Ass1Data_demo.csv` is the synthetic demonstration file.
- `renv/` restores the library recorded in `renv.lock`. The installed library itself is ignored.
- `source_backup/` is a local copy of the original assignment scripts. It is ignored by git and is not part of this repository.
- `docs/` is the portfolio documentation added in Phase 6.

## Testing

From the project root, after `renv` is active:

```r
testthat::test_dir("tests/testthat")
```

From PowerShell:

```powershell
& "C:\Program Files\R\R-4.5.3\bin\Rscript.exe" -e "source('renv/activate.R'); testthat::test_dir('tests/testthat')"
```

The suite was run after the demonstration-data tests were added. The result was:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 301 ]`

## Analytical methodology

A longer account is in `docs/analytical_methodology.md`. The short version:

- **Sensor selection.** Charts start from `sensor1`–`sensor30`. `Y` is an optional extra and is off by default. `ID` is not offered as a plot variable or as a category filter.
- **Pearson and Spearman correlation.** Both use pairwise complete observations. Columns with fewer than two finite values, or with only one distinct finite value, are dropped and named. The heatmap keeps the order you selected.
- **IQR outlier detection.** Fences use the same hinges as the boxplots. The default multiplier is 1.5. A value is flagged only when it falls strictly outside. The percentage uses the count of finite values. Flagged rows stay in the data.
- **Missing-data analysis.** A missing measurement is a non-finite value. Counts are reported by sensor, year, and prefix. Nothing is filled in.
- **D/G comparison.** The group is the leading letters of `ID`. Summaries use the finite values inside each prefix.
- **Distribution analysis.** Missing values are omitted from the drawn distributions. Centering subtracts the mean of the finite values. Scaling divides by their standard deviation and does not divide a constant column.
- **Time-series visualisation.** Each sensor has its own vertical scale. A run of observed values shares a line. A missing value ends that run.
- **Shared filtering.** `apply_shared_filters()` returns the rows in view. Date, prefix, and category limits combine. An empty category selection means every level, including missing. A narrowed date range drops undated rows and the status line counts them. An invalid date leaves the date filter open.

## Data limitations and interpretation

Read these before treating a chart as a finding.

- The supplied dataset is synthetically constructed according to the assignment description.
- Sensor variables have no documented physical meanings.
- `Y` is optional and is not assumed to be a target.
- `D` and `G` are dataset group prefixes, not automatically faulty and normal classes.
- Correlation does not establish causation.
- Outliers are identified for investigation, not automatically removed.
- Missing values are not imputed.
- Results depend on the dataset supplied by the user.
- The demonstration file is generated. Its charts describe those generated rows, not the assignment file.

Column roles, types, and the missing-value counts for the file used during development are in `docs/data_dictionary.md`.

## Project development

- **Phase 1** set up the project, the loader, renv, tests, and the module skeleton, and left the original scripts in `source_backup/`.
- **Phase 2** replaced the archived table-plot dependency, corrected the rising-order axes, and limited GGpairs, correlation, mosaic, and boxplots to the roles above.
- **Phase 3** added outlier investigation, the D/G comparison, missingness summaries, distributions, and relationship ranking.
- **Phase 4** added the shared filters and the time view.
- **Phase 5** hardened empty and invalid inputs, slowed the redraw on the heavy sliders, and tightened the dashboard.

The phase notes are in `reports/`. A narrative is in `docs/development_history.md`. The module layout is in `docs/technical_architecture.md`.

## Future development

These items are not in the application.

- A hosted deployment. That work has not started.
- An export of the filtered table.
- A server-side data table, if a future file grows past a few tens of thousands of rows.
- A supplied display order for Priority, Duration, Temp, Speed, or Price, if an order is provided with the data.
- A faster substitute for GGpairs. Six sensors currently take about four seconds to draw.
