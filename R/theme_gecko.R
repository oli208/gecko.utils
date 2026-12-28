#' Gecko theme for ggplot2
#'
#' Returns a complete theme without adding guides or figure information.
#' Use [style_gecko()] to add the theme, guide defaults and an optional
#' figure caption to an individual plot.
#'
#' The default font family is determined by the graphics device. Text
#' metrics can differ between devices, so PNG and PDF need not look identical.
#'
#' @param title_size Plot title size in points.
#' @param subtitle_size Plot subtitle size in points.
#' @param caption_size Plot caption size in points.
#' @param axis_title_size Axis and legend title size in points.
#' @param axis_text_size Axis and legend text size in points.
#' @param mode Colour mode: `"light"` or `"dark"`.
#' @param accent Optional accent colour passed to [ggplot2::theme_linedraw()].
#'   This does not install a colour or fill scale.
#'
#' @return A complete ggplot2 theme.
#' @export
#' @examples
#' old_theme <- ggplot2::theme_set(theme_gecko())
#' ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
#'   ggplot2::geom_point()
#' ggplot2::theme_set(old_theme)
theme_gecko <- function(
    title_size = 16,
    subtitle_size = 14,
    caption_size = 9,
    axis_title_size = 12,
    axis_text_size = 11,
    mode = c("light", "dark"),
    accent = NULL) {
  mode <- match.arg(mode)
  ink <- if (mode == "dark") "#F2F2F2" else "#000000"
  paper <- if (mode == "dark") "#191919" else "#FFFFFF"

  args <- list(ink = ink, paper = paper)
  if (!is.null(accent)) {
    args$accent <- accent
  }
  base <- do.call(ggplot2::theme_linedraw, args)

  ggplot2::`%+replace%`(
    base,
    ggplot2::theme(
      panel.grid.major = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      plot.title = ggplot2::element_text(
        size = title_size, face = "bold", hjust = 0, vjust = 2
      ),
      plot.subtitle = ggplot2::element_text(size = subtitle_size),
      plot.caption = ggplot2::element_text(
        size = caption_size, hjust = 0, margin = ggplot2::margin(t = 10)
      ),
      axis.title = ggplot2::element_text(size = axis_title_size),
      axis.text = ggplot2::element_text(size = axis_text_size),
      axis.ticks.length = ggplot2::unit(5, "pt"),
      axis.minor.ticks.length = ggplot2::rel(0.6),
      legend.text = ggplot2::element_text(size = axis_text_size),
      legend.title = ggplot2::element_text(size = axis_title_size),
      strip.background = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(
        colour = ink, face = "bold", size = axis_title_size, vjust = 1
      ),
      strip.placement = "outside"
    )
  )
}
