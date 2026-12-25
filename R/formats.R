# File types supported by save_plot_with_metadata()
gecko_filetypes <- c("png", "pdf", "jpeg", "tiff", "svg")

# File types that can be copied from an open graphics device (base R plots)
gecko_device_filetypes <- c("png", "pdf", "jpeg", "tiff")

check_filetype <- function(filetype, use_device = FALSE) {
    allowed <- if (use_device) gecko_device_filetypes else gecko_filetypes

    if (!is.character(filetype) || length(filetype) != 1L || !filetype %in% allowed) {
        what <- if (use_device) "Base R plots (`use_device = TRUE`) support" else "Supported file types are"
        stop(sprintf("Unsupported `filetype` '%s'. %s: %s.",
                     paste(filetype, collapse = ", "), what, paste(allowed, collapse = ", ")),
             call. = FALSE)
    }
    invisible(filetype)
}

check_svglite_available <- function() {
    if (!requireNamespace("svglite", quietly = TRUE)) {
        stop("SVG export requires the 'svglite' package. ",
             "Install it with install.packages(\"svglite\") or choose another `filetype`.",
             call. = FALSE)
    }
    invisible(TRUE)
}
