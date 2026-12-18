# Distribution summaries and plots.
# Missing values are omitted from the drawn values. Constant columns are kept
# when a histogram, boxplot, or violin can show them. A density is not drawn
# for a column with no variation.

distribution_stats <- function(data, columns, center = FALSE, scale = FALSE) {
  columns <- unique(columns)
  if (!length(columns)) {
    return(list(ok = FALSE, message = "Select at least one sensor.", stats = data.frame(), notes = character()))
  }
  prepared <- transform_numeric(data, columns, center = center, scale = scale)
  pieces <- lapply(prepared$columns, function(col) {
    original <- data[[col]]
    values <- prepared$values[[col]]
    observed <- values[is.finite(values)]
    data.frame(
      Sensor = col,
      N = length(original),
      N_missing = sum(!is.finite(original)),
      N_observed = length(observed),
      Mean = if (length(observed)) mean(observed) else NA_real_,
      Median = if (length(observed)) stats::median(observed) else NA_real_,
      SD = if (length(observed) >= 2L) stats::sd(observed) else NA_real_,
      IQR = if (length(observed) >= 2L) stats::IQR(observed) else NA_real_,
      Min = if (length(observed)) min(observed) else NA_real_,
      Max = if (length(observed)) max(observed) else NA_real_,
      stringsAsFactors = FALSE
    )
  })
  stats <- if (length(pieces)) do.call(rbind, pieces) else data.frame()
  rownames(stats) <- NULL
  list(
    ok = nrow(stats) > 0L,
    message = if (nrow(stats)) NULL else "No numeric values are available.",
    stats = stats,
    notes = prepared$notes,
    values = prepared$values,
    columns = prepared$columns
  )
}

distribution_plot <- function(data, columns, kind = c("histogram", "density", "boxplot", "violin"), bins = 30, center = FALSE, scale = FALSE) {
  kind <- match.arg(kind)
  prepared <- distribution_stats(data, columns, center = center, scale = scale)
  if (!isTRUE(prepared$ok)) {
    return(prepared)
  }
  notes <- prepared$notes
  columns <- prepared$columns
  if (identical(kind, "density")) {
    varying <- columns[vapply(columns, function(col) {
      values <- prepared$values[[col]]
      length(unique(values[is.finite(values)])) >= 2L
    }, logical(1))]
    skipped <- setdiff(columns, varying)
    if (length(skipped)) {
      notes <- c(notes, paste0(paste(skipped, collapse = ", "), " has no variation, so no density was drawn."))
    }
    columns <- varying
    if (!length(columns)) {
      return(list(ok = FALSE, message = paste(notes, collapse = " "), stats = prepared$stats, notes = notes))
    }
  }

  pieces <- lapply(columns, function(col) {
    values <- prepared$values[[col]]
    values <- values[is.finite(values)]
    data.frame(Sensor = col, Value = values, stringsAsFactors = FALSE)
  })
  long <- do.call(rbind, pieces)
  long$Sensor <- factor(long$Sensor, levels = columns)
  shared <- isTRUE(center) || isTRUE(scale)
  y_label <- if (isTRUE(center) && isTRUE(scale)) {
    "Centered and scaled value"
  } else if (isTRUE(center)) {
    "Centered value"
  } else if (isTRUE(scale)) {
    "Scaled value"
  } else {
    "Value"
  }
  subtitle <- "Missing values are omitted and are not filled in."
  if (length(notes)) {
    subtitle <- paste(subtitle, paste(notes, collapse = " "))
  }

  plot <- ggplot2::ggplot(long, ggplot2::aes(.data$Value))
  plot <- switch(
    kind,
    histogram = plot +
      ggplot2::geom_histogram(bins = bins, fill = "#2c7fb8", colour = "white") +
      ggplot2::labs(title = "Histograms", y = "Count", x = y_label),
    density = plot +
      ggplot2::geom_density(fill = "#2c7fb8", alpha = 0.45) +
      ggplot2::labs(title = "Density plots", y = "Density", x = y_label),
    boxplot = ggplot2::ggplot(long, ggplot2::aes(.data$Sensor, .data$Value)) +
      ggplot2::geom_boxplot() +
      ggplot2::labs(title = "Boxplots", x = NULL, y = y_label),
    violin = ggplot2::ggplot(long, ggplot2::aes(.data$Sensor, .data$Value)) +
      ggplot2::geom_violin(fill = "#2c7fb8", alpha = 0.45) +
      ggplot2::geom_boxplot(width = 0.12, fill = "white", outlier.shape = NA) +
      ggplot2::labs(title = "Violin plots", x = NULL, y = y_label)
  )
  if (kind %in% c("histogram", "density")) {
    plot <- plot + ggplot2::facet_wrap(~Sensor, scales = if (shared) "fixed" else "free")
  } else if (!shared) {
    plot <- plot + ggplot2::facet_wrap(~Sensor, scales = "free_y", ncol = 4) +
      ggplot2::theme(axis.text.x = ggplot2::element_blank())
  } else {
    plot <- plot + ggplot2::coord_flip()
  }
  plot <- plot +
    ggplot2::labs(subtitle = subtitle) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 12)
  list(ok = TRUE, message = NULL, plot = plot, stats = prepared$stats, notes = notes)
}
