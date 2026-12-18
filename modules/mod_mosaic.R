mosaic_controls <- function(id, cat_vars) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::selectInput(
      ns("mosaic_vars"),
      "Categorical variables for the mosaic plot",
      choices = cat_vars,
      multiple = TRUE,
      selected = c("Price", "Priority")
    ),
    shiny::helpText("Identifiers and sensor measurements are not listed here.")
  )
}

mosaic_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Mosaic",
    shiny::plotOutput(ns("mosaic"), height = "560px"),
    shiny::textOutput(ns("mosaic_note"))
  )
}

mosaic_server <- function(id, dat) {
  shiny::moduleServer(id, function(input, output, session) {
    prepared <- shiny::reactive({
      current <- active_data(dat)
      if (!length(input$mosaic_vars)) {
        return(list(ok = FALSE, message = "Select at least 2 categorical variables."))
      }
      if (!nrow(current)) {
        return(list(ok = FALSE, message = "No rows match the current filters."))
      }
      mosaic_plot(current, input$mosaic_vars)
    })

    output$mosaic <- shiny::renderPlot({
      drawn <- prepared()
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      guard_chart(drawn$plot())
    }, alt = "Mosaic plot of the selected categories.")

    output$mosaic_note <- shiny::renderText({
      drawn <- prepared()
      if (isTRUE(drawn$ok)) drawn$note else drawn$message
    })
  })
}
