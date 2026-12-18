# Mosaic preparation. High-cardinality identifiers are rejected.
# Missing categorical values become an explicit Missing level so they stay
# visible. Sensor measurements are not imputed.

MOSAIC_MAX_LEVELS <- 12L

prepare_mosaic <- function(data, columns) {
  columns <- unique(columns)
  if (length(columns) < 2L) {
    return(list(ok = FALSE, message = "Select at least 2 categorical variables."))
  }
  if (length(columns) > 3L) {
    return(list(ok = FALSE, message = "Select at most 3 categorical variables."))
  }
  if ("ID" %in% columns) {
    return(list(ok = FALSE, message = "ID is an identifier and is excluded from the mosaic plot."))
  }

  display <- data
  missing_counts <- integer()
  for (col in columns) {
    if (!col %in% names(data)) {
      return(list(ok = FALSE, message = paste0(col, " is not a column in the data.")))
    }
    x <- data[[col]]
    if (is.numeric(x) || inherits(x, "Date")) {
      return(list(ok = FALSE, message = paste0(col, " is not categorical.")))
    }
    original_levels <- if (is.factor(x)) levels(x) else unique(as.character(x[!is.na(x)]))
    if (length(original_levels) > MOSAIC_MAX_LEVELS) {
      return(list(
        ok = FALSE,
        message = paste0(
          col, " has ", length(original_levels),
          " levels. Mosaic plots are limited to ", MOSAIC_MAX_LEVELS, " levels."
        )
      ))
    }
    missing_counts[col] <- sum(is.na(x))
    labels <- as.character(x)
    labels[is.na(x)] <- "Missing"
    levels <- original_levels
    if (any(labels == "Missing")) {
      levels <- c(levels, "Missing")
    }
    display[[col]] <- factor(labels, levels = levels)
  }

  incomplete <- !stats::complete.cases(data[, columns, drop = FALSE])
  list(
    ok = TRUE,
    message = NULL,
    data = display,
    n_drawn = nrow(display),
    n_rows_with_missing = sum(incomplete),
    missing_counts = missing_counts,
    columns = columns,
    note = paste0(
      "Observations drawn: ", nrow(display),
      ". Rows with a missing value in the selected variables: ", sum(incomplete),
      ". Missing values are shown as their own level and are not dropped."
    )
  )
}

mosaic_plot <- function(data, columns) {
  prepared <- prepare_mosaic(data, columns)
  if (!isTRUE(prepared$ok)) {
    return(prepared)
  }
  formula <- stats::as.formula(
    paste("~", paste(prepared$columns, collapse = " + "))
  )
  prepared$formula <- formula
  prepared$plot <- function() {
    vcd::mosaic(
      formula,
      data = prepared$data,
      main = paste("Mosaic plot:", paste(prepared$columns, collapse = " vs ")),
      sub = prepared$note
    )
  }
  prepared
}
