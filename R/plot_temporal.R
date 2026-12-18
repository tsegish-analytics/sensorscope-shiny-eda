# Sensor measurements against Date.
# Missing measurements stay missing, so the line stops at a gap.
# Nothing is imputed and nothing is forecast.

temporal_frame <- function(data, columns) {
  columns <- unique(columns)
  columns <- columns[columns %in% names(data)]
  if (!nrow(data) || !length(columns)) {
    return(data.frame(
      Date = as.Date(character()),
      Sensor = character(),
      Value = numeric(),
      Line = integer(),
      stringsAsFactors = FALSE
    ))
  }
  pieces <- lapply(columns, function(col) {
    values <- data[[col]]
    missing <- is.na(values)
    line <- integer(length(values))
    current <- 1L
    for (i in seq_along(values)) {
      if (isTRUE(missing[[i]])) {
        line[[i]] <- NA_integer_
        current <- current + 1L
      } else {
        line[[i]] <- current
      }
    }
    data.frame(
      Date = data$Date,
      Sensor = col,
      Value = values,
      Line = line,
      stringsAsFactors = FALSE
    )
  })
  out <- do.call(rbind, pieces)
  rownames(out) <- NULL
  out$Sensor <- factor(out$Sensor, levels = columns)
  out[order(out$Sensor, out$Date), , drop = FALSE]
}

temporal_plot <- function(data, columns) {
  if (!nrow(data)) {
    return(list(ok = FALSE, message = "No rows match the current filters."))
  }
  columns <- unique(columns)
  columns <- columns[columns %in% names(data) & vapply(columns, function(col) is.numeric(data[[col]]), logical(1))]
  if (!length(columns)) {
    return(list(ok = FALSE, message = "Select at least one sensor."))
  }
  frame <- temporal_frame(data, columns)
  observed <- sum(is.finite(frame$Value))
  missing <- sum(is.na(frame$Value))
  plot <- ggplot2::ggplot(
    frame,
    ggplot2::aes(.data$Date, .data$Value, group = .data$Line)
  ) +
    ggplot2::geom_line(colour = "#2c7fb8", na.rm = TRUE) +
    ggplot2::geom_point(colour = "#2c7fb8", size = 0.9, na.rm = TRUE) +
    ggplot2::facet_wrap(~Sensor, scales = "free_y", ncol = 1) +
    ggplot2::labs(
      title = "Sensors over time",
      subtitle = paste0(
        "Each panel is one sensor. A break in the line is a missing measurement. ",
        observed, " points drawn, ", missing, " missing."
      ),
      x = "Date",
      y = "Value"
    ) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 12)
  list(ok = TRUE, message = NULL, plot = plot, frame = frame)
}
