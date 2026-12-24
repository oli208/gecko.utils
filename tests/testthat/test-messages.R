simple_plot <- function() {
  ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
}

test_that("saving reports the path by default", {
  dir <- withr::local_tempdir()
  withr::local_options(gecko.utils.quiet = FALSE)
  expect_message(
    save_plot_with_metadata("p", plot = simple_plot(), save_dir = dir, prefix = FALSE),
    "Saved plot to"
  )
})

test_that("gecko.utils.quiet silences all package messages", {
  dir <- withr::local_tempdir()
  withr::local_options(gecko.utils.quiet = TRUE)
  expect_no_message(
    save_plot_with_metadata("p", plot = simple_plot(), save_dir = dir,
                            prefix = FALSE, preserve_latest = TRUE)
  )
  expect_no_message(
    save_plot_with_metadata("p", plot = simple_plot(), save_dir = dir,
                            prefix = FALSE, preserve_latest = TRUE)
  )
})
