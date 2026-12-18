temporal_ui <- function(id, sensor_vars) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Time",
    shiny::fluidRow(
      shiny::column(
        3,
        shiny::checkboxInput(ns("all_sensors"), "All sensor variables", FALSE),
        shiny::selectInput(
          ns("sensors"),
          "Sensors",
          choices = sensor_vars,
          selected = c("sensor1", "sensor4", "sensor6", "sensor11"),
          multiple = TRUE
        ),
        shiny::checkboxInput(ns("include_y"), "Include Y", FALSE),
        shiny::helpText("Y is an optional numeric column. Missing measurements are gaps. They are not filled in.")
      ),
      shiny::column(
        9,
        shiny::plotOutput(ns("plot"), height = "auto")
      )
    )
  )
}

temporal_server <- function(id, dat, sensor_vars) {
  shiny::moduleServer(id, function(input, output, session) {
    selected_cols <- shiny::reactive({
      cols <- if (isTRUE(input$all_sensors)) sensor_vars else input$sensors
      if (isTRUE(input$include_y)) {
        cols <- c(cols, "Y")
      }
      unique(cols)
    })

    output$plot <- shiny::renderPlot({
      current <- active_data(dat)
      shiny::validate(shiny::need(
        nrow(current) > 0L,
        "No rows match the current filters."
      ))
      drawn <- temporal_plot(current, selected_cols())
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$plot
    }, height = function() {
      n <- length(selected_cols())
      if (!n) 320L else max(320L, 170L * n)
    }, alt = "Sensors plotted against date. A break in a line is a missing measurement.")
  })
}
