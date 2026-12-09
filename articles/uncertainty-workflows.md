# Uncertainty workflows

Uncertainty in UCDP data is multidimensional. Fatality fields describe
the reported low, best, and high estimates. Spatial and temporal
precision codes describe how precisely an event is located in place and
time. Retrospective revisions describe changes between releases. These
quantities answer different questions, and `ucdpR` does not collapse
them into a single score.

The examples below are fully offline and use small synthetic data.

``` r

library(ucdpR)

events <- data.frame(
  id = 1:6,
  year = c(2020, 2020, 2020, 2021, 2021, 2021),
  low = c(1, 2, 0, 4, 1, NA),
  best = c(2, 3, 1, 5, 2, NA),
  high = c(4, 5, 2, 3, 4, NA),
  where_prec = c(1, 2, 3, 1, 6, 2),
  date_prec = c(1, 2, 4, 1, 5, 2),
  type_of_violence = c(1, 1, 2, 3, 1, 2)
)
```

## Inventory reported uncertainty

Begin with a descriptive inventory. This reveals incomplete fatality
triplets, the range across complete estimates, non-monotonic triplets,
and the distribution of precision codes.

``` r

ucdp_uncertainty(events)
#> # A tibble: 22 × 4
#>    dimension metric             value n_observations
#>    <chr>     <chr>              <dbl>          <int>
#>  1 fatality  n_complete         5                  6
#>  2 fatality  n_partial          0                  6
#>  3 fatality  n_all_missing      1                  6
#>  4 fatality  share_complete     0.833              6
#>  5 fatality  n_nonmonotonic     1                  6
#>  6 fatality  share_nonmonotonic 0.167              6
#>  7 fatality  n_low_above_best   0                  6
#>  8 fatality  n_best_above_high  1                  6
#>  9 fatality  mean_bound_width   2                  6
#> 10 fatality  median_bound_width 3                  6
#> # ℹ 12 more rows
by_year <- ucdp_uncertainty(events, by = "year")
by_year[by_year$metric %in% c(
  "n_complete", "n_nonmonotonic", "share_nonmonotonic",
  "mean_bound_width", "mean_estimate_range"
), ]
#> # A tibble: 10 × 5
#>     year dimension metric              value n_observations
#>    <dbl> <chr>     <chr>               <dbl>          <int>
#>  1  2020 fatality  n_complete          3                  3
#>  2  2020 fatality  n_nonmonotonic      0                  3
#>  3  2020 fatality  share_nonmonotonic  0                  3
#>  4  2020 fatality  mean_bound_width    2.67               3
#>  5  2020 fatality  mean_estimate_range 2.67               3
#>  6  2021 fatality  n_complete          2                  3
#>  7  2021 fatality  n_nonmonotonic      1                  3
#>  8  2021 fatality  share_nonmonotonic  0.333              3
#>  9  2021 fatality  mean_bound_width    1                  3
#> 10  2021 fatality  mean_estimate_range 2.5                3
```

The output keeps fatality, spatial, and temporal dimensions separate. A
wider fatality range is not interchangeable with a less precise
location.

UCDP’s `low`, `best`, and `high` labels do not always form an ordered
interval. In particular, deductions used to avoid double counting in
summary events can produce a `high` value below `best` or `low`. `ucdpR`
preserves those published values and reports `n_nonmonotonic`,
`share_nonmonotonic`, `n_low_above_best`, and `n_best_above_high` as
diagnostics. Do not sort or replace these estimates merely to impose
`low <= best <= high`.

`share_nonmonotonic` divides by all observations in the group, including
incomplete triplets. The legacy width metric uses signed `high - low`
where both endpoints are present; the estimate range uses maximum minus
minimum across complete triplets and is never negative.

## Treat reported estimates as scenarios

[`ucdp_scenarios()`](https://christianoswald.github.io/ucdpR/reference/ucdp_scenarios.md)
creates explicit low, best, and high analytical scenarios. The estimates
are not treated as confidence or credible intervals and are not assumed
to be monotonic.

``` r

scenario_rows <- ucdp_scenarios(events)
head(scenario_rows)
#> # A tibble: 6 × 7
#>      id  year where_prec date_prec type_of_violence fatality_scenario fatalities
#>   <int> <dbl>      <dbl>     <dbl>            <dbl> <chr>                  <dbl>
#> 1     1  2020          1         1                1 low                        1
#> 2     2  2020          2         2                1 low                        2
#> 3     3  2020          3         4                2 low                        0
#> 4     4  2021          1         1                3 low                        4
#> 5     5  2021          6         5                1 low                        1
#> 6     6  2021          2         2                2 low                       NA

year_scenarios <- ucdp_scenarios(
  events,
  by = "year",
  format = "wide",
  fatality_missing = "remove"
)
year_scenarios
#> # A tibble: 2 × 7
#>    year n_observations n_complete n_missing fatalities_low fatalities_best
#>   <dbl>          <int>      <int>     <int>          <dbl>           <dbl>
#> 1  2020              3          3         0              3               6
#> 2  2021              3          2         1              5               7
#> # ℹ 1 more variable: fatalities_high <dbl>
```

Scenario differences can be made explicit:

``` r

ucdp_compare_scenarios(scenario_rows, by = "id")
#> # A tibble: 18 × 7
#>       id fatality_scenario fatalities reference_scenario reference_value
#>    <int> <chr>                  <dbl> <chr>                        <dbl>
#>  1     1 low                        1 best                             2
#>  2     2 low                        2 best                             3
#>  3     3 low                        0 best                             1
#>  4     4 low                        4 best                             5
#>  5     5 low                        1 best                             2
#>  6     6 low                       NA best                            NA
#>  7     1 best                       2 best                             2
#>  8     2 best                       3 best                             3
#>  9     3 best                       1 best                             1
#> 10     4 best                       5 best                             5
#> 11     5 best                       2 best                             2
#> 12     6 best                      NA best                            NA
#> 13     1 high                       4 best                             2
#> 14     2 high                       5 best                             3
#> 15     3 high                       2 best                             1
#> 16     4 high                       3 best                             5
#> 17     5 high                       4 best                             2
#> 18     6 high                      NA best                            NA
#> # ℹ 2 more variables: difference <dbl>, relative_difference <dbl>
```

## Sample only under a stated assumption

[`ucdp_sample_fatalities()`](https://christianoswald.github.io/ucdpR/reference/ucdp_sample_fatalities.md)
is experimental. It samples integer fatalities across the envelope from
the minimum to the maximum of the three reported estimates under a
user-selected uniform or triangular distribution. For the triangular
distribution, `best` is the mode. UCDP does not imply either
distribution: it is an analytical assumption that must be reported and
defended.

``` r

complete_events <- events[stats::complete.cases(
  events[c("low", "best", "high")]
), ]

draws <- ucdp_sample_fatalities(
  complete_events,
  n = 5,
  distribution = "triangular",
  seed = 2026,
  id = "id"
)
head(draws)
#> # A tibble: 6 × 3
#>      id .draw fatalities
#>   <int> <int>      <int>
#> 1     1     1          3
#> 2     1     2          2
#> 3     1     3          2
#> 4     1     4          2
#> 5     1     5          2
#> 6     2     1          2
attr(draws, "ucdp_sampling_spec")
#> $n
#> [1] 5
#> 
#> $distribution
#> [1] "triangular"
#> 
#> $seed
#> [1] 2026
#> 
#> $id
#> [1] "id"
#> 
#> $fatality_columns
#>    low   best   high 
#>  "low" "best" "high" 
#> 
#> $missing
#> [1] "error"
#> 
#> $interpretation
#> [1] "Analyst-assumed distribution across the envelope of reported UCDP estimates; best is the triangular mode"
```

Supplying a seed makes the result reproducible without replacing the
caller’s existing random-number state. The returned specification
records the chosen distribution and column mapping.

## Run a sensitivity grid

[`ucdp_sensitivity()`](https://christianoswald.github.io/ucdpR/reference/ucdp_sensitivity.md)
crosses fatality scenarios with named precision rules. An analysis
function can return one number, a named vector, or a one-row data frame
for each specification.

``` r

sensitivity <- ucdp_sensitivity(
  complete_events,
  scenarios = c("low", "best", "high"),
  where_prec = list(all = NULL, precise = 1:2),
  date_prec = list(all = NULL, precise = 1:2),
  analysis = function(x) {
    c(events = nrow(x), fatalities = sum(x$.ucdp_fatalities))
  }
)

sensitivity$specifications
#> # A tibble: 12 × 7
#>    .specification .scenario .where_precision .date_precision n_rows status error
#>             <int> <chr>     <chr>            <chr>            <int> <chr>  <chr>
#>  1              1 low       all              all                  5 ok     NA   
#>  2              2 low       all              precise              3 ok     NA   
#>  3              3 low       precise          all                  3 ok     NA   
#>  4              4 low       precise          precise              3 ok     NA   
#>  5              5 best      all              all                  5 ok     NA   
#>  6              6 best      all              precise              3 ok     NA   
#>  7              7 best      precise          all                  3 ok     NA   
#>  8              8 best      precise          precise              3 ok     NA   
#>  9              9 high      all              all                  5 ok     NA   
#> 10             10 high      all              precise              3 ok     NA   
#> 11             11 high      precise          all                  3 ok     NA   
#> 12             12 high      precise          precise              3 ok     NA
results <- sensitivity$results
results$meets_threshold <- results$fatalities >= 11
best <- results[results$.scenario == "best", ]
stopifnot(
  best$meets_threshold[best$.where_precision == "all" & best$.date_precision == "all"],
  !best$meets_threshold[best$.where_precision == "precise" &
                         best$.date_precision == "precise"]
)
results[c(".scenario", ".where_precision", ".date_precision",
          "fatalities", "meets_threshold")]
#> # A tibble: 12 × 5
#>    .scenario .where_precision .date_precision fatalities meets_threshold
#>    <chr>     <chr>            <chr>                <dbl> <lgl>          
#>  1 low       all              all                      8 FALSE          
#>  2 low       all              precise                  7 FALSE          
#>  3 low       precise          all                      7 FALSE          
#>  4 low       precise          precise                  7 FALSE          
#>  5 best      all              all                     13 TRUE           
#>  6 best      all              precise                 10 FALSE          
#>  7 best      precise          all                     10 FALSE          
#>  8 best      precise          precise                 10 FALSE          
#>  9 high      all              all                     18 TRUE           
#> 10 high      all              precise                 12 TRUE           
#> 11 high      precise          all                     12 TRUE           
#> 12 high      precise          precise                 12 TRUE
```

Eleven fatalities is an illustrative decision threshold, not a UCDP
definition. The all-events best estimate meets it; applying both
precision filters drops the best estimate below it. The conclusion
depends on the analytical rule.

Compare the fatality result with the best estimate within each precision
rule:

``` r

ucdp_compare_scenarios(
  sensitivity,
  value = "fatalities",
  by = c(".where_precision", ".date_precision")
)
#> # A tibble: 12 × 8
#>    .where_precision .date_precision .scenario fatalities reference_scenario
#>    <chr>            <chr>           <chr>          <dbl> <chr>             
#>  1 all              all             low                8 best              
#>  2 all              precise         low                7 best              
#>  3 precise          all             low                7 best              
#>  4 precise          precise         low                7 best              
#>  5 all              all             best              13 best              
#>  6 all              precise         best              10 best              
#>  7 precise          all             best              10 best              
#>  8 precise          precise         best              10 best              
#>  9 all              all             high              18 best              
#> 10 all              precise         high              12 best              
#> 11 precise          all             high              12 best              
#> 12 precise          precise         high              12 best              
#> # ℹ 3 more variables: reference_value <dbl>, difference <dbl>,
#> #   relative_difference <dbl>
```

These comparisons show sensitivity to specified analytical decisions;
they do not estimate the probability that any scenario is true.

## Prepare input for uncertainUCDP

[`ucdp_to_uncertainUCDP()`](https://christianoswald.github.io/ucdpR/reference/ucdp_to_uncertainUCDP.md)
is a narrow adapter. It maps a fatality column and UCDP type-of-violence
codes to the `fatalities` and `tov` arguments used by `uncertainUCDP`.
It validates the mapping but does not fit or reproduce the external
package’s statistical model.

``` r

prepared <- ucdp_to_uncertainUCDP(
  complete_events,
  fatalities = "best",
  type_of_violence = "type_of_violence",
  check_package = FALSE
)
prepared[c(".ucdp_fatalities", ".ucdp_tov")]
#> # A tibble: 5 × 2
#>   .ucdp_fatalities .ucdp_tov
#>              <dbl> <chr>    
#> 1                2 sb       
#> 2                3 sb       
#> 3                1 ns       
#> 4                5 os       
#> 5                2 sb
```

After installing `uncertainUCDP`, generate draws within a single
violence type or one event at a time. The package’s `tov` argument
selects one model per call, so a mixed vector of violence types should
not be passed directly. The following produces one draw for each event
while retaining its own violence type:

``` r

set.seed(2026)

simulated <- vapply(
  seq_len(nrow(prepared)),
  function(i) {
    uncertainUCDP::runcertainUCDP(
      n = 1,
      fatalities = prepared$.ucdp_fatalities[[i]],
      tov = prepared$.ucdp_tov[[i]]
    )
  },
  numeric(1)
)

prepared$.ucdp_uncertain_draw <- simulated
stopifnot(length(simulated) == nrow(prepared), all(is.finite(simulated)))
```

Consult the `uncertainUCDP` documentation and cite that package when
using its model. Preserve the exact UCDP release, source metadata, and
all assumptions in the research record.
