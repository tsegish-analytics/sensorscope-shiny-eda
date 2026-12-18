find_app_root_from_test <- function() {
  dir <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
  repeat {
    if (file.exists(file.path(dir, "app.R"))) {
      return(dir)
    }
    parent <- dirname(dir)
    if (identical(parent, dir)) {
      stop("Project root not found", call. = FALSE)
    }
    dir <- parent
  }
}

with_data_mode <- function(value, expr) {
  old <- Sys.getenv("SENSORSCOPE_DATA_MODE", unset = NA_character_)
  if (is.na(value)) {
    Sys.unsetenv("SENSORSCOPE_DATA_MODE")
  } else {
    Sys.setenv(SENSORSCOPE_DATA_MODE = value)
  }
  on.exit({
    if (is.na(old)) {
      Sys.unsetenv("SENSORSCOPE_DATA_MODE")
    } else {
      Sys.setenv(SENSORSCOPE_DATA_MODE = old)
    }
  }, add = TRUE)
  force(expr)
}

test_that("the generator does not name the assignment file", {
  root <- find_app_root_from_test()
  text <- paste(
    readLines(file.path(root, "scripts", "generate_demo_data.R"), warn = FALSE),
    collapse = "\n"
  )
  expect_false(grepl("Ass1Data.csv", text, fixed = TRUE))
  expect_false(grepl("source_backup", text, fixed = TRUE))
})

test_that("demo mode and assignment mode load different files", {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "prefixes.R"), local = FALSE)
  source(file.path(root, "R", "plot_boxplot.R"), local = FALSE)
  source(file.path(root, "R", "outliers.R"), local = FALSE)

  assignment <- with_data_mode(NA, load_sensorscope_data())
  demo <- with_data_mode("demo", load_sensorscope_data())

  expect_identical(dim(assignment), c(360L, 44L))
  expect_identical(sum(is.na(assignment)), 521L)
  expect_identical(dim(demo), c(360L, 44L))
  expect_false(identical(sum(is.na(demo$sensor6)), sum(is.na(assignment$sensor6))))

  expect_error(with_data_mode("other", sensorscope_data_mode()), "assignment")
  expect_error(
    load_sensorscope_data(file.path(tempdir(), "Ass1Data_demo.csv")),
    "not used instead"
  )
})

test_that("the synthetic file matches the approved schema and patterns", {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "prefixes.R"), local = FALSE)
  source(file.path(root, "R", "plot_boxplot.R"), local = FALSE)
  source(file.path(root, "R", "outliers.R"), local = FALSE)

  demo <- load_sensorscope_data(file.path(root, "data", "demo", "Ass1Data_demo.csv"))
  expected <- c(
    "Y", "ID", "Operator", "Date", "Priority", "Price", "Speed", "Duration",
    "Temp", "Location", "Agreed", "State", "Class", "Surface",
    paste0("sensor", seq_len(30L))
  )
  expect_identical(names(demo), expected)
  expect_s3_class(demo$Date, "Date")
  expect_true(is.numeric(demo$Y))
  expect_true(is.factor(demo$ID))
  categories <- c(
    "Operator", "Priority", "Price", "Speed", "Duration", "Temp",
    "Location", "Agreed", "State", "Class", "Surface"
  )
  expect_true(all(vapply(categories, function(name) is.factor(demo[[name]]), logical(1))))
  sensors <- paste0("sensor", seq_len(30L))
  expect_true(all(vapply(sensors, function(name) is.numeric(demo[[name]]), logical(1))))

  expect_identical(sum(is.na(demo$Date)), 0L)
  expect_identical(length(unique(demo$Date)), 360L)
  expect_gte(min(demo$Date), as.Date("2018-01-16"))
  expect_lte(max(demo$Date), as.Date("2024-12-10"))
  expect_identical(unique(as.POSIXlt(demo$Date)$wday), 2L)

  prefix <- id_prefix(demo$ID)
  expect_identical(sum(prefix == "D"), 63L)
  expect_identical(sum(prefix == "G"), 297L)
  sensor6_na <- is.na(demo$sensor6)
  expect_gte(sum(sensor6_na), 90L)
  expect_lte(sum(sensor6_na), 120L)
  expect_gte(sum(sensor6_na & prefix == "D"), 1L)
  expect_gte(sum(sensor6_na & prefix == "G"), 1L)
  expect_true(all(vapply(sensors, function(name) {
    observed <- demo[[name]][is.finite(demo[[name]])]
    sum(is.na(demo[[name]])) >= 1L && length(unique(observed)) >= 2L
  }, logical(1))))
  expect_identical(sum(is.na(demo$Y)), 0L)
  expect_identical(sum(is.na(demo$ID)), 0L)
  expect_identical(sum(is.na(demo$Operator)), 0L)
  expect_identical(sum(is.na(demo$Priority)), 0L)
  expect_identical(sum(is.na(demo$Agreed)), 0L)

  shift <- c("sensor4", "sensor8", "sensor11", "sensor16", "sensor22", "sensor24", "sensor28")
  report <- outlier_report(demo, c(shift, "sensor1", "sensor21"), 1.5)
  expect_true(report$ok)
  for (name in shift) {
    flagged <- report$detail$Prefix[report$detail$Sensor == name]
    expect_true(any(flagged == "D"))
  }
  sensor1_n <- report$summary$N_outliers[report$summary$Sensor == "sensor1"]
  sensor21_n <- report$summary$N_outliers[report$summary$Sensor == "sensor21"]
  expect_gte(sensor1_n, 8L)
  expect_gte(sensor21_n, 6L)
  expect_identical(nrow(demo), 360L)
})

test_that("the synthetic file does not copy assignment rows", {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  demo <- load_sensorscope_data(file.path(root, "data", "demo", "Ass1Data_demo.csv"))
  assignment <- load_sensorscope_data(file.path(root, "data", "Ass1Data.csv"))
  expect_identical(sum(as.character(demo$ID) %in% as.character(assignment$ID)), 0L)
  expect_false(identical(sort(demo$Date), sort(assignment$Date)))

  numeric_names <- c("Y", paste0("sensor", seq_len(30L)))
  row_key <- function(data) {
    apply(data[, numeric_names, drop = FALSE], 1, function(values) {
      paste(sprintf("%.6f", values), collapse = "|")
    })
  }
  expect_identical(sum(row_key(demo) %in% row_key(assignment)), 0L)
})

test_that("the assignment files are unchanged", {
  root <- find_app_root_from_test()
  local_csv <- file.path(root, "data", "Ass1Data.csv")
  frozen_csv <- file.path(root, "source_backup", "Ass1Data.csv")
  pinned <- "1369d1cff7e738cf19c132c252e0c873"
  expect_identical(tolower(unname(tools::md5sum(local_csv))), pinned)
  expect_identical(tolower(unname(tools::md5sum(frozen_csv))), pinned)
})

test_that("the application labels demo mode and not assignment mode", {
  root <- find_app_root_from_test()
  app <- paste(readLines(file.path(root, "app.R"), warn = FALSE), collapse = "\n")
  expect_true(grepl("Synthetic demonstration data", app, fixed = TRUE))
  expect_true(grepl('sensorscope_data_mode(), "demo"', app, fixed = TRUE))
})
