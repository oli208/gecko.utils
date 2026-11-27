# Internal state used to register the bundled font only once per session.
.gecko_font_state <- new.env(parent = emptyenv())

#' Register the bundled Noto Sans font with systemfonts
#'
#' Registers the font files shipped in `inst/fonts` as a font family. The
#' registration is used by `systemfonts`-aware devices such as
#' `ragg::agg_png()` and `svglite::svglite()`. It has no effect on
#' `grDevices::cairo_pdf()`, which requires the font to be installed on the
#' operating system.
#'
#' If a font family with the same name is already installed on the system,
#' no registration is performed, because `systemfonts::register_font()`
#' refuses to shadow installed system fonts and the installed font is used.
#'
#' @param family Name under which the font family is registered.
#' @return `TRUE` (invisibly) if the family is available, otherwise `FALSE`.
#' @noRd
gecko_register_fonts <- function(family = "Noto Sans") {
  if (isTRUE(.gecko_font_state[[family]])) {
    return(invisible(TRUE))
  }

  # The installed system font takes precedence; no registration is needed.
  if (gecko_font_installed(family)) {
    .gecko_font_state[[family]] <- TRUE
    return(invisible(TRUE))
  }

  font_dir <- system.file("fonts", package = "gecko.utils")
  font_files <- c(
    regular = "NotoSans-Regular.ttf",
    bold    = "NotoSans-Bold.ttf",
    italic  = "NotoSans-Italic.ttf"
  )
  font_paths <- file.path(font_dir, font_files)
  names(font_paths) <- names(font_files)

  if (identical(font_dir, "") || !all(file.exists(font_paths))) {
    return(invisible(FALSE))
  }

  systemfonts::register_font(
    name       = family,
    plain      = font_paths[["regular"]],
    bold       = font_paths[["bold"]],
    italic     = font_paths[["italic"]],
    bolditalic = font_paths[["bold"]] # No bold italic face is bundled.
  )

  .gecko_font_state[[family]] <- TRUE
  invisible(TRUE)
}

#' Check whether a font family is installed on the operating system
#' @noRd
gecko_font_installed <- function(family = "Noto Sans") {
  family %in% systemfonts::system_fonts()$family
}

#' Resolve the font family used by theme_gecko()
#'
#' Returns the requested family if it is installed or registered. Otherwise a
#' warning is issued and the bundled Noto Sans is used.
#' @noRd
resolve_font_family <- function(font_family) {
  gecko_register_fonts()

  known_families <- c(
    systemfonts::system_fonts()$family,
    systemfonts::registry_fonts()$family
  )

  if (font_family %in% known_families) {
    return(font_family)
  }

  warning(
    sprintf("Font family '%s' was not found. Falling back to 'Noto Sans'.", font_family),
    call. = FALSE
  )
  "Noto Sans"
}
