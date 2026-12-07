# Exact repeated confidence intervals for vaccine or prevention efficacy

Inverts exact binomial efficacy tests at each completed analysis to
obtain repeated confidence intervals for vaccine or prevention efficacy.

## Usage

``` r
repeatedCIBinomialExact(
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

A data frame with one row per completed review containing the observed
counts, efficacy estimate, repeated confidence limits, confidence level,
and one-sided tail level. The scale is efficacy, which equals `1 - HR`
for the experimental-to-control hazard ratio `HR`; hazard ratio limits
are `1 - conf.high` (lower) and `1 - conf.low` (upper). With no events,
the estimate is `NA` and the interval is uninformative (`-Inf` to 1).

## Details

A two-sided interval with confidence level `1 - alpha` uses the same
spending function, spending times, and count path ordering in both
directions, with `alpha / 2` in each tail. The lower efficacy limit
inverts the usual lower event count efficacy test. The upper efficacy
limit inverts its mirror image after exchanging experimental and control
arm event counts. This mirrored test is not the design's futility
boundary.

Non-binding futility and harm are ignored in both directions. Coverage
is generally conservative because the exact rejection regions are
discrete.

Because probability left unspent by an integer bound is carried forward,
the exact bounds are not monotone in the candidate efficacy, and the
values not rejected can contain small gaps. The limits are the smallest
and largest values not rejected (the convex hull), found by tracing
every change in the bounds. This can only widen the interval and
increase coverage. An interval that excludes a value therefore implies
that the sequential test at that value rejects it. However, the test can
reject a value inside the interval, so the prespecified test governs a
claim about a particular value. Gaps tend to be largest at reviews with
little or no new spending, where the bound uses only probability left
unspent earlier; the interval can then be much wider than the main range
of values not rejected. By default, spending time remains relative to
the planned final event count. With `conf.level = 0.8`, each tail has
0.10, so `sfu = sfLDPocock` gives the central 80% interval with Pocock
spending, without changing the monitoring design's separate efficacy and
harm specifications. Matching a harm total of `astar = 0.1` is a nominal
budget interpretation; the numerical cutoffs differ from the design's
because stopping conventions differ.

Reviews with no events, no new events, or spending time already at 1 are
supported. Spending is then flat and previously computed bounds carry
forward.

This follows the repeated confidence interval construction of Jennison
and Turnbull (1984), using exact Bernoulli ordering as in Coe and
Tamhane (1993).

## References

Jennison, C. and Turnbull, B. W. (1984). Repeated confidence intervals
for group sequential clinical trials. *Controlled Clinical Trials*, 5,
33–45.

Coe, P. R. and Tamhane, A. C. (1993). Exact repeated confidence
intervals for Bernoulli parameters in a group sequential clinical trial.
*Controlled Clinical Trials*, 14, 19–29.

## See also

[`ciBinomialExact`](https://keaven.github.io/gsDesign/reference/ciBinomialExact.md),
[`sequentialCIBinomialExact`](https://keaven.github.io/gsDesign/reference/sequentialCIBinomialExact.md),
[`repeatedPValueBinomialExact`](https://keaven.github.io/gsDesign/reference/repeatedPValueBinomialExact.md)

## Examples

``` r
design <- gsSurv(
  k = 3, test.type = 4, timing = c(.45, .7), ratio = 3,
  hr = .3, hr0 = .7
)
counts <- toBinomialExact(design)$n.I
# \donttest{
repeatedCIBinomialExact(design, counts, x = c(12, 23, 38))
#>   Analysis n.I  x  estimate  conf.low conf.high conf.level tail_alpha
#> 1        1  31 12 0.7894737 0.3792904 0.9345737       0.95      0.025
#> 2        2  48 23 0.6933333 0.3477728 0.8562642       0.95      0.025
#> 3        3  68 38 0.5777778 0.2902891 0.7471530       0.95      0.025

# Central 80% interval with Pocock spending (0.10 per tail) on a calendar
# clock at fixed reviews; full remaining spending at the scheduled final one
repeatedCIBinomialExact(
  design, n.I = c(0, 20, 31, 31), x = c(0, 8, 12, 12),
  conf.level = 0.8, sfu = sfLDPocock,
  usTime = c(0.15, 0.575, 0.9, 0.95), finalReview = 4
)
#>   Analysis n.I  x  estimate  conf.low conf.high conf.level tail_alpha
#> 1        1   0  0        NA      -Inf 1.0000000        0.8        0.1
#> 2        2  20  8 0.7777778 0.5215593 0.8999642        0.8        0.1
#> 3        3  31 12 0.7894737 0.6051954 0.8845881        0.8        0.1
#> 4        4  31 12 0.7894737 0.6341381 0.8827921        0.8        0.1
# }
```
