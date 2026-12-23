test_that("this_file detects a script run via source()", {
  script <- withr::local_tempfile(fileext = ".R")
  writeLines("detected <- this_file()", script)
  env <- new.env()
  source(script, local = env)
  expect_equal(basename(env$detected), basename(script))
})

test_that("get_current_script_path finds a sourced script without warnings", {
  withr::local_envvar(QUARTO_DOCUMENT_FILE = NA)
  script <- withr::local_tempfile(fileext = ".R")
  writeLines("detected <- get_current_script_path(only_filename = TRUE)", script)
  env <- new.env()
  expect_no_warning(source(script, local = env))
  expect_equal(env$detected, basename(script))
})
