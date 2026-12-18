# Missingness summaries. Nothing is imputed and no row is dropped.

missing_by_sensor <- function(data, columns) {
  columns <- unique(columns)
  if (!length(columns)) {
    return(data.frame(
      Sensor = character(),
      N = integer(),
      N_missing = integer(),
      N_available = integer(),
      Percent_missing = numeric()
    ))
  }
  n <- nrow(data)
  pieces <- lapply(columns, function(col) {
    x <- data[[col]]
    n_missing <- sum(if (is.numeric(x)) !is.finite(x) else is.na(x))
    data.frame(
      Sensor = col,
      N = n,
      N_missing = n_missing,
      N_available = n - n_missing,
      Percent_missing = if (n > 0L) 100 * n_missing / n else NA_real_,
      stringsAsFactors = FALSE
    )
  })
  out <- if (length(pieces)) do.call(rbind, pieces) else data.frame()
  rownames(out) <- NULL
  out[order(-out$Percent_missing, out$Sensor), , drop = FALSE]
}

missing_by_year <- function(data, columns) {
  if (!length(columns)) {
    return(data.frame(Year = integer(), Sensor = character(), N = integer(), N_missing = integer(), Percent_missing = numeric()))
  }
  year <- as.integer(format(data$Date, "%Y"))
  pieces <- lapply(columns, function(col) {
    x <- data[[col]]
    missing <- if (is.numeric(x)) !is.finite(x) else is.na(x)
    years <- sort(unique(year))
    data.frame(
      Year = years,
      Sensor = col,
      N = as.integer(tapply(rep(1L, length(year)), year, sum)[as.character(years)]),
      N_missing = as.integer(tapply(missing, year, sum)[as.character(years)]),
      stringsAsFactors = FALSE
    )
  })
  out <- do.call(rbind, pieces)
  rownames(out) <- NULL
  out$Percent_missing <- ifelse(out$N > 0L, 100 * out$N_missing / out$N, NA_real_)
  out
}

missing_by_group <- function(data, columns) {
  if (!length(columns)) {
    return(data.frame(
      Sensor = character(),
      Prefix = character(),
      N = integer(),
      N_missing = integer(),
      N_available = integer(),
      Percent_missing = numeric()
    ))
  }
  prefixes <- id_prefix(data$ID)
  groups <- sort(unique(prefixes))
  pieces <- list()
  for (col in columns) {
    x <- data[[col]]
    missing <- if (is.numeric(x)) !is.finite(x) else is.na(x)
    for (group in groups) {
      in_group <- prefixes == group
      n <- sum(in_group)
      n_missing <- sum(missing[in_group])
      pieces[[paste(col, group)]] <- data.frame(
        Sensor = col,
        Prefix = group,
        N = n,
        N_missing = n_missing,
        N_available = n - n_missing,
        Percent_missing = if (n > 0L) 100 * n_missing / n else NA_real_,
        stringsAsFactors = FALSE
      )
    }
  }
  out <- do.call(rbind, pieces)
  rownames(out) <- NULL
  out
}

missing_patterns <- function(data, columns) {
  if (!length(columns) || !nrow(data)) {
    return(data.frame(Pattern = character(), N_sensors_missing = integer(), N = integer(), Percent = numeric()))
  }
  flags <- vapply(columns, function(col) {
    x <- data[[col]]
    if (is.numeric(x)) !is.finite(x) else is.na(x)
  }, logical(nrow(data)))
  if (length(columns) == 1L) {
    flags <- matrix(flags, ncol = 1L)
  }
  n_missing <- rowSums(flags)
  labels <- apply(flags, 1, function(row) {
    if (!any(row)) {
      return("(complete)")
    }
    paste(columns[row], collapse = ", ")
  })
  counts <- table(labels)
  out <- data.frame(
    Pattern = names(counts),
    N = as.integer(counts),
    stringsAsFactors = FALSE
  )
  n_sensors <- vapply(out$Pattern, function(pattern) {
    if (identical(pattern, "(complete)")) {
      return(0L)
    }
    length(strsplit(pattern, ", ", fixed = TRUE)[[1]])
  }, integer(1))
  out$N_sensors_missing <- n_sensors
  out$Percent <- 100 * out$N / nrow(data)
  out <- out[order(-out$N, out$Pattern), c("Pattern", "N_sensors_missing", "N", "Percent")]
  rownames(out) <- NULL
  out
}

high_missing_sensors <- function(sensor_summary, threshold = 10) {
  sensor_summary[sensor_summary$Percent_missing >= threshold, , drop = FALSE]
}

missing_year_plot <- function(data, columns) {
  summary <- missing_by_year(data, columns)
  summary$Year <- factor(summary$Year)
  summary$Sensor <- factor(summary$Sensor, levels = columns)
  ggplot2::ggplot(summary, ggplot2::aes(.data$Sensor, .data$Year, fill = .data$Percent_missing)) +
    ggplot2::geom_tile(colour = "white") +
    ggplot2::scale_fill_gradient(low = "#f7fbff", high = "#08306b", name = "% missing") +
    ggplot2::labs(
      title = "Missing measurements by year",
      subtitle = "Each cell is the percentage of that year's rows with no measurement. Nothing is imputed.",
      x = NULL,
      y = NULL
    ) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 11) +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 90, hjust = 1, vjust = 0.5))
}

missing_sensor_plot <- function(sensor_summary) {
  sensor_summary$Sensor <- factor(
    sensor_summary$Sensor,
    levels = unique(sensor_summary$Sensor)
  )
  ggplot2::ggplot(sensor_summary, ggplot2::aes(.data$Sensor, .data$Percent_missing)) +
    ggplot2::geom_col(fill = "#2c7fb8") +
    ggplot2::labs(
      title = "Missing measurements by sensor",
      subtitle = paste0("Percent of ", sensor_summary$N[1], " rows. Available counts are in the table."),
      x = NULL,
      y = "Percent missing"
    ) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 11) +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 90, hjust = 1, vjust = 0.5))
}
