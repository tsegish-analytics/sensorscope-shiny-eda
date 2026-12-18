# GGpairs guards. ID is rejected. At most 8 columns are drawn.
# Colour is a column of the plotted data, limited to low-cardinality categories.

PAIRS_MAX_COLUMNS <- 8L
PAIRS_MAX_LEVELS <- 15L

validate_pairs_selection <- function(data, columns, color = "None") {
  messages <- character()
  columns <- unique(columns)
  if (length(columns) < 2L) {
    messages <- c(messages, "Select at least 2 variables for GGpairs.")
  }
  if (length(columns) > PAIRS_MAX_COLUMNS) {
    messages <- c(messages, paste0(
      "Select at most ", PAIRS_MAX_COLUMNS, " variables. ",
      length(columns), " are selected."
    ))
  }
  if ("ID" %in% columns) {
    messages <- c(messages, "ID has one level per row and cannot be used in GGpairs.")
  }
  if ("Date" %in% columns) {
    messages <- c(messages, "Date is excluded from GGpairs. It is available as a sort and time variable elsewhere.")
  }
  for (col in columns) {
    if (!col %in% names(data)) {
      messages <- c(messages, paste0(col, " is not a column in the data."))
      next
    }
    x <- data[[col]]
    if (is.factor(x) && nlevels(x) > PAIRS_MAX_LEVELS) {
      messages <- c(messages, paste0(
        col, " has ", nlevels(x), " levels, above the limit of ", PAIRS_MAX_LEVELS, "."
      ))
    }
  }
  if (!is.null(color) && !identical(color, "None") && nzchar(color)) {
    if (identical(color, "ID")) {
      messages <- c(messages, "ID cannot be used to colour GGpairs.")
    } else if (!color %in% names(data)) {
      messages <- c(messages, paste0(color, " is not available for colouring."))
    } else if (is.factor(data[[color]]) && nlevels(data[[color]]) > PAIRS_MAX_LEVELS) {
      messages <- c(messages, paste0(
        color, " has too many levels to use as a colour."
      ))
    }
  }
  messages
}

pairs_plot <- function(data, columns, color = "None") {
  messages <- validate_pairs_selection(data, columns, color)
  if (length(messages)) {
    return(list(ok = FALSE, message = paste(messages, collapse = " "), plot = NULL))
  }
  plot_data <- data[, columns, drop = FALSE]
  if (!is.null(color) && !identical(color, "None") && nzchar(color)) {
    if (!color %in% names(plot_data)) {
      plot_data[[color]] <- data[[color]]
    }
    plot <- suppressWarnings(GGally::ggpairs(
      plot_data,
      mapping = ggplot2::aes(color = .data[[color]]),
      columns = match(columns, names(plot_data)),
      title = paste("GGpairs, coloured by", color),
      legend = 1
    ))
  } else {
    plot <- suppressWarnings(GGally::ggpairs(plot_data, title = "GGpairs"))
  }
  list(ok = TRUE, message = NULL, plot = plot)
}
