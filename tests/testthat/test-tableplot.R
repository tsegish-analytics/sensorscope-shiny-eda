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

source_table_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "plot_tableplot.R"), local = FALSE)
  root
}

test_that("date sorting puts the earliest dates in the first bin", {
  source_table_helpers()
  dat <- load_sensorscope_data()
  drawn <- binned_table(
    dat,
    c("Date", "sensor1", "Priority"),
    sort_by = "Date",
    descending = FALSE,
    n_bins = 20L
  )

  expect_true(drawn$ok)
  first <- drawn$sorted[drawn$sorted$.bin == 1, ]
  last <- drawn$sorted[drawn$sorted$.bin == max(drawn$sorted$.bin), ]
  expect_equal(min(first$Date), min(dat$Date))
  expect_equal(max(last$Date), max(dat$Date))
  expect_true(all(first$Date <= last$Date))

  date_summary <- drawn$summary[drawn$summary$variable == "Date", ]
  expect_true(all(diff(date_summary$value) >= 0))
  expect_s3_class(binned_table_plot(dat, c("Date", "sensor1"), "Date", n_bins = 10)$plot, "patchwork")
})

test_that("descending sensor sort and missing counts are preserved", {
  source_table_helpers()
  dat <- load_sensorscope_data()
  drawn <- binned_table(
    dat,
    c("sensor1", "sensor6", "Priority"),
    sort_by = "sensor1",
    descending = TRUE,
    n_bins = 20L
  )
  first <- drawn$sorted[drawn$sorted$.bin == 1, ]
  expect_equal(max(first$sensor1, na.rm = TRUE), max(dat$sensor1, na.rm = TRUE))

  sensor6 <- drawn$summary[drawn$summary$variable == "sensor6", ]
  bin_miss <- tapply(sensor6$n_missing, sensor6$bin, function(z) z[1])
  expect_identical(sum(bin_miss), 104L)
  expect_identical(sum(is.na(dat$sensor6)), 104L)

  price <- binned_table(dat, c("Price", "sensor1"), "Date", n_bins = 10L)
  price_levels <- price$summary$level[price$summary$variable == "Price"]
  expect_true("Missing" %in% price_levels)

  refused <- binned_table(dat, c("ID", "sensor1"), "Date")
  expect_false(refused$ok)
})
