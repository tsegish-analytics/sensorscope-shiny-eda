# Shared row filters. The returned frame is a subset.
# The data frame passed in is not modified.
# A missing date is kept when the selected range is the full observed range.

active_data <- function(source) {
  if (shiny::is.reactive(source)) {
    source()
  } else {
    source
  }
}

apply_shared_filters <- function(
  data,
  start = NULL,
  end = NULL,
  prefixes = c("D", "G"),
  categories = list(),
  keep_missing_categories = TRUE
) {
  n_full <- nrow(data)
  keep <- rep(TRUE, n_full)
  undated_excluded <- 0L
  date_note <- NULL

  if ("Date" %in% names(data) && !is.null(start) && !is.null(end)) {
    start <- as.Date(start)
    end <- as.Date(end)
    if (length(start) != 1L || length(end) != 1L || is.na(start) || is.na(end)) {
      date_note <- "Enter a valid start and end date. Until both are valid, the date filter stays open."
    } else {
      if (start > end) {
        hold <- start
        start <- end
        end <- hold
        date_note <- "The dates were ordered so the earlier date is the start."
      }
      dates <- data$Date
      observed <- dates[!is.na(dates)]
      if (length(observed)) {
        narrowed <- start > min(observed) || end < max(observed)
        in_range <- !is.na(dates) & dates >= start & dates <= end
        if (narrowed) {
          undated_excluded <- sum(is.na(dates) & keep)
          keep <- keep & in_range
        } else {
          keep <- keep & (is.na(dates) | in_range)
        }
      }
    }
  }

  if ("ID" %in% names(data) && !is.null(prefixes)) {
    keep <- keep & id_prefix(data$ID) %in% prefixes
  }

  if (length(categories)) {
    for (name in names(categories)) {
      selected <- categories[[name]]
      if (!length(selected) || !name %in% names(data)) {
        next
      }
      values <- as.character(data[[name]])
      matched <- values %in% selected
      if (isTRUE(keep_missing_categories)) {
        matched <- matched | is.na(data[[name]])
      }
      keep <- keep & matched
    }
  }

  list(
    data = data[keep, , drop = FALSE],
    n_full = n_full,
    n = sum(keep),
    n_undated_excluded = undated_excluded,
    date_note = date_note
  )
}
