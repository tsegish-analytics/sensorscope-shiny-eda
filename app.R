# SensorScope
# Phase 5 keeps one filtered dataset and tightens the dashboard around it.

activate <- file.path(getwd(), "renv", "activate.R")
if (file.exists(activate)) {
  source(activate, local = FALSE)
}

library(shiny)
library(bslib)
library(vcd)
library(GGally)
library(visdat)
library(DT)
library(dplyr)
library(ggplot2)
library(patchwork)

source("R/load_data.R")
source("R/roles.R")
source("R/transform_numeric.R")
source("R/plot_rising.R")
source("R/plot_tableplot.R")
source("R/plot_pairs.R")
source("R/plot_correlation.R")
source("R/plot_mosaic.R")
source("R/plot_boxplot.R")
source("R/prefixes.R")
source("R/outliers.R")
source("R/groups.R")
source("R/missingness.R")
source("R/distributions.R")
source("R/relationships.R")
source("R/filters.R")
source("R/theme.R")
source("R/ui_safety.R")
source("R/plot_temporal.R")
source("modules/mod_filters.R")
source("modules/mod_temporal.R")
source("modules/mod_overview.R")
source("modules/mod_outliers.R")
source("modules/mod_groups.R")
source("modules/mod_sensor_distribution.R")
source("modules/mod_relationships.R")
source("modules/mod_mosaic.R")
source("modules/mod_pairs.R")
source("modules/mod_correlation.R")
source("modules/mod_missing.R")
source("modules/mod_distribution.R")
source("modules/mod_tableplot.R")
source("modules/mod_table.R")

dat <- load_sensorscope_data()
sensorscope_roles <- column_roles(dat)

sensor_vars <- role_names(dat, "sensor")
cat_vars <- role_names(dat, "categorical")
pair_choices <- c(sensor_vars, role_names(dat, "numeric_other"), cat_vars)
table_choices <- c(
  role_names(dat, "time"),
  cat_vars,
  role_names(dat, "numeric_other"),
  sensor_vars
)

# Modules may return one tab or several. tabsetPanel needs each tab on its own.
collect_panels <- function(...) {
  panels <- list()
  for (item in list(...)) {
    if (inherits(item, "shiny.tag.list")) {
      for (child in item) {
        panels[[length(panels) + 1L]] <- child
      }
    } else {
      panels[[length(panels) + 1L]] <- item
    }
  }
  panels
}

sensorscope_theme <- bslib::bs_add_rules(
  bslib::bs_theme(
    version = 5,
    bg = "#f4f7fb",
    fg = "#1b2430",
    primary = "#1f4e79",
    secondary = "#3d4c5c",
    base_font = bslib::font_collection("Segoe UI", "Helvetica Neue", "Arial", "sans-serif")
  ),
  paste(
    ".app-tagline { color: #1f4e79; font-weight: 600; margin-bottom: 0.75rem; }",
    ".shiny-date-range-input .input-daterange { display: flex; flex-direction: column; gap: 0.35rem; }",
    ".shiny-date-range-input .input-daterange .form-control { width: 100% !important; border-radius: 0.375rem !important; }",
    ".shiny-date-range-input .input-group-text { position: absolute !important; width: 1px !important; height: 1px !important; padding: 0 !important; margin: -1px !important; overflow: hidden !important; clip: rect(0, 0, 0, 0) !important; white-space: nowrap !important; border: 0 !important; }",
    ".help-block, .form-text { color: #3d4c5c !important; }",
    ".app-demo-notice { background: #fff4d6; color: #1b2430; border: 1px solid #1f4e79; border-radius: 0.375rem; padding: 0.55rem 0.65rem; font-weight: 600; margin-bottom: 0.75rem; }",
    sep = "\n"
  )
)

ui <- page_sidebar(
  title = "SensorScope",
  window_title = "SensorScope",
  lang = "en",
  theme = sensorscope_theme,
  sidebar = sidebar(
    width = 340,
    tags$p(class = "app-tagline", "Explore Sensor Data. Discover Patterns."),
    if (identical(sensorscope_data_mode(), "demo")) {
      tags$p(
        class = "app-demo-notice",
        "Synthetic demonstration data. These rows were generated for this deployment and are not the assignment file."
      )
    },
    filter_controls("filters", dat, cat_vars),
    conditionalPanel(
      condition = "input.main_tabs == 'Boxplot'",
      tags$h5("Boxplot"),
      box_controls("distribution", sensor_vars)
    ),
    conditionalPanel(
      condition = "input.main_tabs == 'Rising order'",
      tags$h5("Rising order"),
      rise_controls("distribution", sensor_vars)
    ),
    conditionalPanel(
      condition = "input.main_tabs == 'Correlation'",
      tags$h5("Correlation"),
      correlation_controls("correlation", sensor_vars)
    ),
    conditionalPanel(
      condition = "input.main_tabs == 'GGpairs'",
      tags$h5("GGpairs"),
      pairs_controls("pairs", pair_choices, cat_vars)
    ),
    conditionalPanel(
      condition = "input.main_tabs == 'Binned columns'",
      tags$h5("Binned columns"),
      tableplot_controls("tableplot", table_choices)
    ),
    conditionalPanel(
      condition = "input.main_tabs == 'Mosaic'",
      tags$h5("Mosaic"),
      mosaic_controls("mosaic", cat_vars)
    )
  ),
  do.call(
    tabsetPanel,
    c(
      list(id = "main_tabs"),
      collect_panels(
      overview_ui("overview"),
      mosaic_ui("mosaic"),
      pairs_ui("pairs"),
      correlation_ui("correlation"),
      missing_ui("missing"),
      outlier_ui("outliers", sensor_vars),
      group_ui("groups", sensor_vars),
      sensor_distribution_ui("sensor_dist", sensor_vars),
      relationship_ui("relationships", sensor_vars),
      temporal_ui("temporal", sensor_vars),
      distribution_ui("distribution"),
      tableplot_ui("tableplot"),
      table_ui("table")
      )
    )
  )
)

server <- function(input, output, session) {
  filtered <- filter_server("filters", dat, cat_vars)
  overview_server("overview", filtered)
  mosaic_server("mosaic", filtered)
  pairs_server("pairs", filtered)
  correlation_server("correlation", filtered, sensor_vars)
  missing_server("missing", filtered, sensor_vars)
  outlier_server("outliers", filtered, sensor_vars)
  group_server("groups", filtered, sensor_vars)
  sensor_distribution_server("sensor_dist", filtered)
  relationship_server("relationships", filtered, sensor_vars)
  temporal_server("temporal", filtered, sensor_vars)
  distribution_server("distribution", filtered, sensor_vars)
  tableplot_server("tableplot", filtered)
  table_server("table", filtered)
}

shinyApp(ui, server)
