test_that("clean_script_path handles empty and invalid values", {
  expect_null(clean_script_path(NULL))
  expect_null(clean_script_path(character(0)))
  expect_null(clean_script_path(""))
  expect_null(clean_script_path(NA_character_))
  expect_null(clean_script_path(c("a.R", "b.R")))
  expect_equal(clean_script_path("analysis.R"), "analysis.R")
})

test_that("script_name_from_path strips directory and extension", {
  expect_equal(script_name_from_path("dir/sub/analysis.R"), "analysis")
  expect_equal(script_name_from_path("report.qmd"), "report")
  expect_equal(script_name_from_path("report.rmarkdown"), "report")
  expect_equal(script_name_from_path("report.knit.md"), "report")
  expect_null(script_name_from_path(character(0)))
  expect_null(script_name_from_path(""))
})

test_that("Quarto environment variable is used first", {
  withr::local_envvar(QUARTO_DOCUMENT_FILE = "report.qmd")
  expect_equal(get_current_script_path(only_filename = TRUE), "report.qmd")
})

test_that("missing script name gives NULL or an error depending on the argument", {
  withr::local_envvar(QUARTO_DOCUMENT_FILE = NA)
  skip_if(!is.null(find_script_path()), "A script path is available in this session")
  expect_null(get_current_script_path(throw_error_if_missing = FALSE))
  expect_error(get_current_script_path(), "Unable to determine")
})

test_that("filename has no leading underscore when script name is unavailable", {
  skip_if_not_installed("ggplot2")
  withr::local_envvar(QUARTO_DOCUMENT_FILE = NA)
  skip_if(!is.null(find_script_path()), "A script path is available in this session")
  dir <- withr::local_tempdir()
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
  f <- suppressMessages(save_plot_with_metadata("scatter", plot = p, save_dir = dir))
  expect_false(startsWith(basename(f), "_"))
  expect_true(startsWith(basename(f), "scatter_"))
})
