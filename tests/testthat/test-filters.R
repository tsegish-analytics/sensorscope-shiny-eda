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

source_filter_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "prefixes.R"), local = FALSE)
  source(file.path(root, "R", "filters.R"), local = FALSE)
  root
}

test_that("the default filters keep every row and the source data", {
  source_filter_helpers()
  dat <- load_sensorscope_data()
  full <- apply_shared_filters(
    dat,
    start = min(dat$Date),
    end = max(dat$Date),
    prefixes = c("D", "G")
  )
  expect_identical(full$n, 360L)
  expect_identical(full$n_undated_excluded, 0L)
  expect_identical(nrow(dat), 360L)
  expect_identical(sum(is.na(dat)), 521L)
  expect_identical(min(full$data$Date), min(dat$Date))
  expect_identical(max(full$data$Date), max(dat$Date))
})

test_that("prefix and date filters combine and keep missing dates on the full range", {
  source_filter_helpers()
  dat <- load_sensorscope_data()
  d_only <- apply_shared_filters(dat, prefixes = "D")
  expect_identical(d_only$n, 63L)
  expect_identical(min(d_only$data$Date), as.Date("2018-04-05"))
  expect_identical(max(d_only$data$Date), as.Date("2019-06-13"))
  expect_true(all(diff(d_only$data$Date) >= 0))

  g_only <- apply_shared_filters(dat, prefixes = "G")
  expect_identical(g_only$n, 297L)
  expect_lt(max(g_only$data$sensor4, na.rm = TRUE), 200)

  sample <- dat[1:6, ]
  sample$Date[3] <- as.Date(NA)
  observed <- sample$Date[!is.na(sample$Date)]
  kept <- apply_shared_filters(sample, start = min(observed), end = max(observed))
  expect_identical(kept$n, 6L)
  narrow <- apply_shared_filters(sample, start = min(observed), end = min(observed))
  expect_false(any(is.na(narrow$data$Date)))
  expect_identical(narrow$n_undated_excluded, 1L)
  expect_identical(nrow(dat), 360L)
})

test_that("category filters default to every level and can keep missing values", {
  source_filter_helpers()
  dat <- load_sensorscope_data()
  untouched <- apply_shared_filters(dat, categories = list(Price = character()))
  expect_identical(untouched$n, 360L)

  limited <- apply_shared_filters(
    dat,
    categories = list(Price = "Cheap"),
    keep_missing_categories = FALSE
  )
  expect_true(all(as.character(limited$data$Price) == "Cheap"))
  expect_gt(limited$n, 0L)

  with_missing <- apply_shared_filters(
    dat,
    categories = list(Price = "Cheap"),
    keep_missing_categories = TRUE
  )
  expect_gt(sum(is.na(with_missing$data$Price)), 0L)
  expect_true(all(is.na(with_missing$data$Price) | as.character(with_missing$data$Price) == "Cheap"))
  expect_identical(sum(is.na(dat$Price)), sum(is.na(with_missing$data$Price)))
  expect_identical(apply_shared_filters(dat, prefixes = character())$n, 0L)
})

test_that("invalid and reversed dates are reported and do not drop rows silently", {
  source_filter_helpers()
  dat <- load_sensorscope_data()
  invalid <- apply_shared_filters(dat, start = NA, end = max(dat$Date))
  expect_identical(invalid$n, 360L)
  expect_match(invalid$date_note, "valid start and end date")

  reversed <- apply_shared_filters(
    dat,
    start = as.Date("2019-01-01"),
    end = as.Date("2018-06-01")
  )
  expect_gte(min(reversed$data$Date), as.Date("2018-06-01"))
  expect_lte(max(reversed$data$Date), as.Date("2019-01-01"))
  expect_lt(reversed$n, 360L)
  expect_match(reversed$date_note, "earlier date is the start")

  ordered <- apply_shared_filters(dat, start = min(dat$Date), end = max(dat$Date))
  expect_null(ordered$date_note)
  expect_identical(nrow(dat), 360L)
})
