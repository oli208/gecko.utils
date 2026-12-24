png_dim <- function(path) {
  bytes <- readBin(path, "raw", 24)
  c(width  = sum(as.integer(bytes[17:20]) * 256^(3:0)),
    height = sum(as.integer(bytes[21:24]) * 256^(3:0)))
}

simple_plot <- function() {
  ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
}

test_that("from_inches is the inverse of to_inches", {
  for (u in c("in", "cm", "mm", "px")) {
    expect_equal(to_inches(from_inches(6, u, 300), u, 300), 6)
  }
})

test_that("default size is 8 x 6 inches regardless of units", {
  skip_if_not_installed("ggplot2")
  for (u in c("in", "cm", "mm")) {
    f <- withr::local_tempfile(fileext = ".png")
    save_plot(f, plot_obj = simple_plot(), filetype = "png", units = u, dpi = 100)
    expect_equal(unname(png_dim(f)), c(800, 600), info = paste("units =", u))
  }
})

test_that("explicit pixel size is respected (issue #30)", {
  skip_if_not_installed("ggplot2")
  f <- withr::local_tempfile(fileext = ".png")
  save_plot(f, plot_obj = simple_plot(), filetype = "png",
            width = 400, height = 300, units = "px", dpi = 100)
  expect_equal(unname(png_dim(f)), c(400, 300))
})
