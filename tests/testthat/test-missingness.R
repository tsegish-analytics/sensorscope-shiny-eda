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

source_missing_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "prefixes.R"), local = FALSE)
  source(file.path(root, "R", "missingness.R"), local = FALSE)
  root
}

test_that("sensor6 has 104 missing observations and the pattern table keeps every row", {
  source_missing_helpers()
  dat <- load_sensorscope_data()
  sensors <- names(dat)[grepl("^sensor[0-9]+$", names(dat))]
  by_sensor <- missing_by_sensor(dat, sensors)
  sensor6 <- by_sensor[by_sensor$Sensor == "sensor6", ]
  expect_identical(sensor6$N_missing, 104L)
  expect_identical(sensor6$N, 360L)
  expect_identical(sensor6$N_available, 256L)
  expect_equal(sensor6$Percent_missing, 100 * 104 / 360)

  by_year <- missing_by_year(dat, "sensor6")
  expect_identical(sum(by_year$N_missing), 104L)
  expect_identical(sum(by_year$N), 360L)

  by_group <- missing_by_group(dat, "sensor6")
  expect_identical(by_group$N_missing[by_group$Prefix == "D"], 16L)
  expect_identical(by_group$N_missing[by_group$Prefix == "G"], 88L)
  expect_identical(by_group$N[by_group$Prefix == "D"], 63L)
  expect_identical(by_group$N[by_group$Prefix == "G"], 297L)

  high <- high_missing_sensors(by_sensor, 10)
  expect_true("sensor6" %in% high$Sensor)

  patterns <- missing_patterns(dat, sensors)
  expect_identical(sum(patterns$N), 360L)
  expect_identical(sum(is.na(dat$sensor6)), 104L)
  expect_identical(nrow(missing_by_sensor(dat, character())), 0L)
})
