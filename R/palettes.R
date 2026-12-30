# Default gecko palettes (used by theme_gecko()), one set per mode

gecko_palettes <- list(
  light = list(
    discrete = c(
      "#2997DC",
      "#BA9216",
      "#4D2E38",
      "#D65E88",
      "#557E35",
      "#652B9D"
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
      "#5ECDF9",
      "#F4C739",
      "#B05D76",
      "#9B6FF6",
      "#779D50",
      "#F67AB6"
    ),
    continuous = c(
      "#464B70", "#4A517A", "#4F5784", "#535E8F", "#596497",
      "#606BA0", "#6672A8", "#6F78AE", "#797DB2", "#8283B7",
      "#8C87B9", "#9689B8", "#A08CB6", "#A98EB4", "#B390AE",
      "#BC92A8", "#C594A2", "#CC989B", "#D49D94", "#DBA18D",
      "#DFA789", "#E3AE84", "#E7B480", "#EABB7F", "#ECC282",
      "#EFC984", "#F1CF88", "#F2D68F", "#F4DC95", "#F5E29E",
      "#F8E7AB", "#F9ECB9", "#FBF1C7"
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
