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

source_relationship_helpers <- function() {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "prefixes.R"), local = FALSE)
  source(file.path(root, "R", "plot_correlation.R"), local = FALSE)
  source(file.path(root, "R", "relationships.R"), local = FALSE)
  root
}

seven_sensors <- function() {
  c("sensor4", "sensor8", "sensor11", "sensor16", "sensor22", "sensor24", "sensor28")
}

test_that("correlation ranking orders pairs and separates the D prefix from all rows", {
  source_relationship_helpers()
  dat <- load_sensorscope_data()
  before_na <- sum(is.na(dat))
  ranked <- correlation_ranking(dat, seven_sensors(), "pearson", "all")
  expect_true(ranked$ok)
  expect_true(all(diff(ranked$ranking$Estimate) <= 0))
  top <- ranked$ranking[1, ]
  expect_identical(sort(c(top$Sensor_a, top$Sensor_b)), c("sensor4", "sensor8"))
  expect_gt(top$Estimate, 0.99)

  within_d <- correlation_ranking(dat, c("sensor4", "sensor8"), "pearson", "D")
  pair <- within_d$ranking
  expect_lt(pair$Estimate, 0.5)
  expect_identical(pair$N, 63L)

  positive <- strongest_relationships(ranked$ranking, 5, "positive")
  negative <- strongest_relationships(ranked$ranking, 5, "negative")
  expect_true(all(positive$Estimate > 0))
  expect_true(nrow(negative) == 0L || all(negative$Estimate < 0))

  compared <- method_comparison(dat, c("sensor4", "sensor8"), "all")
  expect_true(all(c("Pearson", "Spearman") %in% names(compared$comparison)))
  expect_identical(sum(is.na(dat)), before_na)
})

test_that("constant columns and empty selections are refused", {
  source_relationship_helpers()
  dat <- load_sensorscope_data()
  sample <- data.frame(
    ID = c("D1", "G2", "D3", "G4"),
    varying = c(1, 2, 3, 4),
    constant = c(5, 5, 5, 5),
    empty = rep(NA_real_, 4),
    other = c(2, 4, 6, 8)
  )
  drawn <- correlation_ranking(sample, c("varying", "constant", "empty", "other"), "spearman", "all")
  expect_true(drawn$ok)
  expect_false(any(drawn$ranking$Sensor_a == "constant" | drawn$ranking$Sensor_b == "empty"))
  expect_true(any(grepl("constant", drawn$dropped)))
  expect_true(any(grepl("missing", drawn$dropped)))

  expect_false(correlation_ranking(dat, "sensor1")$ok)
  expect_false(correlation_ranking(dat, character())$ok)
  expect_false(relationship_scatter(dat, "sensor4", "sensor4")$ok)

  scatter <- relationship_scatter(dat, "sensor4", "sensor8", "D")
  expect_true(scatter$ok)
  expect_identical(scatter$n, 63L)
  expect_lt(scatter$pearson, 0.5)
  expect_true(is.finite(scatter$spearman))
})
