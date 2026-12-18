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

source_distribution_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "transform_numeric.R"), local = FALSE)
  source(file.path(root, "R", "distributions.R"), local = FALSE)
  root
}

test_that("distribution statistics omit missing values and survive constant columns", {
  source_distribution_helpers()
  dat <- load_sensorscope_data()
  drawn <- distribution_stats(dat, c("sensor1", "sensor6"))
  expect_true(drawn$ok)
  sensor6 <- drawn$stats[drawn$stats$Sensor == "sensor6", ]
  expect_identical(sensor6$N_missing, 104L)
  expect_identical(sensor6$N_observed, 256L)
  expect_true(is.finite(sensor6$Mean))
  expect_true(is.finite(sensor6$IQR))

  sample <- data.frame(
    varying = c(1, 2, 3, 4),
    constant = c(5, 5, 5, 5),
    empty = rep(NA_real_, 4)
  )
  quiet <- distribution_stats(sample, c("varying", "constant", "empty"), scale = TRUE)
  expect_false("empty" %in% quiet$stats$Sensor)
  expect_true("constant" %in% quiet$stats$Sensor)
  expect_true(any(grepl("no variance", quiet$notes)))
  expect_true(all(is.na(sample$empty)))

  density <- distribution_plot(sample, c("constant", "varying"), kind = "density")
  expect_true(density$ok)
  expect_false("constant" %in% density$plot$data$Sensor)
  histogram <- distribution_plot(sample, "constant", kind = "histogram", bins = 10)
  expect_s3_class(histogram$plot, "ggplot")
  expect_false(distribution_stats(dat, character())$ok)
})
