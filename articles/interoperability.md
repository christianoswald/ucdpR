# Interoperability with priogrid and peacesciencer

`ucdpR` uses the identifiers native to two established peace-science
tools: `pgid` for the released `priogrid` package and `gwcode`/`ccode`
plus `year` for `peacesciencer`. The bridges preserve UCDP provenance
and keep consequential matching and aggregation decisions explicit.

## Year-sensitive country codes

State systems change over time, so country codes should not be
translated with an ahistorical lookup table.
[`ucdp_country_crosswalk()`](https://christianoswald.github.io/ucdpR/reference/ucdp_country_crosswalk.md)
matches on both code and year. It normally asks `peacesciencer` to
construct the mapping; a frozen crosswalk can be supplied for an offline
replication.

``` r

library(ucdpR)

country_year <- data.frame(
  country_id = c(2, 20, 2),
  year = c(2020, 2020, 2021),
  n_events = c(3, 1, 4)
)

frozen_codes <- data.frame(
  year = c(2020, 2021),
  gwcode = c(2, 2),
  ccode = c(900, 901)
)

mapped <- ucdp_country_crosswalk(
  country_year,
  from = "gw",
  code = "country_id",
  crosswalk = frozen_codes
)
mapped
#> # A tibble: 3 × 4
#>   country_id  year n_events ccode
#>        <dbl> <dbl>    <dbl> <int>
#> 1          2  2020        3   900
#> 2         20  2020        1    NA
#> 3          2  2021        4   901
attr(mapped, "ucdp_crosswalk")
#> $from
#> [1] "gw"
#> 
#> $to
#> [1] "cow"
#> 
#> $code
#> [1] "country_id"
#> 
#> $year
#> [1] "year"
#> 
#> $matched
#> [1] 2
#> 
#> $unmatched
#> [1] 1
#> 
#> $missing_input_keys
#> [1] 0
#> 
#> $source
#> [1] "supplied"
```

The target codes are invented, not valid historical mappings. A matching
country-year key does not guarantee a usable target code. Compare a
successful conversion, a matching key with a missing target, and a
missing input key:

``` r

example_keys <- data.frame(country_id = c(2L, 20L, NA_integer_), year = 2020L)
example_map <- data.frame(year = 2020L, gwcode = c(2L, 20L),
                          ccode = c(900L, NA_integer_))
kept <- ucdp_country_crosswalk(example_keys, crosswalk = example_map)
kept
#> # A tibble: 3 × 3
#>   country_id  year ccode
#>        <int> <int> <int>
#> 1          2  2020   900
#> 2         20  2020    NA
#> 3         NA  2020    NA
attr(kept, "ucdp_crosswalk")[c("matched", "unmatched", "missing_input_keys")]
#> $matched
#> [1] 1
#> 
#> $unmatched
#> [1] 1
#> 
#> $missing_input_keys
#> [1] 1
ucdp_country_crosswalk(example_keys, crosswalk = example_map, unmatched = "drop")
#> # A tibble: 2 × 3
#>   country_id  year ccode
#>        <int> <int> <int>
#> 1          2  2020   900
#> 2         NA  2020    NA
```

`"drop"` removes complete input keys without usable counterparts, but
retains rows whose input key is missing for separate review.

## peacesciencer

[`ucdp_to_peacesciencer()`](https://christianoswald.github.io/ucdpR/reference/ucdp_to_peacesciencer.md)
renames or converts identifiers and calls
[`peacesciencer::declare_attributes()`](https://rdrr.io/pkg/peacesciencer/man/declare_attributes.html).
Input must already be unique at the requested unit. For event data,
aggregate first. The toy table above is already at the state-year level:

``` r

# Use CoW codes and years covered by the capabilities dataset.
state_year <- data.frame(country_id = c(2, 20, 2), year = c(2010, 2010, 2011))

ps_state_year <- ucdp_to_peacesciencer(
  state_year,
  type = "state-year",
  from = "cow",
  system = "cow",
  code = "country_id"
)

# Attach peacesciencer so add_nmc() can resolve its bundled cow_nmc data.
library(peacesciencer)
ps_state_year <- peacesciencer::add_nmc(ps_state_year, keep = "cinc")
stopifnot("cinc" %in% names(ps_state_year),
          !anyDuplicated(ps_state_year[c("ccode", "year")]))
```

Dyad-year data use `code` and `code2` and become `gwcode1`/`gwcode2` or
`ccode1`/`ccode2`. If `from` and `system` differ, supply a frozen
crosswalk or allow `peacesciencer` to build the year-specific
conversion.

## priogrid

Install the released `priogrid` package according to its website. It is
not a hard dependency of `ucdpR`.

``` r

ged <- ucdp_get("ged", version = "25.1", format = "csv")
ged <- ucdp_filter_precision(ged, where_prec = 1:2)
ged_pg <- ucdp_to_priogrid(ged)
attr(ged_pg, "ucdp_priogrid")
grid_year <- ucdp_aggregate(
  ged_pg[!is.na(ged_pg$pgid), ], unit = "grid-year", id = "pgid"
)
```

By default,
[`ucdp_to_priogrid()`](https://christianoswald.github.io/ucdpR/reference/ucdp_to_priogrid.md)
extracts identifiers from `priogrid::prio_blank_grid()`, respecting its
current configuration. For a frozen analysis, save that one-layer
`SpatRaster` and pass it as `grid`. This also makes the analysis
independent of later changes to package defaults.

Coordinates outside the grid or missing coordinates produce `NA` by
default. Use `missing = "drop"` or `"error"` to make a different policy
explicit.

The bridge returns a conventional `pgid` column rather than a private
class. Before joining to a `priogrid` or `priogridR` table, verify that
both sides use the same grid definition, resolution and cell
identifiers.
