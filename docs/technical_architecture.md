# Technical architecture

SensorScope is one Shiny application. `app.R` is the entry point. It activates renv when `renv/activate.R` is present, loads the imported packages, sources `R/` and `modules/`, and calls `shinyApp`.

## Data loading

`load_sensorscope_data()` walks upward from the working directory until it finds both `app.R` and `DESCRIPTION`. With `SENSORSCOPE_DATA_MODE` unset or set to `assignment`, it reads `data/Ass1Data.csv`. With that variable set to `demo`, it reads only `data/demo/Ass1Data_demo.csv`. A missing file stops startup. The two files are never substituted for each other. `Date` becomes a Date. No row is dropped and no missing value is filled. In demo mode the sidebar states that the rows are synthetic.

`column_roles()` labels each column as identifier, time, sensor, other numeric, or categorical. The modules use those labels for their choices. `ID` is not offered as a category.

## Request path

```mermaid
flowchart TD
  mode["SENSORSCOPE_DATA_MODE"] --> load["load_sensorscope_data"]
  assign["data/Ass1Data.csv"] --> load
  demo["data/demo/Ass1Data_demo.csv"] --> load
  load --> raw["Loaded data frame"]
  raw --> filters["filter module"]
  filters --> pure["apply_shared_filters"]
  pure --> frame["Filtered data frame"]
  frame --> views["Overview, charts, tables"]
  views --> draw["ggplot2, GGally, visdat, vcd, DT"]
```

The loaded frame is created once. The filter module owns the only subset. It returns a reactive data frame. Each module accepts either that reactive or a plain data frame, and resolves it with `active_data()` inside the render function, so Shiny can invalidate the visible tab. Hidden tabs stay suspended until they are opened.

Plot math lives in `R/` as ordinary functions that return a list with `ok`, a message, and a plot or a table. The modules wire inputs to those functions. A failed check uses `validate` / `need` and shows the message in that panel.

## Modules

| Module | Tab | Role |
| --- | --- | --- |
| `mod_filters` | sidebar | Date, prefix, and category filters |
| `mod_overview` | Overview, Summary | Counts and `summary()` |
| `mod_mosaic` | Mosaic | Categorical mosaic |
| `mod_pairs` | GGpairs | At most eight columns |
| `mod_correlation` | Correlation | Pearson or Spearman heatmap |
| `mod_missing` | Missingness | Rates, patterns, and the row image |
| `mod_outliers` | Outliers | Fence table |
| `mod_groups` | D and G | Prefix comparison |
| `mod_sensor_distribution` | Distributions | Histogram, density, boxplot, violin |
| `mod_relationships` | Relationships | Pair ranking and a scatter plot |
| `mod_temporal` | Time | Sensors against `Date` |
| `mod_distribution` | Boxplot, Rising order | Combined boxplots and the rising-order plot |
| `mod_tableplot` | Binned columns | Sorted, binned columns |
| `mod_table` | Data Table | The filtered rows |

Phase 2 controls sit in the sidebar and are shown only while their tab is open. Later views keep their controls inside the tab.

## Interface

`page_sidebar` from bslib supplies the page. `R/theme.R` is the shared ggplot theme, used when the app has sourced it. Plots also carry a short text alternative. The filter status is a polite live region. The whisker slider and the bin sliders wait 300 ms after the last movement before redrawing.

## Tests

`tests/testthat/` calls the functions in `R/` directly. The suite checks the loader, the roles, the title, the fences, the correlations, the filters, the time-series gaps, and the absence of the archived table-plot packages from the dependency files. It does not drive a browser. `renv.lock` pins the library those tests use.
