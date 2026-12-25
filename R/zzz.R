# Text of the startup message, or NULL if nothing should be shown.
# Nothing is shown in non-interactive sessions (Rscript, knitr, Quarto) or
# if the package is set to quiet.
gecko_startup_message <- function(version, interactive = base::interactive()) {
    if (!interactive || isTRUE(getOption("gecko.utils.quiet", FALSE))) {
        return(NULL)
    }

    savepath <- getOption("gecko.utils.savepath")
    filetype <- getOption("gecko.utils.filetype", "png")

    if (is.null(savepath)) {
        return(paste0(
            "Welcome to gecko.utils ", version, "!\n",
            "By default, figures are saved in the current folder as ", filetype, " files.\n",
            "To choose a figure folder and a file type, run gecko_config().\n",
            "(To hide this message: suppressPackageStartupMessages(library(gecko.utils)))"
        ))
    }

    sprintf(
        "gecko.utils is ready: figures are saved to \"%s\" as %s files. Change this anytime with gecko_config().",
        savepath, filetype
    )
}

.onAttach <- function(libname, pkgname) {
    msg <- gecko_startup_message(as.character(utils::packageVersion(pkgname)))
    if (!is.null(msg)) {
        packageStartupMessage(msg)
    }
}
