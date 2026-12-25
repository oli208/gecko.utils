test_that("startup message shows version, savepath and filetype", {
  withr::local_options(gecko.utils.savepath = "images",
                       gecko.utils.filetype = "pdf",
                       gecko.utils.quiet = FALSE)
  expect_message(gecko.utils:::.onAttach("", "gecko.utils"), "savepath: images")
  expect_message(gecko.utils:::.onAttach("", "gecko.utils"), "filetype: pdf")
})

test_that("startup message points to gecko_config() if no savepath is set", {
  withr::local_options(gecko.utils.savepath = NULL, gecko.utils.quiet = FALSE)
  expect_message(gecko.utils:::.onAttach("", "gecko.utils"), "gecko_config\\(\\)")
})

test_that("startup message can be silenced", {
  withr::local_options(gecko.utils.quiet = TRUE)
  expect_no_message(gecko.utils:::.onAttach("", "gecko.utils"))
})
