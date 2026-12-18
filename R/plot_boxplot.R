# Boxplots of sensor columns. Outliers are identified and kept.
# outlier_summary() does not delete rows. The Outliers tab lists them.

# Hinges match graphics::boxplot.stats, which geom_boxplot uses.
tukey_fences <- function(x, range = 1.5) {
  observed <- if (is.numeric(x)) is.finite(x) else rep(FALSE, length(x))
  n_observed <- sum(observed)
  if (n_observed < 2L) {
    return(list(
      n_observed = n_observed,
      lower = NA_real_,
      upper = NA_real_,
      iqr = NA_real_
    ))
  }
  hinges <- stats::fivenum(x[observed])
  iqr <- hinges[[4]] - hinges[[2]]
  list(
    n_observed = n_observed,
    lower = hinges[[2]] - range * iqr,
    upper = hinges[[4]] + range * iqr,
    iqr = iqr
  )
}

outlier_summary <- function(data, columns, range = 1.5) {
  pieces <- lapply(columns, function(col) {
    x <- data[[col]]
    if (!is.numeric(x)) {
      return(NULL)
    }
    fences <- tukey_fences(x, range)
    if (!is.finite(fences$lower) || !is.finite(fences$upper)) {
      return(NULL)
    }
    observed <- is.finite(x)
    lower <- fences$lower
    upper <- fences$upper
    hit <- which(observed & (x < lower | x > upper))
    if (!length(hit)) {
      return(NULL)
    }
    data.frame(
      row = hit,
      column = col,
      value = x[hit],
      lower_fence = lower,
      upper_fence = upper,
      stringsAsFactors = FALSE
    )
  })
  pieces <- pieces[!vapply(pieces, is.null, logical(1))]
  if (!length(pieces)) {
    return(data.frame(
      row = integer(),
      column = character(),
      value = numeric(),
      lower_fence = numeric(),
      upper_fence = numeric()
    ))
  }
  out <- do.call(rbind, pieces)
  rownames(out) <- NULL
  out
}

boxplot_plot <- function(data, columns, center = FALSE, scale = FALSE, range = 1.5) {
  prepared <- transform_numeric(data, columns, center = center, scale = scale)
  if (!length(prepared$columns)) {
    return(list(
      ok = FALSE,
      message = paste(c("No numeric values are available for the boxplot.", prepared$notes), collapse = " "),
      outliers = outlier_summary(data, columns, range)
    ))
  }
  long <- lapply(prepared$columns, function(col) {
    y <- prepared$values[[col]]
    y <- y[is.finite(y)]
    data.frame(variable = col, value = y, stringsAsFactors = FALSE)
  })
  long <- do.call(rbind, long)
  long$variable <- factor(long$variable, levels = prepared$columns)
  outliers <- outlier_summary(data, columns, range)
  shared <- isTRUE(center) || isTRUE(scale)
  subtitle <- paste0(
    "Fence ", range, " IQR. Missing values omitted. Outliers kept."
  )
  subtitle <- if (shared) {
    paste("Shared axis.", subtitle)
  } else {
    paste("Own scale per sensor.", subtitle)
  }
  if (length(prepared$notes)) {
    subtitle <- paste(subtitle, paste(prepared$notes, collapse = " "))
  }
  plot <- ggplot2::ggplot(long, ggplot2::aes(.data$variable, .data$value)) +
    ggplot2::geom_boxplot(coef = range, outlier.alpha = 0.45) +
    ggplot2::labs(
      title = "Sensor boxplots",
      subtitle = subtitle,
      x = NULL,
      y = if (shared) "Transformed value" else "Value"
    ) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 12)
  if (shared) {
    plot <- plot +
      ggplot2::coord_flip() +
      ggplot2::scale_x_discrete(limits = rev(prepared$columns))
  } else {
    plot <- plot +
      ggplot2::facet_wrap(~variable, scales = "free_y", ncol = 5) +
      ggplot2::theme(
        axis.text.x = ggplot2::element_blank(),
        axis.ticks.x = ggplot2::element_blank()
      )
  }
  list(
    ok = TRUE,
    message = NULL,
    plot = plot,
    notes = prepared$notes,
    outliers = outliers,
    n_outliers = nrow(outliers)
  )
}
