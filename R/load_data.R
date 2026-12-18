# Load Ass1Data.csv from the app directory.
# Missing values are left as NA. Nothing is imputed or dropped.

find_app_root <- function(start = getwd()) {
  dir <- normalizePath(start, winslash = "/", mustWork = TRUE)
  repeat {
    if (file.exists(file.path(dir, "app.R")) &&
        file.exists(file.path(dir, "DESCRIPTION"))) {
      return(dir)
    }
    parent <- dirname(dir)
    if (identical(parent, dir)) {
      stop(
        "SensorScope app root was not found. Run the app from the project directory.",
        call. = FALSE
      )
    }
    dir <- parent
  }
}

load_sensorscope_data <- function(path = NULL) {
  if (is.null(path)) {
    path <- file.path(find_app_root(), "data", "Ass1Data.csv")
  }
  if (!file.exists(path)) {
    stop(
      "Data file not found at ", path, ". ",
      "Copy Ass1Data.csv into the data/ directory. The CSV is kept locally and is not committed.",
      call. = FALSE
    )
  }

  # Same read as source_backup/global.R, with a path that does not depend on
  # the working directory.
  dat <- utils::read.csv(
    path,
    header = TRUE,
    stringsAsFactors = TRUE
  )
  dat$Date <- as.Date(dat$Date)
  dat
}
