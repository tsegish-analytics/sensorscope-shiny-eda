tableplot_controls <- function(id, choices) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::selectInput(
      ns("tab_vars"),
      "Columns in the binned view",
      choices = choices,
      multiple = TRUE,
      selected = c("Date", "Priority", "sensor1", "sensor4", "sensor6", "sensor11")
    ),
    shiny::selectInput(
      ns("tab_sort"),
      "Sort observations by",
      choices = choices,
      selected = "Date"
    ),
    shiny::checkboxInput(
      ns("tab_desc"),
      "Sort descending",
      FALSE
    ),
    shiny::sliderInput(
      ns("tab_bins"),
      "Number of bins",
      min = 5,
      max = 50,
      value = 20,
      step = 1
    )
  )
}

tableplot_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tabPanel(
    "Binned columns",
    shiny::plotOutput(ns("tabplot_chart"), height = "720px"),
    shiny::textOutput(ns("tab_note"))
  )
}

tableplot_server <- function(id, dat) {
  shiny::moduleServer(id, function(input, output, session) {
    bin_count <- shiny::debounce(shiny::reactive(input$tab_bins), 300)

    output$tabplot_chart <- shiny::renderPlot({
      bins <- bin_count()
      shiny::validate(shiny::need(length(input$tab_vars) >= 1L, "Select at least one column."))
      shiny::validate(shiny::need(!is.null(input$tab_sort) && nzchar(input$tab_sort), "Choose a column to sort by."))
      shiny::validate(shiny::need(!is.null(bins), "Set the number of bins."))
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 1L, "The current filters leave fewer than two rows."))
      drawn <- binned_table_plot(
        current,
        input$tab_vars,
        input$tab_sort,
        descending = isTRUE(input$tab_desc),
        n_bins = bins
      )
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$plot
    }, alt = "Binned columns after sorting. Empty bins stay empty.")

    output$tab_note <- shiny::renderText({
      bins <- bin_count()
      if (!length(input$tab_vars) || is.null(input$tab_sort) || !nzchar(input$tab_sort) || is.null(bins)) {
        return("Select the columns, the sort column, and the number of bins.")
      }
      current <- active_data(dat)
      if (nrow(current) < 2L) {
        return("The current filters leave fewer than two rows.")
      }
      drawn <- binned_table(
        current,
        input$tab_vars,
        input$tab_sort,
        descending = isTRUE(input$tab_desc),
        n_bins = bins
      )
      if (!isTRUE(drawn$ok)) {
        return(drawn$message)
      }
      "Missing values are not filled in. Numeric bars use observed values only. A gap is an empty bin. Categorical panels include a Missing level."
    })
  })
}
