test_that("new users get a welcome message that points to gecko_config()", {
  withr::local_options(gecko.utils.savepath = NULL,
                       gecko.utils.filetype = NULL,
                       gecko.utils.quiet = NULL)
  msg <- gecko.utils:::gecko_startup_message("1.2.3", interactive = TRUE)
  expect_match(msg, "Welcome to gecko.utils 1.2.3", fixed = TRUE)
  expect_match(msg, "gecko_config()", fixed = TRUE)
  expect_match(msg, "suppressPackageStartupMessages", fixed = TRUE)
})

test_that("configured users get a short message without version number", {
  withr::local_options(gecko.utils.savepath = "images",
                       gecko.utils.filetype = "pdf",
                       gecko.utils.quiet = NULL)
  msg <- gecko.utils:::gecko_startup_message("1.2.3", interactive = TRUE)
  expect_match(msg, "images", fixed = TRUE)
  expect_match(msg, "pdf", fixed = TRUE)
  expect_match(msg, "gecko_config()", fixed = TRUE)
  expect_false(grepl("1.2.3", msg, fixed = TRUE))
  expect_false(grepl("\n", msg, fixed = TRUE))
})

test_that("no startup message in non-interactive sessions", {
  withr::local_options(gecko.utils.savepath = NULL, gecko.utils.quiet = NULL)
  expect_null(gecko.utils:::gecko_startup_message("1.2.3", interactive = FALSE))
  expect_no_message(gecko.utils:::.onAttach("", "gecko.utils"))
})

test_that("gecko.utils.quiet silences the startup message", {
  withr::local_options(gecko.utils.quiet = TRUE)
  expect_null(gecko.utils:::gecko_startup_message("1.2.3", interactive = TRUE))
})
