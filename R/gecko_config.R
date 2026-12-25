#' Configure gecko.utils for the current project
#'
#' Shows and sets the package options: the default figure save path, the
#' default file type and whether informational messages are suppressed.
#' Settings are stored as R options and written to the `.Rprofile` of the
#' current project, so they apply again in every new session.
#'
#' @param savepath Character. Directory for saved figures. A relative path is
#'   resolved relative to the project root (RStudio project, R package or git
#'   repository), so it does not depend on the working directory. Absolute
#'   paths are used as they are. Outside a project a relative path refers to
#'   the working directory.
#' @param filetype Character. Default file type, one of `"png"`, `"pdf"`,
#'   `"jpeg"`, `"tiff"` or `"svg"`.
#' @param quiet Logical. If `TRUE`, informational messages from the package
#'   (including the startup message) are suppressed.
#' @param interactive Logical. If `TRUE` (the default in an interactive
#'   session) and no value is given, a menu asks which setting to change.
#'   Every change is applied immediately. With `FALSE`, the current settings
#'   are only shown.
#' @param save_to_project Logical. If `TRUE` (default), the settings are
#'   written to the `.Rprofile` of the current project. With `FALSE` they
#'   apply to the current session only. The `.Rprofile` is always updated
#'   without an additional prompt.
#' @param reset Logical or character. `TRUE` resets all settings to their
#'   defaults, a character vector (e.g. `"savepath"`) resets only those.
#'
#' @return Invisibly, the previous settings as a named list.
#'
#' @examples
#' \dontrun{
#' # Show the current settings
#' gecko_config()
#'
#' # Set the save path and the default file type for the project
#' gecko_config(savepath = "images", filetype = "pdf")
#'
#' # Only for the current session
#' gecko_config(savepath = "images", save_to_project = FALSE)
#'
#' # Back to the defaults
#' gecko_config(reset = TRUE)
#' }
#' @export
gecko_config <- function(savepath,
                         filetype,
                         quiet,
                         interactive = base::interactive(),
                         save_to_project = TRUE,
                         reset = FALSE) {

    specs <- gecko_config_specs()
    old <- gecko_config_current(specs)

    given <- list()
    if (!missing(savepath)) given["savepath"] <- list(savepath)
    if (!missing(filetype)) given["filetype"] <- list(filetype)
    if (!missing(quiet))    given["quiet"]    <- list(quiet)

    if (isTRUE(reset) || is.character(reset)) {
        targets <- if (isTRUE(reset)) names(specs) else reset
        unknown <- setdiff(targets, names(specs))
        if (length(unknown)) {
            stop("Unknown setting(s) to reset: ", paste(unknown, collapse = ", "), ". ",
                 "Available: ", paste(names(specs), collapse = ", "), ".", call. = FALSE)
        }
        for (nm in targets) given[nm] <- list(specs[[nm]]$default)
    }

    if (!length(given) && interactive) {
        gecko_config_show(old, specs)
        gecko_config_menu(specs, save_to_project)
        return(invisible(old))
    }

    if (!length(given)) {
        gecko_config_show(old, specs)
        return(invisible(old))
    }

    new <- old
    for (nm in names(given)) {
        specs[[nm]]$validate(given[[nm]])
        new[nm] <- list(given[[nm]])
    }

    if (save_to_project) {
        gecko_profile_write(new, specs)
    }

    for (nm in names(specs)) {
        value <- new[[nm]]
        do.call(options, stats::setNames(list(value), specs[[nm]]$option))
    }

    gecko_config_show(new, specs)
    invisible(old)
}

# Registry of configurable settings: option name, default and validator.
gecko_config_specs <- function() {
    list(
        savepath = list(
            option   = "gecko.utils.savepath",
            default  = NULL,
            validate = function(value) {
                if (is.null(value)) return(invisible(TRUE))
                if (!is.character(value) || length(value) != 1L || !nzchar(value)) {
                    stop("`savepath` must be a single non-empty string.", call. = FALSE)
                }
                if (grepl("[<>:\"|?*]", sub("^[A-Za-z]:", "", value))) {
                    stop("Invalid `savepath`: ", value, ". Avoid the characters < > : \" | ? *.",
                         call. = FALSE)
                }
                invisible(TRUE)
            }
        ),
        filetype = list(
            option   = "gecko.utils.filetype",
            default  = "png",
            validate = function(value) {
                allowed <- c("png", "pdf", "jpeg", "tiff", "svg")
                if (!is.character(value) || length(value) != 1L || !value %in% allowed) {
                    stop("`filetype` must be one of: ", paste(allowed, collapse = ", "), ".",
                         call. = FALSE)
                }
                invisible(TRUE)
            }
        ),
        quiet = list(
            option   = "gecko.utils.quiet",
            default  = FALSE,
            validate = function(value) {
                if (!is.logical(value) || length(value) != 1L || is.na(value)) {
                    stop("`quiet` must be TRUE or FALSE.", call. = FALSE)
                }
                invisible(TRUE)
            }
        )
    )
}

# Current values of all settings, falling back to the defaults.
gecko_config_current <- function(specs) {
    values <- lapply(specs, function(spec) {
        value <- getOption(spec$option)
        if (is.null(value)) spec$default else value
    })
    names(values) <- names(specs)
    values
}

# Print the settings and mark values that are not set explicitly. A relative
# save path is shown together with the directory it resolves to.
gecko_config_show <- function(values, specs) {
    is_default <- vapply(names(specs), function(nm) {
        is.null(getOption(specs[[nm]]$option))
    }, logical(1))

    format_value <- function(value) {
        if (is.null(value)) return("<not set>")
        if (is.logical(value)) return(as.character(value))
        paste0("\"", value, "\"")
    }

    resolved <- vapply(names(values), function(nm) {
        value <- values[[nm]]
        if (nm != "savepath" || is.null(value)) return("")
        full <- gecko_resolve_path(value)
        if (identical(full, value)) "" else paste0("  -> ", full)
    }, character(1))

    lines <- sprintf("  %-8s %s%s%s",
                     names(values),
                     vapply(values, format_value, character(1)),
                     resolved,
                     ifelse(is_default, "  (default)", ""))
    message("gecko.utils settings\n", paste(lines, collapse = "\n"))
    invisible(values)
}

# Interactive menu. Every change is applied right away by calling
# gecko_config() again, so the menu always shows the current values.
gecko_config_menu <- function(specs, save_to_project) {
    choices <- names(specs)

    apply_change <- function(args) {
        tryCatch(
            do.call(gecko_config,
                    c(args, list(interactive = FALSE, save_to_project = save_to_project))),
            error = function(e) message("Not changed: ", conditionMessage(e))
        )
    }

    repeat {
        current <- gecko_config_current(specs)
        selection <- utils::menu(
            choices = c(
                sprintf("savepath (%s)", if (is.null(current$savepath)) "not set" else current$savepath),
                sprintf("filetype (%s)", current$filetype),
                sprintf("quiet (%s)", current$quiet),
                "reset all settings to defaults",
                "done"
            ),
            title = "Which setting do you want to change?"
        )

        if (selection == 0L || selection == 5L) {
            return(invisible(NULL))
        }

        if (selection <= 3L) {
            nm <- choices[selection]
            value <- tryCatch(
                gecko_config_prompt(nm, current[[nm]]),
                error = function(e) {
                    message(conditionMessage(e))
                    NULL
                }
            )
            if (is.null(value)) next
            apply_change(stats::setNames(list(value), nm))
        } else {
            apply_change(list(reset = TRUE))
        }
    }
}

# Ask for a single value. Returns NULL when the user cancels.
gecko_config_prompt <- function(name, current) {
    if (name == "savepath") {
        path <- readline(sprintf("Directory for figures, relative to the project root [%s]: ",
                                 if (is.null(current)) "not set" else current))
        if (!nzchar(path)) return(NULL)
        full <- gecko_resolve_path(path)
        if (!dir.exists(full)) {
            create <- utils::askYesNo(sprintf("Directory '%s' does not exist. Create it?", full),
                                      default = TRUE)
            if (isTRUE(create)) {
                dir.create(full, recursive = TRUE)
                message("Directory created: ", full)
            } else {
                stop("Directory does not exist and was not created.", call. = FALSE)
            }
        }
        return(path)
    }

    if (name == "filetype") {
        formats <- c("png", "pdf", "jpeg", "tiff", "svg")
        pick <- utils::menu(formats, title = sprintf("Default file type (current: %s)", current))
        if (pick == 0L) return(NULL)
        return(formats[pick])
    }

    if (name == "quiet") {
        answer <- utils::askYesNo("Suppress informational messages?", default = isTRUE(current))
        if (is.na(answer)) return(NULL)
        return(answer)
    }

    NULL
}

# Locate the project root. Returns NULL outside a project.
gecko_project_root <- function() {
    root <- tryCatch(
        rprojroot::find_root(
            rprojroot::is_rstudio_project | rprojroot::is_r_package | rprojroot::is_git_root
        ),
        error = function(e) NULL
    )
    root
}

# Write (or update) the managed block in the project .Rprofile.
gecko_profile_write <- function(values, specs) {
    root <- gecko_project_root()
    if (is.null(root)) {
        stop("No R project found. The settings can only be stored in a project's `.Rprofile`. ",
             "Open an RStudio project, an R package or a git repository, ",
             "or use `save_to_project = FALSE` for session-only settings.", call. = FALSE)
    }

    profile <- file.path(root, ".Rprofile")
    lines <- if (file.exists(profile)) readLines(profile, warn = FALSE) else character()

    # Remove an existing managed block, then rebuild it from the current values
    start <- grep("^# >>> gecko.utils", lines)
    end <- grep("^# <<< gecko.utils", lines)
    if (length(start) && length(end) && end[1] > start[1]) {
        lines <- lines[-seq(start[1], end[1])]
    }

    settings <- vapply(names(specs), function(nm) {
        value <- values[[nm]]
        if (is.null(value)) return(NA_character_)
        formatted <- if (is.logical(value)) as.character(value) else paste0("\"", value, "\"")
        paste0(specs[[nm]]$option, " = ", formatted)
    }, character(1))
    settings <- settings[!is.na(settings)]

    block <- if (length(settings)) {
        c("# >>> gecko.utils (managed by gecko_config(), do not edit) >>>",
          paste0("options(", paste(settings, collapse = ", "), ")"),
          "# <<< gecko.utils <<<")
    } else {
        character()
    }

    lines <- c(lines, if (length(block)) c("", block))
    writeLines(lines, profile)
    message("Settings saved in ", file.path(basename(root), ".Rprofile"), ".")
    invisible(profile)
}
