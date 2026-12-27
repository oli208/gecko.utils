#' Gecko axis guide defaults
#'
#' Adds defaults for the primary Cartesian axes. Explicit guides supplied
#' through [ggplot2::guides()] or a position scale take precedence.
#' Secondary axes and non-position guides are unchanged.
#'
#' @param minor_ticks Whether default axis guides draw minor ticks.
#' @param cap Axis line cap: `"none"`, `"upper"`, `"lower"` or `"both"`.
#' @return A plot addition.
#' @export
guides_gecko <- function(
    minor_ticks = TRUE,
    cap = c("none", "upper", "lower", "both")) {
  if (!is.logical(minor_ticks) ||
      length(minor_ticks) != 1L ||
      is.na(minor_ticks)) {
    stop("`minor_ticks` must be TRUE or FALSE.", call. = FALSE)
  }

  structure(
    list(minor_ticks = minor_ticks, cap = match.arg(cap)),
    class = "gecko_guides"
  )
}

#' @importFrom ggplot2 ggplot_add
#' @export
ggplot_add.gecko_guides <- function(object, plot, ...) {
  parent <- plot$layout
  if (is.null(parent)) {
    parent <- ggplot2::Layout
  }
  if (inherits(parent, "GeckoGuideLayout")) {
    parent <- parent$gecko_parent
  }

  plot$layout <- ggplot2::ggproto(
    "GeckoGuideLayout",
    parent,
    gecko_parent = parent,

    setup_panel_guides = function(self, guides, ...) {
      if (!inherits(self$coord, "CoordCartesian")) {
        return(ggplot2::ggproto_parent(parent, self)$setup_panel_guides(
          guides, ...
        ))
      }

      original_guides <- guides
      fallback_guides <- ggplot2::ggproto(
        NULL,
        original_guides,

        setup = function(self, scales, aesthetics = NULL, ...) {
          for (axis in intersect(c("x", "y"), aesthetics)) {
            view <- scales[[axis]]
            if (is.null(view)) {
              next
            }

            explicit <- self$get_guide(axis)
            scale_guide <- view$guide

            if ((is.null(explicit) || inherits(explicit, "waiver")) &&
                inherits(scale_guide, "waiver")) {
              scales[[axis]] <- ggplot2::ggproto(
                NULL, view,
                guide = ggplot2::guide_axis(
                  minor.ticks = object$minor_ticks,
                  cap = object$cap
                )
              )
            }
          }

          ggplot2::ggproto_parent(original_guides, self)$setup(
            scales, aesthetics, ...
          )
        }
      )

      ggplot2::ggproto_parent(parent, self)$setup_panel_guides(
        fallback_guides, ...
      )
    }
  )
  plot
}
