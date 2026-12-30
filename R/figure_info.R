#' Add figure information as a caption to a ggplot
#'
#' Adds the creation date, the name of the current R script and, optionally,
#' the R version as a caption to a ggplot.
#'
#' If the plot already has a caption, for example set with
#' [ggplot2::labs()], the figure information is appended below the existing
#' caption and nothing is overwritten. Add `figure_info()` after the caption
#' is set: a later call to `labs(caption = ...)` replaces the whole caption,
#' including the figure information.
#'
#' @param custom_text Optional. A string of custom text placed at the beginning
#'   of the figure information.
#' @param include_r_version Optional. A logical indicating whether to include R
#'   version information in the caption. Defaults to TRUE.
#' @param datetime_format Optional. A string defining the date and time format
#'   for the caption. Defaults to "%d.%m.%Y %X".
#' @return A `figure_info` object that can be added to a ggplot object.
#' @import ggplot2
#'
#' @examples
#' library(ggplot2)
#' library(gecko.utils)
#'
#' # Create a simple ggplot with r-version and datetime and R script name
#' ggplot(mtcars, aes(x = wt, y = mpg)) +
#' geom_point() +
#' figure_info()
#'
#' # Create a simple ggplot with additional custom text
#' ggplot(mtcars, aes(x = wt, y = mpg)) +
#' geom_point() +
#' figure_info(custom_text = "Data source: mtcars")
#'
#' # An existing caption is kept; the figure information is appended
#' ggplot(mtcars, aes(x = wt, y = mpg)) +
#' geom_point() +
#' labs(caption = "Data from the 1974 Motor Trend US magazine.") +
#' figure_info()
#'
#' @export
figure_info <- function(custom_text = NULL, include_r_version = TRUE, datetime_format = "%d.%m.%Y %X") {
  # Get the current date and time formatted as per the argument
  current_datetime <- format(Sys.time(), datetime_format)

  # Get the script name using the helper function, fallback if path is unavailable
  script_name <- tryCatch({
    get_current_script_path(only_filename = TRUE)
  }, error = function(e) {
    "Unknown script"
  })

  # Get R version info, clean the string to avoid duplication
  r_version_info <- if (include_r_version) {
    r_version <- utils::sessionInfo()$R.version$version.string
    # Remove the redundant "R version" part
    sub("^R version ", "", r_version)
  } else {
    NULL
  }

  # Construct the caption text
  caption_text <- paste0(
    if (!is.null(custom_text)) paste0(custom_text, "\n") else "",
    if (!is.null(r_version_info)) paste0("R Version: ", r_version_info, "\n") else "",
    "Figure created on: ", current_datetime,
    "\nR Script: ", script_name
  )

  # Return a structure for use in ggplot_add
  structure(list(caption_text = caption_text), class = "figure_info")
}

#' @importFrom ggplot2 ggplot_add
#' @export
ggplot_add.figure_info <- function(object, plot, ...) {
  existing <- plot$labels$caption
  caption <- if (is.character(existing) && length(existing) == 1L &&
                 nzchar(existing)) {
    paste(existing, object$caption_text, sep = "\n")
  } else {
    object$caption_text
  }

  plot +
    ggplot2::labs(caption = caption) +
    ggplot2::theme(
      plot.caption = ggplot2::element_text(margin = ggplot2::margin(t = 10))
    )
}
