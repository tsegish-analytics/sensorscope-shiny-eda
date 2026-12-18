# Load the assignment file, or the synthetic demo file when demo mode is set.
# Missing values are left as NA. Nothing is imputed or dropped.
# A missing file stops the app. One mode never substitutes the other file.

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

sensorscope_data_mode <- function() {
  mode <- tolower(trimws(Sys.getenv("SENSORSCOPE_DATA_MODE", unset = "")))
  if (!nzchar(mode) || identical(mode, "assignment")) {
    return("assignment")
  }
  if (identical(mode, "demo")) {
    return("demo")
  }
  stop(
    "SENSORSCOPE_DATA_MODE must be unset, \"assignment\", or \"demo\".",
    call. = FALSE
  )
}

sensorscope_data_path <- function(mode = sensorscope_data_mode()) {
  root <- find_app_root()
  if (identical(mode, "demo")) {
    file.path(root, "data", "demo", "Ass1Data_demo.csv")
  } else {
    file.path(root, "data", "Ass1Data.csv")
  }
}

load_sensorscope_data <- function(path = NULL) {
  if (is.null(path)) {
    path <- sensorscope_data_path()
  }
  if (!file.exists(path)) {
    if (grepl("Ass1Data_demo.csv", path, fixed = TRUE)) {
      stop(
        "Demo data file not found at ", path, ". ",
        "Demo mode loads only that file. The assignment file is not used instead.",
        call. = FALSE
      )
    }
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
