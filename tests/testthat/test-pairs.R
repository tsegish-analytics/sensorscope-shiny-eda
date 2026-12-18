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

source_pairs_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "plot_pairs.R"), local = FALSE)
  root
}

test_that("GGpairs rejects too many columns, ID, and Date", {
  source_pairs_helpers()
  dat <- load_sensorscope_data()

  too_many <- validate_pairs_selection(dat, paste0("sensor", 1:9))
  expect_true(any(grepl("at most", too_many)))

  too_few <- validate_pairs_selection(dat, "sensor1")
  expect_true(any(grepl("at least 2", too_few)))

  identifier <- validate_pairs_selection(dat, c("ID", "sensor1", "sensor2"))
  expect_true(any(grepl("ID", identifier)))

  dated <- validate_pairs_selection(dat, c("Date", "sensor1", "sensor2"))
  expect_true(any(grepl("Date", dated)))

  coloured_id <- validate_pairs_selection(dat, c("sensor1", "sensor2"), "ID")
  expect_true(any(grepl("ID", coloured_id)))

  expect_length(validate_pairs_selection(dat, paste0("sensor", 1:6), "Priority"), 0L)
})

test_that("a categorical colour is mapped from a column", {
  source_pairs_helpers()
  dat <- load_sensorscope_data()
  drawn <- pairs_plot(dat, c("sensor1", "sensor2"), "Priority")
  expect_true(drawn$ok)
  expect_s3_class(drawn$plot, "ggmatrix")
  expect_true(drawn$plot$title %in% c("GGpairs, coloured by Priority") ||
    grepl("Priority", drawn$plot$title))
})
