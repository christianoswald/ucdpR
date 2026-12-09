test_that("live UCDP catalog remains discoverable", {
  skip_unless_live_ucdp()
  x <- ucdp_catalog(quiet = TRUE)
  expect_s3_class(x, "tbl_df")
  expect_gt(nrow(x), 10)
  expect_true(any(grepl("Georeferenced", x$dataset)))
  expect_true(any(grepl("/ged/", x$url, fixed = TRUE)))
  expected_datasets <- c(
    "UCDP One-sided Violence Dataset",
    "UCDP Non-State Conflict Dataset",
    "UCDP Violent Political Protest Dataset",
    "UCDP Conflict Termination Dataset",
    "UCDP Peace Agreement Dataset"
  )
  expect_true(all(expected_datasets %in% x$dataset))
  expect_true("Disaggregated Event Datasets" %in% x$section)
  expect_true("Other UCDP Datasets" %in% x$section)
  expect_true(any(grepl("^Yearly Datasets covering 1946", x$section)))
  expect_true(any(grepl("^Yearly Datasets covering 1989", x$section)))
  expect_true(all(grepl("^https://", x$url)))
})

test_that("live catalog exposes official codebooks", {
  skip_unless_live_ucdp()
  x <- ucdp_catalog(include_documentation = TRUE, quiet = TRUE)
  docs <- x[x$format == "documentation", , drop = FALSE]
  expect_gt(nrow(docs), 5)
  expect_true(any(grepl("Georeferenced", docs$dataset)))
  expect_true(all(grepl("^https://", docs$url)))
})

test_that("live replication catalog remains discoverable", {
  skip_unless_live_ucdp()
  x <- ucdp_replication_catalog(quiet = TRUE)
  expect_s3_class(x, "tbl_df")
  expect_gt(nrow(x), 50)
  expect_true(any(x$file_type == "data"))
  expect_true(any(x$file_type == "codebook"))
  expect_true(any(x$file_type == "version_history"))
  expect_true(any(x$year >= 2025))
})

test_that("live version histories remain discoverable", {
  skip_unless_live_ucdp()
  x <- ucdpR:::version_history_catalog(quiet = TRUE)
  expect_gt(nrow(x), 3)
  expect_true(any(grepl("Armed Conflict", x$dataset)))
  expect_true(all(x$file_type == "version_history"))
})

test_that("live citation guidance remains extractable", {
  skip_unless_live_ucdp()
  citation <- ucdp_cite("ged", version = "26.1", quiet = TRUE)
  expect_gt(length(citation), 1L)
  expect_equal(citation[[1L]], "Dataset version used: 26.1")
  expect_true(any(grepl("Please cite", citation, ignore.case = TRUE)))
})

test_that("a current dyadic BRD release can be downloaded and imported", {
  skip_unless_live_ucdp()
  skip_if_not_installed("readr")
  catalog <- ucdp_catalog(quiet = TRUE)
  out <- ucdp_get("brd", variant = "dyadic", format = "csv",
                  catalog = catalog, quiet = TRUE)
  expect_gt(nrow(out), 0L)
  expect_true(nzchar(ucdp_metadata(out)$md5))
})
