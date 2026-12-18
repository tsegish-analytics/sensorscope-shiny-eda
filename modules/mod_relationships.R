relationship_ui <- function(id, sensor_vars) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Relationships",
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
        shiny::radioButtons(
          ns("scope"),
          "Rows",
          choices = c("All rows" = "all", "D prefix" = "D", "G prefix" = "G"),
          selected = "all"
        ),
        shiny::sliderInput(ns("n_pairs"), "Pairs to list", min = 5, max = 20, value = 10, step = 1),
        shiny::selectInput(ns("x"), "Scatter x", choices = sensor_vars, selected = "sensor4"),
        shiny::selectInput(ns("y"), "Scatter y", choices = sensor_vars, selected = "sensor8"),
        shiny::checkboxInput(ns("include_y"), "Include Y in the ranking", FALSE),
        shiny::helpText("A correlation describes how two columns vary together. It does not show that one sensor causes the other. The ID prefix is a label for the rows, not a cause. The sidebar prefix filter already limits the rows. This choice is a further slice of those rows.")
      ),
      shiny::column(
        9,
        shiny::h5("Strongest positive"),
        shiny::tableOutput(ns("positive")),
        shiny::h5("Strongest negative"),
        shiny::tableOutput(ns("negative")),
        shiny::h5("Pearson and Spearman"),
        shiny::tableOutput(ns("compare")),
        shiny::plotOutput(ns("scatter"), height = "480px")
      )
    )
  )
}

relationship_server <- function(id, dat, sensor_vars) {
  shiny::moduleServer(id, function(input, output, session) {
    selected <- shiny::reactive({
      cols <- if (isTRUE(input$all_sensors)) sensor_vars else input$sensors
      if (isTRUE(input$include_y)) c(cols, "Y") else cols
    })

    ranked <- shiny::reactive({
      shiny::req(input$scope)
      correlation_ranking(active_data(dat), selected(), method = "pearson", scope = input$scope)
    })

    output$positive <- shiny::renderTable({
      drawn <- ranked()
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      strongest_relationships(drawn$ranking, input$n_pairs, "positive")
    }, digits = 3)

    output$negative <- shiny::renderTable({
      drawn <- ranked()
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      negative <- strongest_relationships(drawn$ranking, input$n_pairs, "negative")
      shiny::validate(shiny::need(
        nrow(negative) > 0L,
        "None of the selected pairs have a negative coefficient on these rows."
      ))
      negative
    }, digits = 3)

    output$compare <- shiny::renderTable({
      shiny::req(input$scope)
      drawn <- method_comparison(active_data(dat), selected(), input$scope)
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      head(drawn$comparison, input$n_pairs)
    }, digits = 3)

    output$scatter <- shiny::renderPlot({
      shiny::req(input$x, input$y, input$scope)
      drawn <- relationship_scatter(active_data(dat), input$x, input$y, input$scope)
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$plot
    }, alt = "Scatter plot of the selected sensors, coloured by ID prefix.")
  })
}
