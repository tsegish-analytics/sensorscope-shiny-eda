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

source_box_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "roles.R"), local = FALSE)
  source(file.path(root, "R", "transform_numeric.R"), local = FALSE)
  source(file.path(root, "R", "plot_boxplot.R"), local = FALSE)
  root
}

test_that("outlier fences keep every row, including constant and empty columns", {
  source_box_helpers()
  dat <- load_sensorscope_data()
  flagged <- outlier_summary(dat, "sensor4", 1.5)
  expect_identical(nrow(flagged), 63L)
  expect_identical(nrow(dat), 360L)
  expect_identical(sum(is.na(dat)), 521L)

  prefix <- sub("[0-9]+$", "", as.character(dat$ID))
  expect_identical(sum(prefix == "D"), 63L)

  sample <- data.frame(
    constant = rep(4, 8),
    empty = rep(NA_real_, 8),
    varying = c(1, 2, 3, 4, 5, 6, 7, 40)
  )
  quiet <- outlier_summary(sample, c("constant", "empty"), 1.5)
  expect_identical(nrow(quiet), 0L)

  drawn <- boxplot_plot(sample, c("constant", "empty", "varying"), center = TRUE, scale = TRUE)
  expect_true(drawn$ok)
  expect_false("empty" %in% unique(drawn$plot$data$variable))
  expect_true(all(is.na(sample$empty)))
  expect_identical(nrow(sample), 8L)

  sensors <- boxplot_plot(dat, role_names(dat, "sensor"), range = 1.5)
  expect_s3_class(sensors$plot, "ggplot")
  expect_gte(sensors$n_outliers, 63L)
})
