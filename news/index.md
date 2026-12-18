# Changelog

## ucdpR 0.8.6

- Country crosswalks distinguish missing input keys from complete keys
  without a usable counterpart. The unmatched policy applies to the
  latter.
- Version comparisons reject conflicting recorded release identifiers
  and retain source metadata for both inputs.
- PRIO-GRID extraction rejects non-point sf geometries.
- Aggregation and panels reject malformed analytical dates and use UTC
  when deriving calendar dates from timestamps.
- The interoperability and uncertainty-and-revisions vignettes
  illustrate these behaviors with offline examples.

## ucdpR 0.8.5

- Honor explicit dates in aggregation and panels built from raw
  observations.
- Reject ambiguous update checks across series with differing versions.
- Report missing geometries and unassigned cells before dropping rows.
- Reject colliding archive destination filenames before any transfer.
- Document explicit numeric comparison keys for grouped sensitivity
  results and expand the reproducibility, access, and spatial vignettes.

## ucdpR 0.8.4

- Compare non-finite numeric values exactly, and reject infinite
  tolerances.
- Report observed groups excluded by panel restrictions and deduplicate
  vector universes.
- Require citation content after a bare citation marker and exclude
  trailing page text from citation lists.
- Reject directory download destinations and test rollback after a
  failed final file move.
- Fix uniform fatality sampling at the upper integer boundary.
- Expand the offline import regression tests and update all seven
  vignettes, including a second-run checksum verification example.
- Make live and external-package smoke tests opt-in.

## ucdpR 0.8.3

- Temporary imports in
  [`ucdp_get()`](https://christianoswald.github.io/ucdpR/reference/ucdp_get.md)
  leave the user-supplied destination untouched. Use `keep_file = TRUE`
  to retain the downloaded archive there.
- Update checks now compare dotted numeric versions component by
  component and return `NA` when the version ordering is indeterminate.
- Fixed one-draw list output from
  [`ucdp_sample_fatalities()`](https://christianoswald.github.io/ucdpR/reference/ucdp_sample_fatalities.md)
  for multiple observations.
- Fatality validation checks recognized estimate columns, parses factors
  by their labels, and flags non-finite estimates without rejecting
  legitimate non-monotonic GED triplets by default.
- Revised all seven vignettes to show practical research decisions and
  distinguish offline examples from live or optional-package workflows.

## ucdpR 0.8.2

- Restored
  [`ucdp_cite()`](https://christianoswald.github.io/ucdpR/reference/ucdp_cite.md)
  compatibility with the current nested UCDP download page and added
  optional version annotation to citation guidance.
- Corrected the treatment of UCDP GED fatality estimates: legitimate
  non-monotonic low, best, and high values are now preserved instead of
  being rejected as invalid bounds.
- Added non-monotonic estimate diagnostics to
  [`ucdp_uncertainty()`](https://christianoswald.github.io/ucdpR/reference/ucdp_uncertainty.md)
  and changed
  [`ucdp_validate()`](https://christianoswald.github.io/ucdpR/reference/ucdp_validate.md)
  to report these observations as warnings rather than data errors.
  Existing width metrics are retained for compatibility, alongside
  clearer range-across-estimates metrics.
- Updated assumption-based sampling to use the full reported estimate
  envelope while retaining the best estimate as the triangular mode.
- Expanded regression tests and uncertainty documentation for UCDP
  summary events and upstream page-structure changes.

## ucdpR 0.8.1

- Audited all package vignettes for executable and substantive
  consistency.
- Corrected the `uncertainUCDP` example so mixed violence types are
  processed one event at a time rather than passed as an unsupported
  mixed model vector.
- Revised synthetic examples to distinguish event identifiers from
  conflict identifiers and to demonstrate meaningful conflict-year
  aggregation and validation keys.
- Updated the getting-started guide to reflect all six detailed
  vignettes and the package’s current aggregation, panel, uncertainty,
  and interoperability capabilities.
- Added a precision-sensitivity example, clearer cross-vignette
  navigation, and guidance that pinned versions are illustrative frozen
  releases.

## ucdpR 0.8.0

- Added
  [`ucdp_uncertainty()`](https://christianoswald.github.io/ucdpR/reference/ucdp_uncertainty.md)
  to inventory fatality-bound completeness and spatial and temporal
  precision without collapsing distinct uncertainty dimensions into a
  single score.
- Added
  [`ucdp_scenarios()`](https://christianoswald.github.io/ucdpR/reference/ucdp_scenarios.md)
  and the experimental
  [`ucdp_sample_fatalities()`](https://christianoswald.github.io/ucdpR/reference/ucdp_sample_fatalities.md)
  for explicit low, best, and high analyses and reproducible
  assumption-based draws within reported fatality bounds.
- Added
  [`ucdp_sensitivity()`](https://christianoswald.github.io/ucdpR/reference/ucdp_sensitivity.md)
  and
  [`ucdp_compare_scenarios()`](https://christianoswald.github.io/ucdpR/reference/ucdp_compare_scenarios.md)
  to evaluate and compare analyses across fatality scenarios and
  alternative precision rules.
- Added
  [`ucdp_to_uncertainUCDP()`](https://christianoswald.github.io/ucdpR/reference/ucdp_to_uncertainUCDP.md)
  as a narrow, validated adapter to the external `uncertainUCDP` model
  interface.
- Added an offline uncertainty-workflows vignette, examples, tests, and
  pkgdown reference organization. Documentation distinguishes reported
  UCDP bounds from probability intervals and analyst-imposed sampling
  assumptions.

## ucdpR 0.7.4

- Added explicit global and entity-specific observational coverage to
  [`ucdp_panel()`](https://christianoswald.github.io/ucdpR/reference/ucdp_panel.md).
  Panel rows outside declared coverage remain missing and are labelled
  `"outside_coverage"`, preventing them from being mistaken for
  structural zeroes.
- Added pre-aggregation duplicate event-key detection to
  [`ucdp_aggregate()`](https://christianoswald.github.io/ucdpR/reference/ucdp_aggregate.md).
  Exact and conflicting duplicate records are distinguished, with
  explicit error, warning, and allow policies.
- Defined missing-value semantics for fatality aggregation through
  `fatality_missing = "remove"`, `"propagate"`, or `"error"`, while
  retaining `na_rm` for backward compatibility and reporting
  partial-total diagnostics.
- Added defensive validation of live catalog discovery. Empty or
  malformed catalogs now fail informatively, while unexpectedly small
  results warn about possible upstream page changes.
- Expanded offline fixtures, regression tests, examples, and vignette
  guidance for these data-integrity safeguards.

## ucdpR 0.7.3

- Downloads now complete in a temporary file before replacing their
  final destination, so failed overwrite attempts preserve existing
  files.
- Integer-coded values are parsed strictly instead of silently
  truncating fractional or non-finite values.
- [`ucdp_update_available()`](https://christianoswald.github.io/ucdpR/reference/ucdp_update_available.md)
  now selects the latest relevant current release independently of
  catalog row order and supports `variant` and `format` filters.
- [`ucdp_as_sf()`](https://christianoswald.github.io/ucdpR/reference/ucdp_as_sf.md)
  now applies `missing = "keep"`, `"drop"`, or `"error"` consistently to
  existing `sf` objects with empty geometries.
- [`ucdp_cite()`](https://christianoswald.github.io/ucdpR/reference/ucdp_cite.md)
  now reports an informative error when a dataset is found but its
  citation guidance cannot be extracted.
- Removed the Codecov workflow, badge, and unused `covr` suggestion
  while retaining the package’s automated multi-platform checks and test
  suite.

## ucdpR 0.7.2

- Restored the README disclosure describing the package’s AI-assisted
  development and human review process.
- Added machine-readable citation metadata, GitHub issue and
  pull-request templates, and automated Codecov test-coverage reporting.
- Expanded the README with a statement of need and the package’s
  relationship to adjacent peace and conflict research tools.
- Made live catalog tests robust to routine annual changes in UCDP’s
  temporal coverage labels.
- Standardized network errors from
  [`ucdp_cite()`](https://christianoswald.github.io/ucdpR/reference/ucdp_cite.md)
  and added offline tests for citation, dataset, codebook, and
  replication-download failures.
- Added validation that rejects unsafe paths in downloaded ZIP archives
  before extraction.

## ucdpR 0.7.1

- Added the package author’s ORCID identifier to the structured package
  metadata so it is displayed and linked by pkgdown.
- Standardized the pkgdown navigation with an explicit Articles dropdown
  that provides direct access to the getting-started guide and
  research-workflow vignettes.
- Added `README.Rmd` as the canonical README source so the rendered
  `README.md` can be regenerated with `devtools::build_readme()`.

## ucdpR 0.7.0

- Ensured
  [`ucdp_to_priogrid()`](https://christianoswald.github.io/ucdpR/reference/ucdp_to_priogrid.md)
  works across supported `terra` releases whose matrix-coordinate
  extraction method does not accept an `ID` argument.
- Added
  [`ucdp_to_priogrid()`](https://christianoswald.github.io/ucdpR/reference/ucdp_to_priogrid.md)
  to assign georeferenced UCDP observations to the `pgid` cells produced
  by the released `priogrid` package. Custom or frozen grid rasters are
  supported for reproducible and future-compatible workflows.
- Added
  [`ucdp_country_crosswalk()`](https://christianoswald.github.io/ucdpR/reference/ucdp_country_crosswalk.md)
  for explicit, year-sensitive conversion between Gleditsch-Ward and
  Correlates of War country identifiers, using `peacesciencer` or a
  user-supplied frozen crosswalk.
- Added
  [`ucdp_to_peacesciencer()`](https://christianoswald.github.io/ucdpR/reference/ucdp_to_peacesciencer.md)
  to standardize state-year and dyad-year keys, verify their uniqueness,
  and declare the attributes expected by `peacesciencer`.
- Added an interoperability vignette, help-page examples, and synthetic
  tests.

## ucdpR 0.6.0

- Added
  [`ucdp_aggregate()`](https://christianoswald.github.io/ucdpR/reference/ucdp_aggregate.md)
  for event counts and fatality-bound aggregation at country, PRIO-GRID,
  conflict, and dyad units with yearly or monthly periods.
- Added
  [`ucdp_panel()`](https://christianoswald.github.io/ucdpR/reference/ucdp_panel.md)
  to construct complete analytical panels from raw or aggregated data.
  Inserted combinations are explicitly identified as zero-filled or
  missing and never silently presented as observed groups.
- Added
  [`ucdp_fatalities()`](https://christianoswald.github.io/ucdpR/reference/ucdp_fatalities.md)
  to summarize low, best, and high UCDP fatality estimates with
  completeness diagnostics and configurable missing-value behavior.
- Expanded tests, examples, README guidance, and the
  reproducible-research vignette for aggregation and panel workflows.

## ucdpR 0.5.1

- Added four focused vignettes covering data access and versioning,
  spatial workflows, uncertainty and revisions, and reproducible
  research.
- Reworked the getting-started vignette into a concise package overview.
- Expanded help-page examples for every exported function, using
  runnable synthetic data and catalogs wherever the function does not
  require network access or file downloads.

## ucdpR 0.5.0

- Added
  [`ucdp_as_sf()`](https://christianoswald.github.io/ucdpR/reference/ucdp_as_sf.md)
  for provenance-preserving conversion of georeferenced UCDP data to
  optional `sf` point objects.
- Added
  [`ucdp_precision()`](https://christianoswald.github.io/ucdpR/reference/ucdp_precision.md)
  and
  [`ucdp_filter_precision()`](https://christianoswald.github.io/ucdpR/reference/ucdp_filter_precision.md)
  to describe and filter GED spatial and temporal precision codes.
- Added
  [`ucdp_version_history()`](https://christianoswald.github.io/ucdpR/reference/ucdp_version_history.md)
  to retrieve official current or historical dataset version histories.
- Added
  [`ucdp_replication_catalog()`](https://christianoswald.github.io/ucdpR/reference/ucdp_replication_catalog.md)
  and
  [`ucdp_replication_download()`](https://christianoswald.github.io/ucdpR/reference/ucdp_replication_download.md)
  for publication-specific frozen data, codebooks, version histories,
  and supplementary files in UCDP’s official replication archive.
- Added
  [`ucdp_schema()`](https://christianoswald.github.io/ucdpR/reference/ucdp_schema.md)
  to inspect variable classes, missingness, uniqueness, ranges,
  examples, and attached provenance.
- Added `sf` as an optional dependency and excluded the default local
  `replication/` download directory from builds and version control.

## ucdpR 0.4.1

- Excluded the suggested local `documentation/` download directory from
  source builds and version control so saved codebooks do not trigger an
  `R CMD check` NOTE.

## ucdpR 0.4.0

- Added
  [`ucdp_metadata()`](https://christianoswald.github.io/ucdpR/reference/ucdp_metadata.md)
  to summarize dataset provenance, dimensions, temporal coverage, and
  coordinate coverage from imported objects, downloaded paths, or
  catalog records.
- Added
  [`ucdp_codebook()`](https://christianoswald.github.io/ucdpR/reference/ucdp_codebook.md)
  to locate and download official UCDP codebooks, including
  exact-version safeguards and support for documentation variants.
- Added
  [`ucdp_validate()`](https://christianoswald.github.io/ucdpR/reference/ucdp_validate.md)
  with structured diagnostics for observation keys, dates, fatality
  estimates, coordinates, and selected UCDP codes.
- New downloads now retain retrieval time and the `ucdpR` package
  version in addition to the catalog record, dataset version, and
  checksum.

## ucdpR 0.3.4

- Reframed the package documentation around reproducible UCDP research
  workflows and present and future convenience functions, rather than
  data downloading alone.
- Expanded the README and introductory vignette with a dedicated
  release- comparison workflow and clearer guidance on package scope and
  direction.

## ucdpR 0.3.3

- Corrected the synthetic HTML fixture used to test catalog text
  extraction. The fixture now spells “Yearly Datasets” correctly while
  retaining the nested-element structure that guards against dropped
  letters.

## ucdpR 0.3.2

- Corrected `clean_text()`: its former regular expression removed the
  literal lower-case letters `n`, `r`, and `t` under R’s default regex
  engine. Whitespace normalization now relies solely on the portable
  POSIX space class.
- Documented the [`print()`](https://rdrr.io/r/base/print.html) and
  [`summary()`](https://rdrr.io/r/base/summary.html) methods separately
  so their method arguments no longer produce an `R CMD check` warning.

## ucdpR 0.3.1

- Fixed catalog titles losing lower-case `n`, `r`, and `t` characters
  because CSS-aware text extraction treated UCDP’s one-letter markup as
  hidden.
- Restricted URL-based canonical naming to genuine fallback cases,
  preventing auxiliary datasets from being relabeled as similarly named
  core datasets.
- Applied the same robust text extraction to citation discovery.

## ucdpR 0.3.0

- Added
  [`ucdp_compare_versions()`](https://christianoswald.github.io/ucdpR/reference/ucdp_compare_versions.md)
  to audit retrospective changes between two downloaded or preloaded
  UCDP releases. It reports schema changes and added, removed, modified,
  and unchanged observations, with optional cell-level details and
  numeric tolerance.

## ucdpR 0.2.3

- CSV imports now detect type-guessing failures and automatically
  re-read with full-file inference. This correctly treats occasionally
  comma-separated UCDP identifier fields as character without slowing
  every import by default.
- Explicit `readr` controls such as `col_types` and `guess_max` remain
  honored.

## ucdpR 0.2.2

- Removed a non-ASCII character from executable R code.
- Qualified [`utils::head()`](https://rdrr.io/r/utils/head.html) for
  clean static code analysis.
- Excluded development-only files from the CRAN source archive.

## ucdpR 0.2.1

- Fixed live catalog discovery after UCDP served dataset headings at a
  different HTML level than the rendered page suggested.
- Fixed the multiple-match diagnostic so it includes a stable headline
  and can be tested reliably.

## ucdpR 0.2.0

- Historical releases are now discovered from UCDP’s dedicated archive.
- Added
  [`ucdp_versions()`](https://christianoswald.github.io/ucdpR/reference/ucdp_versions.md)
  to inspect downloadable versions before selection.
- `version` now supports annual and monthly Candidate release
  identifiers.
- Downloads and imported objects retain source, version, and checksum
  metadata.
- Improved detection of historical dyadic and conflict-level variants.

## ucdpR 0.1.0

- Initial release.
- Added live catalog discovery, search, download, import, citation, and
  update checking helpers.
