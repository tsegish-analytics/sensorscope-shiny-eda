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

test_that("the application title does not reuse the original window title", {
  root <- find_app_root_from_test()
  ui <- readLines(file.path(root, "source_backup", "ui.R"), encoding = "UTF-8", warn = FALSE)
  title_line <- ui[grepl("title\\s*=", ui)][1]
  original_title <- sub('.*"(.+)".*', "\\1", title_line)
  expect_gt(nchar(original_title), 20)

  files <- c(
    file.path(root, "app.R"),
    file.path(root, "README.md"),
    list.files(file.path(root, "R"), pattern = "\\.R$", full.names = TRUE),
    list.files(file.path(root, "modules"), pattern = "\\.R$", full.names = TRUE)
  )
  hits <- character()
  for (f in files) {
    text <- paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n")
    if (grepl(original_title, text, fixed = TRUE)) {
      hits <- c(hits, f)
    }
    if (grepl("Student ID", text, fixed = TRUE)) {
      hits <- c(hits, f)
    }
  }
  expect_identical(unique(hits), character())

  app <- paste(readLines(file.path(root, "app.R"), encoding = "UTF-8", warn = FALSE), collapse = "\n")
  expect_true(grepl('title = "SensorScope"', app, fixed = TRUE))
})
