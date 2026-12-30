#' Gecko theme for ggplot2
#'
#' Returns a complete theme without adding guides or figure information.
#' Use [style_gecko()] to add the theme, guide defaults and an optional
#' figure caption to an individual plot.
#'
#' The theme also sets the default colour and fill palettes and the accent
#' colour (for example for smoothing lines). They depend on `mode`: the light
#' and the dark mode each have their own palettes and accent. The discrete
#' palettes have six colours. If a plot needs more groups, the colours are
#' repeated and a warning is shown. Explicit scales such as
#' [ggplot2::scale_colour_manual()] take precedence over the theme palettes.
#'
#' The default font family is determined by the graphics device. Text
#' metrics can differ between devices, so PNG and PDF need not look identical.
#'
#' @param title_size Plot title size in points.
#' @param subtitle_size Plot subtitle size in points.
#' @param caption_size Plot caption size in points.
#' @param axis_title_size Axis and legend title size in points.
#' @param axis_text_size Axis and legend text size in points.
#' @param mode Colour mode: `"light"` or `"dark"`. It selects the default
#'   palettes and accent colour.
#' @param accent Optional accent colour passed to [ggplot2::theme_linedraw()].
#'   Defaults to the accent of the selected mode. This does not install a
#'   colour or fill scale.
#' @param palette_discrete Optional character vector of colours for discrete
#'   colour and fill scales. Defaults to the gecko palette of the selected mode.
#' @param palette_continuous Optional character vector of colours for
#'   continuous colour and fill scales. Defaults to the gecko palette of the
#'   selected mode.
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
    accent = NULL,
    palette_discrete = NULL,
    palette_continuous = NULL) {
  mode <- match.arg(mode)
  ink <- if (mode == "dark") "#F2F2F2" else "#000000"
  paper <- if (mode == "dark") "#191919" else "#FFFFFF"
  defaults <- gecko_palettes[[mode]]

  if (is.null(palette_discrete)) {
    palette_discrete <- defaults$discrete
  }
  if (is.null(palette_continuous)) {
    palette_continuous <- defaults$continuous
  }
  if (is.null(accent)) {
    accent <- defaults$accent
  }
  gecko_check_colours(palette_discrete, "palette_discrete")
  gecko_check_colours(palette_continuous, "palette_continuous")
  gecko_check_colours(accent, "accent")
  discrete <- gecko_palette_discrete(palette_discrete)

  base <- ggplot2::theme_linedraw(ink = ink, paper = paper, accent = accent)

  ggplot2::`%+replace%`(
    base,
    ggplot2::theme(
      panel.grid.major = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      plot.title = ggplot2::element_text(
        size = title_size, face = "bold", hjust = 0, vjust = 2
      ),
      plot.subtitle = ggplot2::element_text(
        size = subtitle_size, hjust = 0, margin = ggplot2::margin(b = 10)
      ),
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
      strip.placement = "outside",
      palette.colour.discrete = discrete,
      palette.fill.discrete = discrete,
      palette.colour.continuous = palette_continuous,
      palette.fill.continuous = palette_continuous
    )
  )
}
