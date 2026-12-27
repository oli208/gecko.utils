test_that("the Gecko style renders the reference plots", {
  skip_if_not_installed("vdiffr")

  d <- transform(mtcars, cylinders = factor(cyl), centered = mpg - mean(mpg))

  base <- ggplot2::ggplot(d, ggplot2::aes(wt, mpg)) +
    ggplot2::geom_point() +
    ggplot2::labs(title = "Fuel economy", x = "Weight", y = "MPG")

  plots <- list(
    standard = base,
    facets = base + ggplot2::facet_wrap(~cylinders),
    legend = ggplot2::ggplot(
      d, ggplot2::aes(wt, mpg, colour = cylinders)
    ) + ggplot2::geom_point(),
    negative = ggplot2::ggplot(d, ggplot2::aes(wt, centered)) +
      ggplot2::geom_point(),
    secondary_axis = base + ggplot2::scale_y_continuous(
      sec.axis = ggplot2::dup_axis(name = "MPG")
    )
  )

  for (name in names(plots)) {
    vdiffr::expect_doppelganger(
      paste("gecko", name),
      plots[[name]] + style_gecko(title_size = 20, figure_info = FALSE)
    )
  }
})
