# Exact confidence intervals for vaccine or prevention efficacy

Computes an exact confidence interval for vaccine or prevention efficacy
at a fixed look, conditional on the total number of events.

## Usage

``` r
ciBinomialExact(
  x,
  n,
  ratio = 1,
  conf.level = 0.95,
  alternative = c("two.sided", "lower", "upper"),
  method = c("clopper-pearson", "blaker", "bsc")
)
```

## Arguments

- x:

  Number of events in the experimental group.

- n:

  Total number of events.

- ratio:

  Experimental-to-control randomization ratio.

- conf.level:

  Confidence level.

- alternative:

  Character string specifying a two-sided interval, a lower confidence
  bound, or an upper confidence bound for efficacy.

- method:

  Two-sided interval method. Choose `"clopper-pearson"` (default),
  `"blaker"`, or `"bsc"` (Blyth–Still–Casella). One-sided bounds always
  use Clopper–Pearson. Requesting another method for a one-sided bound
  gives a warning.

## Value

A one-row data frame containing the observed counts, randomization
ratio, efficacy estimate, confidence limits, confidence level and the
`method` used.

## Details

Conditional on `n`, `x` is binomial with event probability `p` in the
experimental group. The limits for `p` are transformed using
`efficacy = 1 - p / (ratio * (1 - p))`. Because this transformation is
decreasing, the probability limits are reversed on the efficacy scale.
The same calculation applies to vaccine efficacy (VE) and prevention
efficacy (PE).

At confidence level \\1-\alpha\\, all three two-sided methods bound
total noncoverage by \\\alpha\\. Clopper–Pearson bounds each tail by
\\\alpha/2\\. The other methods can give shorter intervals by allowing
unequal tail probabilities.

Blaker's exact test adds the smaller tail probability to the largest
opposite tail probability no greater than it. The interval spans the
outer limits of the accepted set and may fill gaps in that set.
Intervals are nested across confidence levels, though an endpoint may
stay fixed.

Blyth–Still–Casella (BSC) uses Casella's (1986) refinement with the
endpoint selection rule implemented in the open source rbscCI package
(Huang and Winstein, 2024). The algorithm starts with the
Clopper–Pearson intervals for all counts at fixed `n`. In descending
count order, it raises each lower probability limit as far as coverage
permits and lowers the upper limit for the complementary count by the
same amount. If two limits meet and coverage prevents them from passing
each other, they remain together at that point. The midpoint convention
used by BlythStillCasellaCI can give different limits.

Both Blaker and this BSC construction give intervals contained in the
corresponding Clopper–Pearson interval. BSC intervals need not be nested
across confidence levels or shortest for each observed count.

For both examples in Garner (2015, p. 4), the 95% BSC limits for \\p\\
agree with the published StatXact® results to four decimal places.
StatXact is a registered trademark of Cytel Inc.

These are marginal intervals. In closed testing, use prespecified valid
local tests for every intersection containing the hypothesis, including
the hypothesis itself. For a one-sided efficacy test at level \\a\\, use
the corresponding one-sided bound at confidence level \\1-a\\. A
two-sided Blaker or BSC interval at \\1-2a\\ does not guarantee
one-sided error control at \\a\\. See the Vaccine efficacy trial design
vignette for a worked example and a coverage comparison.

## Acknowledgments

Nan Xiao compared the BSC endpoint conventions, contributed an R
prototype for the refinement and independently checked the results.

## References

Clopper, C. J. and Pearson, E. S. (1934). The use of confidence or
fiducial limits illustrated in the case of the binomial. *Biometrika*,
26, 404–413.

Blaker, H. (2000). Confidence curves and improved exact confidence
intervals for discrete distributions. *Canadian Journal of Statistics*,
28, 783–798.

Blyth, C. R. and Still, H. A. (1983). Binomial confidence intervals.
*Journal of the American Statistical Association*, 78, 108–116.

Casella, G. (1986). Refining binomial confidence intervals. *Canadian
Journal of Statistics*, 14, 113–129.

Huang, S. and Winstein, K. (2024). *rbscCI: Blyth–Still–Casella
Confidence Interval*. R package version 0.1.1.

Garner, W. (2015). Constructing confidence intervals for a single
binomial proportion in SAS. *Western Users of SAS Software*, paper 81.
<https://www.wuss.org/proceedings/2015/wuss2015.081.st.pdf>

Marcus, R., Peritz, E. and Gabriel, K. R. (1976). On closed testing
procedures with special reference to ordered analysis of variance.
*Biometrika*, 63, 655–660.

## See also

[`repeatedCIBinomialExact`](https://keaven.github.io/gsDesign/reference/repeatedCIBinomialExact.md),
[`sequentialCIBinomialExact`](https://keaven.github.io/gsDesign/reference/sequentialCIBinomialExact.md)

## Examples

``` r
ciBinomialExact(x = 16, n = 78, ratio = 3)
#>    x  n ratio  estimate  conf.low conf.high conf.level          method
#> 1 16 78     3 0.9139785 0.8490973 0.9536666       0.95 Clopper-Pearson
ciBinomialExact(16, 78, ratio = 3, method = "blaker")
#>    x  n ratio  estimate  conf.low conf.high conf.level method
#> 1 16 78     3 0.9139785 0.8516271 0.9528576       0.95 Blaker
ciBinomialExact(16, 78, ratio = 3, method = "bsc")
#>    x  n ratio  estimate  conf.low conf.high conf.level              method
#> 1 16 78     3 0.9139785 0.8516271 0.9536666       0.95 Blyth-Still-Casella
ciBinomialExact(16, 78, ratio = 3, conf.level = .975, alternative = "lower")
#>    x  n ratio  estimate  conf.low conf.high conf.level          method
#> 1 16 78     3 0.9139785 0.8490973         1      0.975 Clopper-Pearson
```
