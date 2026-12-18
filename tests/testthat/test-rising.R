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

source_plot_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "roles.R"), local = FALSE)
  source(file.path(root, "R", "transform_numeric.R"), local = FALSE)
  source(file.path(root, "R", "plot_rising.R"), local = FALSE)
  root
}

test_that("rising-order curves share a quantile axis and keep the full value range", {
  source_plot_helpers()
  dat <- load_sensorscope_data()
  columns <- c("sensor1", "sensor4", "sensor6", "sensor11")
  drawn <- rising_order_data(dat, columns)

  expect_true(drawn$ok)
  expect_gte(max(drawn$data$value[drawn$data$column == "sensor4"]), 360)
  expect_gte(max(drawn$data$value[drawn$data$column == "sensor11"]), 360)
  expect_lt(max(drawn$data$value[drawn$data$column == "sensor1"]), 80)
  expect_gte(drawn$y_range[2], max(drawn$data$value[drawn$data$column == "sensor4"]))
  expect_gte(drawn$y_range[2], max(drawn$data$value[drawn$data$column == "sensor11"]))

  for (col in columns) {
    piece <- drawn$data[drawn$data$column == col, ]
    expect_equal(piece$quantile[which.max(piece$value)], 1)
    expect_equal(piece$quantile[which.min(piece$value)], 0)
    expect_identical(nrow(piece), sum(is.finite(dat[[col]])))
  }
  expect_identical(sum(drawn$data$column == "sensor6"), 256L)

  plot <- rising_order_plot(dat, role_names(dat, "sensor"))
  expect_s3_class(plot$plot, "ggplot")
  expect_gte(max(plot$data$value), 360)
})

test_that("different missing-value patterns stay aligned", {
  source_plot_helpers()
  sample <- data.frame(
    low = c(1, 2, NA, 4),
    high = c(NA, 10, 20, 30)
  )
  drawn <- rising_order_data(sample, c("low", "high"))

  low <- drawn$data[drawn$data$column == "low", ]
  high <- drawn$data[drawn$data$column == "high", ]
  expect_equal(low$value, c(1, 2, 4))
  expect_equal(high$value, c(10, 20, 30))
  expect_equal(low$quantile, c(0, 0.5, 1))
  expect_equal(high$quantile, c(0, 0.5, 1))
  expect_equal(nrow(sample), 4L)
  expect_identical(sum(is.na(sample$low)), 1L)
})

test_that("constant and entirely missing columns do not produce non-finite values", {
  source_plot_helpers()
  sample <- data.frame(
    varying = c(1, 2, 3, 4),
    constant = c(5, 5, 5, 5),
    empty = rep(NA_real_, 4)
  )
  scaled <- transform_numeric(sample, c("varying", "constant", "empty"), scale = TRUE)
  expect_false("empty" %in% scaled$columns)
  expect_true("constant" %in% scaled$columns)
  expect_true(all(is.finite(scaled$values$constant)))
  expect_true(any(grepl("entirely missing", scaled$notes)))
  expect_true(any(grepl("no variance", scaled$notes)))

  drawn <- rising_order_data(
    sample,
    c("varying", "constant", "empty"),
    center = TRUE,
    scale = TRUE
  )
  expect_true(drawn$ok)
  expect_true(all(is.finite(drawn$data$value)))
  expect_false("empty" %in% drawn$data$column)

  refused <- rising_order_plot(sample, "empty", scale = TRUE)
  expect_false(refused$ok)
  expect_identical(sum(is.na(sample$empty)), 4L)
})
