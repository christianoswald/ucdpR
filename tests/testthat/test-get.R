test_that("CSV import adapts when ID lists occur after the guessing sample", {
  skip_if_not_installed("readr")
  path <- tempfile(fileext = ".csv")
  on.exit(unlink(path), add = TRUE)
  values <- c(as.character(seq_len(1100)), "156, 28, 3")
  writeLines(c("side_a_id", paste0('"', values, '"')), path)

  expect_no_warning(out <- ucdpR:::read_ucdp_csv(path))
  expect_type(out$side_a_id, "character")
  expect_equal(out$side_a_id[[1101]], "156, 28, 3")
  expect_equal(nrow(readr::problems(out)), 0)
})

test_that("explicit readr type controls are respected", {
  skip_if_not_installed("readr")
  path <- tempfile(fileext = ".csv")
  on.exit(unlink(path), add = TRUE)
  writeLines(c("id", "1", "2"), path)

  out <- ucdpR:::read_ucdp_csv(
    path,
    col_types = readr::cols(id = readr::col_character())
  )
  expect_type(out$id, "character")
})

test_that("archive member validation rejects unsafe extraction paths", {
  expect_invisible(ucdpR:::validate_archive_members(c(
    "data/events.csv", "documentation/codebook.pdf"
  )))

  unsafe <- c(
    "../events.csv",
    "data/../../events.csv",
    "/absolute/events.csv",
    "C:\\absolute\\events.csv"
  )
  for (member in unsafe) {
    expect_error(
      ucdpR:::validate_archive_members(member),
      "unsafe file paths"
    )
  }
})
test_that("temporary imports leave existing files intact on success and failure", {
  skip_if_not_installed("readr")
  skip_if_not("local_mocked_bindings" %in% getNamespaceExports("testthat"))
  destination <- withr::local_tempdir()
  original <- file.path(destination, "ged.csv")
  writeLines("original contents", original)
  staging <- NULL
  local_mocked_bindings(
    ucdp_download = function(dataset, dest_dir, ...) {
      staging <<- dest_dir
      path <- file.path(dest_dir, "ged.csv")
      writeLines(c("id", "1"), path)
      path
    },
    .package = "ucdpR"
  )

  out <- ucdp_get("ged", dest_dir = destination)
  expect_equal(out$id, 1)
  expect_false(dir.exists(staging))
  expect_equal(readLines(original), "original contents")

  expect_error(ucdp_get("ged", dest_dir = destination, col_types = 42))
  expect_false(dir.exists(staging))
  expect_equal(readLines(original), "original contents")
  expect_identical(list.files(destination), "ged.csv")
  retained <- ucdp_get("ged", dest_dir = destination, keep_file = TRUE,
                       overwrite = TRUE)
  expect_equal(retained$id, 1)
  expect_equal(readLines(original), c("id", "1"))
})

test_that("a successful offline transfer goes through the real import pipeline", {
  skip_if_not_installed("readr")
  skip_if_not("local_mocked_bindings" %in% getNamespaceExports("testthat"))
  catalog <- fixture_catalog()
  catalog$file_name[[1L]] <- "ged261.csv"
  catalog$url[[1L]] <- "https://example.org/ged261.csv"
  dest <- withr::local_tempdir()
  local_mocked_bindings(
    transfer_download = function(request, path) writeLines(c("id,year", "1,2020"), path),
    .package = "ucdpR"
  )
  out <- ucdp_get("ged", version = "26.1", catalog = catalog, dest_dir = dest,
                  keep_file = TRUE, overwrite = FALSE, quiet = TRUE)
  expect_equal(out$year, 2020)
  meta <- ucdp_metadata(out)
  expect_identical(meta$version, "26.1")
  expect_identical(meta$md5, unname(tools::md5sum(file.path(dest, "ged261.csv"))))
})
