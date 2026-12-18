table_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Data Table",
    DT::DTOutput(ns("table"))
  )
}

table_server <- function(id, dat) {
  shiny::moduleServer(id, function(input, output, session) {
    output$table <- DT::renderDT({
      DT::datatable(
        active_data(dat),
        options = list(pageLength = 10, scrollX = TRUE)
      )
    })
  })
}
