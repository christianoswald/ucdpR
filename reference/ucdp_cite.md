# Retrieve citation guidance for a UCDP dataset

This function extracts the citation block displayed below a dataset on
the official UCDP download page. Always report the dataset version in
your own work and consult the downloaded codebook for dataset-specific
guidance.

## Usage

``` r
ucdp_cite(dataset, quiet = FALSE, version = NULL)
```

## Arguments

- dataset:

  Dataset name or alias.

- quiet:

  Suppress status messages?

- version:

  Optional dataset version used in the caller's analysis. This annotates
  the returned guidance; the guidance itself is read from the current
  UCDP download page and may not be release-specific.

## Value

A character vector containing the citation guidance.

## Examples

``` r
if (FALSE) { # \dontrun{
# Citation guidance is read from the live UCDP download page.
ucdp_cite("ged")
} # }
```
