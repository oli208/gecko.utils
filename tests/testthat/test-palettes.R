palette_test_plot <- function(n) {
  df <- data.frame(x = seq_len(n), y = seq_len(n), g = factor(seq_len(n)))
  ggplot2::ggplot(df, ggplot2::aes(x, y, colour = g)) +
    ggplot2::geom_point()
}

test_that("the discrete palette comes from the theme", {
  p <- palette_test_plot(3) + theme_gecko()
  expect_equal(toupper(ggplot2::layer_data(p)$colour), gecko_discrete[1:3])
})

test_that("an explicit scale takes precedence over the theme palette", {
  p <- palette_test_plot(3) + theme_gecko() +
    ggplot2::scale_colour_manual(values = rep("#FF0000", 3))
  expect_equal(toupper(ggplot2::layer_data(p)$colour), rep("#FF0000", 3))
})

test_that("colours are repeated with a warning for more than six groups", {
  p <- palette_test_plot(8) + theme_gecko()
  expect_warning(ggplot2::layer_data(p), "colours are repeated")
  cols <- suppressWarnings(toupper(ggplot2::layer_data(p)$colour))
  expect_equal(cols, rep_len(gecko_discrete, 8))
})

test_that("the continuous palette starts and ends with the gecko colours", {
  df <- data.frame(x = 1:10, y = 1:10)
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = y)) +
    ggplot2::geom_point() +
    theme_gecko()
  cols <- tolower(ggplot2::layer_data(p)$colour)
  expect_equal(cols[1], tolower(gecko_continuous[1]))
  expect_equal(cols[10], tolower(gecko_continuous[length(gecko_continuous)]))
})

test_that("custom palettes are used", {
  p <- palette_test_plot(2) +
    theme_gecko(palette_discrete = c("#FF0000", "#00FF00"))
  expect_equal(
    toupper(ggplot2::layer_data(p)$colour),
    c("#FF0000", "#00FF00")
  )
})

test_that("invalid palette colours give an error", {
  expect_error(theme_gecko(palette_discrete = "notacolour"), "invalid colours")
  expect_error(theme_gecko(palette_continuous = 1), "character vector")
})
