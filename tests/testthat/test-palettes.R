palette_test_plot <- function(n) {
  df <- data.frame(x = seq_len(n), y = seq_len(n), g = factor(seq_len(n)))
  ggplot2::ggplot(df, ggplot2::aes(x, y, colour = g)) +
    ggplot2::geom_point()
}

light <- gecko_palettes$light
dark <- gecko_palettes$dark

test_that("the discrete palette comes from the theme", {
  p <- palette_test_plot(3) + theme_gecko()
  expect_equal(toupper(ggplot2::layer_data(p)$colour), light$discrete[1:3])
})

test_that("the dark mode uses the dark discrete palette", {
  p <- palette_test_plot(3) + theme_gecko(mode = "dark")
  expect_equal(toupper(ggplot2::layer_data(p)$colour), dark$discrete[1:3])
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
  expect_equal(cols, rep_len(light$discrete, 8))
})

test_that("the continuous palettes start and end with the mode colours", {
  df <- data.frame(x = 1:10, y = 1:10)
  for (mode in c("light", "dark")) {
    pal <- gecko_palettes[[mode]]$continuous
    p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = y)) +
      ggplot2::geom_point() +
      theme_gecko(mode = mode)
    cols <- tolower(ggplot2::layer_data(p)$colour)
    expect_equal(cols[1], tolower(pal[1]), info = mode)
    expect_equal(cols[10], tolower(pal[length(pal)]), info = mode)
  }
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
  expect_error(theme_gecko(accent = "notacolour"), "invalid colours")
})

test_that("the accent depends on the mode and can be overridden", {
  smooth_colour <- function(...) {
    p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
      ggplot2::geom_smooth(method = "lm", formula = y ~ x, se = FALSE) +
      theme_gecko(...)
    tolower(ggplot2::layer_data(p, 1)$colour[1])
  }
  expect_equal(smooth_colour(), tolower(light$accent))
  expect_equal(smooth_colour(mode = "dark"), tolower(dark$accent))
  expect_equal(smooth_colour(accent = "#00AA00"), "#00aa00")
})
