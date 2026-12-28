#' Apply the Gecko plot style
#'
#' Applies [theme_gecko()] and [guides_gecko()] to a plot. Figure information
#' is not part of the style; add it separately with [figure_info()].
#'
#' @param ... Named arguments passed to [theme_gecko()].
#' @param minor_ticks Whether default axis guides draw minor ticks.
#' @return A plot addition.
#' @export
#' @examples
#' p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
#'   ggplot2::geom_point()
#' p + style_gecko()
#' p + style_gecko(mode = "dark") + figure_info()
style_gecko <- function(..., minor_ticks = TRUE) {
  structure(
    list(
      theme = theme_gecko(...),
      guides = guides_gecko(minor_ticks = minor_ticks)
    ),
    class = "gecko_style"
  )
}

#' @importFrom ggplot2 ggplot_add
#' @export
ggplot_add.gecko_style <- function(object, plot, ...) {
  plot + object$theme + object$guides
}
