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

source_correlation_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "roles.R"), local = FALSE)
  source(file.path(root, "R", "plot_correlation.R"), local = FALSE)
  root
}

test_that("sensor correlations stay finite for both methods and can include Y", {
  source_correlation_helpers()
  dat <- load_sensorscope_data()
  sensors <- role_names(dat, "sensor")

  pearson <- prepare_correlation(dat, sensors, "pearson")
  expect_true(pearson$ok)
  expect_true(pearson$finite)
  expect_identical(dim(pearson$matrix), c(30L, 30L))
  expect_false("Y" %in% colnames(pearson$matrix))
  expect_identical(pearson$method, "pearson")

  with_y <- prepare_correlation(dat, c(sensors, "Y"), "spearman")
  expect_true("Y" %in% colnames(with_y$matrix))
  expect_identical(with_y$method, "spearman")
  expect_identical(sum(is.na(dat)), 521L)

  drawn <- correlation_plot(dat, c("sensor1", "sensor4", "sensor11"), "spearman")
  expect_match(drawn$plot$labels$title, "spearman", fixed = TRUE)
  expect_false(grepl("eigen", paste(deparse(prepare_correlation), collapse = "\n")))
})

test_that("constant, empty, and non-overlapping columns are refused safely", {
  source_correlation_helpers()
  sample <- data.frame(
    a = 1:5,
    constant = rep(3, 5),
    empty = rep(NA_real_, 5),
    d = c(2, 4, 6, 8, 10)
  )
  prepared <- prepare_correlation(sample, c("a", "constant", "empty", "d"), "pearson")
  expect_identical(colnames(prepared$matrix), c("a", "d"))
  expect_true(any(grepl("constant", prepared$dropped)))
  expect_true(any(grepl("missing", prepared$dropped)))

  apart <- data.frame(a = c(1, 2, NA, NA), b = c(NA, NA, 3, 4))
  refused <- correlation_plot(apart, c("a", "b"), "pearson")
  expect_false(refused$ok)
  expect_false(grepl("eigen", refused$message))
})
