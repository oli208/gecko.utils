# Default gecko palettes (used by theme_gecko()), one set per mode

gecko_palettes <- list(
  light = list(
    discrete = c(
      "#2997DC", # sky blue
      "#BA9216", # goldenrod
      "#4D2E38", # dark plum
      "#652B9D", # violet
      "#46692C", # leaf green
      "#D65E88"  # berry pink
    ),
    continuous = c(
      "#222643", "#222A50", "#212F5F", "#25386E", "#2C4279",
      "#334C82", "#42558A", "#505B8F", "#5D6193", "#6A6494",
      "#756794", "#806A93", "#8A6D92", "#947190", "#9D748D",
      "#A57889", "#AC7B85", "#B37E81", "#B9827D", "#BF8579",
      "#C38974", "#C88D6F", "#CC916A", "#D09766", "#D59E65",
      "#D8A766", "#DCB068", "#DFBA6E", "#E3C578", "#E7D187",
      "#EFDD9B", "#F4E7B0", "#F8EFC3"
    ),
    accent = "#D94A22"
  ),
  dark = list(
    discrete = c(
      "#5ECDF9", # sky blue
      "#F4C739", # golden yellow
      "#B05D76", # plum pink
      "#9B6FF6", # violet
      "#779D50", # leaf green
      "#F67AB6"  # berry pink
    ),
    continuous = c(
      "#464B70", "#545F91", "#6975AB", "#8886BA",
      "#A78EB5", "#C594A2", "#DCA28C", "#E8B77E",
      "#F0CD85", "#F5E19B", "#FBF1C7"
    ),
    accent = "#F26A3D"
  )
)

gecko_check_colours <- function(x, arg) {
  if (!is.character(x) || length(x) < 1L) {
    stop("`", arg, "` must be a character vector of colours.", call. = FALSE)
  }
  valid <- vapply(x, function(col) {
    !inherits(try(grDevices::col2rgb(col), silent = TRUE), "try-error")
  }, logical(1))
  if (!all(valid)) {
    stop("`", arg, "` contains invalid colours: ",
         paste(x[!valid], collapse = ", "), call. = FALSE)
  }
  x
}

# Palette function for discrete scales: repeats colours when more groups
# than colours are needed.
gecko_palette_discrete <- function(colours) {
  force(colours)
  function(n) {
    if (n > length(colours)) {
      warning(
        "The palette has ", length(colours), " colours but ", n,
        " are needed, so colours are repeated. ",
        "Consider combining groups or using shapes or facets.",
        call. = FALSE
      )
    }
    rep_len(colours, n)
  }
}
