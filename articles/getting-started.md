# Getting started with ucdpR

`ucdpR` supports reproducible research with data from the Uppsala
Conflict Data Program. It discovers current and historical releases,
imports data, retains provenance, retrieves supporting documentation,
and provides tools for validation, aggregation, panel construction,
spatial preparation, uncertainty and sensitivity analysis,
interoperability, and release comparison.

The usual live-data workflow is deliberately short:

``` r

library(ucdpR)

ucdp_versions("ged", format = "csv")
# Choose the version required by the study; this example pins 25.1.
ged <- ucdp_get("ged", version = "25.1", format = "csv")
ucdp_metadata(ged)
validation <- ucdp_validate(ged)
validation$summary
head(validation$issues)
```

Specifying a version makes the analytical input explicit. Objects
returned by
[`ucdp_get()`](https://christianoswald.github.io/ucdpR/reference/ucdp_get.md)
retain the selected catalog record, source URL, checksum, retrieval
time, and package version in their `ucdp_source` attribute. Version
`25.1` is used here as an illustrative frozen release, not as an
assumption about which release is currently newest.

Inspect flagged records before deciding what to exclude. A warning can
be consistent with UCDP coding conventions, such as a non-monotonic GED
fatality triplet; don’t automatically drop those records.

Most analytical helpers also work with ordinary data frames. This makes
it possible to inspect a prepared subset without another download:

``` r

library(ucdpR)

events <- data.frame(
  event_id = 1:4,
  conflict_id = c(10, 10, 20, 20),
  year = c(2020, 2020, 2021, 2021),
  where_prec = c(1, 2, 2, 6),
  date_prec = c(1, 3, 2, 5),
  latitude = c(50, 51, 52, 53),
  longitude = c(10, 11, 12, 13)
)

ucdp_schema(events)
#> # A tibble: 7 × 9
#>   variable    class  storage_type n_missing pct_missing n_unique minimum maximum
#>   <chr>       <chr>  <chr>            <int>       <dbl>    <int> <chr>   <chr>  
#> 1 event_id    integ… integer              0           0        4 1       4      
#> 2 conflict_id numer… double               0           0        2 10      20     
#> 3 year        numer… double               0           0        2 2020    2021   
#> 4 where_prec  numer… double               0           0        3 1       6      
#> 5 date_prec   numer… double               0           0        4 1       5      
#> 6 latitude    numer… double               0           0        4 50      53     
#> 7 longitude   numer… double               0           0        4 10      13     
#> # ℹ 1 more variable: examples <chr>
ucdp_precision(events)
#> # A tibble: 7 × 6
#>   dimension variable    code label                                       n share
#>   <chr>     <chr>      <int> <chr>                                   <int> <dbl>
#> 1 spatial   where_prec     1 Exact location                              1  0.25
#> 2 spatial   where_prec     2 Within approximately 25 km                  2  0.5 
#> 3 spatial   where_prec     6 Country only                                1  0.25
#> 4 temporal  date_prec      1 Exact date                                  1  0.25
#> 5 temporal  date_prec      2 Two-to-six-day range                        1  0.25
#> 6 temporal  date_prec      3 Week known                                  1  0.25
#> 7 temporal  date_prec      5 More than one month but less than one …     1  0.25
ucdp_filter_precision(events, where_prec = 1:2, date_prec = 1:3)
#>   event_id conflict_id year where_prec date_prec latitude longitude
#> 1        1          10 2020          1         1       50        10
#> 2        2          10 2020          2         3       51        11
#> 3        3          20 2021          2         2       52        12
ucdp_aggregate(
  events,
  unit = "conflict-year",
  id = "conflict_id",
  event_id = "event_id",
  include_fatalities = FALSE
)
#> # A tibble: 2 × 3
#>   conflict_id  year n_events
#>         <dbl> <int>    <int>
#> 1          10  2020        2
#> 2          20  2021        2
```

Six focused vignettes provide the detailed workflows:

- [`vignette("accessing-and-versioning", package = "ucdpR")`](https://christianoswald.github.io/ucdpR/articles/accessing-and-versioning.md)
  explains catalog discovery, exact releases, downloads, imports, and
  update checks.
- [`vignette("spatial-workflows", package = "ucdpR")`](https://christianoswald.github.io/ucdpR/articles/spatial-workflows.md)
  covers precision-aware conversion to `sf` and preparation for
  downstream spatial joins.
- [`vignette("uncertainty-and-revisions", package = "ucdpR")`](https://christianoswald.github.io/ucdpR/articles/uncertainty-and-revisions.md)
  treats precision and retrospective revisions as observable dimensions
  of uncertainty.
- [`vignette("uncertainty-workflows", package = "ucdpR")`](https://christianoswald.github.io/ucdpR/articles/uncertainty-workflows.md)
  covers fatality scenarios, assumption-based sampling, sensitivity
  analysis, and `uncertainUCDP` interoperability.
- [`vignette("reproducible-research", package = "ucdpR")`](https://christianoswald.github.io/ucdpR/articles/reproducible-research.md)
  combines metadata, schemas, validation, codebooks, version histories,
  and replication files.
- [`vignette("interoperability", package = "ucdpR")`](https://christianoswald.github.io/ucdpR/articles/interoperability.md)
  documents bridges to `priogrid` and `peacesciencer`.

`ucdpR` is an independent community client and does not redistribute
UCDP data. Consult UCDP’s documentation and citation guidance for every
dataset and report the exact data version used in published work.
