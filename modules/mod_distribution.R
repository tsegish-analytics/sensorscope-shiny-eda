box_controls <- function(id, sensor_vars) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::helpText("Y is an optional numeric column. It is not a sensor."),
    shiny::checkboxInput(
      ns("box_all"),
      "Boxplots use every sensor variable",
      TRUE
    ),
    shiny::selectInput(
      ns("box_vars"),
      "Sensors for boxplots, used when the box above is off",
      choices = sensor_vars,
      multiple = TRUE,
      selected = character(0)
    ),
    shiny::checkboxInput(
      ns("box_include_y"),
      "Include Y in boxplots",
      FALSE
    ),
    shiny::checkboxInput(
      ns("center"),
      "Center numeric variables for boxplot",
      FALSE
    ),
    shiny::checkboxInput(
      ns("scale"),
      "Scale numeric variables for box plot",
      FALSE
    ),
    shiny::sliderInput(
      ns("outlier"),
      "Outlier threshold (boxplot)",
      min = 1,
      max = 3,
      value = 1.5,
      step = 0.1
    )
  )
}

rise_controls <- function(id, sensor_vars) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::checkboxInput(
      ns("rise_all"),
      "Rising-order plot uses every sensor variable",
      TRUE
    ),
    shiny::selectInput(
      ns("rise_var"),
      "Sensors for the rising-order plot, used when the box above is off",
      choices = sensor_vars,
      multiple = TRUE,
      selected = c("sensor1", "sensor4", "sensor6", "sensor11")
    ),
    shiny::checkboxInput(
      ns("rise_include_y"),
      "Include Y in the rising-order plot",
      FALSE
    ),
    shiny::checkboxInput(
      ns("center_data"),
      "Center data for rising plot",
      value = FALSE
    ),
    shiny::checkboxInput(
      ns("scale_data"),
      "Scale data for rising plot",
      value = FALSE
    )
  )
}

distribution_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::tabPanel(
      "Boxplot",
      shiny::plotOutput(ns("boxplot"), height = "900px"),
      shiny::textOutput(ns("box_note"))
    ),
    shiny::tabPanel(
      "Rising order",
      shiny::plotOutput(ns("risingPlot"), height = "640px"),
      shiny::textOutput(ns("rise_note"))
    )
  )
}

distribution_server <- function(id, dat, sensor_vars) {
  shiny::moduleServer(id, function(input, output, session) {
    box_columns <- function() {
      cols <- if (isTRUE(input$box_all)) sensor_vars else input$box_vars
      if (isTRUE(input$box_include_y)) {
        cols <- c(cols, "Y")
      }
      unique(cols)
    }

    rise_columns <- function() {
      cols <- if (isTRUE(input$rise_all)) sensor_vars else input$rise_var
      if (isTRUE(input$rise_include_y)) {
        cols <- c(cols, "Y")
      }
      unique(cols)
    }

    whisker <- shiny::debounce(shiny::reactive(input$outlier), 300)

    output$boxplot <- shiny::renderPlot({
      cols <- box_columns()
      range <- whisker()
      shiny::validate(shiny::need(length(cols) >= 1, "Select at least one sensor."))
      shiny::validate(shiny::need(!is.null(range), "Set the outlier threshold."))
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 0L, "No rows match the current filters."))
      drawn <- boxplot_plot(
        current,
        cols,
        center = isTRUE(input$center),
        scale = isTRUE(input$scale),
        range = range
      )
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$plot
    }, alt = "Boxplots of the selected sensors. Each sensor has its own scale.")

    output$box_note <- shiny::renderText({
      range <- whisker()
      if (is.null(range)) {
        return("")
      }
      cols <- box_columns()
      if (!length(cols)) {
        return("Select at least one sensor.")
      }
      flagged <- outlier_summary(active_data(dat), cols, range)
      paste0(
        nrow(flagged),
        " observed values sit outside the ",
        range,
        " IQR fence. They stay in the data. The Outliers tab lists each one."
      )
    })

    output$risingPlot <- shiny::renderPlot({
      cols <- rise_columns()
      shiny::validate(shiny::need(length(cols) >= 1, "Select at least one sensor."))
      current <- active_data(dat)
      shiny::validate(shiny::need(nrow(current) > 0L, "No rows match the current filters."))
      drawn <- rising_order_plot(
        current,
        cols,
        center = isTRUE(input$center_data),
        scale = isTRUE(input$scale_data)
      )
      shiny::validate(shiny::need(drawn$ok, drawn$message))
      drawn$plot
    }, alt = "Selected sensors with values sorted from smallest to largest.")

    output$rise_note <- shiny::renderText({
      cols <- rise_columns()
      if (!length(cols)) {
        return("Select at least one sensor.")
      }
      drawn <- rising_order_data(
        active_data(dat),
        cols,
        center = isTRUE(input$center_data),
        scale = isTRUE(input$scale_data)
      )
      if (!isTRUE(drawn$ok)) {
        return(drawn$message)
      }
      if (length(drawn$notes)) {
        return(paste(drawn$notes, collapse = " "))
      }
      ""
    })
  })
}
