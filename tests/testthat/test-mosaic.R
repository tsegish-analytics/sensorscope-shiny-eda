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

source_mosaic_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "plot_mosaic.R"), local = FALSE)
  root
}

test_that("the mosaic keeps every row and reports the count", {
  source_mosaic_helpers()
  dat <- load_sensorscope_data()
  prepared <- prepare_mosaic(dat, c("Price", "Priority"))

  expect_true(prepared$ok)
  expect_identical(prepared$n_drawn, 360L)
  expect_identical(prepared$n_rows_with_missing, sum(!stats::complete.cases(dat[, c("Price", "Priority")])))
  expect_gt(prepared$n_rows_with_missing, 0L)
  expect_true("Missing" %in% levels(prepared$data$Price))
  expect_match(prepared$note, "Observations drawn: 360", fixed = TRUE)
  expect_identical(nrow(dat), 360L)
  expect_identical(sum(is.na(dat$Price)), unname(prepared$missing_counts[["Price"]]))

  refused <- prepare_mosaic(dat, c("ID", "Price"))
  expect_false(refused$ok)
  expect_match(refused$message, "ID", fixed = TRUE)
})
