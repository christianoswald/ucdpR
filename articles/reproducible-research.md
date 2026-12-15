# Reproducible research with UCDP data

A reproducible UCDP workflow records the exact release, inspects the
imported structure, checks analytical assumptions, and retains the
corresponding documentation. `ucdpR` keeps these tasks separate so that
each decision remains visible.

``` r

library(ucdpR)

conflicts <- data.frame(
  event_id = 1:5,
  conflict_id = c(1, 1, 1, 2, 2),
  year = c(2020, 2020, 2021, 2021, 2021),
  location = c("A", "A", "A", "B", "B"),
  low = c(0, 1, 2, 1, 2),
  best = c(1, 2, 3, 2, 3),
  high = c(2, 3, 4, 3, 5),
  latitude = c(10, 11, 12, 20, 21),
  longitude = c(40, 41, 42, 50, 51)
)
```

## Describe the object and its coverage

[`ucdp_metadata()`](https://christianoswald.github.io/ucdpR/reference/ucdp_metadata.md)
gives a compact record of dimensions and available temporal or
coordinate coverage. Imported UCDP objects additionally report their
source record, checksum, retrieval time, and package version.

``` r

ucdp_metadata(conflicts, dataset = "Synthetic conflict data")
#> # A tibble: 1 × 20
#>   dataset             version variant format file_name source_url catalog_source
#>   <chr>               <chr>   <chr>   <chr>  <chr>     <chr>      <chr>         
#> 1 Synthetic conflict… NA      NA      NA     NA        NA         NA            
#> # ℹ 13 more variables: retrieved_at <chr>, md5 <chr>, ucdpR_version <chr>,
#> #   n_rows <int>, n_columns <int>, year_min <int>, year_max <int>,
#> #   date_min <chr>, date_max <chr>, latitude_min <dbl>, latitude_max <dbl>,
#> #   longitude_min <dbl>, longitude_max <dbl>
```

[`ucdp_schema()`](https://christianoswald.github.io/ucdpR/reference/ucdp_schema.md)
works at the variable level and is useful before joins, transformations,
or model preparation.

``` r

schema <- ucdp_schema(conflicts)
schema[c("variable", "class", "n_missing", "n_unique", "minimum", "maximum")]
#> # A tibble: 9 × 6
#>   variable    class     n_missing n_unique minimum maximum
#>   <chr>       <chr>         <int>    <int> <chr>   <chr>  
#> 1 event_id    integer           0        5 1       5      
#> 2 conflict_id numeric           0        2 1       2      
#> 3 year        numeric           0        2 2020    2021   
#> 4 location    character         0        2 NA      NA     
#> 5 low         numeric           0        3 0       2      
#> 6 best        numeric           0        3 1       3      
#> 7 high        numeric           0        4 2       5      
#> 8 latitude    numeric           0        5 10      21     
#> 9 longitude   numeric           0        5 40      51
```

## Validate assumptions without altering data

Validation checks are applied only when their required variables are
present. The result separates a compact summary from record-level
issues.

``` r

validation <- ucdp_validate(conflicts, key = "event_id")
validation$valid
#> [1] TRUE
validation$summary
#> # A tibble: 5 × 3
#>   check       status  n_issues
#>   <chr>       <chr>      <int>
#> 1 keys        pass           0
#> 2 dates       skipped        0
#> 3 fatalities  pass           0
#> 4 coordinates pass           0
#> 5 codes       skipped        0
validation$issues
#> # A tibble: 0 × 6
#> # ℹ 6 variables: check <chr>, severity <chr>, row <int>, column <chr>,
#> #   value <chr>, message <chr>
```

Warnings identify observations for inspection; they do not establish
that UCDP made a coding error. With `strict = TRUE`, warnings also make
the overall validation result invalid, which can be useful in automated
pipelines.

## Aggregate events and retain fatality uncertainty

Fatality estimates should be aggregated as a low, best, and high triplet
rather than reducing every observation to its best estimate alone.

``` r

ucdp_fatalities(
  conflicts,
  by = "year",
  fatality_missing = "propagate"
)
#> # A tibble: 2 × 7
#>    year n_observations n_complete n_missing fatalities_low fatalities_best
#>   <dbl>          <int>      <int>     <int>          <dbl>           <dbl>
#> 1  2020              2          2         0              1               3
#> 2  2021              3          3         0              5               8
#> # ℹ 1 more variable: fatalities_high <dbl>

conflict_year <- ucdp_aggregate(
  conflicts,
  unit = "conflict-year",
  id = "conflict_id",
  event_id = "event_id",
  fatality_missing = "propagate"
)
conflict_year
#> # A tibble: 3 × 8
#>   conflict_id  year n_events n_fatality_complete n_fatality_missing
#>         <dbl> <int>    <int>               <int>              <int>
#> 1           1  2020        2                   2                  0
#> 2           1  2021        1                   1                  0
#> 3           2  2021        2                   2                  0
#> # ℹ 3 more variables: fatalities_low <dbl>, fatalities_best <dbl>,
#> #   fatalities_high <dbl>

ucdp_validate(conflict_year, key = c("conflict_id", "year"))
#> UCDP data validation
#> Result: valid
#> Key: conflict_id, year
#> 
#> # A tibble: 5 × 3
#>   check       status  n_issues
#>   <chr>       <chr>      <int>
#> 1 keys        pass           0
#> 2 dates       skipped        0
#> 3 fatalities  pass           0
#> 4 coordinates skipped        0
#> 5 codes       skipped        0
```

[`ucdp_aggregate()`](https://christianoswald.github.io/ucdpR/reference/ucdp_aggregate.md)
also supports country, PRIO-GRID, and dyad units with yearly or monthly
periods. Common entity and fatality columns are detected, while `id`,
`date`, `low`, `best`, and `high` provide explicit overrides. If
`event_id` or `id` is present, duplicated event identifiers stop
aggregation by default; `event_id` can name a compound key. This
protects event counts and fatality totals from accidental double
counting.

The fatality policy is explicit. `fatality_missing = "propagate"` treats
a group total as unknown if any contributing estimate is missing;
`"remove"` produces a partial total and reports completeness counts; and
`"error"` stops when missing estimates occur.

## Construct complete panels transparently

``` r

panel_events <- data.frame(
  conflict_id = c(1, 1, 2),
  year = c(2020, 2022, 2021),
  low = c(0, 1, 2), best = c(1, 2, 3), high = c(2, 3, 4)
)

panel <- ucdp_panel(
  panel_events,
  unit = "conflict-year",
  start = 2019,
  end = 2023,
  coverage = c(2020, 2022),
  universe = 1:3,
  fill = "zero"
)
panel[c(
  "conflict_id", "year", "n_events", ".ucdp_observed",
  ".ucdp_in_coverage", ".ucdp_fill"
)]
#> # A tibble: 15 × 6
#>    conflict_id  year n_events .ucdp_observed .ucdp_in_coverage .ucdp_fill      
#>          <int> <int>    <int> <lgl>          <lgl>             <chr>           
#>  1           1  2019       NA FALSE          FALSE             outside_coverage
#>  2           1  2020        1 TRUE           TRUE              observed        
#>  3           1  2021        0 FALSE          TRUE              zero_filled     
#>  4           1  2022        1 TRUE           TRUE              observed        
#>  5           1  2023       NA FALSE          FALSE             outside_coverage
#>  6           2  2019       NA FALSE          FALSE             outside_coverage
#>  7           2  2020        0 FALSE          TRUE              zero_filled     
#>  8           2  2021        1 TRUE           TRUE              observed        
#>  9           2  2022        0 FALSE          TRUE              zero_filled     
#> 10           2  2023       NA FALSE          FALSE             outside_coverage
#> 11           3  2019       NA FALSE          FALSE             outside_coverage
#> 12           3  2020        0 FALSE          TRUE              zero_filled     
#> 13           3  2021        0 FALSE          TRUE              zero_filled     
#> 14           3  2022        0 FALSE          TRUE              zero_filled     
#> 15           3  2023       NA FALSE          FALSE             outside_coverage
```

Rows introduced to complete the panel remain identifiable. A zero-filled
row does not prove that UCDP observed a true zero; it records the
analyst’s chosen completion rule. Supplying `coverage` prevents periods
outside the dataset’s declared observational window from being turned
into structural zeroes. These rows have `.ucdp_in_coverage = FALSE`,
`.ucdp_fill = "outside_coverage"`, and missing measures. Coverage can be
global, as above, or entity-specific. Use `fill = "missing"` when
unobserved combinations inside coverage should remain missing, and
supply `universe` when the panel must include entities that never appear
in the event data. Here, conflict 3 is included only because it is in
the declared universe. In an applied study that universe should come
from the research design or a separate roster, not from an arbitrary
sequence of IDs. If you restrict the universe or date range, inspect how
many observed groups the restriction left out:

``` r

attr(panel, "ucdp_panel")$excluded_observed_groups
#> [1] 0
```

## Choose the analytical date

An explicit analytical date overrides the periods already stored in the
input. Here, an event beginning in December is assigned to January when
the research design uses its analytical date instead:

``` r

event <- data.frame(
  conflict_id = 1L, year = 2020L, month = 12L,
  date_start = as.Date("2020-12-31"),
  analytical_date = as.Date("2021-01-02")
)
by_start <- ucdp_aggregate(event, "conflict-month", date = "date_start")
by_analysis <- ucdp_aggregate(event, "conflict-month", date = "analytical_date")
stopifnot(by_start$month == 12L, by_analysis$month == 1L)
rbind(by_start, by_analysis)
#> # A tibble: 2 × 4
#>   conflict_id  year month n_events
#>         <int> <int> <int>    <int>
#> 1           1  2020    12        1
#> 2           1  2021     1        1
```

Record which date defines the unit of analysis before comparing period
counts.

## Retain provenance with live data

``` r

dir.create("provenance", showWarnings = FALSE)
prio <- ucdp_get(
  "prio", version = "25.1", format = "csv",
  dest_dir = "data-raw", keep_file = TRUE, overwrite = FALSE
)
metadata <- ucdp_metadata(prio)
utils::write.csv(metadata, "provenance/prio-25.1.csv",
                 row.names = FALSE)
ucdp_schema(prio)
validation <- ucdp_validate(prio, key = c("conflict_id", "year"))
validation$summary
stopifnot(validation$valid)
saveRDS(prio, "provenance/prio-25.1.rds")
```

The pinned version is an illustrative frozen release. A new project
should select and record the exact release required by its research
design rather than treating an example version as the current default.

On the second run, load the saved object and confirm that its provenance
matches both the saved record and the retained download. No download is
needed:

``` r

prio <- readRDS("provenance/prio-25.1.rds")
record <- utils::read.csv("provenance/prio-25.1.csv", colClasses = "character")
archive <- file.path("data-raw", record$file_name)
stopifnot(file.exists(archive))
metadata <- ucdp_metadata(prio)
stopifnot(
  identical(metadata$version, record$version),
  identical(metadata$md5, record$md5),
  identical(unname(tools::md5sum(archive)), record$md5)
)
stopifnot(ucdp_validate(prio, key = c("conflict_id", "year"))$valid)
```

The conflict panel above uses synthetic events; the live PRIO data here
are already at conflict-year level.

## Keep documentation with the release

Codebooks explain variables and coding rules; version histories explain
changes between releases; citation guidance records the attribution
requested by UCDP.

``` r

ucdp_codebook(
  "prio", version = "25.1", dest_dir = "documentation"
)
ucdp_version_history(
  "prio", version = "25.1", dest_dir = "documentation"
)
ucdp_cite("prio", version = "25.1") # Current guidance, annotated with the release used
```

Exact historical documentation is returned only when UCDP explicitly
lists a matching artifact. The package does not silently substitute a
current codebook for an older release.

## Use publication-specific replication files

UCDP’s replication archive is distinct from its ordinary dataset
catalog. It contains frozen files associated with particular
publications.

``` r

replication <- ucdp_replication_catalog(
  query = "Georeferenced", year = 2025, type = "data"
)

paths <- ucdp_replication_download(
  "ged", version = "25.1", year = 2025,
  dest_dir = "replication"
)

attr(paths, "ucdp_records")
attr(paths, "md5")
```

## A practical project record

For each empirical analysis, retain at least:

1.  the dataset name, exact version, and variant;
2.  the original file or its source URL and checksum;
3.  the retrieval date and `ucdpR` version;
4.  the matching codebook and version history;
5.  validation output and explicit filtering decisions;
6.  the R and package versions used, for example from
    [`sessionInfo()`](https://rdrr.io/r/utils/sessionInfo.html); and
7.  UCDP’s requested citation.

These records do not eliminate all sources of uncertainty, but they make
the analytical input reconstructable and revisions auditable.
