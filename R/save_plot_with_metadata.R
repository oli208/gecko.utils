#' Universal Plot Saving Function with Metadata
#'
#' A flexible function to save plots (ggplot2, base R, etc.) with a customizable filename.
#' The filename includes metadata such as the script name, plot name, and current date.
#' It also supports automatic versioning by maintaining the latest plot version while archiving older versions.
#'
#' Informational messages (saving, archiving) can be silenced with
#' `gecko_config(quiet = TRUE)` or `options(gecko.utils.quiet = TRUE)`.
#'
#' @param plot_name A string for the plot's name, which will be part of the filename.
#' @param plot A ggplot2 plot object. If not provided, defaults to the last ggplot created (`ggplot2::last_plot()`).
#' @param save_dir Base directory for saving the plot. If not given, the path set with
#'   [gecko_config()] (option `gecko.utils.savepath`) is used. A relative path from this
#'   setting is resolved relative to the project root (RStudio project, R package or git
#'   repository), independent of the working directory. Without a setting, the current
#'   directory is used. A `save_dir` that you pass explicitly is interpreted relative to the
#'   working directory, as usual.
#' @param filetype The output file format: `"png"`, `"pdf"`, `"jpeg"`, `"tiff"` or `"svg"`.
#'   `"svg"` requires the svglite package. With `use_device = TRUE` (base R plots)
#'   `"svg"` is not available. Defaults to the option `gecko.utils.filetype` (see
#'   [gecko_config()]), otherwise `"png"`.
#' @param prefix `TRUE` (default) adds the script name as a prefix to the filename (see
#'   [get_current_script_path()] for how it is detected, including Quarto and knitr). A string
#'   is used as a custom prefix. `FALSE` omits the prefix. If the script name cannot be
#'   determined, only `plot_name` is used and a hint is shown once per session.
#' @param timestamp_format The date format used in filenames (default: `"%y%m%d"`).
#'   With `preserve_latest = TRUE` it also names the archive file. Add a time
#'   (e.g. `"%y%m%d_%H%M%S"`) to keep more than one archived version per day.
#' @param preserve_latest Logical. If `TRUE`, the newest export is stored without
#'   a date suffix in `latest_subdir`. The first export of a day moves the previous
#'   file to `archive_subdir` with the current date (one backup per day, i.e. the
#'   state before today's work). Further exports on the same day only overwrite
#'   the latest file. The old file is only replaced after the new export succeeded.
#' @param latest_subdir The subdirectory where the latest version of the plot is stored when `preserve_latest = TRUE`.
#' @param archive_subdir The subdirectory where older versions of the plot are archived when `preserve_latest = TRUE`.
#' @param use_device Logical. If `TRUE`, the function will save from the active graphics device (useful for base R plots).
#' @param ... Further arguments for the export:
#'   * `width`, `height`: plot size in `units`. Default is 8 x 6 inches; the default is
#'     converted if only `units` is changed.
#'   * `units`: one of `"in"` (default), `"cm"`, `"mm"` or `"px"`.
#'   * `dpi`: resolution for raster formats (default 300).
#'   * `device`: optional graphics device (function or string), only used for ggplot2
#'     plots (`use_device = FALSE`). PDF files are written with `grDevices::cairo_pdf()`
#'     unless a device is given. Base R plots (`use_device = TRUE`) ignore this argument.
#'
#'   All other arguments are passed to `ggplot2::ggsave()` (ggplot2 plots) or to the
#'   `png()`/`jpeg()`/`tiff()`/`cairo_pdf()` device (base R plots).
#' @return Returns the full path of the saved plot.
#'
#' @examples
#' \dontrun{
#' library(ggplot2)
#' library(gecko.utils)
#' # Example 1: Save a ggplot2 plot with metadata (scriptname, plot_name, date) in the filename
#' p <- ggplot(mtcars, aes(x = wt, y = mpg)) + geom_point()
#' save_plot_with_metadata(plot = p, plot_name = "mtcars_scatter", save_dir = "figures")
#'
#' # Example 2:  Keep only the latest version, archiving older versions automatically
#' # (useful for workflows with direct linked figures)
#' # The latest version will be stored in the "latest" subdirectory, if there is
#' # an older file with the same name, the old file will be archived.
#' save_plot_with_metadata("mtcars_scatter", save_dir = "figures", preserve_latest = TRUE)
#'
#' # Example 3: Save a plot with custom dimensions
#' save_plot_with_metadata("mtcars_scatter", save_dir = "figures",
#'     width = 15, height = 10, units = "cm")
#'
#' # Example 4: Save a base R plot with a custom filename
#' plot(1:10, 1:10)
#' save_plot_with_metadata("base_r_plot", use_device = TRUE)
#' }
#'
#' @export
save_plot_with_metadata <- function(plot_name, plot = NULL,
                                    save_dir = gecko_default_save_dir(),
                                    filetype = getOption("gecko.utils.filetype", "png"),
                                    prefix = TRUE, timestamp_format = "%y%m%d", preserve_latest = FALSE,
                                    latest_subdir = "latest", archive_subdir = "archive",
                                    use_device = FALSE, ...) {

    check_filetype(filetype, use_device)
    if (filetype == "svg" && is.null(list(...)$device)) {
        check_svglite_available()
    }

    # Normalize and create the main save directory if it doesn't exist
    normalized_save_dir <- normalizePath(save_dir, winslash = "/", mustWork = FALSE)
    if (!dir.exists(normalized_save_dir)) dir.create(normalized_save_dir, recursive = TRUE)

    # Set up directories for the latest and archive paths when preserve_latest is TRUE
    latest_path <- if (preserve_latest) file.path(normalized_save_dir, latest_subdir) else NULL
    archive_path <- if (preserve_latest) file.path(normalized_save_dir, archive_subdir) else NULL

    if (preserve_latest) {
        if (!dir.exists(latest_path)) dir.create(latest_path, recursive = TRUE)
        if (!dir.exists(archive_path)) dir.create(archive_path, recursive = TRUE)
    }

    # Determine the script name prefix (NULL if unavailable)
    script_name <- NULL
    if (is.logical(prefix) && isTRUE(prefix)) {
        script_name <- script_name_from_path(get_current_script_path(throw_error_if_missing = FALSE))
        if (is.null(script_name) && is.null(.gecko_state$script_name_hint_shown)) {
            .gecko_state$script_name_hint_shown <- TRUE
            gecko_message("Script name could not be determined; the filename only contains the plot name. ",
                          "Use `prefix = \"name\"` to set it, or `prefix = FALSE` to silence this hint.")
        }
    } else if (is.character(prefix) && length(prefix) == 1L && nzchar(prefix)) {
        script_name <- prefix
    }

    # If script name is NULL, base_filename is only plot_name
    if (is.null(script_name)) {
        base_filename <- plot_name
    } else {
        base_filename <- paste0(script_name, "_", plot_name)
    }

    current_date <- format(Sys.time(), timestamp_format)

    if (preserve_latest) {
        latest_file <- file.path(latest_path, paste(base_filename, filetype, sep = "."))
        # Write to a temporary file first, so an existing "latest" file
        # survives a failed export
        write_path <- tempfile(pattern = ".gecko_tmp_", tmpdir = latest_path,
                               fileext = paste0(".", filetype))
        on.exit(unlink(write_path), add = TRUE)
    } else {
        latest_file <- NULL
        full_path <- file.path(normalized_save_dir,
                               paste0(base_filename, "_", current_date, ".", filetype))
        write_path <- full_path
    }

    # Use helper function to save plot based on plot type
    save_plot(
        full_path = write_path,
        plot_obj = plot,
        print_from_device = use_device,
        filetype = filetype,
        ...
    )

    if (preserve_latest) {
        # Export succeeded: archive the previous version (max. one per timestamp)
        if (file.exists(latest_file)) {
            archive_file <- file.path(archive_path,
                                      paste0(base_filename, "_", current_date, ".", filetype))
            if (!file.exists(archive_file)) {
                file.rename(latest_file, archive_file)
                gecko_message(sprintf("Archived old version to: %s", archive_file))
            }
        }
        if (!file.rename(write_path, latest_file)) {
            stop("Could not replace the latest file: ", latest_file, call. = FALSE)
        }
        full_path <- latest_file
    }

    gecko_message(sprintf("Saved plot to: %s", full_path))

    # Return the path of the saved plot for logging or further use
    return(full_path)
}
