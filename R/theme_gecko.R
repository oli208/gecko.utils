#' Custom theme for ggplot2
#'
#' A clean, minimalistic ggplot2 theme based on `theme_linedraw()` with
#' adjustable text sizes. The theme does not set any font family, so ggplot2's
#' default font of the active graphics device is used.
#'
#' @param title_size Font size for the plot title. Defaults to 20.
#' @param subtitle_size Font size for the plot subtitle. Defaults to 14.
#' @param caption_size Font size for the plot caption. Defaults to 9.
#' @param axis_title_size Font size for the axis titles. Defaults to 12.
#' @param axis_text_size Font size for the axis text. Defaults to 11.
#'
#' @return A ggplot2 theme object.
#' @import ggplot2
#'
#' @examples
#' library(ggplot2)
#'
#' data <- within(mtcars, {
#'   vs <- factor(vs, labels = c("V-shaped", "Straight"))
#'   am <- factor(am, labels = c("Automatic", "Manual"))
#'   cyl <- factor(cyl)
#'   gear <- factor(gear)
#' })
#'
#' ggplot(data) +
#'   geom_point(aes(x = wt, y = mpg, colour = am)) +
#'   labs(
#'     title = "Fuel economy declines as weight increases",
#'     caption = "Data from the 1974 Motor Trend US magazine.",
#'     x = "Weight (1000 lbs)",
#'     y = "Fuel economy (mpg)",
#'     colour = "Gears"
#'   ) +
#'   theme_gecko()
#'
#' @export
theme_gecko <- function(title_size = 20,
                        subtitle_size = 14,
                        caption_size = 9,
                        axis_title_size = 12,
                        axis_text_size = 11) {
  list(
    ggplot2::guides(
      x = ggplot2::guide_axis(minor.ticks = TRUE),
      y = ggplot2::guide_axis(minor.ticks = TRUE)
    ),
    ggplot2::theme_linedraw() %+replace%
      ggplot2::theme(
        # Grid elements
        panel.grid.major = ggplot2::element_blank(),
        panel.grid.minor = ggplot2::element_blank(),

        # Text elements (no font family: ggplot2 default is used)
        plot.title = ggplot2::element_text(
          size = title_size,
          face = "bold",
          hjust = 0,
          vjust = 2
        ),

        plot.subtitle = ggplot2::element_text(
          size = subtitle_size
        ),

        plot.caption = ggplot2::element_text(
          size = caption_size,
          hjust = 0,
          margin = ggplot2::margin(t = 10)
        ),

        axis.title = ggplot2::element_text(
          size = axis_title_size
        ),

        axis.text = ggplot2::element_text(
          size = axis_text_size
        ),

        axis.ticks.length = ggplot2::unit(5, "pt"),
        axis.minor.ticks.length = ggplot2::rel(0.6),

        legend.text = ggplot2::element_text(
          size = axis_text_size
        ),

        legend.title = ggplot2::element_text(
          size = axis_title_size
        ),

        strip.background = ggplot2::element_blank(),
        strip.text = ggplot2::element_text(
          color = "#000000",
          face = "bold",
          size = axis_title_size,
          vjust = 1
        ),
        strip.placement = "outside"
      )
  )
}
