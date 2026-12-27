#' Apply the Gecko plot style
#'
#' Applies [theme_gecko()], [guides_gecko()] and, by default,
#' [figure_info()]. An existing caption is kept.
#'
#' @param ... Named arguments passed to [theme_gecko()].
#' @param figure_info Whether to add figure information as a caption.
#' @param figure_info_args Named arguments passed to [figure_info()].
#' @param minor_ticks Whether default axis guides draw minor ticks.
#' @param cap Axis line cap passed to [guides_gecko()].
#' @return A plot addition.
#' @export
#' @examples
#' p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
#'   ggplot2::geom_point()
#' p + style_gecko()
#' p + style_gecko(mode = "dark", figure_info = FALSE)
style_gecko <- function(
    ...,
    figure_info = TRUE,
    figure_info_args = list(),
    minor_ticks = TRUE,
    cap = c("none", "upper", "lower", "both")) {
  if (!is.logical(figure_info) ||
      length(figure_info) != 1L ||
      is.na(figure_info)) {
    stop("`figure_info` must be TRUE or FALSE.", call. = FALSE)
  }

  arg_names <- names(figure_info_args)
  if (!is.list(figure_info_args) ||
      (length(figure_info_args) > 0L &&
        (is.null(arg_names) || anyNA(arg_names) ||
          any(!nzchar(arg_names)) || anyDuplicated(arg_names)))) {
    stop("`figure_info_args` must be a named list.", call. = FALSE)
  }

  structure(
    list(
      theme = theme_gecko(...),
      guides = guides_gecko(minor_ticks = minor_ticks, cap = match.arg(cap)),
      add_info = figure_info,
      info_args = figure_info_args
    ),
    class = "gecko_style"
  )
}

#' @importFrom ggplot2 ggplot_add
#' @export
ggplot_add.gecko_style <- function(object, plot, ...) {
  plot <- plot + object$theme + object$guides

  if (object$add_info && is.null(plot$labels$caption)) {
    info <- do.call(figure_info, object$info_args)
    plot <- plot + ggplot2::labs(caption = info$caption_text)
  }

  plot
}
