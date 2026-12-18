# Outlier fences use the same hinges as the boxplots.
# Rows are reported. They are not removed from the source data.

empty_outlier_detail <- function() {
  data.frame(
    ID = character(),
    Date = as.Date(character()),
    Prefix = character(),
    Sensor = character(),
    Value = numeric(),
    Lower_fence = numeric(),
    Upper_fence = numeric(),
    stringsAsFactors = FALSE
  )
}

empty_outlier_summary <- function() {
  data.frame(
    Sensor = character(),
    N = integer(),
    N_observed = integer(),
    N_missing = integer(),
    Lower_fence = numeric(),
    Upper_fence = numeric(),
    N_outliers = integer(),
    Percent_outliers = numeric(),
    stringsAsFactors = FALSE
  )
}

outlier_report <- function(data, columns, range = 1.5) {
  columns <- unique(columns)
  if (!length(columns)) {
    return(list(
      ok = FALSE,
      message = "Select at least one sensor.",
      summary = empty_outlier_summary(),
      detail = empty_outlier_detail()
    ))
  }

  prefixes <- id_prefix(data$ID)
  summaries <- list()
  details <- list()

  for (col in columns) {
    if (!col %in% names(data) || !is.numeric(data[[col]])) {
      next
    }
    x <- data[[col]]
    fences <- tukey_fences(x, range)
    n_missing <- sum(!is.finite(x))
    hit <- integer()
    if (is.finite(fences$lower) && is.finite(fences$upper)) {
      hit <- which(is.finite(x) & (x < fences$lower | x > fences$upper))
    }
    n_out <- length(hit)
    percent <- if (fences$n_observed > 0L) {
      100 * n_out / fences$n_observed
    } else {
      NA_real_
    }
    summaries[[col]] <- data.frame(
      Sensor = col,
      N = length(x),
      N_observed = fences$n_observed,
      N_missing = n_missing,
      Lower_fence = fences$lower,
      Upper_fence = fences$upper,
      N_outliers = n_out,
      Percent_outliers = percent,
      stringsAsFactors = FALSE
    )
    if (n_out > 0L) {
      details[[col]] <- data.frame(
        ID = as.character(data$ID[hit]),
        Date = data$Date[hit],
        Prefix = prefixes[hit],
        Sensor = col,
        Value = x[hit],
        Lower_fence = fences$lower,
        Upper_fence = fences$upper,
        stringsAsFactors = FALSE
      )
    }
  }

  summary <- if (length(summaries)) {
    do.call(rbind, summaries)
  } else {
    empty_outlier_summary()
  }
  detail <- if (length(details)) {
    do.call(rbind, details)
  } else {
    empty_outlier_detail()
  }
  rownames(summary) <- NULL
  rownames(detail) <- NULL
  if (nrow(detail)) {
    detail <- detail[order(detail$Sensor, -detail$Value), , drop = FALSE]
    rownames(detail) <- NULL
  }

  list(
    ok = nrow(summary) > 0L,
    message = if (nrow(summary)) NULL else "No numeric sensors were selected.",
    summary = summary,
    detail = detail,
    n_flagged = nrow(detail),
    note = paste0(
      "Fence multiplier ", range,
      ". Percentages use observed values. Flagged rows stay in the data.",
      if (nrow(summary) && any(summary$N_observed < 4L)) {
        " Columns with fewer than 4 observed values do not have a stable fence."
      } else {
        ""
      }
    )
  )
}
