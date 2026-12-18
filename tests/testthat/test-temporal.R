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

source_temporal_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "prefixes.R"), local = FALSE)
  source(file.path(root, "R", "filters.R"), local = FALSE)
  source(file.path(root, "R", "plot_temporal.R"), local = FALSE)
  root
}

test_that("the time series keeps missing measurements as gaps", {
  source_temporal_helpers()
  dat <- load_sensorscope_data()
  frame <- temporal_frame(dat, "sensor6")
  expect_identical(nrow(frame), 360L)
  expect_identical(sum(is.na(frame$Value)), 104L)
  expect_true(all(diff(as.numeric(frame$Date)) >= 0))

  gap <- which(is.na(frame$Value))
  interior <- gap[gap > 1L & gap < nrow(frame)]
  interior <- interior[!is.na(frame$Value[interior - 1L]) & !is.na(frame$Value[interior + 1L])]
  expect_gt(length(interior), 0L)
  i <- interior[1]
  expect_true(is.na(frame$Line[i]))
  expect_false(identical(frame$Line[i - 1L], frame$Line[i + 1L]))

  drawn <- temporal_plot(dat, c("sensor1", "sensor4"))
  expect_s3_class(drawn$plot, "ggplot")
  expect_gte(max(drawn$frame$Value[drawn$frame$Sensor == "sensor4"], na.rm = TRUE), 360)

  g_only <- apply_shared_filters(dat, prefixes = "G")$data
  g_plot <- temporal_plot(g_only, "sensor4")
  expect_lt(max(g_plot$frame$Value, na.rm = TRUE), 200)
  expect_false(temporal_plot(dat[0, , drop = FALSE], "sensor1")$ok)
  expect_false(temporal_plot(dat, character())$ok)
  expect_identical(sum(is.na(dat$sensor6)), 104L)
})
