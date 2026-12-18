# Descriptive comparison of ID prefixes.
# The prefix names the row group. It does not classify a measurement as faulty.

group_sensor_stats <- function(data, columns) {
  columns <- unique(columns)
  if (!length(columns)) {
    return(list(
      ok = FALSE,
      message = "Select at least one sensor.",
      stats = data.frame()
    ))
  }
  prefixes <- id_prefix(data$ID)
  groups <- sort(unique(prefixes))
  pieces <- list()
  for (col in columns) {
    if (!col %in% names(data) || !is.numeric(data[[col]])) {
      next
    }
    x <- data[[col]]
    for (group in groups) {
      in_group <- prefixes == group
      values <- x[in_group]
      observed <- values[is.finite(values)]
      n <- sum(in_group)
      n_missing <- sum(!is.finite(values))
      pieces[[paste(col, group)]] <- data.frame(
        Sensor = col,
        Prefix = group,
        N = n,
        N_missing = n_missing,
        Percent_missing = if (n > 0L) 100 * n_missing / n else NA_real_,
        Mean = if (length(observed)) mean(observed) else NA_real_,
        Median = if (length(observed)) stats::median(observed) else NA_real_,
        SD = if (length(observed) >= 2L) stats::sd(observed) else NA_real_,
        IQR = if (length(observed) >= 2L) stats::IQR(observed) else NA_real_,
        stringsAsFactors = FALSE
      )
    }
  }
  stats <- if (length(pieces)) do.call(rbind, pieces) else data.frame()
  rownames(stats) <- NULL
  list(ok = nrow(stats) > 0L, message = if (nrow(stats)) NULL else "No numeric sensors were selected.", stats = stats)
}

group_long <- function(data, columns) {
  prefixes <- id_prefix(data$ID)
  pieces <- lapply(columns, function(col) {
    if (!col %in% names(data) || !is.numeric(data[[col]])) {
      return(NULL)
    }
    observed <- is.finite(data[[col]])
    if (!any(observed)) {
      return(NULL)
    }
    data.frame(
      Sensor = col,
      Prefix = prefixes[observed],
      Value = data[[col]][observed],
      stringsAsFactors = FALSE
    )
  })
  pieces <- pieces[!vapply(pieces, is.null, logical(1))]
  if (!length(pieces)) {
    return(data.frame(Sensor = character(), Prefix = character(), Value = numeric()))
  }
  out <- do.call(rbind, pieces)
  rownames(out) <- NULL
  out
}

group_comparison_plot <- function(data, columns) {
  long <- group_long(data, columns)
  if (!nrow(long)) {
    return(list(ok = FALSE, message = "No observed sensor values are available for these groups.", plot = NULL))
  }
  long$Sensor <- factor(long$Sensor, levels = intersect(columns, unique(long$Sensor)))
  base <- ggplot2::ggplot(long, ggplot2::aes(.data$Prefix, .data$Value, fill = .data$Prefix)) +
    ggplot2::scale_fill_manual(values = c(D = "#d95f02", G = "#1b9e77"), name = "ID prefix") +
    ggplot2::facet_wrap(~Sensor, scales = "free_y", ncol = 4) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 12) +
    ggplot2::theme(legend.position = "bottom")
  boxes <- base +
    ggplot2::geom_boxplot(outlier.alpha = 0.45) +
    ggplot2::labs(
      title = "ID prefix comparison: boxplots",
      subtitle = "Each panel keeps that sensor's own scale. Missing values are omitted and are not filled in.",
      x = "ID prefix",
      y = "Value"
    )
  violins <- base +
    ggplot2::geom_violin(colour = NA, alpha = 0.85) +
    ggplot2::geom_boxplot(width = 0.12, fill = "white", outlier.shape = NA) +
    ggplot2::labs(
      title = "ID prefix comparison: violin plots",
      subtitle = "The prefix is a row label. It is not a classification of the measurement.",
      x = "ID prefix",
      y = "Value"
    )
  list(
    ok = TRUE,
    message = NULL,
    plot = patchwork::wrap_plots(boxes, violins, ncol = 1),
    data = long
  )
}
