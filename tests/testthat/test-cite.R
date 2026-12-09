test_that("citation guidance is extracted from the dataset section", {
  page <- xml2::read_html(paste0(
    "<h2>UCDP Georeferenced Event Dataset (GED)</h2>",
    "<p>Downloads</p>",
    "<p>Please cite the UCDP GED codebook.</p>",
    "<p>Dataset version 26.1.</p>",
    "<h2>Another dataset</h2>"
  ))

  out <- ucdpR:::extract_ucdp_citation(page, "ged")
  expect_equal(
    out,
    c("Please cite the UCDP GED codebook.", "Dataset version 26.1.")
  )
})

test_that("citation guidance is extracted across nested containers", {
  page <- xml2::read_html(paste0(
    "<main><section><h3>UCDP Georeferenced Event Dataset (GED)</h3>",
    "<div><p>Available as CSV</p><div><p>Please cite</p>",
    "<ul><li>GED citation one.</li><li>GED citation two.</li></ul>",
    "<p>Other downloads and links.</p></div></div>",
    "</section><section><h3>Another dataset</h3>",
    "<p>Please cite</p><p>Other citation.</p></section></main>"
  ))

  expect_equal(
    ucdpR:::extract_ucdp_citation(page, "ged"),
    c("Please cite", "GED citation one.", "GED citation two.")
  )
})

test_that("ucdp_cite validates a requested version before retrieval", {
  expect_identical(names(formals(ucdp_cite)), c("dataset", "quiet", "version"))
  expect_error(ucdp_cite("ged", version = ""), "non-empty")
  expect_error(ucdp_cite("ged", version = c("25.1", "26.1")), "non-empty")
})

test_that("missing citation guidance fails informatively", {
  page <- xml2::read_html(paste0(
    "<h2>UCDP Georeferenced Event Dataset (GED)</h2>",
    "<p>Downloads only</p>",
    "<h2>Another dataset</h2>"
  ))

  expect_error(
    ucdpR:::extract_ucdp_citation(page, "ged"),
    "Citation guidance could not be extracted"
  )
})

test_that("missing citation dataset fails separately", {
  page <- xml2::read_html("<h2>Another dataset</h2>")
  expect_error(
    ucdpR:::extract_ucdp_citation(page, "ged"),
    "No dataset matching"
  )
})

test_that("a bare citation marker and footer are insufficient", {
  page <- xml2::read_html(paste0(
    "<h2>UCDP Georeferenced Event Dataset (GED)</h2>",
    "<p>Please cite:</p><footer><p>Copyright 2026</p></footer>"
  ))
  expect_error(ucdpR:::extract_ucdp_citation(page, "ged"),
               "Citation guidance could not be extracted")
})
