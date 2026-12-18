pairs_controls <- function(id, choices, color_choices) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::selectInput(
      ns("ggvars"),
      "Variables for GGpairs (2 to 8)",
      choices = choices,
      selected = paste0("sensor", 1:6),
      multiple = TRUE
    ),
    shiny::selectInput(
      ns("color_var"),
      "Colour GGpairs by",
      choices = c("None", color_choices),
      selected = "None"
    ),
    shiny::helpText("ID and Date are excluded. A colour variable must be categorical. Missing values are omitted inside each panel. They are not filled in.")
  )
}

pairs_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "GGpairs",
    shiny::plotOutput(ns("pairs"), height = "700px")
  )
}

pairs_server <- function(id, dat) {
  shiny::moduleServer(id, function(input, output, session) {
    output$pairs <- shiny::renderPlot({
      # Shiny prints the returned plot after this expression, which is too late
      # to catch the per-panel missing-value warnings. Print here, then return
      # an invisible value so Shiny does not print it a second time.
      muffle_omitted_rows(guard_chart({
        current <- active_data(dat)
        shiny::validate(shiny::need(
          nrow(current) > 1L,
          "The current filters leave fewer than two rows."
        ))
        drawn <- pairs_plot(current, input$ggvars, input$color_var)
        shiny::validate(shiny::need(drawn$ok, drawn$message))
        print(drawn$plot)
        invisible(NULL)
      }))
    }, alt = "Pairwise plot of the selected variables. Missing values are omitted from each panel.")
  })
}
