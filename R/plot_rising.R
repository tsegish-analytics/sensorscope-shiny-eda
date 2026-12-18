# Rising-order curves on a shared quantile axis.
# Each series is sorted on its own observed values. The x position is the
# quantile of those observed values, so a missing value cannot shift another
# series along the axis. The y axis covers every plotted value.

rising_order_data <- function(data, columns, center = FALSE, scale = FALSE) {
  prepared <- transform_numeric(data, columns, center = center, scale = scale)
  if (!length(prepared$columns)) {
    return(list(
      ok = FALSE,
      message = paste(c(
        "No numeric values are available for the rising-order plot.",
        prepared$notes
      ), collapse = " "),
      data = NULL,
      notes = prepared$notes,
      y_label = NULL
    ))
  }

  pieces <- lapply(prepared$columns, function(col) {
    y <- prepared$values[[col]]
    y <- y[is.finite(y)]
    y <- sort(y)
    n <- length(y)
    x <- if (n == 1L) 0.5 else seq(0, 1, length.out = n)
    data.frame(
      quantile = x,
      value = y,
      series = paste0(col, " (n=", n, ")"),
      column = col,
      stringsAsFactors = FALSE
    )
  })
  series <- do.call(rbind, pieces)
  rownames(series) <- NULL

  y_label <- if (isTRUE(center) && isTRUE(scale)) {
    "Centered and scaled value"
  } else if (isTRUE(center)) {
    "Centered value"
  } else if (isTRUE(scale)) {
    "Scaled value (divided by SD)"
  } else {
    "Value"
  }

  list(
    ok = TRUE,
    message = NULL,
    data = series,
    notes = prepared$notes,
    y_label = y_label,
    y_range = range(series$value)
  )
}

rising_order_plot <- function(data, columns, center = FALSE, scale = FALSE) {
  prepared <- rising_order_data(data, columns, center = center, scale = scale)
  if (!isTRUE(prepared$ok)) {
    return(prepared)
  }
  subtitle <- "Each curve is that variable's observed values in increasing order. The x-axis is the quantile of those observed values."
  if (length(prepared$notes)) {
    subtitle <- paste(subtitle, paste(prepared$notes, collapse = " "))
  }
  prepared$plot <- ggplot2::ggplot(
    prepared$data,
    ggplot2::aes(.data$quantile, .data$value, color = .data$series)
  ) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::labs(
      title = "Rising-order plot",
      subtitle = subtitle,
      x = "Quantile of non-missing values",
      y = prepared$y_label,
      color = NULL
    ) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 12) +
    ggplot2::theme(
      legend.position = "bottom",
      legend.text = ggplot2::element_text(size = 8)
    ) +
    ggplot2::guides(color = ggplot2::guide_legend(ncol = 5))
  prepared
}
