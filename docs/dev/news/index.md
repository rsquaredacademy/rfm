# Changelog

## rfm (development version)

- The vignette and README now lead with a recommended six-segment scheme
  (recency score crossed with a combined frequency-monetary score); the
  classic ten segments are kept as a second example.

## rfm 0.5.1

CRAN release: 2026-11-15

### Bug fixes

- Corrected the customer-scoring return documentation and
  segment-summary plot title documentation.
- The package now requires dplyr 1.1.0 or later, matching the imported
  join API.
- Financial and fractional median plot labels now retain two decimal
  places instead of rounding to whole numbers; customer and order counts
  keep integer labels.
- Segment summary charts now show negative revenue and average order
  value, including all-negative data, with room for their labels.
- Interactive median and scatter hover text now names the selected
  metrics correctly.
- Deprecated scatter and histogram wrappers now forward axis labels,
  titles and `print_plot` correctly and name their existing
  replacements.
- Segment names such as `"1"` are now assigned correctly, preserving
  first-match precedence and assigning unmatched customers to
  `"Others"`.
- Heatmaps now preserve an observed missing monetary mean as `NA`,
  filling only absent score combinations with zero.
- Automatic RFM bins now use right-closed quantile intervals without
  adding one to cut points, so currency conversions preserve monetary
  scores. Customers near a quantile boundary can receive different
  recency, frequency or monetary scores and segments; custom thresholds
  keep their lower-inclusive rule.
- Transaction scoring now keeps only metadata that is constant within
  each customer and names dropped columns in a message, preserving
  customer totals.
- Customer scoring now rejects duplicated customer IDs instead of
  multiplying rows and totals.
- [`rfm_table_customer()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_table_customer.md)
  now accepts either a date or a day-count recency column, with or
  without a `recency_days` column present
  ([\#111](https://github.com/rsquaredacademy/rfm/issues/111)).
- [`rfm_table_customer_2()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_table_customer.md)
  now runs instead of failing because of a missing argument
  ([\#112](https://github.com/rsquaredacademy/rfm/issues/112)).
- [`rfm_table_order()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_table_order.md)
  and
  [`rfm_table_customer()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_table_customer.md)
  now support different bin counts for recency, frequency and monetary;
  the threshold table is padded with `NA` to the longest dimension
  ([\#113](https://github.com/rsquaredacademy/rfm/issues/113)). Segment
  definitions must fit the bin counts, as scores above the number of
  bins for a dimension never occur.
- [`rfm_heatmap_data()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_heatmap_data.md)
  and
  [`rfm_plot_heatmap()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_plot_heatmap.md)
  now work with custom threshold vectors, and missing recency levels are
  no longer placed in the frequency column
  ([\#114](https://github.com/rsquaredacademy/rfm/issues/114)).

## rfm 0.5.0

CRAN release: 2026-10-16

This is a maintenance and trust restoration release.

### Lifecycle Notice

- `rfm` is now in maintenance mode: it will keep receiving fixes, and a
  successor package is in development.

### Trust & CRAN Compliance Fixes

- Completely removed unsolicited network checks
  ([`available.packages()`](https://rdrr.io/r/utils/available.packages.html)),
  update prompts, and [`runif()`](https://rdrr.io/r/stats/Uniform.html)
  lottery from `.onAttach()`. Package attachment is now 100% offline and
  instantaneous.
- Fixed report template corruption in
  [`rfm_create_report()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_create_report.md):
  changed [`file.rename()`](https://rdrr.io/r/base/files.html) to safe
  [`file.copy()`](https://rdrr.io/r/base/files.html)
  (copy-only-if-missing), preserving user modifications and leaving the
  package installation template intact.
- Eliminated all runtime interactive
  [`install.packages()`](https://rdrr.io/r/utils/install.packages.html)
  calls in
  [`rfm_create_report()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_create_report.md)
  and
  [`rfm_launch_app()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_launch_app.md).
  Functions now throw polite, structured, and informative errors via
  [`cli::cli_abort()`](https://cli.r-lib.org/reference/cli_abort.html)
  in both interactive and non-interactive sessions.
- Promoted `cli` to `Imports`.
- Trimmed `Imports` by demoting heavy visualization packages (`plotly`,
  `gganimate`, `treemapify`, and `xplorerr`) to `Suggests`, adding
  `gifski` to `Suggests`.
- Added runtime guards at all public entrypoints for optional
  interactive and animated features.
- Cleaned legacy test graphics artifacts (`tests/figs/`,
  `tests/testthat/Rplots.pdf`).

## rfm 0.4.0

CRAN release: 2026-04-30

This is a minor release for bug fixes and enhancements.

### Bug Fixes

- missing column error when handling customer level
  data([\#92](https://github.com/rsquaredacademy/rfm/issues/92))
- customer id fault
  ([\#96](https://github.com/rsquaredacademy/rfm/issues/96))

### Others

- move plotly to
  imports([\#93](https://github.com/rsquaredacademy/rfm/issues/93))
- move gganimate to
  imports([\#94](https://github.com/rsquaredacademy/rfm/issues/94))

## rfm 0.3.0

CRAN release: 2024-02-26

### Enhancements

- segment overview
  ([\#76](https://github.com/rsquaredacademy/rfm/issues/76))
- [`rfm_create_report()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_create_report.md)
  generates a segmentation analysis report
- [`rfm_table_customer()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_table_customer.md)
  handles customer level data with both recency date and days
- `interactive` argument in plotting function generates interactive
  plots using [plotly](https://plotly.com/r/)
- `animate` argument in plotting functions adds animation using
  [gganimate](https://gganimate.com)

### Bug Fixes

- incorrect package alias
  ([\#88](https://github.com/rsquaredacademy/rfm/issues/88))
- cran checks badge
  ([\#80](https://github.com/rsquaredacademy/rfm/issues/80))

## rfm 0.2.2

CRAN release: 2020-07-21

This is a patch release for an urgent bug fix.

- Avoid overwriting of segments ([@leungi](https://github.com/leungi),
  [\#67](https://github.com/rsquaredacademy/rfm/issues/67))

## rfm 0.2.1

CRAN release: 2020-04-23

This is a patch release for minor bug fixes and enhancements.

- update vignettes
  ([\#50](https://github.com/rsquaredacademy/rfm/issues/50))
- ggplot2 changes
  ([\#54](https://github.com/rsquaredacademy/rfm/issues/54))
- option to return plot objects
  ([\#60](https://github.com/rsquaredacademy/rfm/issues/60))
- frequency bin class
  ([\#57](https://github.com/rsquaredacademy/rfm/issues/57))
- user specified threshold for scores
  ([\#63](https://github.com/rsquaredacademy/rfm/issues/63))

## rfm 0.2.0

CRAN release: 2019-01-14

This is a minor release for bug fixes and enhancements.

### Enhancements

- Export plot prep data
  ([\#20](https://github.com/rsquaredacademy/rfm/issues/20))
- Default customer segments
  ([\#24](https://github.com/rsquaredacademy/rfm/issues/24))
- Median recency
  ([\#26](https://github.com/rsquaredacademy/rfm/issues/26))
- Median frequency
  ([\#27](https://github.com/rsquaredacademy/rfm/issues/27))
- Median monetary value
  ([\#28](https://github.com/rsquaredacademy/rfm/issues/28))

### Bug Fixes

- Error in segmentation plot
  ([\#36](https://github.com/rsquaredacademy/rfm/issues/36))
- Duplicated vignette titles
  ([\#42](https://github.com/rsquaredacademy/rfm/issues/42))

## rfm 0.1.1

Patch release to fix the shiny app.

## rfm 0.1.0

CRAN release: 2018-04-09

This is a minor release for bug fixes and enhancements.

### Enhancements

- Shiny app for interactive analysis
  ([\#1](https://github.com/rsquaredacademy/rfm/issues/1))
- Use customer data as input
  ([\#3](https://github.com/rsquaredacademy/rfm/issues/3))

## rfm 0.0.1

First release
