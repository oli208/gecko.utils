simple_plot <- function() {
  ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
}

test_that("unsupported file types are rejected with the list of allowed types", {
  for (ft in c("eps", "ps", "tex", "wmf", "bmp")) {
    expect_error(check_filetype(ft), "png, pdf, jpeg, tiff, svg")
  }
  expect_error(check_filetype(c("png", "pdf")), "Unsupported")
})

test_that("svg is not available for base R plots", {
  expect_error(check_filetype("svg", use_device = TRUE), "png, pdf, jpeg, tiff")
  expect_silent(check_filetype("jpeg", use_device = TRUE))
})

test_that("svg without svglite gives an installation hint", {
  skip_if(requireNamespace("svglite", quietly = TRUE))
  dir <- withr::local_tempdir()
  expect_error(
    save_plot_with_metadata("p", plot = simple_plot(), save_dir = dir,
                            prefix = FALSE, filetype = "svg"),
    "svglite"
  )
  expect_length(list.files(dir), 0)
})

test_that("svg export works when svglite is installed", {
  skip_if_not_installed("svglite")
  dir <- withr::local_tempdir()
  path <- suppressMessages(
    save_plot_with_metadata("p", plot = simple_plot(), save_dir = dir,
                            prefix = FALSE, filetype = "svg")
  )
  expect_true(file.exists(path))
})

test_that("save_dir and filetype default to the gecko.utils options", {
  dir <- withr::local_tempdir()
  withr::local_options(gecko.utils.savepath = dir, gecko.utils.filetype = "jpeg")
  path <- suppressMessages(
    save_plot_with_metadata("p", plot = simple_plot(), prefix = FALSE)
  )
  expect_equal(normalizePath(dirname(path)), normalizePath(dir))
  expect_match(path, "\\.jpeg$")
})
