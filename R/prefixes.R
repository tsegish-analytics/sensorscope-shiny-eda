# ID prefix is the leading letters of ID. It is a label for a row group.
# It is not a judgement about the measurements.

id_prefix <- function(id) {
  sub("[0-9]+$", "", as.character(id))
}

prefix_counts <- function(data) {
  prefixes <- id_prefix(data$ID)
  counts <- table(prefixes, useNA = "ifany")
  out <- data.frame(
    Prefix = names(counts),
    N = as.integer(counts),
    stringsAsFactors = FALSE
  )
  out[order(out$Prefix), , drop = FALSE]
}
