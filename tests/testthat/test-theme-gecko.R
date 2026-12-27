gecko_test_plot <- function() {
  ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
    ggplot2::geom_point()
}

gecko_has_axis <- function(plot, side) {
  table <- ggplot2::ggplotGrob(plot)
  axis <- grepl(paste0("^axis-", side, "($|-)"), table$layout$name)
  any(vapply(
    table$grobs[axis],
    function(x) !inherits(x, "zeroGrob"),
    logical(1)
  ))
}

test_that("theme_gecko can be used as the global theme", {
  old <- ggplot2::theme_get()
  on.exit(ggplot2::theme_set(old), add = TRUE)
  expect_no_error(ggplot2::theme_set(theme_gecko()))
  expect_equal(ggplot2::theme_get()$plot.title$size, 18)
  expect_null(gecko_test_plot()$labels$caption)
})

test_that("the scale's explicit y guide takes precedence in both orders", {
  p <- gecko_test_plot()
  right <- ggplot2::scale_y_continuous(
    guide = ggplot2::guide_axis(position = "right", minor.ticks = FALSE)
  )
  reference <- p + right + ggplot2::guides(
    x = ggplot2::guide_axis(minor.ticks = TRUE)
  )

  for (plot in list(
    p + right + style_gecko(figure_info = FALSE),
    p + style_gecko(figure_info = FALSE) + right
  )) {
    expect_true(gecko_has_axis(plot, "r"))
    expect_false(gecko_has_axis(plot, "l"))
    expect_equal(
      ggplot2::get_guide_data(plot, "y"),
      ggplot2::get_guide_data(reference, "y")
    )
    expect_equal(
      ggplot2::get_guide_data(plot, "x"),
      ggplot2::get_guide_data(reference, "x")
    )
  }
})

test_that("explicit guides and disabled guides take precedence", {
  p <- gecko_test_plot()
  explicit <- ggplot2::guides(
    x = ggplot2::guide_axis(minor.ticks = FALSE),
    y = "none"
  )
  reference <- p + explicit

  for (plot in list(p + explicit + guides_gecko(),
                    p + guides_gecko() + explicit)) {
    expect_equal(
      ggplot2::get_guide_data(plot, "x"),
      ggplot2::get_guide_data(reference, "x")
    )
    expect_false(gecko_has_axis(plot, "l"))
    expect_false(gecko_has_axis(plot, "r"))
  }
})

test_that("style_gecko adds optional figure information", {
  p <- gecko_test_plot()
  styled <- p + style_gecko(
    figure_info_args = list(
      custom_text = "Source: mtcars",
      include_r_version = FALSE
    )
  )

  expect_match(styled$labels$caption, "Source: mtcars", fixed = TRUE)
  expect_false(grepl("R Version:", styled$labels$caption, fixed = TRUE))
  expect_null((p + style_gecko(figure_info = FALSE))$labels$caption)
})

test_that("style_gecko does not overwrite existing captions", {
  p <- gecko_test_plot()
  caption <- ggplot2::labs(caption = "My caption")

  expect_identical((p + caption + style_gecko())$labels$caption, "My caption")
  expect_identical((p + style_gecko() + caption)$labels$caption, "My caption")
  expect_warning(p + caption + figure_info(), "did not overwrite")
})
