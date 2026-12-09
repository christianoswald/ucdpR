# Contributing to ucdpR

Bug reports and pull requests are welcome at
<https://github.com/christianoswald/ucdpR>. Please include a minimal
reproducible example with bug reports. New code should include tests and
should pass `devtools::check()` and `urlchecker::url_check()`.

By contributing, you agree to follow the project’s code of conduct.

### Smoke tests

The default test suite does not contact the live UCDP site. To exercise
live discovery, citation retrieval and a BRD download, run:

``` r

withr::with_envvar(c(UCDPR_RUN_LIVE = "true"),
                  devtools::test(filter = "^live$"))
```

To run the optional `peacesciencer` and `uncertainUCDP` handoff tests,
install both packages and run the following in a fresh R session. Attach
`peacesciencer` so that
[`add_nmc()`](https://rdrr.io/pkg/peacesciencer/man/add_nmc.html) can
resolve its bundled `cow_nmc` data.

``` r

library(peacesciencer)
withr::with_envvar(c(UCDPR_RUN_INTEGRATIONS = "true"),
                  devtools::test(filter = "^interoperability$"))
```
