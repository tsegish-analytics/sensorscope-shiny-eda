# Chart failures stay in one panel. The message is also written to the log.
# shiny.silent.error is a validation message and is shown as written.

guard_chart <- function(expr) {
  tryCatch(
    force(expr),
    error = function(e) {
      if (inherits(e, "shiny.silent.error")) {
        stop(e)
      }
      message("SensorScope chart error: ", conditionMessage(e))
      shiny::validate(shiny::need(
        FALSE,
        "This chart could not be drawn for the current selection. Adjust the filters or the selected columns."
      ))
    }
  )
}

# GGpairs prints one "Removed N rows..." warning per panel.
# Those warnings describe omitted missing values. The plot note says that once.
muffle_omitted_rows <- function(expr) {
  withCallingHandlers(
    force(expr),
    warning = function(w) {
      if (grepl("^Removed ", conditionMessage(w))) {
        invokeRestart("muffleWarning")
      }
    }
  )
}
