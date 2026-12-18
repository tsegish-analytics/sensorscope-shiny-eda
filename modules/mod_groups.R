group_ui <- function(id, sensor_vars) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "D and G",
    shiny::fluidRow(
      shiny::column(
        3,
        shiny::checkboxInput(ns("all_sensors"), "All sensor variables", FALSE),
        shiny::selectInput(
          ns("sensors"),
          "Sensors to compare",
          choices = sensor_vars,
          selected = c("sensor4", "sensor8", "sensor11", "sensor16"),
          multiple = TRUE
        ),
        shiny::checkboxInput(ns("include_y"), "Include Y", FALSE),
        shiny::helpText("Y is an optional numeric column. Groups come from the ID prefix. The prefix is a label, not a judgement about the measurements.")
      ),
      shiny::column(
        9,
        shiny::textOutput(ns("counts")),
        shiny::tableOutput(ns("stats")),
        shiny::plotOutput(ns("plot"), height = "760px")
      )
    )
  )
}

group_server <- function(id, dat, sensor_vars) {
  shiny::moduleServer(id, function(input, output, session) {
    selected <- shiny::reactive({
      cols <- if (isTRUE(input$all_sensors)) sensor_vars else input$sensors
      if (isTRUE(input$include_y)) c(cols, "Y") else cols
    })

    output$counts <- shiny::renderText({
      counts <- prefix_counts(active_data(dat))
      paste(vapply(seq_len(nrow(counts)), function(i) {
        paste0(counts$Prefix[i], " = ", counts$N[i], " observations")
      }, character(1)), collapse = ". ")
    })

    output$stats <- shiny::renderTable({
      drawn <- group_sensor_stats(active_data(dat), selected())
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$stats
    }, digits = 2)

    output$plot <- shiny::renderPlot({
      drawn <- group_comparison_plot(active_data(dat), selected())
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$plot
    }, alt = "Boxplots and violins of the selected sensors, split by ID prefix.")
  })
}
