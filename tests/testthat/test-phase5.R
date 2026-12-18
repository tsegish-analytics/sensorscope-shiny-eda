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

test_that("the shared plot theme is a ggplot theme", {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "theme.R"), local = FALSE)
  expect_s3_class(theme_sensorscope(11), "theme")
})

test_that("only the repeated omitted-row warnings are muffled", {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "ui_safety.R"), local = FALSE)
  expect_warning(
    muffle_omitted_rows(warning("Something else happened")),
    "Something else happened"
  )
  expect_warning(
    muffle_omitted_rows(warning("Removed 3 rows containing missing values")),
    NA
  )
})
