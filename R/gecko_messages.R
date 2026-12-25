# Informational messages of the package. They can be silenced for the whole
# session with options(gecko.utils.quiet = TRUE) or gecko_config(quiet = TRUE).
gecko_message <- function(...) {
    if (isTRUE(getOption("gecko.utils.quiet", FALSE))) {
        return(invisible(NULL))
    }
    message(...)
}
