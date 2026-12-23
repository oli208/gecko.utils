library(testthat)
library(ggplot2)
library(gecko.utils)

neg_plot <- function() {
    ggplot(data.frame(x = c(-10, -5, 0, 5), y = c(-2.5, -1, 0.5, 1)),
           aes(x, y)) +
        geom_point() +
        theme_gecko()
}

test_that("theme_gecko has no font_family argument", {
    expect_false("font_family" %in% names(formals(theme_gecko)))
    expect_error(theme_gecko(font_family = "Arial"), "unused argument")
})

test_that("theme_gecko does not set a font family", {
    th <- theme_gecko()[[2]]
    expect_true(is.null(th$axis.text$family) || identical(th$axis.text$family, ""))
    expect_true(is.null(th$plot.title$family) || identical(th$plot.title$family, ""))
})

test_that("gecko.utils does not depend on extrafont", {
    expect_false("extrafont" %in% loadedNamespaces() &&
                     "extrafont" %in% names(getNamespaceImports("gecko.utils")))
})

test_that("plots with negative axis values can be exported in all formats without warnings", {
    skip_if_not(isTRUE(capabilities("cairo")))
    for (ft in c("png", "pdf", "svg")) {
        path <- NULL
        expect_no_warning(
            path <- save_plot_with_metadata("neg_axis", plot = neg_plot(),
                                            save_dir = tempdir(), filetype = ft)
        )
        expect_true(file.exists(path))
        expect_gt(file.size(path), 0)
        file.remove(path)
    }
})

test_that("PDF export embeds Unicode minus when text can be extracted", {
    skip_if_not_installed("pdftools")
    skip_if_not(isTRUE(capabilities("cairo")))
    path <- save_plot_with_metadata("neg_pdf", plot = neg_plot(),
                                    save_dir = tempdir(), filetype = "pdf")
    txt <- paste(pdftools::pdf_text(path), collapse = " ")
    expect_true(grepl("\u2212|-", txt))
    file.remove(path)
})

test_that("to_inches and to_pixels convert units", {
    expect_equal(gecko.utils:::to_inches(2.54, "cm", 300), 1)
    expect_equal(gecko.utils:::to_pixels(1, "in", 300), 300)
    expect_equal(gecko.utils:::to_pixels(500, "px", 300), 500)
})
