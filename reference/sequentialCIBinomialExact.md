# Exact sequential confidence intervals for vaccine or prevention efficacy

Forms a sequential confidence interval after each completed analysis by
intersecting the exact repeated confidence intervals through that
analysis.

## Usage

``` r
sequentialCIBinomialExact(
  gsD,
  n.I = NULL,
  x = NULL,
  conf.level = 0.95,
  tol = 1e-08,
  maxiter = 100,
  usTime = NULL,
  finalReview = NULL,
  sfu = NULL,
  sfupar = NULL
)
```

## Arguments

- gsD:

  A `gsSurv` object with non-binding `test.type` 1, 4, 6, or 8.

- n.I:

  Non-decreasing non-negative integer total event counts at completed
  reviews. Zero events and unchanged counts between reviews are allowed.
  If `NULL`, planned integer event counts from `toInteger(gsD)` are
  used.

- x:

  Integer experimental arm event counts at the reviews in `n.I`. These
  must be non-decreasing and cannot increase by more than `n.I`.

- conf.level:

  Two-sided confidence level.

- tol:

  Absolute tolerance on the conditional binomial event probability scale
  for locating each change in the exact bounds.

- maxiter:

  Maximum bisection iterations for locating each change in the exact
  bounds.

- usTime:

  Optional non-decreasing spending times (length of `n.I`) in \\\[0,
  1\]\\ (larger values are set to 1) for the inference spending
  function, for example elapsed calendar time over the planned final
  calendar time. If `NULL` (default), spending uses
  `min(n.I / planned final events, 1)`, where planned final events are
  `gsD$maxn.IPlan` if available, otherwise `max(gsD$n.I)`. Use the
  original planned denominator, never a realized future final count or
  time.

- finalReview:

  Optional integer index of the scheduled final review. Spending time is
  set to 1 at that review and any later ones, so the remaining spending
  is a target there; discreteness can leave achieved spending below it.
  Only the scheduled final review triggers this: neither the last
  supplied review nor an earlier boundary crossing does, and earlier
  spending is unchanged. This is the analog of `maxSpend` in
  [`toBinomialExact`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md).
  If `NULL` (default), no override is applied.

- sfu, sfupar:

  Optional spending function and parameter used for both confidence
  interval tails, replacing `gsD$upper$sf` and `gsD$upper$param` without
  modifying `gsD`. For example, `sfu = sfLDPocock` gives Pocock
  spending. If `sfu` is given without `sfupar`, the parameter is `NULL`.

## Value

A data frame with one row per completed analysis containing the observed
counts, efficacy estimate, sequential confidence limits, confidence
level, and one-sided tail level.

## Details

The interval is the inversion of
[`sequentialPValueBinomialExact`](https://keaven.github.io/gsDesign/reference/sequentialPValueBinomialExact.md)
applied in both directions: a candidate efficacy remains in the
confidence set only when neither one-sided repeated test has rejected it
at any completed analysis. Thus the sequential interval through analysis
`j` is the intersection of repeated intervals 1 through `j`.

## See also

[`ciBinomialExact`](https://keaven.github.io/gsDesign/reference/ciBinomialExact.md),
[`repeatedCIBinomialExact`](https://keaven.github.io/gsDesign/reference/repeatedCIBinomialExact.md),
[`sequentialPValueBinomialExact`](https://keaven.github.io/gsDesign/reference/sequentialPValueBinomialExact.md)

## Examples

``` r
design <- gsSurv(
  k = 3, test.type = 4, timing = c(.45, .7), ratio = 3,
  hr = .3, hr0 = .7
)
counts <- toBinomialExact(design)$n.I
# \donttest{
sequentialCIBinomialExact(design, counts, x = c(12, 23, 38))
#>   Analysis n.I  x  estimate  conf.low conf.high conf.level tail_alpha
#> 1        1  31 12 0.7894737 0.3792904 0.9345737       0.95      0.025
#> 2        2  48 23 0.6933333 0.3792904 0.8562642       0.95      0.025
#> 3        3  68 38 0.5777778 0.3792904 0.7471530       0.95      0.025
# }
```
