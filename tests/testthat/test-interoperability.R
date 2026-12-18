test_that("country crosswalk adds year-specific counterpart codes", {
  x <- data.frame(country_id = c(2, 20, 2), year = c(2020, 2020, 2021))
  attr(x, "ucdp_source") <- list(ucdp_version = "26.1")
  map <- data.frame(year = c(2020, 2020, 2021), gwcode = c(2, 20, 2),
                    ccode = c(2, 20, 200))
  out <- ucdp_country_crosswalk(x, crosswalk = map)
  expect_equal(out$ccode, c(2L, 20L, 200L))
  expect_equal(attr(out, "ucdp_source")$ucdp_version, "26.1")
  expect_equal(attr(out, "ucdp_crosswalk")$unmatched, 0)
  expect_equal(attr(out, "ucdp_crosswalk")$source, "supplied")
})

test_that("country crosswalk handles unmatched rows explicitly", {
  x <- data.frame(country_id = c(2, 999), year = 2020)
  map <- data.frame(year = 2020, gwcode = 2, ccode = 2)
  kept <- ucdp_country_crosswalk(x, crosswalk = map)
  expect_equal(kept$ccode, c(2L, NA_integer_))
  expect_warning(ucdp_country_crosswalk(x, crosswalk = map, unmatched = "warn"), "1 row")
  expect_equal(nrow(ucdp_country_crosswalk(x, crosswalk = map, unmatched = "drop")), 1)
  expect_error(ucdp_country_crosswalk(x, crosswalk = map, unmatched = "error"), "1 row")
})

test_that("country crosswalk validates inputs", {
  x <- data.frame(country_id = 2, year = 2020)
  expect_error(ucdp_country_crosswalk(x, crosswalk = data.frame(year = 2020)), "lacks")
  duplicate <- data.frame(year = c(2020, 2020), gwcode = c(2, 2), ccode = c(2, 3))
  expect_error(ucdp_country_crosswalk(x, crosswalk = duplicate), "duplicate")
  expect_error(ucdp_country_crosswalk(transform(x, country_id = "two"),
                                      crosswalk = duplicate), "non-integer")
})

test_that("PRIO-GRID assignment accepts a frozen raster", {
  skip_if_not_installed("sf")
  skip_if_not_installed("terra")
  grid <- terra::rast(nrows = 2, ncols = 2, xmin = 0, xmax = 2,
                      ymin = 0, ymax = 2, crs = "EPSG:4326")
  terra::values(grid) <- 1:4
  x <- data.frame(id = 1:3, longitude = c(0.5, 1.5, 3), latitude = c(1.5, 0.5, 3))
  out <- ucdp_to_priogrid(x, grid = grid)
  expect_equal(out$pgid, c(1, 4, NA))
  expect_equal(attr(out, "ucdp_priogrid")$unmatched, 1)
  expect_equal(nrow(ucdp_to_priogrid(x, grid = grid, missing = "drop")), 2)
  expect_error(ucdp_to_priogrid(x, grid = grid, missing = "error"), "1 row")
  x <- rbind(x, data.frame(id = 4, longitude = NA_real_, latitude = NA_real_))
  kept <- ucdp_to_priogrid(x, grid = grid)
  dropped <- ucdp_to_priogrid(x, grid = grid, missing = "drop")
  info <- attr(dropped, "ucdp_priogrid")
  expect_equal(dropped$id, 1:2)
  expect_identical(info, attr(kept, "ucdp_priogrid"))
  expect_equal(info$missing_geometry, 1)
  expect_equal(info$no_cell_assignment, 1)
  expect_equal(info$matched + info$unmatched, nrow(x))
})

test_that("peacesciencer bridge standardizes state-year keys", {
  skip_if_not_installed("peacesciencer")
  x <- data.frame(country_id = c(2, 20), yr = c(2020, 2020), events = c(1, 3))
  out <- ucdp_to_peacesciencer(x, code = "country_id", year = "yr")
  expect_equal(out$gwcode, c(2L, 20L))
  expect_equal(out$year, c(2020L, 2020L))
  expect_equal(attr(out, "ucdp_interoperability")$type, "state-year")
})

test_that("peacesciencer bridge catches duplicate analytical keys", {
  skip_if_not_installed("peacesciencer")
  x <- data.frame(country_id = c(2, 2), year = c(2020, 2020))
  expect_error(ucdp_to_peacesciencer(x), "not unique")
})

test_that("country crosswalk rejects fractional identifiers", {
  map <- data.frame(year = 2020L, gwcode = 2L, ccode = 2L)
  expect_error(
    ucdp_country_crosswalk(
      data.frame(country_id = 2.5, year = 2020),
      from = "gw", crosswalk = map
    ),
    "non-integer"
  )
  expect_error(
    ucdp_country_crosswalk(
      data.frame(country_id = 2, year = 2020.5),
      from = "gw", crosswalk = map
    ),
    "non-integer"
  )
})
test_that("a state-year table can receive national capabilities", {
  skip_unless_ucdp_integrations()
  skip_if_not_installed("peacesciencer")
  x <- data.frame(country_id = c(2, 20, 2), year = c(2010, 2010, 2011))
  state_year <- ucdp_to_peacesciencer(x, type = "state-year",
                                    from = "cow", system = "cow",
                                    code = "country_id")
  out <- peacesciencer::add_nmc(state_year, keep = "cinc")
  expect_equal(nrow(out), nrow(x))
  expect_false(anyDuplicated(out[c("ccode", "year")]) > 0L)
  expect_true("cinc" %in% names(out))
  expect_true(any(is.finite(out$cinc)))
})

test_that("adapted events work with one uncertainUCDP draw per violence type", {
  skip_unless_ucdp_integrations()
  skip_if_not_installed("uncertainUCDP")
  withr::local_seed(2026)
  x <- ucdp_to_uncertainUCDP(data.frame(
    best = c(2, 3, 5), type_of_violence = 1:3
  ))
  draws <- vapply(seq_len(nrow(x)), function(i) {
    uncertainUCDP::runcertainUCDP(n = 1, fatalities = x$.ucdp_fatalities[[i]],
                                 tov = x$.ucdp_tov[[i]])
  }, numeric(1))
  expect_length(draws, 3)
  expect_true(all(is.finite(draws)))
})
test_that("crosswalk policies distinguish absent counterparts from missing keys", {
  x <- data.frame(country_id = c(2L, 20L, NA_integer_, 21L), year = 2020L)
  map <- data.frame(year = 2020L, gwcode = c(2L, 20L, NA_integer_),
                    ccode = c(900L, NA_integer_, 999L))
  kept <- ucdp_country_crosswalk(x, crosswalk = map)
  expect_equal(kept$ccode, c(900L, NA_integer_, NA_integer_, NA_integer_))
  info <- attr(kept, "ucdp_crosswalk")
  expect_equal(info$matched, 1)
  expect_equal(info$unmatched, 2)
  expect_equal(info$missing_input_keys, 1)
  dropped <- ucdp_country_crosswalk(x, crosswalk = map, unmatched = "drop")
  expect_equal(dropped$country_id, c(2L, NA_integer_))
  expect_identical(attr(dropped, "ucdp_crosswalk"), info)
  expect_warning(ucdp_country_crosswalk(x, crosswalk = map, unmatched = "warn"), "2 row")
  expect_error(ucdp_country_crosswalk(x, crosswalk = map, unmatched = "error"), "2 row")
})

test_that("PRIO-GRID assignment rejects non-point sf features", {
  skip_if_not_installed("sf")
  skip_if_not_installed("terra")
  coords <- matrix(c(0, 0, 1, 1), ncol = 2, byrow = TRUE)
  for (geometry in list(sf::st_linestring(coords), sf::st_multipoint(coords))) {
    x <- sf::st_sf(id = 1L, geometry = sf::st_sfc(geometry, crs = 4326))
    expect_error(ucdp_to_priogrid(x), "only POINT")
  }
})
