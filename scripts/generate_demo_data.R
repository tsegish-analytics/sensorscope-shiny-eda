# Synthetic demonstration data for SensorScope.
# Seed 20261219. Sensor columns have no physical meaning. Y is not a target.
# This script builds every value from the rules below. It does not open an
# assignment file, and it does not impute or delete outliers.

find_project_root <- function(start = getwd()) {
  dir <- normalizePath(start, winslash = "/", mustWork = TRUE)
  repeat {
    if (file.exists(file.path(dir, "app.R")) &&
        file.exists(file.path(dir, "DESCRIPTION"))) {
      return(dir)
    }
    parent <- dirname(dir)
    if (identical(parent, dir)) {
      stop("Project root was not found. Run this script from the project directory.", call. = FALSE)
    }
    dir <- parent
  }
}

draw_block <- function(n, center, loading, factor, noise_sd) {
  center + loading * factor + rnorm(n, 0, noise_sd)
}

keep_positive <- function(x) {
  bad <- which(!is.finite(x) | x <= 0)
  if (length(bad)) {
    x[bad] <- runif(length(bad), 5, 20)
  }
  x
}

mask_missing <- function(x, rate, protect = integer()) {
  drop <- rbinom(length(x), 1L, rate) == 1L
  if (length(protect)) {
    drop[protect] <- FALSE
  }
  x[drop] <- NA_real_
  x
}

draw_category <- function(n, levels, probs, missing_rate = 0) {
  x <- sample(levels, n, replace = TRUE, prob = probs)
  if (missing_rate > 0) {
    x[rbinom(n, 1L, missing_rate) == 1L] <- NA_character_
  }
  x
}

generate_demo_data <- function(seed = 20261219L) {
  set.seed(seed)
  n <- 360L
  n_d <- 63L
  dates <- seq(as.Date("2018-01-16"), by = 7L, length.out = n)
  d_pos <- sort(sample.int(n, n_d))
  prefix <- rep("G", n)
  prefix[d_pos] <- "D"

  id <- character(n)
  id[prefix == "D"] <- sprintf("D%d", 1000L + seq_len(n_d))
  id[prefix == "G"] <- sprintf("G%d", 2000L + seq_len(n - n_d))

  f_compact <- rnorm(n)
  f_mid <- rnorm(n)
  f_wide <- rnorm(n)
  f_low <- rnorm(n)
  f_high <- rnorm(n)

  y <- 20 + 4 * f_compact + rnorm(n, 0, 6)

  values <- list()
  compact <- c(1, 2, 3, 5, 6, 7, 9, 10)
  mid <- c(12, 13, 14, 15, 17, 18, 19, 20)
  wide <- c(21, 23, 25, 26, 27, 29, 30)
  shifted <- c(4, 8, 11, 16, 22, 24, 28)

  for (k in compact) {
    values[[k]] <- draw_block(n, 20, 8, f_compact, 8)
  }
  for (k in mid) {
    values[[k]] <- keep_positive(draw_block(n, 65, 10, f_mid, 8))
  }
  for (k in wide) {
    values[[k]] <- draw_block(n, 20, 25, f_wide, 20)
  }
  low <- draw_block(n, 28, 6, f_low, 6)
  high <- 240 + 6 * f_high + rnorm(n, 0, 4)
  for (k in shifted) {
    column <- low
    column[d_pos] <- high[d_pos]
    values[[k]] <- column
  }

  spike_sensor1 <- sample.int(n, 8L)
  values[[1]][spike_sensor1] <- 160 + rnorm(8L, 0, 2)
  spike_sensor21 <- sample.int(n, 6L)
  values[[21]][spike_sensor21] <- -220 + rnorm(6L, 0, 2)

  for (k in seq_len(30L)) {
    rate <- if (k == 6L) 0.26 else 0.03
    protect <- integer()
    if (k == 1L) {
      protect <- spike_sensor1
    }
    if (k == 21L) {
      protect <- spike_sensor21
    }
    values[[k]] <- mask_missing(values[[k]], rate, protect)
  }

  equal <- function(k) rep(1 / k, k)
  frame <- data.frame(
    Y = y,
    ID = id,
    Operator = draw_category(n, c("HN", "IK", "OL", "TX"), equal(4)),
    Date = format(dates, "%Y-%m-%d"),
    Priority = draw_category(n, c("High", "Low", "Medium"), equal(3)),
    Price = draw_category(n, c("Cheap", "Expensive", "Fair"), equal(3), 0.03),
    Speed = draw_category(n, c("Fast", "Medium", "Slow"), equal(3), 0.03),
    Duration = draw_category(n, c("Long", "Short", "Very Long"), equal(3), 0.03),
    Temp = draw_category(n, c("Cold", "Hot", "Warm"), equal(3), 0.03),
    Location = draw_category(n, c("Control room", "Steam plant", "Storage tanks"), equal(3), 0.03),
    Agreed = draw_category(n, c("No", "Yes"), equal(2)),
    State = draw_category(n, c("Checked", "Uncertain", "Under review"), equal(3), 0.03),
    Class = draw_category(n, c("Ceramic", "Metal", "Plastic", "Wooden"), equal(4), 0.03),
    Surface = draw_category(n, c("Rough", "Smooth", "Textured"), equal(3), 0.03),
    stringsAsFactors = FALSE
  )
  for (k in seq_len(30L)) {
    frame[[paste0("sensor", k)]] <- values[[k]]
  }

  expected <- c(
    "Y", "ID", "Operator", "Date", "Priority", "Price", "Speed", "Duration",
    "Temp", "Location", "Agreed", "State", "Class", "Surface",
    paste0("sensor", seq_len(30L))
  )
  frame <- frame[, expected, drop = FALSE]
  if (!identical(dim(frame), c(360L, 44L)) || !identical(names(frame), expected)) {
    stop("Synthetic frame does not match the 360 by 44 schema.", call. = FALSE)
  }
  frame
}

write_demo_data <- function(root = find_project_root()) {
  dest_dir <- file.path(root, "data", "demo")
  dir.create(dest_dir, recursive = TRUE, showWarnings = FALSE)
  dest <- file.path(dest_dir, "Ass1Data_demo.csv")
  utils::write.csv(generate_demo_data(), dest, row.names = FALSE, na = "NA")
  dest
}

args <- commandArgs(trailingOnly = FALSE)
if (any(grepl("--file=", args, fixed = TRUE))) {
  written <- write_demo_data()
  message("Wrote ", written)
}
