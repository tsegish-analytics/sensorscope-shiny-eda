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

source_outlier_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "prefixes.R"), local = FALSE)
  source(file.path(root, "R", "plot_boxplot.R"), local = FALSE)
  source(file.path(root, "R", "outliers.R"), local = FALSE)
  root
}

seven_sensors <- function() {
  c("sensor4", "sensor8", "sensor11", "sensor16", "sensor22", "sensor24", "sensor28")
}

test_that("the 1.5 IQR fence flags the same 63 D-prefix rows on each listed sensor", {
  source_outlier_helpers()
  dat <- load_sensorscope_data()
  before_na <- sum(is.na(dat))
  drawn <- outlier_report(dat, seven_sensors(), 1.5)

  expect_true(drawn$ok)
  expect_identical(drawn$summary$N_outliers, rep(63L, 7L))
  ids <- lapply(seven_sensors(), function(sensor) sort(drawn$detail$ID[drawn$detail$Sensor == sensor]))
  expect_true(all(vapply(ids[-1], identical, logical(1), ids[[1]])))
  expect_identical(unique(drawn$detail$Prefix), "D")
  expect_identical(length(unique(drawn$detail$ID)), 63L)
  expect_true(all(c("ID", "Date", "Prefix", "Sensor", "Value", "Lower_fence", "Upper_fence") %in% names(drawn$detail)))
  expect_identical(nrow(dat), 360L)
  expect_identical(sum(is.na(dat)), before_na)

  sensor4 <- drawn$summary[drawn$summary$Sensor == "sensor4", ]
  expect_equal(sensor4$Percent_outliers, 100 * 63 / sensor4$N_observed)
  expect_true(sensor4$Lower_fence < sensor4$Upper_fence)
})

test_that("a wider fence changes the outlier counts and empty input is refused", {
  source_outlier_helpers()
  dat <- load_sensorscope_data()
  wide <- outlier_report(dat, seven_sensors(), 3)

  count_of <- function(sensor) {
    wide$summary$N_outliers[wide$summary$Sensor == sensor]
  }
  expect_identical(count_of("sensor4"), 63L)
  expect_identical(count_of("sensor8"), 63L)
  expect_identical(count_of("sensor11"), 63L)
  expect_identical(count_of("sensor16"), 63L)
  expect_identical(count_of("sensor22"), 16L)
  expect_identical(count_of("sensor28"), 10L)
  expect_identical(count_of("sensor24"), 0L)
  expect_false("sensor24" %in% wide$detail$Sensor)

  sample <- data.frame(
    ID = paste0("G", 1:6),
    Date = as.Date("2020-01-01") + 0:5,
    constant = rep(4, 6),
    empty = rep(NA_real_, 6)
  )
  quiet <- outlier_report(sample, c("constant", "empty"), 1.5)
  expect_identical(quiet$summary$N_outliers, c(0L, 0L))
  expect_identical(nrow(quiet$detail), 0L)
  expect_true(is.na(quiet$summary$Lower_fence[quiet$summary$Sensor == "empty"]))

  expect_false(outlier_report(dat, character(), 1.5)$ok)
})

test_that("a fence from fewer than four observed values is described as unstable", {
  source_outlier_helpers()
  dat <- load_sensorscope_data()
  tiny <- outlier_report(dat[1:3, , drop = FALSE], "sensor1", 1.5)
  expect_true(tiny$ok)
  expect_match(tiny$note, "fewer than 4 observed values")
  full <- outlier_report(dat, "sensor1", 1.5)
  expect_false(grepl("fewer than 4", full$note))
})
