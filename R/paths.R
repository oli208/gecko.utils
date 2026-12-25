# Is the path absolute? (Unix, home directory and Windows drive letters)
gecko_is_absolute <- function(path) {
    startsWith(path, "/") || startsWith(path, "~") || grepl("^[A-Za-z]:", path)
}

# Resolve a configured save path: relative paths are interpreted relative to
# the project root (independent of the working directory). Outside a project
# the path stays relative to the working directory.
gecko_resolve_path <- function(path) {
    if (is.null(path) || gecko_is_absolute(path)) {
        return(path)
    }
    root <- gecko_project_root()
    if (is.null(root)) {
        return(path)
    }
    file.path(root, path)
}

# Default for `save_dir` in save_plot_with_metadata(): the configured
# `gecko.utils.savepath` (resolved from the project root) or the working
# directory.
gecko_default_save_dir <- function() {
    path <- getOption("gecko.utils.savepath")
    if (is.null(path)) {
        return("./")
    }
    gecko_resolve_path(path)
}
