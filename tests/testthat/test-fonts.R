test_that("theme_gecko() can be exported with the default pdf() device", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
    ggplot2::geom_point() +
    ggplot2::labs(title = "y-axis -1", x = expression(N[-1]^2)) +
    theme_gecko()

  path <- tempfile(fileext = ".pdf")
  on.exit(unlink(path), add = TRUE)

  suppressMessages(
    ggplot2::ggsave(path, p, device = grDevices::pdf, width = 6, height = 4)
  )

  testthat::expect_true(file.exists(path))
  testthat::expect_gt(file.size(path), 0)
})

test_that("gecko_register_pdf_fallback() registers a family only once", {
  family <- "Gecko Test Family"
  suppressMessages(first <- gecko_register_pdf_fallback(family))
  second <- gecko_register_pdf_fallback(family)

  testthat::expect_true(first)
  testthat::expect_false(second)
  testthat::expect_true(family %in% base::names(grDevices::pdfFonts()))
})
