overview_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::tabPanel(
      "Overview",
      bslib::layout_column_wrap(
        width = "180px",
        fill = FALSE,
        bslib::value_box(
          title = "Rows shown",
          value = shiny::textOutput(ns("n_rows"), inline = TRUE),
          theme = "primary"
        ),
        bslib::value_box(
          title = "Columns",
          value = shiny::textOutput(ns("n_cols"), inline = TRUE)
        ),
        bslib::value_box(
          title = "Missing cells",
          value = shiny::textOutput(ns("n_na"), inline = TRUE)
        ),
        bslib::value_box(
          title = "D prefix",
          value = shiny::textOutput(ns("n_d"), inline = TRUE)
        ),
        bslib::value_box(
          title = "G prefix",
          value = shiny::textOutput(ns("n_g"), inline = TRUE)
        )
      ),
      shiny::textOutput(ns("span")),
      shiny::helpText("These counts follow the sidebar filters. The loaded file is unchanged.")
    ),
    shiny::tabPanel(
      "Summary",
      shiny::verbatimTextOutput(ns("summary"))
    )
  )
}

overview_server <- function(id, dat) {
  shiny::moduleServer(id, function(input, output, session) {
    current <- shiny::reactive(active_data(dat))

    output$n_rows <- shiny::renderText(nrow(current()))
    output$n_cols <- shiny::renderText(ncol(current()))
    output$n_na <- shiny::renderText(sum(is.na(current())))
    output$n_d <- shiny::renderText({
      counts <- prefix_counts(current())
      d_row <- counts$N[counts$Prefix == "D"]
      if (length(d_row)) d_row else 0L
    })
    output$n_g <- shiny::renderText({
      counts <- prefix_counts(current())
      g_row <- counts$N[counts$Prefix == "G"]
      if (length(g_row)) g_row else 0L
    })
    output$span <- shiny::renderText({
      dates <- current()$Date
      dates <- dates[!is.na(dates)]
      if (!length(dates)) {
        return("No dated rows are in the current filter.")
      }
      paste("Dates", format(min(dates)), "through", format(max(dates)))
    })

    output$summary <- shiny::renderPrint({
      summary(current())
    })
  })
}
