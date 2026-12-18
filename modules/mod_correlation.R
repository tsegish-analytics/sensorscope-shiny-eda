correlation_controls <- function(id, sensor_vars) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::checkboxInput(
      ns("corr_all"),
      "Correlation uses every sensor variable",
      TRUE
    ),
    shiny::selectInput(
      ns("corr_vars"),
      "Sensors in the correlation, used when the box above is off",
      choices = sensor_vars,
      multiple = TRUE,
      selected = character(0)
    ),
    shiny::checkboxInput(
      ns("corr_include_y"),
      "Include Y in the correlation",
      FALSE
    ),
    shiny::selectInput(
      ns("corr_method"),
      "Correlation method",
      choices = c("pearson", "spearman"),
      selected = "pearson"
    ),
    shiny::helpText("Y is an optional numeric column. It is not a sensor.")
  )
}

correlation_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Correlation",
    shiny::plotOutput(ns("corr"), height = "820px")
  )
}

correlation_server <- function(id, dat, sensor_vars) {
  shiny::moduleServer(id, function(input, output, session) {
    output$corr <- shiny::renderPlot({
      shiny::req(input$corr_method)
      cols <- if (isTRUE(input$corr_all)) sensor_vars else input$corr_vars
      if (isTRUE(input$corr_include_y)) {
        cols <- c(cols, "Y")
      }
      shiny::validate(shiny::need(length(cols) >= 2, "Select at least two sensors."))
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 1L, "The current filters leave fewer than two rows."))
      drawn <- correlation_plot(current, unique(cols), input$corr_method)
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$plot
    }, alt = "Correlation heatmap of the selected numeric columns.")
  })
}
