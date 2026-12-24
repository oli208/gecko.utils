# Session state (used to show hints only once per session)
.gecko_state <- new.env(parent = emptyenv())

#' Get the full path or filename of the currently running script
#'
#' Tries several sources in a fixed order and returns the first match:
#' 1. the Quarto environment variable `QUARTO_DOCUMENT_FILE` (file name only),
#' 2. the document currently rendered by knitr (`knitr::current_input()`),
#' 3. the file run via `source()` or `Rscript`,
#' 4. the active editor tab in RStudio (interactive sessions only).
#'
#' The RStudio editor is checked last on purpose: when a script is started via
#' `source()` while another tab is active, the active tab would be wrong.
#'
#' @param only_filename Logical; if `TRUE`, only the filename (not the full path) is returned. Defaults to `FALSE`.
#' @param throw_error_if_missing Logical; if `TRUE`, throws an error if the path cannot be determined. If `FALSE`, returns `NULL`. Defaults to `TRUE`.
#' @return A string with either the full path or just the filename of the current script, based on `only_filename`.
#' @details Returns `NULL` if the script path cannot be determined and `throw_error_if_missing` is `FALSE`.
#'   For Quarto documents the file name refers to the rendered document and may carry the extension `.rmarkdown`.
#' @importFrom rstudioapi getActiveDocumentContext isAvailable
#' @examples
#' get_current_script_path(throw_error_if_missing = FALSE)
#' get_current_script_path(only_filename = TRUE, throw_error_if_missing = FALSE)
#' @export
get_current_script_path <- function(only_filename = FALSE, throw_error_if_missing = TRUE) {
    path <- find_script_path()

    if (is.null(path)) {
        if (throw_error_if_missing) {
            stop("Unable to determine the script file path. This may happen if the code is run from the console or an unsaved document.",
                 call. = FALSE)
        }
        return(NULL)
    }

    if (only_filename) basename(path) else path
}

# Try each source in order, return the first usable path or NULL
find_script_path <- function() {
    sources <- list(
        function() Sys.getenv("QUARTO_DOCUMENT_FILE", unset = NA_character_),
        function() {
            if (isTRUE(getOption("knitr.in.progress")) && requireNamespace("knitr", quietly = TRUE)) {
                knitr::current_input()
            }
        },
        function() this_file(),
        function() {
            if (interactive() && rstudioapi::isAvailable()) {
                rstudioapi::getActiveDocumentContext()$path
            }
        }
    )

    for (get_path in sources) {
        path <- clean_script_path(tryCatch(get_path(), error = function(e) NULL))
        if (!is.null(path)) return(path)
    }
    NULL
}

# Path of the file run via Rscript (--file=) or source() (variable `ofile`
# in the frame of source()). Returns NULL if neither applies.
this_file <- function() {
    args <- commandArgs(trailingOnly = FALSE)
    file_arg <- sub("^--file=", "", args[grepl("^--file=", args)])
    if (length(file_arg) == 1L) return(file_arg)

    for (env in rev(sys.frames())) {
        ofile <- get0("ofile", envir = env, inherits = FALSE)
        if (is.character(ofile) && length(ofile) == 1L) return(ofile)
    }
    NULL
}

# Return a single non-empty string or NULL (handles NULL, NA, character(0), "")
clean_script_path <- function(x) {
    if (is.null(x) || length(x) != 1L || is.na(x) || !nzchar(x)) return(NULL)
    x
}

# Script name without directory and extension (also for .rmarkdown / .knit.md)
script_name_from_path <- function(path) {
    path <- clean_script_path(path)
    if (is.null(path)) return(NULL)
    name <- tools::file_path_sans_ext(basename(path))
    name <- sub("\\.knit$", "", name)
    if (!nzchar(name)) NULL else name
}
