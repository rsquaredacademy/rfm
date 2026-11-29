# rfm

rfm helps marketers and analysts segment customers by recency, frequency
and monetary value, with scores, segment labels and plots.

> **Maintenance notice:** `rfm` is now in maintenance mode. It will keep
> receiving fixes, while a successor package is in development.

## Installation

\
`# Release version from CRAN`\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"rfm"``)`\
\
`# Development version from GitHub`\
`# install.packages("pak")`\
`pak``::`[`pak`](https://pak.r-lib.org/reference/pak.html)`(``"rsquaredacademy/rfm"``)`

## Quick example

**RFM** (recency, frequency, monetary) analysis is a behaviour-based
technique used to segment customers by examining their transaction
history such as:

- how recently a customer has purchased (recency)
- how often they purchase (frequency)
- how much the customer spends (monetary)

RFM analysis helps to identify customers who are more likely to respond
to promotions by segmenting them into various categories.

### Score each customer

Which customers are recent, frequent and valuable?

`rfm_data_orders` holds one row per order. The call scores every
customer against an analysis date.

\
`# analysis date`\
`analysis_date`` ``<-`` `[`as.Date`](https://rdrr.io/r/base/as.Date.html)`(``"2006-12-31"``)`\
\
`# generate rfm score`\
`rfm_result`` ``<-`` `[`rfm_table_order`](https://rfm.rsquaredacademy.com/dev/reference/rfm_table_order.md)`(`\
`  ``rfm_data_orders``, ``customer_id``, ``order_date``, ``revenue``, ``analysis_date`\
`)`\
\
`# the first five customers`\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(`\
`  ``rfm_result``$``rfm``[``1``:``5``, `[`c`](https://rdrr.io/r/base/c.html)`(``"customer_id"``, ``"recency_days"``, ``"transaction_count"``,`\
`                        ``"amount"``, ``"recency_score"``, ``"frequency_score"``,`\
`                        ``"monetary_score"``, ``"rfm_score"``)``]`\
`)`

| customer_id | recency_days | transaction_count | amount | recency_score | frequency_score | monetary_score | rfm_score |
|:---|---:|---:|---:|---:|---:|---:|---:|
| Abbey O’Reilly | 205 | 6 | 472 | 3 | 4 | 3 | 343 |
| Add Senger | 140 | 3 | 340 | 4 | 1 | 2 | 412 |
| Aden Lesch | 194 | 4 | 405 | 3 | 2 | 3 | 323 |
| Aden Murphy | 98 | 7 | 596 | 5 | 4 | 4 | 544 |
| Admiral Senger | 132 | 5 | 448 | 4 | 3 | 3 | 433 |

Each row is one customer. `recency_days` counts days since the last
order, `transaction_count` counts orders and `amount` is total spend.
The three scores run from 1 to 5, and `rfm_score` joins them. So 343 is
recency 3, frequency 4 and monetary 3.

Revenue is concentrated: in this data the top 20% of customers bring in
35.6% of revenue.

### Group customers into segments

Which customers should we reward, and which should we win back?

[`rfm_segment()`](https://rfm.rsquaredacademy.com/dev/reference/rfm_segment.md)
labels customers with the classic ten segments, one score range per
dimension. The classic rules overlap, so a customer’s segment depends on
the order the rules are listed in: the first match wins (see the
[development docs](https://rfm.rsquaredacademy.com/dev/)).

\
`# segment names`\
`segment_names`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Champions"``, ``"Potential Loyalist"``, ``"Loyal Customers"``,`\
`                   ``"Promising"``, ``"New Customers"``, ``"Can't Lose Them"``,`\
`                   ``"At Risk"``, ``"Need Attention"``, ``"About To Sleep"``, ``"Lost"``)`\
\
`# segment intervals`\
`recency_lower`` ``<-``   `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``3``, ``2``, ``3``, ``4``, ``1``, ``1``, ``1``, ``2``, ``1``)`\
`recency_upper`` ``<-``   `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``5``, ``4``, ``4``, ``5``, ``2``, ``2``, ``3``, ``3``, ``1``)`\
`frequency_lower`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``3``, ``2``, ``1``, ``1``, ``3``, ``2``, ``3``, ``1``, ``1``)`\
`frequency_upper`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``5``, ``4``, ``3``, ``3``, ``4``, ``5``, ``5``, ``3``, ``5``)`\
`monetary_lower`` ``<-``  `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``2``, ``2``, ``3``, ``1``, ``4``, ``4``, ``3``, ``1``, ``1``)`\
`monetary_upper`` ``<-``  `[`c`](https://rdrr.io/r/base/c.html)`(``5``, ``5``, ``4``, ``5``, ``5``, ``5``, ``5``, ``5``, ``4``, ``5``)`\
\
`# generate segments`\
`segments`` ``<-`` `[`rfm_segment`](https://rfm.rsquaredacademy.com/dev/reference/rfm_segment.md)`(``rfm_result``, ``segment_names``, ``recency_lower``,`\
`                        ``recency_upper``, ``frequency_lower``, ``frequency_upper``,`\
`                        ``monetary_lower``, ``monetary_upper``)`\
\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(`[`rfm_segment_summary`](https://rfm.rsquaredacademy.com/dev/reference/rfm_segment_summary.md)`(``segments``)``)`

| segment            | customers | orders | revenue |    aov |
|:-------------------|----------:|-------:|--------:|-------:|
| About To Sleep     |       101 |    279 |   23194 |  83.13 |
| At Risk            |        28 |    216 |   22227 | 102.90 |
| Can’t Lose Them    |        48 |    281 |   33144 | 117.95 |
| Champions          |        35 |    316 |   31646 | 100.15 |
| Lost               |       148 |    393 |   35324 |  89.88 |
| Loyal Customers    |       171 |    803 |   76817 |  95.66 |
| Need Attention     |        10 |     57 |    4562 |  80.04 |
| New Customers      |       104 |    329 |   28837 |  87.65 |
| Potential Loyalist |       341 |   2204 |  204158 |  92.63 |
| Promising          |         9 |     28 |    4249 | 151.75 |

Potential Loyalist is the largest group at 341 customers, and Promising
is the smallest at 9. Average order value (`aov`) divides revenue by the
number of orders.

### Recommended: six segments

For a simpler plan, we recommend six segments: the recency score crossed
with a combined frequency-monetary score. Each segment comes with an
action, what to avoid and a metric to watch. It is written up in the
[development docs](https://rfm.rsquaredacademy.com/dev/); built-in
support is planned for a future release.

| Segment | Rule | Action | Avoid | Metric to watch |
|----|----|----|----|----|
| Champions | Bought recently, buy often and spend well (R 4–5, FM 4–5) | Reward them: early access, referrals; no discounts needed | Blanket discounts and extra mailings; they already buy | Revenue per customer, repeat purchase rate |
| Loyal | High value with middling recency, or recent with mid value (R 3 + FM 4–5, or R 4–5 + FM 3) | Cross-sell, loyalty perks, move them up to Champions | Deep discounts that train them to wait for offers | Share of the segment moving up to Champions |
| New / promising | Bought recently, low value so far (R 4–5, FM 1–2) | Onboarding and a second-purchase nudge | Win-back spend or big discounts before they settle in | Second-purchase rate |
| Needs attention | Middling recency, low to mid value (R 3, FM 1–3) | A timely reminder and a light offer | Costly personal outreach, or messaging them again and again | Response rate to the reminder |
| At risk (high value) | Haven’t bought lately but were valuable (R 1–2, FM 3–5) | Win-back: personal outreach, the strongest offer | One generic mass email, or waiting another quarter | Win-back rate, revenue recovered |
| Lost / hibernating | Haven’t bought lately, low value (R 1–2, FM 1–2) | Low-cost reactivation, or suppress to save spend | Full-cost campaigns; the spend will not pay back | Reactivation revenue per dollar spent |

R is the recency score (1–5, 5 = most recent); FM is the average of the
frequency and monetary scores, rounded (1–5).

## Learn more

- [Documentation site](https://rfm.rsquaredacademy.com)
- Vignettes:
  - [RFM -
    Introduction](https://rfm.rsquaredacademy.com/articles/rfm-introduction.html)
- [NEWS](https://rfm.rsquaredacademy.com/news/index.html)

## Getting help and contributing

**Help:** open an [issue](https://github.com/rsquaredacademy/rfm/issues)
with a minimal reproducible example, built with
[reprex](https://reprex.tidyverse.org/).

**Contributing:** read the [contributing
guide](https://github.com/rsquaredacademy/rfm/blob/develop/.github/CONTRIBUTING.md).

**Code of Conduct:** Please note that the rfm project is released with a
[Contributor Code of
Conduct](https://rfm.rsquaredacademy.com/CONDUCT.html). By contributing
to this project, you agree to abide by its terms.

**Citation:** run `citation("rfm")`. The [authors
page](https://rfm.rsquaredacademy.com/authors.html) lists the package
authors.
