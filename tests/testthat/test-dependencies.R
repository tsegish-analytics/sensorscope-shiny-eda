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

test_that("tabplot and ffbase are no longer dependencies", {
  root <- find_app_root_from_test()
  description <- paste(readLines(file.path(root, "DESCRIPTION"), warn = FALSE), collapse = "\n")
  app <- paste(readLines(file.path(root, "app.R"), warn = FALSE), collapse = "\n")
  lock <- paste(readLines(file.path(root, "renv.lock"), warn = FALSE), collapse = "\n")

  expect_false(grepl("tabplot", description, fixed = TRUE))
  expect_false(grepl("ffbase", description, fixed = TRUE))
  expect_false(grepl("library(tabplot)", app, fixed = TRUE))
  expect_false(grepl("library(ffbase)", app, fixed = TRUE))
  expect_false(grepl("tableplot(", app, fixed = TRUE))
  expect_false(grepl('"Package": "tabplot"', lock, fixed = TRUE))
  expect_false(grepl('"Package": "ffbase"', lock, fixed = TRUE))
})
