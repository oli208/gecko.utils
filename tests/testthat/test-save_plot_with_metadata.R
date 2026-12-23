test_that("failed export keeps the existing latest file", {
  skip_if_not_installed("ggplot2")
  dir <- withr::local_tempdir()
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()

  f <- save_plot_with_metadata("scatter", plot = p, save_dir = dir,
                               prefix = FALSE, preserve_latest = TRUE)
  before <- tools::md5sum(f)

  expect_error(
    save_plot_with_metadata("scatter", plot = p, save_dir = dir, prefix = FALSE,
                            preserve_latest = TRUE, width = -1)
  )
  expect_true(file.exists(f))
  expect_equal(unname(tools::md5sum(f)), unname(before))
  expect_length(list.files(file.path(dir, "latest"), all.files = TRUE, no.. = TRUE), 1)
})

test_that("preserve_latest archives once per timestamp", {
  skip_if_not_installed("ggplot2")
  dir <- withr::local_tempdir()
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
  for (i in 1:3) {
    suppressMessages(save_plot_with_metadata("scatter", plot = p, save_dir = dir,
                     prefix = FALSE, preserve_latest = TRUE))
  }
  expect_length(list.files(file.path(dir, "archive")), 1)
})
