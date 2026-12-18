# Pairwise sensor relationships.
# A coefficient describes co-variation. It does not show that one column causes another.

rows_for_scope <- function(data, scope = c("all", "D", "G")) {
  scope <- match.arg(scope)
  if (identical(scope, "all")) {
    return(data)
  }
  data[id_prefix(data$ID) == scope, , drop = FALSE]
}

correlation_ranking <- function(data, columns, method = c("pearson", "spearman"), scope = c("all", "D", "G")) {
  method <- match.arg(method)
  scope <- match.arg(scope)
  columns <- unique(columns)
  if (length(columns) < 2L) {
    return(list(
      ok = FALSE,
      message = "Select at least two sensors.",
      ranking = data.frame(),
      dropped = character(),
      method = method,
      scope = scope
    ))
  }
  scoped <- rows_for_scope(data, scope)
  prepared <- prepare_correlation(scoped, columns, method)
  if (!isTRUE(prepared$ok) || !isTRUE(prepared$finite)) {
    return(list(
      ok = FALSE,
      message = if (!is.null(prepared$message)) prepared$message else "The correlation matrix is not finite.",
      ranking = data.frame(),
      dropped = prepared$dropped,
      method = method,
      scope = scope
    ))
  }
  mat <- prepared$matrix
  kept <- colnames(mat)
  pieces <- list()
  for (i in seq_along(kept)) {
    for (j in seq_along(kept)) {
      if (j <= i) {
        next
      }
      pair <- scoped[, c(kept[i], kept[j]), drop = FALSE]
      n <- sum(stats::complete.cases(pair))
      pieces[[paste(i, j)]] <- data.frame(
        Sensor_a = kept[i],
        Sensor_b = kept[j],
        Method = method,
        Scope = scope,
        Estimate = mat[i, j],
        N = n,
        stringsAsFactors = FALSE
      )
    }
  }
  ranking <- do.call(rbind, pieces)
  rownames(ranking) <- NULL
  ranking <- ranking[order(-ranking$Estimate, ranking$Sensor_a, ranking$Sensor_b), , drop = FALSE]
  rownames(ranking) <- NULL
  list(
    ok = TRUE,
    message = NULL,
    ranking = ranking,
    dropped = prepared$dropped,
    method = method,
    scope = scope
  )
}

strongest_relationships <- function(ranking, n = 10, direction = c("positive", "negative")) {
  direction <- match.arg(direction)
  if (!nrow(ranking)) {
    return(ranking)
  }
  if (identical(direction, "positive")) {
    kept <- ranking[ranking$Estimate > 0, , drop = FALSE]
    head(kept, n)
  } else {
    kept <- ranking[ranking$Estimate < 0, , drop = FALSE]
    kept <- kept[order(kept$Estimate, kept$Sensor_a), , drop = FALSE]
    head(kept, n)
  }
}

method_comparison <- function(data, columns, scope = c("all", "D", "G")) {
  scope <- match.arg(scope)
  pearson <- correlation_ranking(data, columns, "pearson", scope)
  spearman <- correlation_ranking(data, columns, "spearman", scope)
  if (!isTRUE(pearson$ok) || !isTRUE(spearman$ok)) {
    return(list(
      ok = FALSE,
      message = paste(c(pearson$message, spearman$message), collapse = " "),
      comparison = data.frame()
    ))
  }
  spearman$ranking$Spearman <- spearman$ranking$Estimate
  merged <- merge(
    pearson$ranking[, c("Sensor_a", "Sensor_b", "Estimate", "N")],
    spearman$ranking[, c("Sensor_a", "Sensor_b", "Spearman")],
    by = c("Sensor_a", "Sensor_b")
  )
  names(merged)[names(merged) == "Estimate"] <- "Pearson"
  merged$Scope <- scope
  merged <- merged[order(-abs(merged$Pearson), merged$Sensor_a), , drop = FALSE]
  rownames(merged) <- NULL
  list(ok = TRUE, message = NULL, comparison = merged, dropped = unique(c(pearson$dropped, spearman$dropped)))
}

relationship_scatter <- function(data, x, y, scope = c("all", "D", "G")) {
  scope <- match.arg(scope)
  if (identical(x, y)) {
    return(list(ok = FALSE, message = "Choose two different sensors."))
  }
  scoped <- rows_for_scope(data, scope)
  if (!x %in% names(scoped) || !y %in% names(scoped)) {
    return(list(ok = FALSE, message = "Both sensors need to be columns in the data."))
  }
  plot_data <- data.frame(
    x = scoped[[x]],
    y = scoped[[y]],
    Prefix = id_prefix(scoped$ID),
    stringsAsFactors = FALSE
  )
  observed <- is.finite(plot_data$x) & is.finite(plot_data$y)
  plot_data <- plot_data[observed, , drop = FALSE]
  if (nrow(plot_data) < 2L) {
    return(list(ok = FALSE, message = "This pair has fewer than two complete observations."))
  }
  pearson <- stats::cor(plot_data$x, plot_data$y, method = "pearson")
  spearman <- stats::cor(plot_data$x, plot_data$y, method = "spearman")
  plot <- ggplot2::ggplot(plot_data, ggplot2::aes(.data$x, .data$y, colour = .data$Prefix)) +
    ggplot2::geom_point(alpha = 0.75) +
    ggplot2::scale_colour_manual(values = c(D = "#d95f02", G = "#1b9e77"), name = "ID prefix") +
    ggplot2::labs(
      title = paste(x, "and", y),
      subtitle = paste0(
        "Pearson ", sprintf("%.3f", pearson),
        ", Spearman ", sprintf("%.3f", spearman),
        ", n = ", nrow(plot_data),
        ". Correlation is not causation."
      ),
      x = x,
      y = y
    ) +
    (if (exists("theme_sensorscope", mode = "function")) theme_sensorscope else ggplot2::theme_minimal)(base_size = 12)
  list(
    ok = TRUE,
    message = NULL,
    plot = plot,
    pearson = pearson,
    spearman = spearman,
    n = nrow(plot_data)
  )
}
