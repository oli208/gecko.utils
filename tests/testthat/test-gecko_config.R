reset_options <- function(env = parent.frame()) {
  withr::local_options(
    gecko.utils.savepath = NULL,
    gecko.utils.filetype = NULL,
    gecko.utils.quiet = NULL,
    .local_envir = env
  )
}

test_that("gecko_config sets options for the session", {
  reset_options()
  suppressMessages(
    gecko_config(savepath = "images", filetype = "pdf", quiet = TRUE,
                 interactive = FALSE, save_to_project = FALSE)
  )
  expect_equal(getOption("gecko.utils.savepath"), "images")
  expect_equal(getOption("gecko.utils.filetype"), "pdf")
  expect_true(getOption("gecko.utils.quiet"))
})

test_that("gecko_config returns the previous settings invisibly", {
  reset_options()
  suppressMessages(gecko_config(filetype = "pdf", interactive = FALSE, save_to_project = FALSE))
  old <- suppressMessages(
    gecko_config(filetype = "tiff", interactive = FALSE, save_to_project = FALSE)
  )
  expect_equal(old$filetype, "pdf")
})

test_that("gecko_config validates values", {
  reset_options()
  expect_error(gecko_config(filetype = "bmp", interactive = FALSE, save_to_project = FALSE),
               "png, pdf, jpeg, tiff, svg")
  expect_error(gecko_config(quiet = "yes", interactive = FALSE, save_to_project = FALSE),
               "TRUE or FALSE")
  expect_error(gecko_config(savepath = "a<b", interactive = FALSE, save_to_project = FALSE),
               "Invalid `savepath`")
})

test_that("gecko_config(reset = ...) restores defaults", {
  reset_options()
  suppressMessages(
    gecko_config(savepath = "images", filetype = "pdf", interactive = FALSE, save_to_project = FALSE)
  )
  suppressMessages(gecko_config(reset = "savepath", interactive = FALSE, save_to_project = FALSE))
  expect_null(getOption("gecko.utils.savepath"))
  expect_equal(getOption("gecko.utils.filetype"), "pdf")
  suppressMessages(gecko_config(reset = TRUE, interactive = FALSE, save_to_project = FALSE))
  expect_equal(getOption("gecko.utils.filetype"), "png")
  expect_error(gecko_config(reset = "nonsense", interactive = FALSE, save_to_project = FALSE),
               "Unknown setting")
})

test_that("gecko_config writes one managed block to the project .Rprofile", {
  reset_options()
  project <- withr::local_tempdir()
  dir.create(file.path(project, ".git"))
  writeLines("options(my.option = 1)", file.path(project, ".Rprofile"))
  withr::local_dir(project)

  suppressMessages(gecko_config(savepath = "images", interactive = FALSE))
  suppressMessages(gecko_config(filetype = "pdf", interactive = FALSE))

  lines <- readLines(file.path(project, ".Rprofile"))
  expect_equal(sum(grepl("^# >>> gecko.utils", lines)), 1)
  expect_true("options(my.option = 1)" %in% lines)
  expect_true(any(grepl('gecko.utils.savepath = "images"', lines, fixed = TRUE)))
  expect_true(any(grepl('gecko.utils.filetype = "pdf"', lines, fixed = TRUE)))
})

test_that("gecko_config outside a project asks for save_to_project = FALSE", {
  reset_options()
  skip_if(!is.null(gecko.utils:::gecko_project_root()), "temporary directory is inside a project")
  withr::local_dir(withr::local_tempdir())
  expect_error(gecko_config(savepath = "images", interactive = FALSE), "save_to_project = FALSE")
})
