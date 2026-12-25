simple_plot <- function() {
  ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
}

make_project <- function(env = parent.frame()) {
  project <- withr::local_tempdir(.local_envir = env)
  dir.create(file.path(project, ".git"))
  dir.create(file.path(project, "sub"))
  dir.create(file.path(project, "figs"))
  project
}

test_that("a relative savepath is resolved from the project root", {
  project <- make_project()
  withr::local_dir(file.path(project, "sub"))
  withr::local_options(gecko.utils.savepath = "figs")
  expect_equal(
    normalizePath(gecko.utils:::gecko_default_save_dir()),
    normalizePath(file.path(project, "figs"))
  )
})

test_that("plots are saved below the project root, not the working directory", {
  project <- make_project()
  withr::local_dir(file.path(project, "sub"))
  withr::local_options(gecko.utils.savepath = "figs")
  path <- suppressMessages(
    save_plot_with_metadata("p", plot = simple_plot(), prefix = FALSE)
  )
  expect_true(file.exists(file.path(project, "figs", basename(path))))
  expect_false(dir.exists(file.path(project, "sub", "figs")))
})

test_that("an explicit save_dir stays relative to the working directory", {
  project <- make_project()
  withr::local_dir(file.path(project, "sub"))
  withr::local_options(gecko.utils.savepath = "figs")
  path <- suppressMessages(
    save_plot_with_metadata("p", plot = simple_plot(), save_dir = "explicit", prefix = FALSE)
  )
  expect_true(file.exists(file.path(project, "sub", "explicit", basename(path))))
})

test_that("an absolute savepath is used as it is", {
  abs_dir <- withr::local_tempdir()
  withr::local_options(gecko.utils.savepath = abs_dir)
  expect_equal(gecko.utils:::gecko_default_save_dir(), abs_dir)
})

test_that("without a project a relative savepath refers to the working directory", {
  skip_if(!is.null(gecko.utils:::gecko_project_root()), "temporary directory is inside a project")
  withr::local_dir(withr::local_tempdir())
  withr::local_options(gecko.utils.savepath = "figs")
  expect_equal(gecko.utils:::gecko_default_save_dir(), "figs")
})

test_that("without a setting the working directory is used", {
  withr::local_options(gecko.utils.savepath = NULL)
  expect_equal(gecko.utils:::gecko_default_save_dir(), "./")
})
