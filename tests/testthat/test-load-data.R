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

test_that("data loads from the app directory and preserves missing values", {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)

  dat <- load_sensorscope_data()

  expect_identical(dim(dat), c(360L, 44L))
  expect_s3_class(dat$Date, "Date")
  expect_identical(sum(is.na(dat$Date)), 0L)
  expect_identical(sum(is.na(dat$sensor6)), 104L)
  expect_identical(sum(is.na(dat)), 521L)

  prefix <- sub("[0-9]+$", "", as.character(dat$ID))
  expect_identical(sum(prefix == "D"), 63L)
  expect_identical(sum(prefix == "G"), 297L)
})

test_that("the local CSV matches the frozen source file", {
  root <- find_app_root_from_test()
  local_csv <- file.path(root, "data", "Ass1Data.csv")
  frozen_csv <- file.path(root, "source_backup", "Ass1Data.csv")
  expect_true(file.exists(local_csv))
  expect_true(file.exists(frozen_csv))
  expect_identical(
    unname(tools::md5sum(local_csv)),
    unname(tools::md5sum(frozen_csv))
  )
})
