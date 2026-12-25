.onAttach <- function(libname, pkgname) {
    if (isTRUE(getOption("gecko.utils.quiet", FALSE))) {
        return(invisible(NULL))
    }

    version <- as.character(utils::packageVersion(pkgname))
    savepath <- getOption("gecko.utils.savepath")
    filetype <- getOption("gecko.utils.filetype", "png")

    path_line <- if (is.null(savepath)) {
        "not set (use gecko_config() to set one)"
    } else {
        savepath
    }

    packageStartupMessage(sprintf("gecko.utils %s\n  savepath: %s\n  filetype: %s",
                                  version, path_line, filetype))
}
