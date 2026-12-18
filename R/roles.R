# Column roles used by the plot controls.
# Y is numeric_other. No meaning is assigned to it, and it is not a sensor.

column_roles <- function(data) {
  storage <- vapply(data, function(x) class(x)[1], character(1))
  info <- dplyr::tibble(
    name = names(data),
    storage = storage
  )
  dplyr::mutate(
    info,
    role = dplyr::case_when(
      name == "ID" ~ "id",
      name == "Date" ~ "time",
      name == "Y" ~ "numeric_other",
      grepl("^sensor[0-9]+$", name) ~ "sensor",
      storage == "factor" ~ "categorical",
      TRUE ~ "other"
    )
  )
}

role_names <- function(data, role) {
  roles <- column_roles(data)
  roles$name[roles$role == role]
}
