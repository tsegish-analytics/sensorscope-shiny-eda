sensor_distribution_ui <- function(id, sensor_vars) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Distributions",
    shiny::fluidRow(
      shiny::column(
        3,
        shiny::selectInput(
          ns("sensors"),
          "Sensors",
          choices = sensor_vars,
          selected = c("sensor1", "sensor4", "sensor6"),
          multiple = TRUE
        ),
        shiny::radioButtons(
          ns("kind"),
          "Chart",
          choices = c("histogram", "density", "boxplot", "violin"),
          selected = "histogram"
        ),
        shiny::sliderInput(ns("bins"), "Histogram bins", min = 5, max = 60, value = 30, step = 1),
        shiny::checkboxInput(ns("center"), "Center", FALSE),
        shiny::checkboxInput(ns("scale"), "Scale", FALSE),
        shiny::checkboxInput(ns("include_y"), "Include Y", FALSE),
        shiny::helpText("Y is an optional numeric column. Missing values are omitted from the charts.")
      ),
      shiny::column(
        9,
        shiny::plotOutput(ns("plot"), height = "560px"),
        shiny::tableOutput(ns("stats"))
      )
    )
  )
}

sensor_distribution_server <- function(id, dat) {
  shiny::moduleServer(id, function(input, output, session) {
    chosen <- shiny::reactive({
      cols <- input$sensors
      if (isTRUE(input$include_y)) c(cols, "Y") else cols
    })
    bin_count <- shiny::debounce(shiny::reactive(input$bins), 300)

    output$plot <- shiny::renderPlot({
      shiny::validate(shiny::need(!is.null(input$kind), "Choose a chart."))
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 0L, "No rows match the current filters."))
      bins <- if (identical(input$kind, "histogram")) bin_count() else 30L
      shiny::validate(shiny::need(!identical(input$kind, "histogram") || !is.null(bins), "Set the number of bins."))
      drawn <- distribution_plot(
        current,
        chosen(),
        kind = input$kind,
        bins = bins,
        center = isTRUE(input$center),
        scale = isTRUE(input$scale)
      )
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$plot
    }, alt = "Distribution of the selected sensors. Missing values are omitted.")

    output$stats <- shiny::renderTable({
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 0L, "No rows match the current filters."))
      drawn <- distribution_stats(
        current,
        chosen(),
        center = isTRUE(input$center),
        scale = isTRUE(input$scale)
      )
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$stats
    }, digits = 2)
  })
}
