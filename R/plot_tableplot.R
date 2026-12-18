# Binned column view. Rows are sorted, then split into contiguous bins.
# Numeric and Date summaries use observed values only. Categorical panels
# keep a Missing level. The source data is not modified or imputed.

order_for_bins <- function(data, sort_by, descending = FALSE) {
  if (!sort_by %in% names(data)) {
    stop("Sort variable is not in the data.", call. = FALSE)
  }
  key <- data[[sort_by]]
  data[order(key, decreasing = isTRUE(descending), na.last = TRUE), , drop = FALSE]
}

assign_bins <- function(sorted, n_bins) {
  n <- nrow(sorted)
  n_bins <- min(as.integer(n_bins), n)
  edges <- floor(seq(0, n, length.out = n_bins + 1L))
  bin <- integer(n)
  for (i in seq_len(n_bins)) {
    idx <- seq.int(edges[i] + 1L, edges[i + 1L])
    if (length(idx)) {
      bin[idx] <- i
    }
  }
  sorted$.bin <- bin
  sorted
}

binned_table <- function(data, columns, sort_by, descending = FALSE, n_bins = 20L) {
  columns <- unique(columns)
  if (length(columns) < 2L) {
    return(list(ok = FALSE, message = "Select at least two variables."))
  }
  if (length(columns) > 8L) {
    return(list(ok = FALSE, message = "Select at most eight variables."))
  }
  if (!sort_by %in% names(data)) {
    return(list(ok = FALSE, message = "Choose a variable to sort by."))
  }
  if ("ID" %in% columns || identical(sort_by, "ID")) {
    return(list(ok = FALSE, message = "ID is an identifier and is not plotted in the binned view."))
  }

  sorted <- assign_bins(order_for_bins(data, sort_by, descending), n_bins)
  bins <- sort(unique(sorted$.bin))
  summaries <- lapply(columns, function(col) {
    x <- sorted[[col]]
    pieces <- lapply(bins, function(bin_id) {
      xb <- x[sorted$.bin == bin_id]
      observed <- if (is.numeric(xb) || inherits(xb, "Date")) {
        is.finite(xb)
      } else {
        !is.na(xb)
      }
      n_miss <- sum(!observed)
      if (is.numeric(xb) || inherits(xb, "Date")) {
        data.frame(
          bin = bin_id,
          variable = col,
          kind = if (inherits(xb, "Date")) "date" else "numeric",
          level = NA_character_,
          value = if (any(observed)) mean(as.numeric(xb[observed])) else NA_real_,
          n_observed = sum(observed),
          n_missing = n_miss,
          stringsAsFactors = FALSE
        )
      } else {
        labels <- as.character(xb)
        labels[is.na(xb)] <- "Missing"
        level_order <- if (is.factor(xb)) levels(xb) else unique(labels[labels != "Missing"])
        if (any(labels == "Missing")) {
          level_order <- c(level_order, "Missing")
        }
        counts <- as.data.frame(
          table(factor(labels, levels = level_order)),
          stringsAsFactors = FALSE
        )
        names(counts) <- c("level", "n")
        counts <- counts[counts$n > 0, , drop = FALSE]
        data.frame(
          bin = bin_id,
          variable = col,
          kind = "categorical",
          level = counts$level,
          value = counts$n / length(xb),
          n_observed = sum(!is.na(xb)),
          n_missing = n_miss,
          stringsAsFactors = FALSE
        )
      }
    })
    do.call(rbind, pieces)
  })
  summary <- do.call(rbind, summaries)
  rownames(summary) <- NULL

  direction <- if (isTRUE(descending)) "descending" else "ascending"
  list(
    ok = TRUE,
    message = NULL,
    sorted = sorted,
    summary = summary,
    n_bins = length(bins),
    title = paste0(
      "Binned columns sorted by ", sort_by, " (", direction, "), ",
      length(bins), " bins"
    ),
    subtitle = "Means use observed values only. Categorical bars include a Missing level."
  )
}

binned_table_plot <- function(data, columns, sort_by, descending = FALSE, n_bins = 20L) {
  prepared <- binned_table(data, columns, sort_by, descending, n_bins)
  if (!isTRUE(prepared$ok)) {
    return(prepared)
  }
  summary <- prepared$summary
  bin_levels <- sort(unique(summary$bin))
  panel_of <- function(var) {
    rows <- summary[summary$variable == var, , drop = FALSE]
    bin_miss <- tapply(rows$n_missing, rows$bin, function(z) z[1])
    paste0(var, " (", sum(bin_miss), " missing)")
  }
  panels <- vapply(unique(summary$variable), panel_of, character(1))
  summary$panel <- factor(
    unname(panels[summary$variable]),
    levels = unname(panels[columns])
  )
  summary$bin <- factor(summary$bin, levels = bin_levels)

  numeric_part <- summary[summary$kind == "numeric", , drop = FALSE]
  date_part <- summary[summary$kind == "date", , drop = FALSE]
  category_part <- summary[summary$kind == "categorical", , drop = FALSE]
  plots <- list()

  if (nrow(numeric_part)) {
    plots[[length(plots) + 1L]] <- ggplot2::ggplot(
      numeric_part,
      ggplot2::aes(.data$bin, .data$value)
    ) +
      ggplot2::geom_col(width = 0.9, fill = "#2c7fb8", na.rm = TRUE) +
      ggplot2::facet_wrap(~panel, scales = "free_y", nrow = 1) +
      ggplot2::scale_x_discrete(drop = FALSE) +
      ggplot2::labs(x = "Bin after sorting", y = "Mean of observed values") +
      (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 11)
  }
  if (nrow(date_part)) {
    date_part$date_value <- as.Date(round(date_part$value), origin = "1970-01-01")
    plots[[length(plots) + 1L]] <- ggplot2::ggplot(
      date_part,
      ggplot2::aes(.data$bin, .data$date_value, group = 1)
    ) +
      ggplot2::geom_line(na.rm = TRUE, color = "#2c7fb8") +
      ggplot2::geom_point(na.rm = TRUE, color = "#2c7fb8") +
      ggplot2::facet_wrap(~panel, nrow = 1) +
      ggplot2::scale_x_discrete(drop = FALSE) +
      ggplot2::labs(x = "Bin after sorting", y = "Mean date") +
      (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 11)
  }
  if (nrow(category_part)) {
    plots[[length(plots) + 1L]] <- ggplot2::ggplot(
      category_part,
      ggplot2::aes(.data$bin, .data$value, fill = .data$level)
    ) +
      ggplot2::geom_col(width = 0.9, position = "stack") +
      ggplot2::facet_wrap(~panel, nrow = 1) +
      ggplot2::scale_x_discrete(drop = FALSE) +
      ggplot2::scale_fill_discrete(name = NULL) +
      ggplot2::labs(x = "Bin after sorting", y = "Share of bin") +
      (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 11)
  }

  prepared$plot <- if (length(plots) == 1L) {
    plots[[1]] + ggplot2::labs(title = prepared$title, subtitle = prepared$subtitle)
  } else {
    patchwork::wrap_plots(plots, ncol = 1) +
      patchwork::plot_annotation(title = prepared$title, subtitle = prepared$subtitle)
  }
  prepared
}
