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

test_that("column roles separate sensors, Y, the identifier, and time", {
  root <- find_app_root_from_test()
  source(file.path(root, "R", "load_data.R"), local = FALSE)
  source(file.path(root, "R", "roles.R"), local = FALSE)

  dat <- load_sensorscope_data()
  roles <- column_roles(dat)

  expect_identical(sum(roles$role == "sensor"), 30L)
  expect_identical(role_names(dat, "numeric_other"), "Y")
  expect_identical(role_names(dat, "id"), "ID")
  expect_identical(role_names(dat, "time"), "Date")
  expect_false("Y" %in% role_names(dat, "sensor"))
  expect_false("ID" %in% role_names(dat, "categorical"))
  expect_false("ID" %in% role_names(dat, "sensor"))
})
