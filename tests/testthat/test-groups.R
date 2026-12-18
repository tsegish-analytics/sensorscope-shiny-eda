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

source_group_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "prefixes.R"), local = FALSE)
  source(file.path(root, "R", "groups.R"), local = FALSE)
  root
}

test_that("ID prefixes are 63 D rows and 297 G rows", {
  source_group_helpers()
  dat <- load_sensorscope_data()
  counts <- prefix_counts(dat)
  expect_identical(counts$N[counts$Prefix == "D"], 63L)
  expect_identical(counts$N[counts$Prefix == "G"], 297L)
  expect_identical(sum(counts$N), 360L)
})

test_that("group statistics keep missing values and both prefixes", {
  source_group_helpers()
  dat <- load_sensorscope_data()
  drawn <- group_sensor_stats(dat, c("sensor4", "sensor6"))
  expect_true(drawn$ok)
  sensor4 <- drawn$stats[drawn$stats$Sensor == "sensor4", ]
  expect_identical(sort(sensor4$Prefix), c("D", "G"))
  expect_gt(sensor4$Mean[sensor4$Prefix == "D"], 300)
  expect_lt(sensor4$Median[sensor4$Prefix == "G"], 40)
  expect_true(all(c("SD", "IQR", "N_missing", "Percent_missing") %in% names(drawn$stats)))

  sensor6 <- drawn$stats[drawn$stats$Sensor == "sensor6", ]
  expect_identical(sum(sensor6$N_missing), 104L)
  expect_identical(nrow(dat), 360L)
  expect_identical(sum(is.na(dat$sensor6)), 104L)

  plot <- group_comparison_plot(dat, "sensor4")
  expect_s3_class(plot$plot, "patchwork")
  expect_false(group_sensor_stats(dat, character())$ok)
})
