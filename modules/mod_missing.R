missing_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Missingness",
    shiny::fluidRow(
      shiny::column(
        3,
        shiny::sliderInput(
          ns("threshold"),
          "High missingness, percent",
          min = 1,
          max = 50,
          value = 10,
          step = 1
        ),
        shiny::helpText("Counts use the original missing values. Nothing is filled in and no row is removed.")
      ),
      shiny::column(
        9,
        shiny::h5("Sensors at or above the threshold"),
        shiny::tableOutput(ns("high")),
        shiny::plotOutput(ns("bars"), height = "420px"),
        shiny::tableOutput(ns("by_sensor")),
        shiny::plotOutput(ns("by_year"), height = "420px"),
        shiny::h5("Missingness by ID prefix"),
        shiny::tableOutput(ns("by_group")),
        shiny::h5("Observed missingness patterns"),
        shiny::textOutput(ns("pattern_note")),
        DT::DTOutput(ns("patterns")),
        shiny::h5("Row view"),
        shiny::plotOutput(ns("miss"), height = "640px")
      )
    )
  )
}

missing_server <- function(id, dat, sensor_vars) {
  shiny::moduleServer(id, function(input, output, session) {
    by_sensor <- shiny::reactive({
      current <- active_data(dat)
      if (!nrow(current)) {
        return(missing_by_sensor(current, sensor_vars))
      }
      missing_by_sensor(current, sensor_vars)
    })

    output$high <- shiny::renderTable({
      shiny::req(input$threshold)
      high_missing_sensors(by_sensor(), input$threshold)
    }, digits = 2)

    output$bars <- shiny::renderPlot({
      summary <- by_sensor()
      shiny::validate(shiny::need(nrow(summary) > 0L && summary$N[1] > 0L, "No rows match the current filters."))
      missing_sensor_plot(summary)
    }, alt = "Percent of missing values for each sensor.")

    output$by_sensor <- shiny::renderTable({
      by_sensor()
    }, digits = 2)

    output$by_year <- shiny::renderPlot({
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 0L, "No rows match the current filters."))
      missing_year_plot(current, sensor_vars)
    }, alt = "Percent of missing values by sensor and year.")

    output$by_group <- shiny::renderTable({
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 0L, "No rows match the current filters."))
      missing_by_group(current, sensor_vars)
    }, digits = 2)

    output$pattern_note <- shiny::renderText({
      current <- active_data(dat)
      patterns <- missing_patterns(current, sensor_vars)
      paste0(
        nrow(current), " rows. ",
        sum(patterns$N[patterns$Pattern == "(complete)"]),
        " rows are complete across the sensor columns. ",
        "A pattern lists the sensors that are missing together."
      )
    })

    output$patterns <- DT::renderDT({
      DT::datatable(
        missing_patterns(active_data(dat), sensor_vars),
        rownames = FALSE,
        filter = "top",
        options = list(pageLength = 8, scrollX = TRUE)
      )
    })

    output$miss <- shiny::renderPlot({
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 0L, "No rows match the current filters."))
      guard_chart(
        visdat::vis_miss(current) +
          ggplot2::ggtitle("Missing values by row")
      )
    }, alt = "Grid of missing and observed cells, one row per observation.")
  })
}
