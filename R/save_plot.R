#' Helper function to save ggplot or base R plots
#'
#' Saves a plot (ggplot2 or base R) to a file. PDF output is written with
#' `grDevices::cairo_pdf()`, which supports the full Unicode range (e.g. the
#' typographic minus sign U+2212 used in axis labels). The default
#' `grDevices::pdf()` device uses Type 1 fonts and cannot render such glyphs.
#'
#' @param full_path The full file path where the plot will be saved.
#' @param plot_obj The plot object for ggplot2 (if applicable).
#' @param print_from_device A logical indicating whether to save the plot from the current device (for base R plots).
#' @param filetype The file type to save the plot. For base R plots, use "png", "pdf", "jpeg" or "tiff". For ggplot2 plots, "svg" is also possible (requires svglite).
#' @param width,height Plot size in `units`. If `NULL`, the default size of
#'   8 x 6 inches is used, independent of `units` (so the physical size stays
#'   the same when only `units` is changed).
#' @param dpi Resolution for raster formats.
#' @param units One of `"in"`, `"cm"`, `"mm"`, `"px"`.
#' @param device Optional graphics device (function or string) passed to
#'   `ggplot2::ggsave()`. If `NULL`, a suitable device is chosen automatically.
#' @param ... Additional arguments passed to the ggsave function (for ggplot) or the base R device.
#' @importFrom grDevices dev.copy dev.off dev.copy2pdf pdf png
#' @return The full path of the saved file.
#' @noRd
save_plot <- function(full_path, plot_obj = NULL,
                      print_from_device = FALSE,
                      filetype = "png",
                      width = NULL,
                      height = NULL,
                      dpi = 300,
                      units = c("in", "cm", "mm", "px"),
                      device = NULL,
                      ...) {

    units <- match.arg(units)

    # Sizes are handled in inches internally. The default is exactly 8 x 6
    # inches, which avoids rounding errors from converting back and forth.
    width_in  <- if (is.null(width))  8 else to_inches(width, units, dpi)
    height_in <- if (is.null(height)) 6 else to_inches(height, units, dpi)

    if (print_from_device) {
        if (grDevices::dev.cur() == 1) {
            stop("No open graphics device to copy from. Create a plot on a device first, ",
                 "or set print_from_device = FALSE and pass a plot object.", call. = FALSE)
        }
    }

    if (!print_from_device) {
        if (is.null(plot_obj)) {
            plot_obj <- ggplot2::last_plot()
            if (is.null(plot_obj)) {
                stop("No ggplot object provided and no last ggplot found.", call. = FALSE)
            }
        }

        ggplot2::ggsave(
            filename = full_path,
            plot     = plot_obj,
            device   = resolve_device(filetype, device),
            width    = width_in,
            height   = height_in,
            units    = "in",
            dpi      = dpi,
            ...
        )

    } else if (filetype %in% c("png", "jpeg", "tiff")) {
        raster_device <- switch(filetype,
            png  = grDevices::png,
            jpeg = grDevices::jpeg,
            tiff = grDevices::tiff
        )
        grDevices::dev.copy(
            raster_device,
            filename = full_path,
            width    = to_pixels(width_in, "in", dpi),
            height   = to_pixels(height_in, "in", dpi),
            res      = dpi,
            ...
        )
        grDevices::dev.off()

    } else if (filetype == "pdf") {
        check_cairo_available()
        # cairo_pdf() uses `filename`, whereas pdf() uses `file`
        grDevices::dev.copy(
            grDevices::cairo_pdf,
            filename = full_path,
            width    = width_in,
            height   = height_in,
            ...
        )
        grDevices::dev.off()

    } else {
        stop("Unsupported file type for base R plots: ", filetype, call. = FALSE)
    }

    full_path
}

# Choose the graphics device for a file type: PDF always uses cairo_pdf(),
# SVG needs svglite, all other formats are left to ggplot2::ggsave().
resolve_device <- function(filetype, device = NULL) {
    if (!is.null(device)) {
        return(device)
    }
    if (identical(filetype, "pdf")) {
        check_cairo_available()
        return(grDevices::cairo_pdf)
    }
    if (identical(filetype, "svg")) {
        check_svglite_available()
    }
    NULL
}

check_cairo_available <- function() {
    if (!isTRUE(base::capabilities("cairo"))) {
        stop("PDF export requires Cairo support, which is not available in this R build. ",
             "Pass a custom `device` to override.", call. = FALSE)
    }
    invisible(TRUE)
}

# Convert width/height to inches (used for PDF output and px conversion)
to_inches <- function(value, units, dpi) {
    switch(units,
        "in" = value,
        "cm" = value / 2.54,
        "mm" = value / 25.4,
        "px" = value / dpi,
        stop("Unknown units in to_inches(): ", units, call. = FALSE)
    )
}

# Convert width/height to pixels (used for raster output)
to_pixels <- function(value, units, dpi) {
    if (units == "px") return(round(value))
    round(to_inches(value, units, dpi) * dpi)
}
