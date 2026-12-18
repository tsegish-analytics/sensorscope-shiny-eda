filter_controls <- function(id, data, categorical_vars) {
  ns <- shiny::NS(id)
  date_min <- min(data$Date, na.rm = TRUE)
  date_max <- max(data$Date, na.rm = TRUE)
  category_inputs <- lapply(categorical_vars, function(var) {
    shiny::selectInput(
      ns(paste0("cat_", var)),
      var,
      choices = levels(data[[var]]),
      selected = character(0),
      multiple = TRUE
    )
  })
  shiny::tagList(
    shiny::h5("Filters"),
    shiny::helpText("These filters apply to every tab. The loaded file is not changed."),
    shiny::dateRangeInput(
      ns("dates"),
      "Date range",
      start = date_min,
      end = date_max,
      min = date_min,
      max = date_max,
      width = "100%"
    ),
    shiny::radioButtons(
      ns("prefix"),
      "ID prefix",
      choices = c("Both" = "both", "D only" = "D", "G only" = "G"),
      selected = "both"
    ),
    shiny::checkboxInput(
      ns("keep_missing"),
      "When a category is limited, also keep its missing values",
      TRUE
    ),
    bslib::accordion(
      id = ns("category_panels"),
      open = FALSE,
      bslib::accordion_panel(
        "Categories",
        shiny::helpText("Leave a list empty to include every level. ID is not a category filter."),
        do.call(shiny::tagList, category_inputs)
      )
    ),
    shiny::tags$div(
      `aria-live` = "polite",
      shiny::textOutput(ns("status"))
    ),
    shiny::hr()
  )
}

filter_server <- function(id, data, categorical_vars) {
  shiny::moduleServer(id, function(input, output, session) {
    result <- shiny::reactive({
      prefixes <- if (is.null(input$prefix) || identical(input$prefix, "both")) {
        c("D", "G")
      } else {
        input$prefix
      }
      categories <- stats::setNames(
        lapply(categorical_vars, function(var) input[[paste0("cat_", var)]]),
        categorical_vars
      )
      start <- NULL
      end <- NULL
      if (!is.null(input$dates) && length(input$dates) == 2L) {
        start <- input$dates[[1]]
        end <- input$dates[[2]]
      }
      apply_shared_filters(
        data,
        start = start,
        end = end,
        prefixes = prefixes,
        categories = categories,
        keep_missing_categories = isTRUE(input$keep_missing)
      )
    })

    output$status <- shiny::renderText({
      current <- result()
      undated <- if (current$n_undated_excluded > 0L) {
        paste0(" ", current$n_undated_excluded, " undated rows are outside this range.")
      } else {
        ""
      }
      note <- if (is.null(current$date_note)) "" else paste0(" ", current$date_note)
      paste0("Showing ", current$n, " of ", current$n_full, " rows.", undated, note)
    })

    shiny::reactive(result()$data)
  })
}
