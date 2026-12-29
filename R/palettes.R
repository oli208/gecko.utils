# Default gecko palettes (used by theme_gecko())

gecko_discrete <- c(
  "#2997DC", # sky blue
  "#BA9216", # goldenrod
  "#4D2E38", # dark plum
  "#652B9D", # violet
  "#46692C", # leaf green
  "#D65E88"  # berry pink
)

gecko_continuous <- c(
  "#222643", "#222A50", "#212F5F", "#25386E", "#2C4279",
  "#334C82", "#42558A", "#505B8F", "#5D6193", "#6A6494",
  "#756794", "#806A93", "#8A6D92", "#947190", "#9D748D",
  "#A57889", "#AC7B85", "#B37E81", "#B9827D", "#BF8579",
  "#C38974", "#C88D6F", "#CC916A", "#D09766", "#D59E65",
  "#D8A766", "#DCB068", "#DFBA6E", "#E3C578", "#E7D187",
  "#EFDD9B", "#F4E7B0", "#F8EFC3"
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
gecko_palette_discrete <- function(colours = gecko_discrete) {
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
