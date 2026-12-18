# Column-wise centering and scaling that leaves the source data unchanged.
# Scaling divides by the standard deviation of observed values.
# A constant column is not divided. An all-missing column is omitted.
# Nothing is imputed.

transform_numeric <- function(data, columns, center = FALSE, scale = FALSE) {
  transformed <- vector("list", length(columns))
  names(transformed) <- columns
  kept <- character()
  notes <- character()

  for (col in columns) {
    x <- data[[col]]
    if (!is.numeric(x)) {
      notes <- c(notes, paste0(col, " is not numeric and was skipped."))
      next
    }
    observed <- is.finite(x)
    if (!any(observed)) {
      notes <- c(notes, paste0(col, " is entirely missing and was skipped."))
      next
    }
    y <- x
    if (isTRUE(center)) {
      y[observed] <- y[observed] - mean(y[observed])
    }
    if (isTRUE(scale)) {
      spread <- stats::sd(y[observed])
      if (!is.finite(spread) || spread == 0) {
        notes <- c(notes, paste0(col, " has no variance and was not scaled."))
      } else {
        y[observed] <- y[observed] / spread
      }
    }
    transformed[[col]] <- y
    kept <- c(kept, col)
  }

  values <- if (length(kept)) {
    as.data.frame(transformed[kept], optional = TRUE, check.names = FALSE)
  } else {
    data.frame()
  }

  list(values = values, columns = kept, notes = notes)
}
