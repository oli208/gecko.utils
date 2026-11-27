test_that("resolve_device() selects cairo_pdf for PDF and defers otherwise", {
  testthat::skip_if_not(isTRUE(grDevices::capabilities("cairo")))
  suppressWarnings(
    testthat::expect_identical(resolve_device("pdf"), grDevices::cairo_pdf)
  )
  testthat::expect_null(resolve_device("png"))
  testthat::expect_identical(resolve_device("pdf", device = "svg"), "svg")
})

test_that("PDF export embeds the font and keeps hyphenated text", {
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("pdftools")
  testthat::skip_if_not(isTRUE(grDevices::capabilities("cairo")))
  testthat::skip_if_not(gecko_font_installed("Noto Sans"), "Noto Sans is not installed.")

  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
    ggplot2::geom_point() +
    ggplot2::labs(title = "y-axis -1") +
    theme_gecko()

  path <- tempfile(fileext = ".pdf")
  on.exit(unlink(path), add = TRUE)
  save_plot(path, plot_obj = p, filetype = "pdf", width = 6, height = 4)

  fonts <- pdftools::pdf_fonts(path)
  testthat::expect_true(any(grepl("NotoSans", fonts$name)))
  testthat::expect_true(all(fonts$embedded))
  testthat::expect_match(pdftools::pdf_text(path), "y-axis", fixed = TRUE)
})
