test_that("copy_extdata() copies to a given directory without asking", {
  dir <- withr::local_tempdir()
  expect_message(ok <- copy_extdata("screensurvey.csv", dir = dir), "copied")
  expect_true(ok)
  expect_true(file.exists(file.path(dir, "screensurvey.csv")))
})

test_that("copy_extdata() refuses to overwrite unless asked", {
  dir <- withr::local_tempdir()
  suppressMessages(copy_extdata("screensurvey.csv", dir = dir))
  expect_error(copy_extdata("screensurvey.csv", dir = dir), "already exists")
  expect_message(copy_extdata("screensurvey.csv", dir = dir, overwrite = TRUE),
                 "copied")
})

test_that("copy_extdata() needs dir in a non-interactive session", {
  local_mocked_bindings(is_interactive = function() FALSE)
  expect_error(copy_extdata("screensurvey.csv"), "Give the directory")
})

test_that("copy_extdata() asks before copying to the working directory", {
  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  local_mocked_bindings(is_interactive = function() TRUE,
                        confirm_copy = function(filename, dir) FALSE)
  expect_message(ok <- copy_extdata("screensurvey.csv"), "not copied")
  expect_false(ok)
  expect_false(file.exists("screensurvey.csv"))

  local_mocked_bindings(confirm_copy = function(filename, dir) TRUE)
  suppressMessages(ok <- copy_extdata("screensurvey.csv"))
  expect_true(ok)
  expect_true(file.exists("screensurvey.csv"))
})

test_that("copy_extdata() reports a missing file or directory", {
  expect_error(copy_extdata("nonesuch.csv", dir = tempdir()), "not found")
  expect_error(copy_extdata("screensurvey.csv", dir = file.path(tempdir(), "nonesuch")),
               "does not exist")
})
