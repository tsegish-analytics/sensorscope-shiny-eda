# SensorScope

**Explore Sensor Data. Discover Patterns.**

SensorScope is an interactive R Shiny platform for sensor-focused exploratory analysis and data-quality investigation.

A wide sensor file is awkward to inspect one column at a time. Each row carries an identifier, a date, a group prefix, categorical fields, and thirty numeric sensor columns. Missing values, unusual measurements, and associations between sensors are easy to miss in a static script, and they change when the row set changes.

SensorScope loads one file and applies one shared row filter. Each view answers a different question about the rows in view: how complete they are, how the sensors move together, which values sit outside an IQR fence, how the two identifier prefixes differ, and how the sensors look across the dates.

## Live demonstration

- Live application: [SensorScope on Posit Connect Cloud](https://connect.posit.cloud/tsigabd/content/01a28a4e-cd30-a5b3-1b0d-a948f5ccd2c2)
- Source: [github.com/tsigabd2015-rgb/sensorscope-shiny-eda](https://github.com/tsigabd2015-rgb/sensorscope-shiny-eda)

In demonstration mode the sidebar states that the rows are synthetic.

## Screenshots

These images were captured from the local application with the assignment file loaded and the filters at their defaults. They show aggregate views. They are not screenshots of the public synthetic demonstration.

The overview includes the shared filter sidebar.

![Overview, with the shared filters and the summary cards](docs/images/overview.png)

![Pearson correlation of the thirty sensors](docs/images/correlation.png)

![Percent of rows missing, by sensor](docs/images/missingness.png)

![D and G comparison for four sensors](docs/images/groups.png)

![Four sensors across the observed dates](docs/images/time.png)

The outlier view is available in the application. Its local screenshot lists individual rows from the assignment file, so that image is excluded from the repository.

## Key features

- **Dataset overview and summary statistics.** The overview counts the rows in view, the columns, the missing cells, and the two identifier prefixes, and it shows the date span of the filtered rows. The summary tab reports `summary()` for the filtered frame.
- **Sensor distributions.** Histograms, densities, boxplots, and violins, with optional centering and scaling of the finite values. Separate boxplot and rising-order views compare sensors on their own scales.
- **Correlation and pairwise relationships.** A Pearson or Spearman heatmap of the selected sensors, a GGpairs matrix for up to eight columns, and a ranking of sensor pairs with both coefficients and a scatter plot.
- **Missingness analysis.** Missing rates by sensor, year, and prefix, the combinations of sensors missing together, and a row-level image of the gaps.
- **Outlier investigation.** Values outside an adjustable IQR fence are listed. The rows stay in the data.
- **Temporal analysis.** Selected sensors plotted against `Date`. A missing measurement breaks the line.
- **D/G group comparisons.** Summaries, boxplots, and violins for the two prefixes of `ID`.
- **Shared filtering and interactive visualisations.** One sidebar limits every tab by date, by the `D` or `G` prefix, and by the eleven categorical fields. Mosaic plots, binned columns, and a paged data table use the same filtered rows.

`Y` is an optional numeric column. It is off by default and is not treated as a target. `ID` is not offered as a plot variable or as a category filter.

## Technology stack

Developed with R 4.5.3. The project requires R 4.5.0 or newer.

| Component | Role | Version in `renv.lock` |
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
| testthat | Tests, edition 3 | 3.3.2 |
| renv | Locked library | 1.3.1 |

Exact versions for these packages and their dependencies are in `renv.lock`. The lockfile was taken from CRAN at `https://cloud.r-project.org`.

The binned-column view uses ggplot2.

## Architecture

`app.R` is the entry point. It activates renv when `renv/activate.R` is present, loads the imported packages, sources `R/` and `modules/`, and calls `shinyApp()`.

Data loading walks upward from the working directory until it finds both `app.R` and `DESCRIPTION`. `SENSORSCOPE_DATA_MODE` then selects the file. `Date` is converted with `as.Date`. No row is dropped and no missing value is filled.

The loaded frame is created once. The filter module owns the only subset and returns a reactive data frame. Each analytical module reads that frame. Plot and table calculations live in `R/` as ordinary functions. The modules connect those functions to the sidebar and the tabs. A failed check shows its message in that panel.

| Area | Contents |
| --- | --- |
| `R/` | Loader, column roles, shared filter, and the analysis functions |
| `modules/` | One Shiny module for each view, plus the shared filters |
| `tests/testthat/` | Tests that call the functions in `R/` directly |

A longer account is in `docs/technical_architecture.md`. The methods are in `docs/analytical_methodology.md`.

## Data modes and privacy

`SENSORSCOPE_DATA_MODE` selects the file.

| Mode | Setting | File |
| --- | --- | --- |
| Default, or assignment | Variable unset, empty, or `assignment` | `data/Ass1Data.csv` |
| Demo | `SENSORSCOPE_DATA_MODE=demo` | `data/demo/Ass1Data_demo.csv` |

Demo mode reads only the synthetic file. The public demonstration dataset is synthetic and was generated independently of the original university assignment dataset. `scripts/generate_demo_data.R` builds it from seed `20261219` and does not read the assignment file.

The original university assignment dataset is not published. The repository does not contain `data/Ass1Data.csv`. `.gitignore` excludes that file, other CSV files directly under `data/`, and `source_backup/`. The synthetic file in `data/demo/` is tracked.

A missing selected file stops startup. Each mode reads only its own file. An unsupported value of `SENSORSCOPE_DATA_MODE` also stops startup.

The application reads a fixed path. It does not provide a CSV upload control.

## Installation and local execution

You need R 4.5.0 or newer. The lockfile was built with R 4.5.3. RStudio is optional. On Windows, `Rscript.exe` is enough. R is not always on `PATH`; if the commands below are not found, call `Rscript.exe` from the R installation directory.

Clone the repository and open the project directory. Then restore the locked library:

```r
renv::restore()
```

The first restore needs a network connection to CRAN. `.Rprofile` activates renv when R starts in the project directory.

### Synthetic demonstration

The repository includes `data/demo/Ass1Data_demo.csv`. In R, with the working directory set to the project root:

```r
Sys.setenv(SENSORSCOPE_DATA_MODE = "demo")
shiny::runApp()
```

From PowerShell:

```powershell
$env:SENSORSCOPE_DATA_MODE = "demo"
Rscript -e "shiny::runApp()"
```

If the demo file is missing, startup stops.

### Assignment mode

Use this mode only when an authorised local copy of the assignment dataset is available. Save that file at this path, relative to the project root:

```text
data/Ass1Data.csv
```

Leave `SENSORSCOPE_DATA_MODE` unset, or set it to `assignment`. In R:

```r
shiny::runApp()
```

From PowerShell, clear a previous demo setting in that terminal before starting R:

```powershell
Remove-Item Env:SENSORSCOPE_DATA_MODE -ErrorAction SilentlyContinue
Rscript -e "shiny::runApp()"
```

If `data/Ass1Data.csv` is missing, startup stops. The synthetic file is not used in its place.

To stop the application, press Escape in the R console, use the Stop button in RStudio, or press Ctrl+C in the terminal that launched it.

## Testing and quality assurance

From the project root, after `renv` is active:

```r
testthat::test_dir("tests/testthat")
```

From PowerShell:

```powershell
Rscript -e "source('renv/activate.R'); testthat::test_dir('tests/testthat')"
```

The recorded project validation, run locally with `SENSORSCOPE_DATA_MODE` unset and the assignment file present, was:

`[ FAIL 0 | WARN 0 | SKIP 0 | PASS 301 ]`

That result refers to the recorded validation of this project. The suite checks the loader, both data modes, the synthetic file, the filters, and the analytical functions. Several tests read the local assignment file, so a clone that has only the synthetic file will not complete the full suite.

## Analytical principles and limitations

Read these before treating a chart as a finding.

- Missing values are left missing. The application does not impute them.
- Outliers are flagged for investigation. The application does not remove them.
- Sensor variables have no documented physical meaning. The application does not assign one.
- `Y` is optional and is not assumed to be a target.
- `D` and `G` are identifier prefixes. They are not treated as fault and normal classes.
- Correlation describes association on the rows in view. It does not establish causation.
- The application does not fit predictive models and does not include machine learning.
- Results depend on the file that was loaded. Charts drawn from the demonstration file describe those generated rows.

Column roles and the counts for the assignment file used during development are in `docs/data_dictionary.md`. Those counts do not describe the synthetic demonstration file.

## Project structure

```text
app.R                 starts the application
DESCRIPTION           package name and direct dependencies
renv.lock             exact package versions
.Rprofile             activates renv
.gitignore            excludes the assignment CSV, the library, and local session files
.renvignore           keeps source_backup out of dependency discovery
R/                    loading, filters, and analytical functions
modules/              one Shiny module per view
tests/testthat/       the test suite
reports/              phase notes and the dataset profile
data/.gitkeep         keeps the data directory in the repository
data/demo/            synthetic CSV for the public demonstration
scripts/              generator for the synthetic CSV
renv/                 activation script and settings
docs/                 dictionary, methods, architecture, and history
docs/images/          screenshots from the local application
```

- `app.R` loads the packages, sources `R/` and `modules/`, builds the page, and starts Shiny.
- `R/` holds the functions the tests call.
- `modules/` connects those functions to the interface.
- `data/Ass1Data.csv` is the local assignment file. It is not tracked.
- `data/demo/Ass1Data_demo.csv` is the synthetic demonstration file.
- `renv/library/` is the installed library. It is ignored.
- `source_backup/` is a local copy of the original assignment scripts. It is ignored and is not part of the repository.
- `docs/images/outliers.png` stays on the local machine. It is ignored.

## Deployment

The application is hosted on Posit Connect Cloud:

[https://connect.posit.cloud/tsigabd/content/01a28a4e-cd30-a5b3-1b0d-a948f5ccd2c2](https://connect.posit.cloud/tsigabd/content/01a28a4e-cd30-a5b3-1b0d-a948f5ccd2c2)

A public deployment uses `SENSORSCOPE_DATA_MODE=demo`, so the host reads the synthetic file. Automatic publishing on push is currently disabled. Deployments are started manually.

## Future development

These items are not in the application. They are possible later work.

- An export of the filtered table.
- A server-side data table, if a later file is much larger than the current 360 rows.
- A supplied display order for Priority, Duration, Temp, Speed, or Price, if an order is provided with the data.
- A faster substitute for GGpairs. Six sensors currently take several seconds to draw.
