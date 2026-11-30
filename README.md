
<!-- README.md is generated from README.Rmd. Please edit that file. -->

# ucdpR

<!-- badges: start -->

[![R-CMD-check](https://github.com/christianoswald/ucdpR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/christianoswald/ucdpR/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License: GPL
v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
<!-- badges: end -->

`ucdpR` is a toolkit for reproducible research with data from the
[Uppsala Conflict Data Program](https://ucdp.uu.se/). It provides a
consistent R interface for finding, downloading, importing, documenting,
validating, spatially preparing, and comparing UCDP datasets.
Downloading data is the foundation, but the package is designed to grow
around the wider tasks that applied researchers repeatedly encounter
when working with UCDP data.

The package currently helps researchers:

- discover available datasets without hard-coding download URLs;
- download or directly import current and historical releases;
- pin exact versions for reproducible research;
- preserve source URLs, versions, retrieval details, and file checksums;
- retrieve official codebooks and dataset citation guidance;
- discover official version histories and publication replication
  materials;
- validate common identifiers, dates, fatality estimates, coordinates,
  and codes;
- inspect schemas and summarize or filter event precision;
- inventory fatality-estimate and precision uncertainty without
  conflating them;
- run explicit fatality scenarios, assumption-based sampling, and
  sensitivity analyses;
- aggregate events and reported fatality estimates to common analytical
  units;
- construct complete, explicitly labelled yearly and monthly panels;
- create provenance-preserving `sf` point data;
- assign georeferenced events to cells from the released `priogrid`
  package;
- harmonize year-sensitive Gleditsch-Ward and CoW country codes;
- prepare state-year and dyad-year data for `peacesciencer`; and
- audit retrospective changes between two releases; and
- prepare validated inputs for the external `uncertainUCDP` model.

Because the catalog is read from the official download center at run
time, new UCDP releases generally do not require a package update.
`ucdpR` does not bundle or redistribute UCDP data.

## Why ucdpR?

Applied researchers often download UCDP files manually, record versions
in project notes, and repeat similar validation, aggregation, and
spatial preparation steps across projects. This makes it easy for a
later data release or an undocumented transformation to change an
analysis. `ucdpR` brings these steps into a version-aware and testable
workflow while preserving the official files and UCDP’s requested
attribution.

The package complements rather than replaces adjacent research tools.
`peacesciencer` supports analysis-ready state and dyad workflows, while
`priogrid` provides the PRIO-GRID structure and spatial data
infrastructure. `ucdpR` focuses specifically on discovering,
documenting, validating, and transforming official UCDP releases, with
explicit bridges to those packages and ordinary `sf` workflows.

## Installation

``` r
# install.packages("ucdpR") # after CRAN release
# pak::pak("christianoswald/ucdpR")
```

## Guides

The package includes a concise getting-started guide and six detailed
vignettes:

``` r
vignette("getting-started", package = "ucdpR")
vignette("accessing-and-versioning", package = "ucdpR")
vignette("spatial-workflows", package = "ucdpR")
vignette("uncertainty-and-revisions", package = "ucdpR")
vignette("uncertainty-workflows", package = "ucdpR")
vignette("reproducible-research", package = "ucdpR")
vignette("interoperability", package = "ucdpR")
```

## Find and import data

``` r
library(ucdpR)

# See all current downloadable data files
catalog <- ucdp_catalog()

# Search without remembering exact titles
ucdp_search("georeferenced|candidate", catalog)

# Download a reproducible local copy
path <- ucdp_download("ged", format = "csv", dest_dir = "data-raw")

# Or download and import it directly
ged <- ucdp_get("ged", format = "csv")

# Inspect and download a frozen historical release
ucdp_versions("ged", format = "csv")
ged_24 <- ucdp_get("ged", version = "24.1", format = "csv")

# Monthly Candidate releases can be pinned in the same way
candidate <- ucdp_get("candidate", version = "25.0.12", format = "csv")

# Select a specific file when a dataset has multiple variants
brd <- ucdp_get("brd", variant = "dyadic", format = "csv")
```

For reproducible research, specify `version` explicitly and record the
returned filename, source metadata, and checksum. Imported objects
retain these details in their `ucdp_source` attribute. Cite the dataset
as requested by UCDP and avoid silently replacing frozen research data.
`ucdp_cite("ged")` retrieves the current citation guidance.

## Document provenance and retrieve codebooks

Objects imported with `ucdp_get()` retain their source record, exact
version, retrieval time, checksum, and the package version used.
Summarize these details alongside basic data coverage with:

``` r
ucdp_metadata(ged)

# Metadata can also be inspected before downloading a release
ucdp_metadata("ged", version = "24.1")
```

Download the official codebook listed with a dataset:

``` r
ucdp_codebook("ged", dest_dir = "documentation")
```

When several distinct documents match, refine the request with
`variant`. Historical requests return only codebooks explicitly
associated with the requested version and never silently substitute
current documentation.

Retrieve the corresponding official version history where one exists:

``` r
ucdp_version_history("prio", version = "24.1")
```

## Inspect structure and precision

Inspect variable classes, missingness, uniqueness, ranges, and examples:

``` r
ucdp_schema(ged)
```

For GED-style event data, summarize spatial and temporal precision:

``` r
ucdp_precision(ged)
ucdp_precision(ged, by = "year")

precise <- ucdp_filter_precision(
  ged,
  where_prec = 1:2,
  date_prec = 1:3
)
```

Precision filters are explicit: the requested numeric codes remain
visible in the analysis script, and missing values can be dropped,
retained, or treated as an error.

## Aggregate events and construct panels

Aggregate event counts and available low, best, and high fatality
estimates to country, PRIO-GRID, conflict, or dyad units:

``` r
country_year <- ucdp_aggregate(
  ged,
  unit = "country-year",
  fatality_missing = "propagate"
)

fatalities <- ucdp_fatalities(
  ged,
  by = c("country_id", "country", "year"),
  fatality_missing = "propagate"
)
```

Yearly and monthly units are supported. For monthly aggregation,
existing `year` and `month` columns are used when available; otherwise
the period can be derived from a date column. Duplicate event
identifiers are rejected by default to prevent accidental double
counting. Fatality missingness can be propagated, removed with
completeness counts, or treated as an error.

Construct a complete panel directly from raw data or from an
aggregation:

``` r
country_panel <- ucdp_panel(
  ged,
  unit = "country-year",
  start = 1989,
  end = 2025,
  coverage = c(1989, 2025),
  fill = "zero"
)
```

The `.ucdp_in_coverage` and `.ucdp_fill` columns distinguish inserted
structural zeroes from periods outside declared observational coverage.
An entity-specific coverage table can be supplied when coverage differs
across panel units.

Inserted rows are marked with `.ucdp_observed = FALSE` and
`.ucdp_fill = "zero_filled"`. This distinction is important: a
zero-filled combination is an analytical construction and is not
presented as an observed source record. Use `fill = "missing"` when
absence should remain `NA`, and pass an explicit `universe` to include
entities that never occur in the input.

## Interoperate with priogrid and peacesciencer

Assign GED events to the configured half-degree grid from the released
[`priogrid`](https://prio-data.github.io/priogrid/) package:

``` r
# priogrid is currently installed from GitHub; sf and terra are also required
# renv::install("prio-data/priogrid")
ged_pg <- ucdp_to_priogrid(ged)

grid_year <- ucdp_aggregate(ged_pg, unit = "grid-year", id = "pgid")
```

Country-code conversion is year-sensitive. By default, the mapping is
built from `peacesciencer`; a frozen `year`/`gwcode`/`ccode` table may
instead be supplied through `crosswalk` for exact replication:

``` r
country_year <- ucdp_country_crosswalk(
  country_year,
  from = "gw",
  code = "country_id"
)

ps_country_year <- ucdp_to_peacesciencer(
  country_year,
  type = "state-year",
  system = "gw",
  code = "country_id"
)
```

The bridge standardizes keys and declares `peacesciencer` attributes; it
does not silently aggregate duplicate observations. This makes
unit-of-analysis decisions visible in the research script. The output
conventions (`pgid`, `gwcode`, `ccode`, and `year`) are intentionally
simple so a future `priogridR` package can support them without breaking
existing workflows.

## Prepare spatial data

Convert event coordinates to an `sf` object while retaining UCDP
provenance:

``` r
ged_sf <- ucdp_as_sf(ged)
```

`sf` is optional and is only required for spatial conversion. The
resulting EPSG 4326 point data provide a stable basis for later spatial
joins, including workflows with the released `priogrid` package and the
planned `priogridR`.

## Retrieve publication replication files

UCDP maintains a publication-specific archive containing frozen
datasets, codebooks, version histories, appendices, and special data
variants:

``` r
replication <- ucdp_replication_catalog(year = 2025)

ucdp_replication_download(
  "ged",
  version = "25.1",
  dest_dir = "replication"
)
```

Ambiguous download requests fail unless they are refined or
`download_all = TRUE` is supplied.

## Validate imported data

`ucdp_validate()` performs transparent, non-destructive diagnostics:

``` r
validation <- ucdp_validate(ged)
validation$summary
validation$issues
```

The function checks plausible observation keys, date consistency,
fatality bounds, coordinate ranges, and selected UCDP categorical codes
when the relevant variables are present. Warnings flag values for
inspection rather than asserting that UCDP made a coding error. Use
`strict = TRUE` when warnings should also make the overall result
invalid.

## Compare releases

UCDP datasets can be retrospectively revised. `ucdp_compare_versions()`
turns two official releases into a structured revision audit:

``` r
comparison <- ucdp_compare_versions(
  "ged",
  old_version = "24.1",
  new_version = "25.1"
)

comparison$overview   # added, removed, modified, and unchanged rows
comparison$variables  # number of revisions by variable
comparison$added      # complete newly added observations
comparison$removed    # complete removed observations
comparison$modified   # keys and variables changed in matched observations
```

For cell-level old and new values, set `detail = "cells"`. For large
releases where only counts are required, use `detail = "summary"` to
limit memory use.

## Evaluate uncertainty assumptions

Inventory fatality-estimate completeness and spatial and temporal
precision without collapsing them into a single score:

``` r
ucdp_uncertainty(ged, by = "year")
```

Construct low, best, and high fatality scenarios, or run a systematic
sensitivity grid across scenarios and precision rules:

``` r
scenarios <- ucdp_scenarios(ged, by = "year")

sensitivity <- ucdp_sensitivity(
  ged,
  where_prec = list(all = NULL, precise = 1:2),
  analysis = function(x) sum(x$.ucdp_fatalities, na.rm = TRUE)
)
```

`ucdp_sample_fatalities()` can generate reproducible integer draws under
an explicit uniform or triangular distribution. This function is
experimental: UCDP’s reported estimates do not define a probability
distribution, so the chosen distribution is an analyst-imposed
assumption. `ucdp_to_uncertainUCDP()` prepares validated input for the
external `uncertainUCDP` model without reimplementing it. See
`vignette("uncertainty-workflows", package = "ucdpR")` for a complete
offline workflow and interpretation guidance.

## Package direction

Future convenience functions will build on the same principles:
reproducible inputs, explicit versions, transparent transformations, and
outputs that fit ordinary R workflows. The aim is to reduce recurring
data-management work for UCDP users while keeping analytical choices
visible and under the researcher’s control.

## AI-assisted development

This package has been developed with assistance from OpenAI’s ChatGPT
and Codex. AI tools have been used to support code drafting and
refactoring, test development, documentation, troubleshooting, and
discussion of package design.

All substantive design decisions, review of generated material, package
testing, and responsibility for the correctness and maintenance of
`ucdpR` remain with the package author. AI-assisted contributions are
reviewed and validated through the package’s test suite, examples, and
`R CMD check` before release.

## Scope and attribution

This package is an independent community client. It is not affiliated
with or endorsed by UCDP or Uppsala University, and it does not
redistribute UCDP data. Data remain subject to UCDP’s documentation,
citation guidance, and terms.
