outlier_ui <- function(id, sensor_vars) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Outliers",
    shiny::fluidRow(
      shiny::column(
        3,
        shiny::checkboxInput(ns("all_sensors"), "All sensor variables", FALSE),
        shiny::selectInput(
          ns("sensors"),
          "Sensors",
          choices = sensor_vars,
          selected = c("sensor4", "sensor8", "sensor11", "sensor16", "sensor22", "sensor24", "sensor28"),
          multiple = TRUE
        ),
        shiny::sliderInput(ns("range"), "IQR multiplier", min = 1, max = 3, value = 1.5, step = 0.1),
        shiny::checkboxInput(ns("include_y"), "Include Y", FALSE),
        shiny::helpText("Y is an optional numeric column. Fences follow the boxplot hinges. Flagged rows stay in the data.")
      ),
      shiny::column(
        9,
        shiny::textOutput(ns("note")),
        shiny::tableOutput(ns("summary")),
        DT::DTOutput(ns("detail"))
      )
    )
  )
}

outlier_server <- function(id, dat, sensor_vars) {
  shiny::moduleServer(id, function(input, output, session) {
    report <- shiny::reactive({
      cols <- if (isTRUE(input$all_sensors)) sensor_vars else input$sensors
      if (isTRUE(input$include_y)) {
        cols <- c(cols, "Y")
      }
      outlier_report(active_data(dat), cols, input$range)
    })

    output$note <- shiny::renderText({
      drawn <- report()
      if (!isTRUE(drawn$ok)) drawn$message else drawn$note
    })

    output$summary <- shiny::renderTable({
      drawn <- report()
      shiny::req(drawn$ok)
      drawn$summary
    }, digits = 2)

    output$detail <- DT::renderDT({
      drawn <- report()
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      DT::datatable(
        drawn$detail,
        rownames = FALSE,
        filter = "top",
        options = list(pageLength = 10, scrollX = TRUE)
      )
    })
  })
}
