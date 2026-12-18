# Pairwise correlations for sensor columns.
# Constant and all-missing columns are dropped before cor() is called.
# The matrix is drawn without an eigen decomposition.

prepare_correlation <- function(data, columns, method = c("pearson", "spearman")) {
  method <- match.arg(method)
  kept <- character()
  dropped <- character()

  for (col in unique(columns)) {
    if (!col %in% names(data)) {
      dropped <- c(dropped, paste0(col, " (not in the data)"))
      next
    }
    x <- data[[col]]
    if (!is.numeric(x)) {
      dropped <- c(dropped, paste0(col, " (not numeric)"))
      next
    }
    observed <- x[is.finite(x)]
    if (length(observed) < 2L) {
      dropped <- c(dropped, paste0(col, " (entirely missing or a single value)"))
      next
    }
    if (length(unique(observed)) < 2L) {
      dropped <- c(dropped, paste0(col, " (constant)"))
      next
    }
    kept <- c(kept, col)
  }

  if (length(kept) < 2L) {
    return(list(
      ok = FALSE,
      message = paste(c(
        "At least two varying numeric columns are required.",
        dropped
      ), collapse = " "),
      dropped = dropped,
      method = method
    ))
  }

  mat <- stats::cor(
    data[, kept, drop = FALSE],
    use = "pairwise.complete.obs",
    method = method
  )
  list(
    ok = TRUE,
    message = NULL,
    matrix = mat,
    method = method,
    dropped = dropped,
    finite = isTRUE(all(is.finite(mat)))
  )
}

correlation_plot <- function(data, columns, method = c("pearson", "spearman")) {
  prepared <- prepare_correlation(data, columns, method)
  if (!isTRUE(prepared$ok)) {
    return(prepared)
  }
  if (!isTRUE(prepared$finite)) {
    prepared$ok <- FALSE
    prepared$message <- "The correlation matrix contains non-finite values, so it was not drawn."
    return(prepared)
  }
  long <- as.data.frame(as.table(prepared$matrix), stringsAsFactors = FALSE)
  names(long) <- c("row_var", "col_var", "estimate")
  order_levels <- rownames(prepared$matrix)
  long$row_var <- factor(long$row_var, levels = order_levels)
  long$col_var <- factor(long$col_var, levels = order_levels)
  show_text <- nrow(prepared$matrix) <= 12L
  subtitle <- "Pairwise complete observations. Variables stay in the selected order."
  if (length(prepared$dropped)) {
    subtitle <- paste0(subtitle, " Excluded: ", paste(prepared$dropped, collapse = "; "), ".")
  }
  if (!show_text) {
    subtitle <- paste(subtitle, "Cell colour is the coefficient.")
  }
  prepared$plot <- ggplot2::ggplot(
    long,
    ggplot2::aes(.data$row_var, .data$col_var, fill = .data$estimate)
  ) +
    ggplot2::geom_tile(color = "white") +
    ggplot2::scale_y_discrete(limits = rev(order_levels)) +
    ggplot2::scale_fill_gradient2(
      low = "#b2182b",
      mid = "white",
      high = "#2166ac",
      midpoint = 0,
      limits = c(-1, 1),
      name = prepared$method
    ) +
    ggplot2::labs(
      title = paste0("Correlation (", prepared$method, ")"),
      subtitle = subtitle,
      x = NULL,
      y = NULL
    ) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 11) +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 90, hjust = 1, vjust = 0.5))
  if (show_text) {
    prepared$plot <- prepared$plot +
      ggplot2::geom_text(ggplot2::aes(label = sprintf("%.2f", .data$estimate)), size = 3)
  }
  prepared
}
