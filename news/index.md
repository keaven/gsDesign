# Changelog

## gsDesign (development version)

### New features

- [`ciBinomialExact()`](https://keaven.github.io/gsDesign/reference/ciBinomialExact.md)
  now offers Blaker and Blyth–Still–Casella two-sided intervals. The
  latter uses the endpoint rule implemented in rbscCI. Clopper–Pearson
  remains the default and is used for all one-sided bounds. The Vaccine
  efficacy vignette compares coverage and illustrates closed testing
  ([@keaven](https://github.com/keaven),
  [@nanxstats](https://github.com/nanxstats),
  [\#392](https://github.com/keaven/gsDesign/issues/392),
  [\#393](https://github.com/keaven/gsDesign/issues/393)).

### Bug fixes

- [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md),
  [`tEventsIA()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md),
  and
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  now require a single positive, finite numeric `tol` and report
  anything else with the same error on every version of R. Zero and
  negative tolerances, which
  [`uniroot()`](https://rdrr.io/r/stats/uniroot.html) accepts from R
  4.7.0, where a negative one switches off its convergence check, remain
  errors. Logical and character tolerances, which were converted, and
  vectors, which were cut to their first element, are now errors too
  ([@keaven](https://github.com/keaven),
  [@nanxstats](https://github.com/nanxstats),
  [\#394](https://github.com/keaven/gsDesign/issues/394),
  [\#395](https://github.com/keaven/gsDesign/issues/395)).

### Testing

- Tests now use the dependency-free testit package instead of testthat,
  and plot snapshots use svglite with the Liberation fonts instead of
  vdiffr, removing testthat, vdiffr, and 13 other packages from the
  dependencies. Printed output snapshots are Markdown files that show
  the code with its output, and plot snapshots are SVG files that do not
  depend on system fonts. Local test runs stop if the package cannot be
  installed, tests distinguish classed errors from warnings, and
  creating a snapshot requires `--update`. Tests run about twice as fast
  on CRAN ([@nanxstats](https://github.com/nanxstats),
  [\#388](https://github.com/keaven/gsDesign/issues/388),
  [\#389](https://github.com/keaven/gsDesign/issues/389)).

## gsDesign 4.0.0 (December 2026)

CRAN release: 2026-12-08

### Breaking changes

- Absent lower and harm bounds now use `-Inf`, and absent upper bounds
  use `Inf`, instead of the finite `-20`/`20` sentinel. This includes
  zero spending and skipped analyses. Use
  [`is.finite()`](https://rdrr.io/r/base/is.finite.html) to identify
  active bounds.
  [`gsBoundCP()`](https://keaven.github.io/gsDesign/reference/gsBoundCP.md)
  returns `NA` at an absent bound
  ([@nanxstats](https://github.com/nanxstats),
  [\#242](https://github.com/keaven/gsDesign/issues/242),
  [\#321](https://github.com/keaven/gsDesign/issues/321)).
- `astar` now defaults to 0.1 in
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md),
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  and
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md),
  and harm designs default to `sfharm = sfLDPocock`. For types 5 and 6
  this replaces the earlier default lower bound spending of `1 - alpha`,
  under which the lower and upper bounds meet at the final analysis;
  specify `astar = 1 - alpha` to reproduce earlier designs. The input
  `astar = 0` is deprecated: for types 5 to 8 it still selects
  `1 - alpha` for types 5 and 6 and 0.1 for types 7 and 8, with a
  warning, and is planned to become an error in a future release. It is
  ignored without a warning for types 1 to 4. Explicit spending choices
  are preserved ([@keaven](https://github.com/keaven),
  [\#352](https://github.com/keaven/gsDesign/issues/352),
  [\#371](https://github.com/keaven/gsDesign/issues/371)).
- Harm spending for `test.type = 7` and `8` is now calibrated ignoring
  futility stopping, while retaining efficacy stopping. Reported harm
  probabilities still assume all active stopping rules are followed and
  can be below the spending targets. This also applies to type 8 exact
  binomial conversion. Harm remains capped at futility where both are
  active ([@keaven](https://github.com/keaven),
  [\#352](https://github.com/keaven/gsDesign/issues/352)).
- Median follow-up now refers to all planned participants, with dropout
  and optional event stopping. Use
  [`medianFollowUp()`](https://keaven.github.io/gsDesign/reference/medianFollowUp.md)
  for a forward calculation;
  [`minMedianFollowUp()`](https://keaven.github.io/gsDesign/reference/medianFollowUp.md)
  now solves for cutoff time with a named `target`.
  [`plotMinMedianFollowUp()`](https://keaven.github.io/gsDesign/reference/plotMinMedianFollowUp.md)
  uses the revised definition ([@keaven](https://github.com/keaven),
  [\#281](https://github.com/keaven/gsDesign/issues/281)).

### Major changes

- Replaced **gt** with the lightweight **lt** package as the default
  table rendering framework throughout gsDesign. The package now
  re-exports [`lt()`](https://rdrr.io/pkg/lt/man/lt.html), and its table
  output workflows use **lt** functions. Package-specific support
  includes an [`lt()`](https://rdrr.io/pkg/lt/man/lt.html) method for
  `gsBinomialExactTable` objects.
  [`as_gt()`](https://keaven.github.io/gsDesign/reference/as_gt.md)
  remains available for compatibility but is deprecated and requires the
  suggested **gt** package ([@yihui](https://github.com/yihui),
  [\#282](https://github.com/keaven/gsDesign/issues/282)).

### New features

#### Spending calibration

- Added
  [`gsCPFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsCPFutilitySpending.md)
  to calibrate beta spending futility parameters and statistical
  information to conditional power targets at one or more interim
  analyses for `test.type` 3, 4, 7, and 8
  ([@keaven](https://github.com/keaven),
  [\#318](https://github.com/keaven/gsDesign/issues/318)).
- Added
  [`gsPPFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsPPFutilitySpending.md)
  to calibrate futility spending to posterior predictive power targets
  using a fixed discrete or continuous grid prior, sharing the CP
  calibration solver. The futility spending vignette compares CP- and
  PP-targeted survival designs using the default summary prior
  ([@keaven](https://github.com/keaven),
  [\#326](https://github.com/keaven/gsDesign/issues/326)).
- [`gsPPFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsPPFutilitySpending.md)
  now defaults to the same normal prior as
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md),
  while continuing to accept user-specified priors
  ([@keaven](https://github.com/keaven),
  [\#354](https://github.com/keaven/gsDesign/issues/354)).
- Unified conditional POS spending calibration in
  [`gsCPOSFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsCPOSFutilitySpending.md)
  with `mode = "preserve_power"` or `"fixed_information"`; retained
  [`gsCAFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsCAFutilitySpending.md)
  as a backward-compatible wrapper
  ([@keaven](https://github.com/keaven),
  [\#328](https://github.com/keaven/gsDesign/issues/328),
  [\#329](https://github.com/keaven/gsDesign/issues/329)).
- Added power-preserving unconditional POS calibration with
  [`gsPOSFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsPOSFutilitySpending.md)
  ([@keaven](https://github.com/keaven),
  [\#330](https://github.com/keaven/gsDesign/issues/330)).
- Added
  [`gsEffectSpending()`](https://keaven.github.io/gsDesign/reference/gsEffectSpending.md)
  to calibrate efficacy, futility and harm spending to natural scale
  effect targets separately or jointly, with difference, risk ratio and
  explicitly specified event scale hazard ratio mappings
  ([@keaven](https://github.com/keaven),
  [\#331](https://github.com/keaven/gsDesign/issues/331)).
- All six spending calibration functions accept survival designs from
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md),
  and
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md),
  retaining survival classes and rebuilding enrollment and event
  summaries ([@keaven](https://github.com/keaven),
  [\#345](https://github.com/keaven/gsDesign/issues/345)).

#### Exact binomial designs

- Added exact conditional power, fixed look Clopper–Pearson, repeated,
  and sequential confidence intervals for vaccine or prevention
  efficacy, plus
  [`VEtable()`](https://keaven.github.io/gsDesign/reference/VEtable.md)
  summaries and automatic [`lt()`](https://rdrr.io/pkg/lt/man/lt.html)
  formatting for exact binomial spending designs
  ([@keaven](https://github.com/keaven),
  [\#316](https://github.com/keaven/gsDesign/issues/316)).
- Exact repeated and sequential confidence intervals and p-values
  ([`repeatedCIBinomialExact()`](https://keaven.github.io/gsDesign/reference/repeatedCIBinomialExact.md),
  [`sequentialCIBinomialExact()`](https://keaven.github.io/gsDesign/reference/sequentialCIBinomialExact.md),
  [`repeatedPValueBinomialExact()`](https://keaven.github.io/gsDesign/reference/repeatedPValueBinomialExact.md),
  [`sequentialPValueBinomialExact()`](https://keaven.github.io/gsDesign/reference/sequentialPValueBinomialExact.md))
  gain `usTime` (explicit spending clock, such as calendar time),
  `finalReview` (scheduled final review that spends the remaining
  budget, without altering earlier spending) and `sfu`/`sfupar`
  (inference spending, for example Pocock with `conf.level = 0.8`,
  without modifying the design). Defaults and existing results are
  unchanged. Reviews may now have zero events, unchanged counts or flat
  spending, including repeated reviews after full spending; inconsistent
  count histories are rejected. Exact lower bounds are computed by a
  single convolution rather than repeated
  [`gsBinomialExact()`](https://keaven.github.io/gsDesign/reference/gsBinomialExact.md)
  calls. Exact repeated confidence limits are the smallest and largest
  values not rejected (the convex hull), found by tracing every change
  in the integer bounds, so an interval never excludes a value its
  sequential test does not reject ([@keaven](https://github.com/keaven),
  [\#371](https://github.com/keaven/gsDesign/issues/371)).
- [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  supports fixed survival designs and single observed event counts for
  them;
  [`gsBinomialExact()`](https://keaven.github.io/gsDesign/reference/gsBinomialExact.md)
  supports one-analysis probabilities
  ([@keaven](https://github.com/keaven),
  [\#222](https://github.com/keaven/gsDesign/issues/222)).

#### Estimation

- Added
  [`sequentialMedianEstimate()`](https://keaven.github.io/gsDesign/reference/sequentialMedianEstimate.md)
  for the median unbiased estimate of Liu and Anderson (2008) after
  group sequential testing, with the sequential confidence bounds that
  define it. It uses efficacy spending by default, or harm, futility or
  a supplied spending function, with optional spending times, and
  reports on the natural or standardized scale
  ([@keaven](https://github.com/keaven),
  [\#378](https://github.com/keaven/gsDesign/issues/378)).
- Added
  [`repeatedMedianEstimate()`](https://keaven.github.io/gsDesign/reference/sequentialMedianEstimate.md)
  for the repeated bounds, from which the sequential bounds are the
  running maximum and minimum; it also gives normal theory repeated
  confidence intervals. Added
  [`repeatedMedianEstimateBinomialExact()`](https://keaven.github.io/gsDesign/reference/sequentialMedianEstimateBinomialExact.md)
  and
  [`sequentialMedianEstimateBinomialExact()`](https://keaven.github.io/gsDesign/reference/sequentialMedianEstimateBinomialExact.md)
  for exact binomial versions, which invert the exact sequential tests
  with one half in each tail and take the midpoint on the log hazard
  ratio scale ([@keaven](https://github.com/keaven),
  [\#381](https://github.com/keaven/gsDesign/issues/381)).

#### Numerical integration

- Added opt-in Gauss-Legendre quadrature for boundary crossing
  calculations via `options(gsDesign.quadrature = "gl")`. The node count
  adapts to the continuation region and neighboring information
  increments, with `r` controlling resolution. Research benchmarks show
  faster calculations and smaller integration errors. The default
  Jennison and Turnbull grid (`"jt"`) is unchanged; see the numerical
  integration section of
  [`?gsDesign`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  ([@nanxstats](https://github.com/nanxstats),
  [\#323](https://github.com/keaven/gsDesign/issues/323)).

### Performance

- Reduced repeated work in the C density update and boundary searches
  while retaining the Jennison and Turnbull grid and numerical results.
  Research benchmarks measured roughly 20% to 35% faster core routines.
  R’s normal tail calculations remain the default; `-DGS_USE_ERFC`
  enables an optional C library alternative
  ([@nanxstats](https://github.com/nanxstats),
  [\#322](https://github.com/keaven/gsDesign/issues/322)).
- Accelerated futility calibration by searching near reference
  parameters first, avoiding unnecessary optimizer restarts, and
  deferring rate-scaled survival reconstruction until the final fit.
  Target tolerances remain enforced on the returned design, with full
  reconstruction as a fallback. Earlier stopping can slightly change
  fitted spending parameters compared with previous versions while
  retaining the requested probability accuracy
  ([@keaven](https://github.com/keaven),
  [\#356](https://github.com/keaven/gsDesign/issues/356)).
- Reduced package check time. Input validation, survival expected event
  counts, and
  [`simBinomial()`](https://keaven.github.io/gsDesign/reference/varBinomial.md)
  now avoid repeated work, so design, calibration, and simulation
  functions are typically two to three times faster with identical
  results. Tests now use the testthat 3rd edition, drop duplicated
  tests, and run exhaustive calibration checks and plot snapshot
  rendering only outside CRAN. Vignette code is not evaluated when
  `R CMD check` re-builds vignettes on CRAN; the installed vignettes
  keep their full output ([@nanxstats](https://github.com/nanxstats),
  [\#386](https://github.com/keaven/gsDesign/issues/386),
  [\#387](https://github.com/keaven/gsDesign/issues/387)).

### Bug fixes

#### Design calculations

- [`varBinomial()`](https://keaven.github.io/gsDesign/reference/varBinomial.md)
  with `scale = "Difference"` and nonzero `delta0` now solves the
  restricted maximum likelihood equations with `p1 - p2 = delta0`,
  matching its documentation and
  [`nBinomial()`](https://keaven.github.io/gsDesign/reference/varBinomial.md).
  Previously it used the opposite sign, giving an incorrect variance
  ([@chenyangsu](https://github.com/chenyangsu),
  [\#374](https://github.com/keaven/gsDesign/issues/374)).
- Types 7 and 8 now use one joint cumulative spending calibration
  routine. Harm spending lost to a futility cap is carried to later
  active harm looks, and changing only final harm or futility monitoring
  does not change interim bounds. Capped designs can consequently differ
  from earlier calculations ([@keaven](https://github.com/keaven),
  [\#366](https://github.com/keaven/gsDesign/issues/366),
  [\#367](https://github.com/keaven/gsDesign/issues/367)).
- Updated the R interfaces and convergence checks to handle infinite
  bounds, and fixed
  [`gsDensity()`](https://keaven.github.io/gsDesign/reference/gsDensity.md)
  for one-sided designs ([@nanxstats](https://github.com/nanxstats),
  [\#242](https://github.com/keaven/gsDesign/issues/242),
  [\#321](https://github.com/keaven/gsDesign/issues/321)).
- Guarded the Newton boundary search against `0/0` updates and separated
  its iteration limit and finite iterate clamp from the absent bound
  values ([@nanxstats](https://github.com/nanxstats),
  [\#242](https://github.com/keaven/gsDesign/issues/242),
  [\#321](https://github.com/keaven/gsDesign/issues/321)).

#### Survival designs

- Survival interim event calculations now use the experimental arm
  dropout rate for experimental events, keeping calendar calibration
  consistent when dropout differs between arms
  ([@keaven](https://github.com/keaven),
  [\#345](https://github.com/keaven/gsDesign/issues/345)).
- [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) and
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  now forward the numerical integration grid parameter `r` to their
  internal
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  calls, including the follow-up duration search in
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  when both `T` and `minfup` are `NULL`. Previously, multi-look survival
  designs silently used the default `r = 18` and out of range values
  were not rejected.
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  and
  [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  now retain the input design’s `r` when rebuilding the design, and
  single look
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  designs validate `r` as
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  does ([@nanxstats](https://github.com/nanxstats),
  [\#369](https://github.com/keaven/gsDesign/issues/369),
  [\#370](https://github.com/keaven/gsDesign/issues/370)).

#### Exact binomial designs

- [`repeatedPValueBinomialExact()`](https://keaven.github.io/gsDesign/reference/repeatedPValueBinomialExact.md)
  and
  [`sequentialPValueBinomialExact()`](https://keaven.github.io/gsDesign/reference/sequentialPValueBinomialExact.md)
  now return the largest alpha level at which the observed count does
  not cross, so the count crosses at every larger level. Exact bounds
  need not be monotone in alpha, and the previous bisection could stop
  inside a gap, returning a p-value at or below a level whose test did
  not reject. Results are unchanged where the bounds are monotone
  ([@keaven](https://github.com/keaven),
  [\#371](https://github.com/keaven/gsDesign/issues/371)).
- [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  uses the final planned event count `n.I[k]` when `maxn.IPlan` is unset
  (`0`), as for
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  designs with integer `targetEvents`. Previously, default spending
  times and the `observedEvents` check used `0` as the planned final
  count, so conversion failed ([@keaven](https://github.com/keaven),
  [\#372](https://github.com/keaven/gsDesign/issues/372)).
- Exact binomial conversion preserves skipped futility looks without
  invalid provisional boundaries during beta spending calibration
  ([@keaven](https://github.com/keaven),
  [\#333](https://github.com/keaven/gsDesign/issues/333)).

#### Spending calibration

- [`gsCPFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsCPFutilitySpending.md)
  inherits the reference design’s futility spending function when `sfl`
  is omitted; explicit overrides remain supported
  ([@keaven](https://github.com/keaven),
  [\#318](https://github.com/keaven/gsDesign/issues/318)).
- PP, CA, CPOS, and POS futility calibration now inherit the reference
  futility spending function by default, matching CP calibration. This
  fixes multi-target PP calibration with a two-parameter reference
  family; explicit spending overrides and the one-parameter requirement
  for POS remain supported ([@keaven](https://github.com/keaven),
  [\#354](https://github.com/keaven/gsDesign/issues/354)).
- Futility calibration retries unsuccessful deferred survival searches
  with full reconstruction and preserves internal `sfLinear` warm starts
  near spending limits. Starting diagnostics remain available when the
  backward sweep is skipped, and scalar root searches bracket
  consecutive valid grid points even when an intermediate grid point is
  infeasible ([@keaven](https://github.com/keaven),
  [\#356](https://github.com/keaven/gsDesign/issues/356)).

#### Summaries, printing, and plots

- [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  retains actual stopping probabilities in all ordinary `P(Cross)` rows.
  Optional `P(Cross, no futility)` Harm rows, requested by omitting
  `"No futility"` from `exclude`, show the calibration procedure
  separately. Console, [`lt()`](https://rdrr.io/pkg/lt/man/lt.html),
  RTF, and
  [`xprint()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  explain this distinction ([@keaven](https://github.com/keaven),
  [\#366](https://github.com/keaven/gsDesign/issues/366),
  [\#367](https://github.com/keaven/gsDesign/issues/367)).
- Fixed
  [`gsBoundCP()`](https://keaven.github.io/gsDesign/reference/gsBoundCP.md)
  to return `NA` at absent harm bounds, including bounds with zero
  spending. This also fixes
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  when conditional power is requested for selective harm bound designs
  ([@nanxstats](https://github.com/nanxstats),
  [\#335](https://github.com/keaven/gsDesign/issues/335)).
- [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  now skips conditional power calculations separately for excluded `CP`
  and `CP H1` rows ([@nanxstats](https://github.com/nanxstats),
  [\#335](https://github.com/keaven/gsDesign/issues/335)).
- Survival calculation methods are reported in
  [`summary()`](https://rdrr.io/r/base/summary.html), not boundary
  tables.
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  keeps all analysis annotations when POS or excluded statistics require
  unequal block sizes ([@keaven](https://github.com/keaven),
  [\#332](https://github.com/keaven/gsDesign/issues/332)).
- Log scale HR summaries recover missing null and alternative hazard
  ratios from retained `delta0` and `delta1`, avoiding a spurious
  warning after survival designs are reconstructed with
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  and preserving non-unit null ratios and effect direction, including
  alternate alpha summaries ([@keaven](https://github.com/keaven),
  [\#347](https://github.com/keaven/gsDesign/issues/347)).
- [`print.gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  no longer truncates spending function parameters with decimal values,
  such as the t-distribution parameters printed as
  `a = -1.63774, b = 2.96683, df = 3`
  ([@yihui](https://github.com/yihui),
  [\#307](https://github.com/keaven/gsDesign/issues/307)).
- Information-based boundary plots label actual information as `I=` with
  two decimal places, rather than rounding it to a sample size
  ([@keaven](https://github.com/keaven),
  [\#315](https://github.com/keaven/gsDesign/issues/315)).
- Power plots omit curves and annotations for inactive boundaries while
  retaining cumulative probabilities and original analysis numbers. Use
  `showSkipped = TRUE` to include skipped looks
  ([@keaven](https://github.com/keaven),
  [\#349](https://github.com/keaven/gsDesign/issues/349)).

### Documentation

#### Spending calibration

- Added a futility spending calibration vignette comparing all six
  two-parameter families and piecewise linear spending with three
  conditional power targets, including reconstructed designs and
  practical guidance on early futility and sample size inflation.
  Examples cover risk differences, normal means, survival designs, and
  calibrated spending curves with interpretation of effects at the
  bounds ([@keaven](https://github.com/keaven),
  [\#318](https://github.com/keaven/gsDesign/issues/318)).
- Added a separate vignette comparing conditional assurance and
  unconditional POS spending calibration, including the Dragalin fixed
  information benchmark and operating characteristic checks
  ([@keaven](https://github.com/keaven),
  [\#330](https://github.com/keaven/gsDesign/issues/330)).
- Added an effect spending vignette using the public interface for joint
  boundaries, risk differences and HRs explicitly scaled to events
  ([@keaven](https://github.com/keaven),
  [\#331](https://github.com/keaven/gsDesign/issues/331)).
- Clarified that all six spending calibrators hold analysis information
  fractions (`x$timing`) fixed, separately from spending times. Defined
  CP targets in the argument documentation as total future efficacy
  probabilities and added a verified two-target example
  ([@keaven](https://github.com/keaven),
  [\#346](https://github.com/keaven/gsDesign/issues/346)).
- Documented all
  [`gsCPFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsCPFutilitySpending.md)
  solver controls, defaults, and spending family restrictions, with a
  tighter CP tolerance example ([@keaven](https://github.com/keaven),
  [\#318](https://github.com/keaven/gsDesign/issues/318)).
- Updated the
  [`gsCPFutilitySpending()`](https://keaven.github.io/gsDesign/reference/gsCPFutilitySpending.md)
  example to target conditional power 0.3 under the observed effect,
  reuse fitted futility spending parameters in
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  and [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  with matching test type, timing, and spending, and verify conditional
  power using
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md).
  The example uses `sfLDOF` efficacy spending and futility testing only
  at IA 1 ([@keaven](https://github.com/keaven),
  [\#318](https://github.com/keaven/gsDesign/issues/318)).

#### Harm monitoring

- Restructured the harm monitoring vignette to lead with fixed size OS
  harm monitoring (type 6 without separate futility, then type 8 with
  optional futility). Added approximate HRs at the exact cutoffs, error
  rate definitions, repeated 80% intervals (0.10 per tail) with OS event
  and calendar spending clocks, a summary of the paper’s coverage
  experiment and its limits, and pointers from the
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md),
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  and
  [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  help ([@keaven](https://github.com/keaven),
  [\#371](https://github.com/keaven/gsDesign/issues/371)).
- Explained harm calibration versus actual stopping probabilities in the
  help and harm/selective monitoring vignettes, with a worked
  skipped-look example. Documented the 0.1/Pocock rationale, nominal
  harm tail p-values, and the tradeoff in increasing total harm spending
  when more analyses are planned ([@keaven](https://github.com/keaven),
  [\#352](https://github.com/keaven/gsDesign/issues/352)).
- Added a sparse-event mortality example using type 6 non-binding harm
  monitoring without separate futility, exact binomial integer
  boundaries, harm detection sensitivity, and a fixed analysis precision
  illustration. Distinguished detecting harm from ruling it out and
  corrected the FDA reference to the August 2025 draft guidance
  ([@keaven](https://github.com/keaven),
  [\#352](https://github.com/keaven/gsDesign/issues/352)).
- Added a median unbiased hazard ratio example using harm spending to
  the harm monitoring vignette, with normal and exact binomial versions
  ([@keaven](https://github.com/keaven),
  [\#378](https://github.com/keaven/gsDesign/issues/378),
  [\#381](https://github.com/keaven/gsDesign/issues/381)).
- Streamlined the harm monitoring vignette with titled tables, decimal
  probabilities, and a direct comparison of actual harm stopping,
  no-futility harm crossing, and null spending. Removed redundant output
  and marked the worked binding design as optional
  ([@keaven](https://github.com/keaven),
  [\#366](https://github.com/keaven/gsDesign/issues/366),
  [\#367](https://github.com/keaven/gsDesign/issues/367)).

#### General

- Added a historical vignette covering the package’s statistical
  foundations, contributors, software modernization, and recent
  development ([@keaven](https://github.com/keaven),
  [\#304](https://github.com/keaven/gsDesign/issues/304)).
- Updated package vignettes to use **lt** consistently for formatted
  data frame and matrix output, with compact row spacing for long tables
  and no significant changes to the rendered HTML tables
  ([@yihui](https://github.com/yihui),
  [\#282](https://github.com/keaven/gsDesign/issues/282)).
- Reorganized the pkgdown reference index by workflow, highlighting
  spending calibration and keeping shared help topics together. The
  Articles menu now lists every article directly under category headings
  ([@keaven](https://github.com/keaven),
  [\#354](https://github.com/keaven/gsDesign/issues/354)).
- The README cites the second edition of Jennison and Turnbull, *Group
  Sequential and Adaptive Methods for Clinical Trials* (2025), alongside
  the 2000 first edition ([@keaven](https://github.com/keaven),
  [\#379](https://github.com/keaven/gsDesign/issues/379)).
- Reduced rendered HTML size in selected vignettes with figures by
  switching from the base R SVG device to PNG device with optimized
  parameters ([@nanxstats](https://github.com/nanxstats),
  [\#325](https://github.com/keaven/gsDesign/issues/325),
  [\#344](https://github.com/keaven/gsDesign/issues/344)).
- Remastered the hex sticker logo with a reproducible parametric logo
  generation script ([@nanxstats](https://github.com/nanxstats),
  [\#327](https://github.com/keaven/gsDesign/issues/327)).

### Testing

- Added regression fixtures, multivariate normal reference checks, and
  print snapshots for the numerical integration routines and their R
  interfaces ([@nanxstats](https://github.com/nanxstats),
  [\#242](https://github.com/keaven/gsDesign/issues/242),
  [\#320](https://github.com/keaven/gsDesign/issues/320)).
- Added harm calibration checks against an independent boundary solver
  and bivariate integration, plus default propagation, selective bound,
  and exact binomial checks. Regenerated only the four affected harm
  design numerical fixtures for the intentional new calibration and
  defaults ([@keaven](https://github.com/keaven),
  [\#352](https://github.com/keaven/gsDesign/issues/352)).
- Verified survival CP calibration retains the 0.1/Pocock harm defaults
  and harm calibration independent of futility stopping
  ([@keaven](https://github.com/keaven),
  [\#345](https://github.com/keaven/gsDesign/issues/345)).
- Added tests for natural effect calibration, joint boundary targets, HR
  allocation/direction handling and design replay
  ([@keaven](https://github.com/keaven),
  [\#331](https://github.com/keaven/gsDesign/issues/331)).
- Added exact inference tests for spending clocks: explicit event time
  equivalence, calendar spending, scheduled final review behavior,
  zero/flat histories checked by path enumeration, mirrored tails and
  history validation. Added convex hull checks for non-monotone bounds
  in the candidate value and in alpha, and reproduced the harm paper’s
  type 6/8 exact bounds, null probabilities and repeated 80% intervals
  ([@keaven](https://github.com/keaven),
  [\#371](https://github.com/keaven/gsDesign/issues/371)).
- Reduced default test suite runtime by using smaller stress test grids,
  fewer Monte Carlo iterations, and toy exact binomial p-value event
  counts. Set `GSDESIGN_RUN_STRESS_TESTS=true` to run the larger stress
  test settings ([@keaven](https://github.com/keaven), 35e606e).
- Updated RTF summary tests to expect no warning when log scale HR
  metadata can be recovered, retaining the existing output snapshots
  ([@keaven](https://github.com/keaven),
  [\#347](https://github.com/keaven/gsDesign/issues/347)).
- Declared `svglite` as a test dependency for information label
  rendering checks ([@keaven](https://github.com/keaven),
  [\#315](https://github.com/keaven/gsDesign/issues/315)).

## gsDesign 3.11.0 (August 2026)

CRAN release: 2026-08-29

### New features

- [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  results now have primary class “gsSurvPower” while retaining
  inheritance from “gsSurv” and “gsDesign”. They also retain evaluated,
  replayable arguments in `inputs`, enabling downstream packages to
  identify and reproduce power calculations
  ([\#313](https://github.com/keaven/gsDesign/issues/313)).
- [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  now aligns its expected analysis cut grammar with
  `simtrial::get_analysis_date()`: overall and per-stratum event and
  enrollment requirements can be combined, `maxCalendarTime` provides an
  absolute cap, and `spending = "min_planned_actual"` supports reference
  design planned-versus-actual spending. Existing unstratified
  `targetEvents`, `minN`, and relative `maxExtension` behavior is
  retained ([\#303](https://github.com/keaven/gsDesign/issues/303)).
- All `gsSurv` objects now include `N`, the cumulative total expected
  enrollment at each analysis. `nSurv` objects retain scalar `n` and
  also return identical scalar `N` as a non-breaking alias
  ([\#299](https://github.com/keaven/gsDesign/issues/299)).
- Added survival enrollment planning documentation for four-period
  ramp-up, the three combinations of fixed or solved enrollment and
  follow-up duration, calendar time analyses, power sensitivity, integer
  conversion, and stratified designs. `gsSurv(T = NULL, minfup = ...)`
  now consistently keeps enrollment rates fixed and solves enrollment
  duration ([\#300](https://github.com/keaven/gsDesign/issues/300)).
- Added
  [`minMedianFollowUp()`](https://keaven.github.io/gsDesign/reference/medianFollowUp.md)
  and
  [`plotMinMedianFollowUp()`](https://keaven.github.io/gsDesign/reference/plotMinMedianFollowUp.md)
  to compute and plot minimum median follow-up at any calendar time from
  the piecewise enrollment assumptions in an `nSurv` or `gsSurv` design.
  The plot accepts arbitrary time unit labels through `timename`; month
  and year labels default to x-axis breaks every 6 months and 0.5 years,
  respectively, while other units use automatic breaks
  ([\#281](https://github.com/keaven/gsDesign/issues/281)).
- Sequential p-values, including exact binomial repeated and sequential
  efficacy p-values, now support `test.type = 8` by ignoring its
  non-binding futility and harm bounds.
  [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  now provides full exact conversion for non-binding test types 1, 4, 6,
  and 8. For type 6, the upper event count boundary targets lower bound
  spending under the null hypothesis. For type 8, exact upper event
  count stops are partitioned into mutually exclusive futility and harm
  regions, targeting beta spending under the alternative and harm
  spending under the null, respectively
  ([\#287](https://github.com/keaven/gsDesign/issues/287)).

### Documentation

- Expanded the main
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  help discussion to describe binding and non-binding futility plus harm
  monitoring for `test.type = 7` and `8`
  ([\#308](https://github.com/keaven/gsDesign/issues/308)).
- Clarified the two intended uses of
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md),
  expanded guidance for scenario and combined timing rule analyses,
  including mixed-`NA` rules by analysis, added survival workflow
  routing, and documented that expected value calculations do not
  replace simulation of stochastic trial execution
  ([\#303](https://github.com/keaven/gsDesign/issues/303)).
- Clarified beta spending in
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  scenario analyses, distinguishing design beta from achieved beta and
  defining `informationRates` as planned information fraction caps used
  to derive effective spending time
  ([\#303](https://github.com/keaven/gsDesign/issues/303)).
- Expanded the
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  vignette with common timing pitfalls for explicit `minfup`, `targetN`,
  `maxExtension`, and `minN + minFollowUp` workflows
  ([\#291](https://github.com/keaven/gsDesign/issues/291),
  [\#293](https://github.com/keaven/gsDesign/issues/293),
  [\#295](https://github.com/keaven/gsDesign/issues/295),
  [\#296](https://github.com/keaven/gsDesign/issues/296)).
- Explained why skipping futility while retaining harm monitoring can
  recalibrate earlier harm bounds, and documented recommended final
  analysis testing schedules using common event-driven survival design
  assumptions for all selective bound examples
  ([\#306](https://github.com/keaven/gsDesign/issues/306)).

### Testing

- Added
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  tests for combined overall and per-stratum timing rules, absolute and
  relative caps on stratified event waits, and planned-versus-actual
  spending with mixed cuts and delayed information
  ([\#303](https://github.com/keaven/gsDesign/issues/303)).

### Bug fixes

- [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  now validates mixed-`NA` timing inputs consistently, rejects missing
  testing indicators and spending times with informative messages, and
  detects analyses without an active timing rule or follow-up values
  without a corresponding enrollment requirement
  ([\#303](https://github.com/keaven/gsDesign/issues/303)).
- A matrix supplied to `gsSurvPower(targetEvents = ...)` is now treated
  as a deprecated alias for `targetEventsPerStratum` and its entries are
  enforced as per-stratum requirements. Previously, the rows were
  reduced to overall sums, which did not enforce the documented
  stratified cut
  ([\#303](https://github.com/keaven/gsDesign/issues/303)).
- [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  now respects an explicitly supplied `minfup` as a final analysis
  timing floor for event-driven designs, so the final analysis is not
  scheduled before the end of enrollment plus minimum follow-up
  ([\#291](https://github.com/keaven/gsDesign/issues/291)).
- `gsSurvPower(targetN = ...)` now works when `R` is omitted by
  expanding and rescaling enrollment period durations to match the
  supplied `gamma` periods. Documentation now clarifies that `targetN`
  changes enrollment duration; for fixed duration enrollment, specify
  `R` and scale `gamma` directly
  ([\#293](https://github.com/keaven/gsDesign/issues/293)).
- [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  now gives an informative error when `maxExtension` is used without a
  floor timing criterion such as `plannedCalendarTime`, `minN`, or
  `minTimeFromPreviousAnalysis`
  ([\#295](https://github.com/keaven/gsDesign/issues/295)).
- [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  can now use `minN` plus `minFollowUp` as the primary timing criterion,
  solves for the earliest time at which enrollment reaches `minN`, and
  reports a clear error if the criteria do not produce strictly
  increasing analyses
  ([\#296](https://github.com/keaven/gsDesign/issues/296)).
- [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  now retains exact event totals when `targetEvents` determines an
  analysis, rather than exposing small root finding residuals that could
  make
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  round an integer event target up by one
  ([\#294](https://github.com/keaven/gsDesign/issues/294)).
- Survival sample size outputs now normalize machine-precision
  representations of integers before applying display rounding, so
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  and
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  preserve exact arm and total sample sizes
  ([\#290](https://github.com/keaven/gsDesign/issues/290)).
- Single-analysis survival designs now use a fixed design
  [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) path
  in `gsSurv(k = 1)` and `gsSurvPower(k = 1)`. The resulting objects
  work with
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  and
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md),
  including alternate alpha summaries and use all alpha at the sole
  analysis without displaying an irrelevant spending function in
  [`summary()`](https://rdrr.io/r/base/summary.html). An
  [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  object can now also be passed directly to
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  and is returned as an `nSurv` object with integer event and sample
  size targets ([\#289](https://github.com/keaven/gsDesign/issues/289)).
- Power plots for test types 7 and 8 now treat crossing the futility
  threshold as the union of futility-only and harm stops. The separate
  harm curve remains harm-only, and the mutually exclusive probabilities
  stored on the design are unchanged
  ([\#287](https://github.com/keaven/gsDesign/issues/287)).
- Sample size derivation now accounts for analyses where efficacy,
  futility, or harm testing is skipped, avoiding power above the
  requested target. Harm, futility, and efficacy crossing probabilities
  are reported as mutually exclusive outcomes. Alternate alpha summaries
  and power calculations retain the planned efficacy testing schedule,
  and survival design inputs retain the applicable testing flags.
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  reports every characteristic, including cumulative crossing
  probability, as `NA` when its bound is not tested at an analysis
  ([\#287](https://github.com/keaven/gsDesign/issues/287)).
- Alternate alpha summaries are now limited to one-sided and non-binding
  test types 1, 4, 6, and 8. Binding test type 7 is no longer presented
  as compatible with the Maurer–Bretz graphical multiple testing
  framework ([\#287](https://github.com/keaven/gsDesign/issues/287)).

## gsDesign 3.10.1 (July 2026)

CRAN release: 2026-07-20

### Bug fixes

- Futility and harm bounds can now be skipped independently at an
  analysis; skipping futility no longer also removes an active harm
  bound ([\#284](https://github.com/keaven/gsDesign/issues/284)).

## gsDesign 3.10.0 (July 2026)

CRAN release: 2026-07-03

### New features

- Added `testUpper`, `testLower`, and `testHarm` parameters to
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md),
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  and
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  for selective bound testing at interim analyses. Each accepts a
  logical scalar or vector of length `k` specifying which analyses
  should include that boundary. Inactive bounds are set to extreme
  values (±20 on Z-scale) and displayed as `NA` in
  [`print()`](https://rdrr.io/r/base/print.html) and
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  output. This enables designs such as futility-only at early interims,
  deferred efficacy testing, or selective harm monitoring
  ([@keaven](https://github.com/keaven),
  [\#141](https://github.com/keaven/gsDesign/issues/141)).
- Added `test.type = 7` (binding futility and binding harm bounds) and
  `test.type = 8` (non-binding futility and non-binding harm bounds) to
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md),
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  and
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md).
  These three-boundary designs support monitoring for efficacy,
  futility, and potential harm simultaneously, motivated by FDA guidance
  on overall survival monitoring in oncology trials
  ([@keaven](https://github.com/keaven),
  [\#237](https://github.com/keaven/gsDesign/issues/237)).
- New `sfharm` and `sfharmparam` parameters control the spending
  function for the harm bound independently from efficacy and futility
  spending ([@keaven](https://github.com/keaven),
  [\#237](https://github.com/keaven/gsDesign/issues/237)).
- All six [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
  types,
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md),
  [`print()`](https://rdrr.io/r/base/print.html),
  [`summary()`](https://rdrr.io/r/base/summary.html), and
  [`xtable()`](https://keaven.github.io/gsDesign/reference/xtable.md)
  methods support the new three-boundary designs
  ([@keaven](https://github.com/keaven),
  [\#237](https://github.com/keaven/gsDesign/issues/237)).
- Added `HarmBound` vignette demonstrating harm bound design and
  interpretation ([@keaven](https://github.com/keaven),
  [\#237](https://github.com/keaven/gsDesign/issues/237)).
- Survival design functions
  ([`nEvents()`](https://keaven.github.io/gsDesign/reference/nSurvival.md),
  [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md),
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md))
  now support `hr > hr0` for time-to-event designs where a larger hazard
  ratio is the alternative hypothesis. This enables direct specification
  of designs for time-to-response, safety endpoints, or reversed HR
  conventions. All sample size methods (Lachin-Foulkes, Schoenfeld,
  Freedman, Bernstein-Lagakos) and plotting functions handle both
  directions symmetrically ([@keaven](https://github.com/keaven),
  [\#251](https://github.com/keaven/gsDesign/issues/251)).
- New
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  function computes power for a group sequential survival design with
  specified enrollment, dropout, treatment effect, and analysis timing.
  Unlike
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) and
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  which solve for sample size,
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  takes fixed assumptions and computes power. Supports calendar time and
  event-driven timing, stratified designs, all test types (1–8 including
  harm bounds), and flexible analysis timing criteria (`targetEvents`,
  `plannedCalendarTime`, `maxExtension`, `minTimeFromPreviousAnalysis`,
  `minN`, `minFollowUp`). When an existing `gsSurv` design is provided
  via `x`, parameters can be selectively overridden for “what-if”
  sensitivity analyses. Changing `alpha` preserves original futility
  bounds (following
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  convention) while recomputing efficacy bounds
  ([@keaven](https://github.com/keaven),
  [\#109](https://github.com/keaven/gsDesign/issues/109)).
- [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  now supports `informationRates` to cap spending at planned versus
  realized information fractions and `fullSpendingAtFinal` to force the
  final spending fraction to 1 when desired. This makes it easier to
  evaluate delayed event accrual while keeping spending tied to a
  planned information schedule. It also preserves the original one-sided
  versus two-sided design convention when inheriting defaults from an
  existing `gsSurv` object
  ([\#258](https://github.com/keaven/gsDesign/issues/258)).
- New vignette “Power Computation for Group Sequential Survival Designs”
  ([`vignette("gsSurvPower")`](https://keaven.github.io/gsDesign/articles/gsSurvPower.md))
  with worked examples for sensitivity analysis, alpha reallocation,
  biomarker subgroup to stratified design, and event-driven timing
  ([@keaven](https://github.com/keaven),
  [\#109](https://github.com/keaven/gsDesign/issues/109)).
- Added
  [`repeatedPValueBinomialExact()`](https://keaven.github.io/gsDesign/reference/repeatedPValueBinomialExact.md)
  and
  [`sequentialPValueBinomialExact()`](https://keaven.github.io/gsDesign/reference/sequentialPValueBinomialExact.md)
  to compute repeated and sequential exact binomial p-values under
  spending function designs derived from
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  objects ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Added
  [`simBinomialSeasonalExact()`](https://keaven.github.io/gsDesign/reference/simBinomialSeasonalExact.md)
  to run fixed and blinded-adaptive seasonal rare-event simulations with
  exact binomial efficacy monitoring summaries
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  now supports explicit spending time overrides via `usTime` and
  `lsTime` (for `test.type = 4`) to align with
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  and [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  conventions when updating bounds with `observedEvents`
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  now accepts an `alpha` override for deriving updated exact efficacy
  bounds ([\#167](https://github.com/keaven/gsDesign/issues/167)).
- [`simBinomialSeasonalExact()`](https://keaven.github.io/gsDesign/reference/simBinomialSeasonalExact.md)
  now supports `usTime`/`lsTime` inputs and reports futility stopping
  probabilities (`futility_stop_rate` with `futility_mc_se`) in scenario
  summaries ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- [`simBinomialSeasonalExact()`](https://keaven.github.io/gsDesign/reference/simBinomialSeasonalExact.md)
  now accepts `ve = 0` and `ve < 0`, allowing null hypothesis (`ve = 0`)
  and non-inferiority margin (`ve < 0`) scenarios. Validation now
  requires only that `ve` values are finite and less than 1. A
  feasibility check verifies that the implied experimental arm event
  rates (`control_event_rate * (1 - ve)`) remain in `[0, 1)`
  ([\#267](https://github.com/keaven/gsDesign/issues/267)).

### Bug fixes

- [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  now warns before defaulting missing `hr0` to 1 for hazard ratio
  boundary summaries
  ([\#42](https://github.com/keaven/gsDesign/issues/42)).
- [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) and
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) now
  validate fixed survival timing inputs before enrollment periods are
  adjusted, giving a clear error when `R`/`gamma` imply accrual beyond
  `T - minfup` instead of failing later while assigning row names
  ([\#274](https://github.com/keaven/gsDesign/issues/274)).
- [`Power.ssrCP()`](https://keaven.github.io/gsDesign/reference/ssrCP.md)
  now uses the interim efficacy bound when integrating the region
  without sample size re-estimation and when falling back to the upper
  conditional power changepoint
  ([\#213](https://github.com/keaven/gsDesign/issues/213)).
- [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) and
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) now
  use the requested survival sample size method when either `T` or
  `minfup` is `NULL`.
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  also uses the input accrual rate and duration when both `T` and
  `minfup` are `NULL`, solving follow-up duration against the final
  group sequential event requirement. This allows Schoenfeld survival
  designs to reproduce SAS PROC SEQDESIGN’s fixed accrual follow-up
  solve ([\#270](https://github.com/keaven/gsDesign/issues/270)).
- [`simBinomialSeasonalExact()`](https://keaven.github.io/gsDesign/reference/simBinomialSeasonalExact.md)
  now stops simulated trials at the first efficacy or futility boundary
  crossing for reporting stopping time, total events, and total
  enrollment, while preserving the non-binding futility convention for
  efficacy crossing probability. The simulation also updates exact
  binomial bounds within each trial using the observed total event
  counts and defaults fixed per-season enrollment to the design’s
  planned seasonal enrollment
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  now preserves selective bound flags (`testUpper`, `testLower`,
  `testHarm`) and harm bound spending (`sfharm`, `sfharmparam` for
  `test.type` 7 or 8) when recomputing the design after integer sample
  size or event count rounding. Previously the internal
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  call omitted these settings, so inactive looks could incorrectly
  become active
  ([\#261](https://github.com/keaven/gsDesign/issues/261)).
- [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  now preserves the intended survival design behavior that
  `roundUpFinal = TRUE` rounds the final event count up. If the
  independently rounded final sample size, using the usual `ratio + 1`
  allocation multiple, cannot support the integer event target,
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  adjusts sample size by allocation multiples, with a warning, until the
  target is achievable. Designs where the rounded sample size already
  supports the integer event target retain the previous behavior
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  survival integerization now keeps the calendar design fixed while
  deriving interim integer events from timing and final integer event
  target. Enrollment is inflated minimally by scaling accrual rates and
  then rounded to allocation multiples, avoiding unnecessary enrollment
  increases driven by calendar extensions for small final event rounding
  changes. A variable-duration fallback is retained with a warning when
  fixed calendar inflation is infeasible
  ([\#271](https://github.com/keaven/gsDesign/issues/271)).
- Fixed sign inconsistency in
  [`hrn2z()`](https://keaven.github.io/gsDesign/reference/nSurvival.md)
  which used `sign(hr0 - hr1)` while
  [`zn2hr()`](https://keaven.github.io/gsDesign/reference/nSurvival.md)
  used `sign(hr1 - hr0)`, preventing correct round-trip conversion. Both
  now use `sign(hr1 - hr0)` ([@keaven](https://github.com/keaven),
  [\#251](https://github.com/keaven/gsDesign/issues/251)).
- Fixed
  [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  one-sided (`test.type = 1`) updating with `observedEvents` so futility
  adjustment code is only executed when `test.type = 4`
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  now respects selective futility testing (`testLower`) when present on
  a `gsSurv` object by flattening lower spending at inactive looks
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).

### Documentation

- Clarified the `SeqDesignSurvival` vignette scope as a SAS PROC
  SEQDESIGN sample size translation, with upfront guidance on
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  enrollment and follow-up workflows versus
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  power calculations
  ([\#271](https://github.com/keaven/gsDesign/issues/271)).
- Updated the `SeqDesignSurvival` vignette to use the one-sided
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  alpha convention when reproducing SAS PROC SEQDESIGN fractional time
  survival output
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Corrected and generalized the multi-season rare-event vignette so
  enrollment timing, planned counts, and simulation event rate inputs
  are derived from the stated design specifications, with calendar-timed
  seasonal analyses, piecewise seasonal failure hazards, and
  cross-references to the exact binomial vaccine efficacy vignette
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Expanded
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  help and vignette guidance for survival design final event rounding,
  final sample size feasibility adjustment, and seasonal designs with a
  final zero event rate period
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Documented `test.type` restriction in
  [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md):
  only `test.type = 1` and `4` are supported; other types (including 7
  and 8) produce an error ([@keaven](https://github.com/keaven),
  [\#109](https://github.com/keaven/gsDesign/issues/109)).
- Consolidated shared roxygen2 `@param` documentation using
  `@inheritParams` so that `test.type`, spending function parameters,
  and other shared arguments are defined once in
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  or [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  and inherited by
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) and
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  ([@keaven](https://github.com/keaven),
  [\#237](https://github.com/keaven/gsDesign/issues/237)).
- New vignette “Selective bound testing at interim analyses”
  ([`vignette("SelectiveBoundTesting")`](https://keaven.github.io/gsDesign/articles/SelectiveBoundTesting.md))
  with worked examples for all supported scenarios
  ([@keaven](https://github.com/keaven),
  [\#255](https://github.com/keaven/gsDesign/issues/255)).
- Expanded
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  documentation and vignette guidance for `informationRates`, calendar
  spending, and `fullSpendingAtFinal`, including a corrected worked
  example of the spending fractions used at the final analysis
  ([\#258](https://github.com/keaven/gsDesign/issues/258)).
- Clarified the PROC SEQDESIGN survival vignette comparison by using
  `test.type = 2`, `alpha = 0.025`, `method = "Schoenfeld"`, and
  `T = minfup = NULL` to match SAS’s symmetric two-sided fixed accrual
  design, with guidance on fractional time information schedules
  ([\#270](https://github.com/keaven/gsDesign/issues/270)).
- Added vignette “Multi-season studies for rare events”
  ([`vignette("MultiSeasonRareEvents")`](https://keaven.github.io/gsDesign/articles/MultiSeasonRareEvents.md))
  demonstrating exact binomial seasonal monitoring, analysis time bound
  updates via `toBinomialExact(observedEvents = ...)`, and blinded
  information-adaptive enrollment scenarios
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Expanded the multi-season vignette with: initial
  [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  output, IA1-only futility illustration, VE and nominal one-sided
  p-values at exact binomial bounds, and clearer simulation tables
  including efficacy and futility stopping probabilities with
  non-binding Type I interpretation notes
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Reorganized pkgdown article sections to separate general materials,
  exact binomial workflows, and multiple hypothesis testing content
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).

### Testing

- Added
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  regression tests for selective bound preservation on `gsDesign` and
  `gsSurv` objects, including `test.type` 8 with custom harm spending
  ([\#261](https://github.com/keaven/gsDesign/issues/261)).
- Added focused
  [`gsSurvPower()`](https://keaven.github.io/gsDesign/reference/gsSurvPower.md)
  regression tests for `informationRates`, `fullSpendingAtFinal`, and
  inherited sidedness behavior from existing time-to-event designs
  ([\#258](https://github.com/keaven/gsDesign/issues/258)).
- Added independent tests for exact binomial repeated/sequential
  p-values and for
  [`simBinomialSeasonalExact()`](https://keaven.github.io/gsDesign/reference/simBinomialSeasonalExact.md)
  input validation, reproducibility, and adaptive enrollment behavior
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Added regression test confirming
  [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  one-sided (`test.type = 1`) updates with `observedEvents`
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Added regression tests for
  [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  `usTime`/`lsTime` overrides and selective futility behavior, plus
  tests for new futility stopping summary outputs from
  [`simBinomialSeasonalExact()`](https://keaven.github.io/gsDesign/reference/simBinomialSeasonalExact.md)
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Added regression tests for
  [`simBinomialSeasonalExact()`](https://keaven.github.io/gsDesign/reference/simBinomialSeasonalExact.md)
  stopping summaries, design-based fixed enrollment defaults, and the
  rare-event
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  equal allocation path
  ([\#264](https://github.com/keaven/gsDesign/issues/264)).
- Expanded
  [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) and
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  regression tests across the supported `T`/`minfup` timing combinations
  for Schoenfeld, Freedman, and Bernstein-Lagakos methods
  ([\#270](https://github.com/keaven/gsDesign/issues/270)).

## gsDesign 3.9.0 (February 2026)

CRAN release: 2026-02-15

### Breaking changes

- The R native pipe operator `|>` is now used throughout the code and
  documentation, so R \>= 4.1.0 is now required
  ([@nanxstats](https://github.com/nanxstats),
  [\#236](https://github.com/keaven/gsDesign/issues/236)).

### New features

- [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) and
  [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) now
  incorporate Schoenfeld and Freedman methods for sample size and power
  for time-to-event studies with proportional hazards. This allows
  matching versus other software ([@keaven](https://github.com/keaven),
  [\#243](https://github.com/keaven/gsDesign/issues/243)).

### Improvements

- Corrected weighting for stratified time-to-event studies with
  proportional hazards. This was done for Lachin-Foulkes method, but we
  also added Bernstein and Lagakos method
  ([@keaven](https://github.com/keaven),
  [\#243](https://github.com/keaven/gsDesign/issues/243)).
- [`print.nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  and
  [`print.gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md)
  now use refreshed output formatting
  ([@keaven](https://github.com/keaven),
  [\#243](https://github.com/keaven/gsDesign/issues/243)).
- C code under `src/` is now consistently formatted with `clang-format`,
  and C function comments now use Doxygen blocks with clearer parameter
  and return documentation ([@nanxstats](https://github.com/nanxstats),
  [\#238](https://github.com/keaven/gsDesign/issues/238)).
- C normal density calculations now use a shared `gs_inv_sqrt_2pi`
  constant from `src/gsDesign.h`, which now also has include guards,
  replacing duplicated magic numbers and repeated division
  ([@nanxstats](https://github.com/nanxstats),
  [\#241](https://github.com/keaven/gsDesign/issues/241)).
- Time-to-event design code is now split into focused `R/gsSurv-*.R`
  files, improving maintainability and future extension without changing
  user-facing behavior ([@nanxstats](https://github.com/nanxstats),
  [\#240](https://github.com/keaven/gsDesign/issues/240)).

### Bug fixes

- [`gsBound()`](https://keaven.github.io/gsDesign/reference/gsBound.md)
  now prints the last two lower boundary values correctly in an internal
  diagnostic message (`atem` and `atem2`) when `printerr` is enabled
  ([@nanxstats](https://github.com/nanxstats),
  [\#238](https://github.com/keaven/gsDesign/issues/238)).

### Testing

- Added regression tests for
  [`gsBound()`](https://keaven.github.io/gsDesign/reference/gsBound.md),
  [`gsBound1()`](https://keaven.github.io/gsDesign/reference/gsBound.md),
  [`gsDensity()`](https://keaven.github.io/gsDesign/reference/gsDensity.md),
  and
  [`gsProbability()`](https://keaven.github.io/gsDesign/reference/gsProbability.md)
  to verify stable behavior after normal density constant refactoring
  ([@nanxstats](https://github.com/nanxstats),
  [\#241](https://github.com/keaven/gsDesign/issues/241)).
- Increased unit test coverage across core gsDesign, spending, and
  binomial utilities ([@keaven](https://github.com/keaven),
  [\#243](https://github.com/keaven/gsDesign/issues/243)).
- Updated
  [`as_gt()`](https://keaven.github.io/gsDesign/reference/as_gt.md)
  snapshots for gt 1.3.0 LaTeX output changes so tests pass reliably
  across environments ([@nanxstats](https://github.com/nanxstats),
  [\#239](https://github.com/keaven/gsDesign/issues/239)).

## gsDesign 3.8.0 (December 2025)

CRAN release: 2025-12-07

### New features

- [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  now displays calendar time for `gsNB` objects from the gsDesignNB
  package when analysis times are provided
  ([@keaven](https://github.com/keaven),
  [\#229](https://github.com/keaven/gsDesign/issues/229),
  [\#233](https://github.com/keaven/gsDesign/issues/233)).

### Improvements

- `plotgsPower()` now uses `linewidth` instead of deprecated `size`
  aesthetic for
  [`geom_line()`](https://ggplot2.tidyverse.org/reference/geom_path.html)
  calls, avoiding ggplot2 (\>= 3.4.0) warnings
  ([@nanxstats](https://github.com/nanxstats),
  [\#217](https://github.com/keaven/gsDesign/issues/217)).

### Bug fixes

- [`sfXG3()`](https://keaven.github.io/gsDesign/reference/sfXG.md) now
  correctly reports its name as “Xi-Gallo, method 3” instead of
  “Xi-Gallo, method 1” ([@DMuriuki](https://github.com/DMuriuki),
  [\#223](https://github.com/keaven/gsDesign/issues/223)).
- Fixed base plotting for conditional power (`plottype = 4`) so labels
  passed to [`text()`](https://rdrr.io/r/graphics/text.html) match the
  plotted points. This prevents r-devel (R 4.6.0) truncation warnings
  and keeps vdiffr snapshots bitwise reproducible across R versions
  ([@nanxstats](https://github.com/nanxstats),
  [\#231](https://github.com/keaven/gsDesign/issues/231)).

### Testing

- Added independent unit tests for
  [`sfXG1()`](https://keaven.github.io/gsDesign/reference/sfXG.md),
  [`sfXG2()`](https://keaven.github.io/gsDesign/reference/sfXG.md), and
  [`sfXG3()`](https://keaven.github.io/gsDesign/reference/sfXG.md)
  ([@DMuriuki](https://github.com/DMuriuki),
  [\#223](https://github.com/keaven/gsDesign/issues/223)).
- Added independent unit tests for
  [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  and
  [`xtable()`](https://keaven.github.io/gsDesign/reference/xtable.md)
  ([@DMuriuki](https://github.com/DMuriuki),
  [\#224](https://github.com/keaven/gsDesign/issues/224)).
- Updated
  [`as_gt()`](https://keaven.github.io/gsDesign/reference/as_gt.md)
  snapshot tests for gt 1.1.0 compatibility
  ([@nanxstats](https://github.com/nanxstats),
  [\#221](https://github.com/keaven/gsDesign/issues/221)).
- Snapshot files are now included in the built package to satisfy
  testthat (\>= 3.3.0) requirements
  ([@jdblischak](https://github.com/jdblischak),
  [\#227](https://github.com/keaven/gsDesign/issues/227)).
- Reduced visual regression test output verbosity by wrapping base
  graphics plotting expressions in
  [`capture.output()`](https://rdrr.io/r/utils/capture.output.html)
  ([@nanxstats](https://github.com/nanxstats),
  [\#217](https://github.com/keaven/gsDesign/issues/217)).

### Documentation

- [`nNormal()`](https://keaven.github.io/gsDesign/reference/nNormal.md)
  now links to
  [`vignette("nNormal")`](https://keaven.github.io/gsDesign/articles/nNormal.md)
  in its See Also section for the full derivation and examples
  ([@keaven](https://github.com/keaven),
  [\#220](https://github.com/keaven/gsDesign/issues/220)).

### Maintenance

- Added `workflow_dispatch` trigger to `R CMD check` workflow for easier
  testing on forks ([@jdblischak](https://github.com/jdblischak),
  [\#225](https://github.com/keaven/gsDesign/issues/225)).

## gsDesign 3.7.0 (August 2025)

CRAN release: 2025-08-25

### Breaking changes

- `hGraph()` has been formally removed from gsDesign
  ([@nanxstats](https://github.com/nanxstats),
  [\#215](https://github.com/keaven/gsDesign/issues/215)). It was
  soft-deprecated in gsDesign 3.4.0 and moved to gMCPLite. Use
  `gMCPLite::hGraph()` instead.

  This change also preemptively fixes an `R CMD check` issue with
  ggplot2 (\>= 4.0.0) that would otherwise require declaring MASS as an
  explicit dependency (tidyverse/ggplot2#6578).

### Testing

- Added independent unit tests for `gsAdaptSim()` and `gsSimulate()`
  ([@DMuriuki](https://github.com/DMuriuki),
  [\#212](https://github.com/keaven/gsDesign/issues/212)).
- Added independent unit tests for
  [`binomialPowerTable()`](https://keaven.github.io/gsDesign/reference/binomialPowerTable.md)
  ([@DMuriuki](https://github.com/DMuriuki),
  [\#214](https://github.com/keaven/gsDesign/issues/214)).

## gsDesign 3.6.9 (June 2025)

CRAN release: 2025-06-25

### Documentation

- Added new vignette
  [`vignette("binomialTwoSample")`](https://keaven.github.io/gsDesign/articles/binomialTwoSample.md)
  for binomial two-arm trial design and analysis
  ([@keaven](https://github.com/keaven),
  [\#202](https://github.com/keaven/gsDesign/issues/202)). Covers
  superiority, non-inferiority, and super-superiority designs using
  risk-difference methods. Includes sample size calculations, power
  analysis, and protocol wording with both asymptotic approximations and
  simulation approaches.

### New features

- New function
  [`binomialPowerTable()`](https://keaven.github.io/gsDesign/reference/binomialPowerTable.md)
  generates power tables across control rates and treatment effects.
  Supports both analytical calculations and fast simulation for exact
  results.

## gsDesign 3.6.8 (May 2025)

CRAN release: 2025-05-21

### Bug fixes

- [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  (as updated in gsDesign 3.6.6) did not consider spending time for
  alternate alpha levels when the `alpha` argument was specified. This
  issue has been resolved; `lsTime` and `usTime` are now correctly used
  for updated bounds with these alternate alpha levels
  ([@keaven](https://github.com/keaven),
  [\#203](https://github.com/keaven/gsDesign/issues/203)).

### Testing

- Added independent unit tests for
  [`as_gt()`](https://keaven.github.io/gsDesign/reference/as_gt.md)
  ([@DMuriuki](https://github.com/DMuriuki),
  [\#196](https://github.com/keaven/gsDesign/issues/196)).

### Documentation

- Switched the pkgdown math renderer from KaTeX to MathJaX for improved
  compatibility, as the MathJaX support was improved in pkgdown 2.1.2
  ([@nanxstats](https://github.com/nanxstats),
  [\#200](https://github.com/keaven/gsDesign/issues/200)).
- Added Research Organization Registry (ROR) ID to `DESCRIPTION`
  ([@jdblischak](https://github.com/jdblischak),
  [\#201](https://github.com/keaven/gsDesign/issues/201)).

## gsDesign 3.6.7 (March 2025)

CRAN release: 2025-03-03

### Improvements

- All plots in vignettes are now generated by the native SVG device for
  sharper appearance and fewer package dependencies
  ([@nanxstats](https://github.com/nanxstats),
  [\#188](https://github.com/keaven/gsDesign/issues/188)).

### Testing

- Add independent unit tests for
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  ([@DMuriuki](https://github.com/DMuriuki),
  [\#186](https://github.com/keaven/gsDesign/issues/186)).

## gsDesign 3.6.6 (February 2025)

CRAN release: 2025-02-11

### New features

- [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  gains a new argument `alpha` to assemble a summary table with multiple
  efficacy boundaries ([@keaven](https://github.com/keaven),
  [\#183](https://github.com/keaven/gsDesign/issues/183)).

### Testing

- Add essential unit tests for
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  ([@keaven](https://github.com/keaven),
  [\#178](https://github.com/keaven/gsDesign/issues/178)).
- Refactor graphical tests with
  [`vdiffr::expect_doppelganger()`](https://vdiffr.r-lib.org/reference/expect_doppelganger.html)
  ([@nanxstats](https://github.com/nanxstats),
  [\#176](https://github.com/keaven/gsDesign/issues/176)).
- Use `CODECOV_TOKEN` to fix code coverage uploads
  ([@jdblischak](https://github.com/jdblischak),
  [\#179](https://github.com/keaven/gsDesign/issues/179)).

### Documentation

- Add more details to the parameter `r` for controlling numerical
  integration grid points ([@nanxstats](https://github.com/nanxstats),
  [\#181](https://github.com/keaven/gsDesign/issues/181)).

## gsDesign 3.6.5 (November 2024)

CRAN release: 2024-11-14

### Improvements

- [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  (introduced in gsDesign 3.5.0) is updated to match broader,
  non-gsDesign conventions for deriving integer sample size and event
  counts ([@keaven](https://github.com/keaven),
  [\#172](https://github.com/keaven/gsDesign/issues/172)).

  This update may result in different outputs compared to previous
  versions. Users who use this function should review the updated
  function documentation
  ([`?toInteger`](https://keaven.github.io/gsDesign/reference/toInteger.md))
  and
  [`vignette("toInteger")`](https://keaven.github.io/gsDesign/articles/toInteger.md)
  for details.

### Testing

- Add snapshot tests for
  [`as_rtf()`](https://keaven.github.io/gsDesign/reference/as_rtf.md)
  methods ([@DMuriuki](https://github.com/DMuriuki),
  [\#168](https://github.com/keaven/gsDesign/issues/168)).

### Documentation

- Add the `cph` role to the `Authors@R` field following best practices
  ([@nanxstats](https://github.com/nanxstats),
  [\#166](https://github.com/keaven/gsDesign/issues/166)).

## gsDesign 3.6.4 (July 2024)

CRAN release: 2024-07-26

### Improvements

We have made the spending function summary output more readable and
informative.

- Text summaries for spending functions with multiple parameters are now
  properly formatted. For instance, `a b = 0.5 1.5` is now displayed as
  `a = 0.5, b = 1.5` ([@jdblischak](https://github.com/jdblischak),
  [\#162](https://github.com/keaven/gsDesign/issues/162)).
- The [`summary()`](https://rdrr.io/r/base/summary.html) method for
  [`sfLDOF()`](https://keaven.github.io/gsDesign/reference/sfLDOF.md) no
  longer includes the redundant `none = 1` in its output
  ([@jdblischak](https://github.com/jdblischak),
  [\#159](https://github.com/keaven/gsDesign/issues/159)).

### Documentation

- Added a note about using a positive scalar for `sfupar` in
  [`sfLDOF()`](https://keaven.github.io/gsDesign/reference/sfLDOF.md) to
  create a generalized O’Brien-Fleming spending function
  ([@keaven](https://github.com/keaven),
  [52cc711](https://github.com/keaven/gsDesign/commit/52cc711),
  [99996b](https://github.com/keaven/gsDesign/commit/99996b)).
- Improved math rendering in our pkgdown site vignettes by switching to
  KaTeX, which is now supported in pkgdown 2.1.0
  ([@nanxstats](https://github.com/nanxstats),
  [\#161](https://github.com/keaven/gsDesign/issues/161)).
- Standardized vignette titles and headings by using h2 as the base
  level and adopting sentence case throughout
  ([@nanxstats](https://github.com/nanxstats),
  [\#158](https://github.com/keaven/gsDesign/issues/158)).

## gsDesign 3.6.3 (July 2024)

CRAN release: 2024-07-09

### New features

- Implemented conditional error spending functions
  [`sfXG1()`](https://keaven.github.io/gsDesign/reference/sfXG.md),
  [`sfXG2()`](https://keaven.github.io/gsDesign/reference/sfXG.md), and
  [`sfXG3()`](https://keaven.github.io/gsDesign/reference/sfXG.md) based
  on Xi and Gallo (2019). See
  [`vignette("ConditionalErrorSpending")`](https://keaven.github.io/gsDesign/articles/ConditionalErrorSpending.md)
  for details and reproduced examples from the literature
  ([@keaven](https://github.com/keaven),
  [\#147](https://github.com/keaven/gsDesign/issues/147). Thanks,
  [@xidongdxi](https://github.com/xidongdxi), for comments on vignette).

### Improvements

- Enhanced
  [`eEvents()`](https://keaven.github.io/gsDesign/reference/eEvents.md)
  with input validation to ensure `lambda` is not `NULL`
  ([@keaven](https://github.com/keaven),
  [97f629d](https://github.com/keaven/gsDesign/commit/97f629d)).

### Testing

- Added independent testing for
  [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  ([@myeongjong](https://github.com/myeongjong),
  [\#144](https://github.com/keaven/gsDesign/issues/144)).
- Expanded test coverage for
  [`gsBinomialExact()`](https://keaven.github.io/gsDesign/reference/gsBinomialExact.md)
  ([@menglu2](https://github.com/menglu2),
  [\#143](https://github.com/keaven/gsDesign/issues/143)).

## gsDesign 3.6.2 (April 2024)

CRAN release: 2024-04-09

### Documentation

- Add new vignette on conditional power and conditional error, see
  [`vignette("ConditionalPowerPlot")`](https://keaven.github.io/gsDesign/articles/ConditionalPowerPlot.md)
  ([beb2957](https://github.com/keaven/gsDesign/commit/beb2957),
  [727fe20](https://github.com/keaven/gsDesign/commit/727fe20),
  [57394fe](https://github.com/keaven/gsDesign/commit/57394fe)).
- Fix roxygen2 warning and use magrittr pipes in vignette for
  consistency ([\#131](https://github.com/keaven/gsDesign/issues/131)).

### Testing

- Move independently programmed functions for validation as standard
  test helper files
  ([\#130](https://github.com/keaven/gsDesign/issues/130)).

## gsDesign 3.6.1 (February 2024)

CRAN release: 2024-02-13

### New features

- [`gsBoundSummary()`](https://keaven.github.io/gsDesign/reference/gsBoundSummary.md)
  now has the
  [`as_rtf()`](https://keaven.github.io/gsDesign/reference/as_rtf.md)
  method implemented to generate RTF outputs for bound summary tables
  ([@wangben718](https://github.com/wangben718),
  [\#107](https://github.com/keaven/gsDesign/issues/107)).
- `plotgsPower()` gets new arguments `offset` and `titleAnalysisLegend`
  to enable more flexible and accurate power plots (`plottype = 2`)
  ([@jdblischak](https://github.com/jdblischak),
  [\#121](https://github.com/keaven/gsDesign/issues/121),
  [\#123](https://github.com/keaven/gsDesign/issues/123)).

### Improvements

- The plotting functions now use
  [`dplyr::reframe()`](https://dplyr.tidyverse.org/reference/reframe.html)
  to replace
  [`dplyr::summarize()`](https://dplyr.tidyverse.org/reference/summarise.html)
  when performing grouped
  [`cumsum()`](https://rdrr.io/r/base/cumsum.html)
  ([@jdblischak](https://github.com/jdblischak),
  [\#114](https://github.com/keaven/gsDesign/issues/114)).
- The plotting functions are updated to use the `.data` pronoun from
  rlang with
  [`ggplot2::aes()`](https://ggplot2.tidyverse.org/reference/aes.html).
  This simplifies the code and follows the recommended practice when
  using ggplot2 in packages
  ([@jdblischak](https://github.com/jdblischak),
  [\#124](https://github.com/keaven/gsDesign/issues/124)).
- `hGraph()` now uses named `guide` argument in the
  [`scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
  call to be compatible with ggplot2 3.5.0
  ([@teunbrand](https://github.com/teunbrand),
  [\#115](https://github.com/keaven/gsDesign/issues/115)). **Note**:
  this function has been deprecated and moved to gMCPLite since gsDesign
  3.4.0. It will be removed from gsDesign in a future version. Please
  use `gMCPLite::hGraph()` instead.

### Documentation

- `vignettes("SurvivalOverview")` is updated with more details and minor
  corrections ([@keaven](https://github.com/keaven),
  [\#126](https://github.com/keaven/gsDesign/issues/126)).
- Fix equation syntax in plotting function documentation to render math
  symbols properly ([@keaven](https://github.com/keaven),
  [\#118](https://github.com/keaven/gsDesign/issues/118)).

## gsDesign 3.6.0 (November 2023)

CRAN release: 2023-11-12

### Breaking changes

- [`gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) and
  [`nSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md) have
  updated default values for `T` and `minfup` so that function calls
  with no arguments will run. Legacy code with `T` or `minfup` not
  explicitly specified could break
  ([\#105](https://github.com/keaven/gsDesign/issues/105)).

### New features

- [`gsSurvCalendar()`](https://keaven.github.io/gsDesign/reference/gsSurvCalendar.md)
  function added to enable group sequential design for time-to-event
  outcomes using calendar timing of interim analysis specification
  ([\#105](https://github.com/keaven/gsDesign/issues/105)).
- [`as_rtf()`](https://keaven.github.io/gsDesign/reference/as_rtf.md)
  method for
  [`gsBinomialExact()`](https://keaven.github.io/gsDesign/reference/gsBinomialExact.md)
  objects added, enable RTF table outputs for standard word processing
  software ([\#102](https://github.com/keaven/gsDesign/issues/102)).

### Improvements

- [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  and
  [`gsBinomialExact()`](https://keaven.github.io/gsDesign/reference/gsBinomialExact.md):
  fix error checking in bound computations, improve documentation and
  error messages
  ([\#105](https://github.com/keaven/gsDesign/issues/105)).
- [`print.gsSurv()`](https://keaven.github.io/gsDesign/reference/nSurv.md):
  Improve the display of targeted events (very minor). The boundary
  crossing probability computations did not change. The need is made
  evident by the addition of the
  [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  function ([\#105](https://github.com/keaven/gsDesign/issues/105)).
- [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md):
  Fix the documentation and execution based on the `ratio` argument
  ([\#105](https://github.com/keaven/gsDesign/issues/105)).
- Update the vaccine efficacy, Poisson mixture model, and toInteger
  vignettes ([\#105](https://github.com/keaven/gsDesign/issues/105)).
- Standardize and improve roxygen2 documentation
  ([\#104](https://github.com/keaven/gsDesign/issues/104)).

## gsDesign 3.5.0 (July 2023)

CRAN release: 2023-07-19

- [`sfPower()`](https://keaven.github.io/gsDesign/reference/sfPower.md)
  now allows a wider parameter range (0, 15\].
- [`toInteger()`](https://keaven.github.io/gsDesign/reference/toInteger.md)
  function added to convert `gsDesign` or `gsSurv` classes to integer
  sample size and event counts.
- [`toBinomialExact()`](https://keaven.github.io/gsDesign/reference/toBinomialExact.md)
  function added to convert time-to-event bounds to exact binomial for
  low event rate studies.
- Added “A Gentle Introduction to Group Sequential Design” vignette for
  an introduction to asymptotics for group sequential design.
- [`as_table()`](https://keaven.github.io/gsDesign/reference/as_table.md)
  and [`as_gt()`](https://keaven.github.io/gsDesign/reference/as_gt.md)
  methods for `gsBinomialExact` objects added, as described in the new
  “Binomial SPRT” vignette.
- In
  [`plot.ssrCP()`](https://keaven.github.io/gsDesign/reference/ssrCP.md),
  the `hat` syntax in the mathematical expression is revised, resolving
  labeling issues.
- [`ggplot2::qplot()`](https://ggplot2.tidyverse.org/reference/qplot.html)
  usage replaced due to its deprecation in ggplot2 3.4.0.
- Link update for the gsDesign manual in the documentation, now directly
  pointing to the gsDesign technical manual bookdown project.
- Introduced a new hex sticker logo.

## gsDesign 3.4.0 (October 2022)

CRAN release: 2022-10-12

- Removed restriction on
  [`gsCP()`](https://keaven.github.io/gsDesign/reference/gsCP.md)
  interim test statistic zi
  ([\#63](https://github.com/keaven/gsDesign/issues/63)).
- Removed gMCP dependency. Updated vignettes and linked to vignettes in
  gMCPLite ([\#69](https://github.com/keaven/gsDesign/issues/69)).
- Added deprecation warning to `hGraph()` and suggested using
  `gMCPLite::hGraph()` instead
  ([\#70](https://github.com/keaven/gsDesign/issues/70)).
- Moved ggplot2 from `Depends` to `Imports`
  ([\#56](https://github.com/keaven/gsDesign/issues/56)).

## gsDesign 3.3.0 (May 2022)

CRAN release: 2022-05-27

- Addition of vignettes
  - Demonstrate cure model and calendar-based analysis timing for
    time-to-event endpoint design
  - Vaccine efficacy design using spending bounds and exact binomial
    boundary crossing probabilities
- Minor fix to labeling in print.gsProbability
- Fixed error in sfStep
- Updates to reduce R CMD check and other minor issues

## gsDesign 3.2.2 (January 2022)

CRAN release: 2022-02-02

- Use [`inherits()`](https://rdrr.io/r/base/class.html) instead of
  `is()` to determine if an object is an instance of a class, when
  appropriate
- Correctly close graphics device in unit tests to avoid plot output
  file not found issues
- Minor fixes to hGraph() for multiplicity graphs
- Minor fix to nBinomial() when odds-ratio scale specified to resolve
  user issue
- Minor changes to vignettes

## gsDesign 3.2.1 (July 2021)

CRAN release: 2021-07-12

- Changed gt package usage in a vignette due to deprecated gt function
- Replied to minor comments from CRAN reviewer (no functionality impact)
- Minor update to DESCRIPTION citing Jennison and Turnbull reference

## gsDesign 3.2.0 (January 2021)

CRAN release: 2021-03-13

- Substantially updated unit testing to increase code coverage above 80%
- Updated error checking messages to print function where check fails
- Removed dependencies on plyr packages
- Updated github actions

## gsDesign 3.1.1 (May 2020)

CRAN release: 2020-05-07

- Vignettes updated
- Added `hGraph()` to support ggplot2 versions of multiplicity graphs
- Eliminated unnecessary check from `sequentialPValue`
- Targeted release to CRAN
- Removed dependencies on reshape2, plyr
- Updated continuous integration
- Updated license

## gsDesign 3.1.0 (April 2019)

- Addition of pkgdown web site
- Updated unit testing to from RUnit to testthat
- Converted to roxygen2 generation of help files
- Converted vignettes to R Markdown
- Added Travis-CI and Appveyor support
- Added `sequentialPValue` function
- Backwards compatible addition of spending time capabilities to
  `gsDesign` and `gsSurv`

## gsDesign 3.0-5 (January 2018)

- Registered C routines
- Fixed “gsbound”
- Replaced “array” by “rep” calls to avoid `R CMD check` warnings

## gsDesign 3.0-4 (September 2017)

- First Github-based release
- Cleaned up documentation for
  [`nBinomial1Sample()`](https://keaven.github.io/gsDesign/reference/gsBinomialExact.md)
- Updated documentation and code (including one default value for an
  argument) for
  [`nBinomial1Sample()`](https://keaven.github.io/gsDesign/reference/gsBinomialExact.md)
  to improve error handling and clarity
- Updated
  [`sfLDOF()`](https://keaven.github.io/gsDesign/reference/sfLDOF.md) to
  generalize with rho parameter; still backwards compatible for
  Lan-DeMets O’Brien-Fleming

## gsDesign 3.0-3

- Introduced spending time as a separate concept from information time
  to enable concepts such as calendar-based spending functions. The only
  user function changed is the
  [`gsDesign()`](https://keaven.github.io/gsDesign/reference/gsDesign.md)
  function and the change is the addition of the parameters `usTime` and
  `lsTime`; default behavior is backwards compatible.

## gsDesign 3.0-2 (February 2016)

- Simplified conditional power section of gsDesignManual.pdf in doc
  directory
- Corrected basic calculation in
  [`gsCP()`](https://keaven.github.io/gsDesign/reference/gsCP.md)
- Eliminated deprecated ggplot2 function `opts()`

## gsDesign 3.0-1 (January 2016)

CRAN release: 2016-02-01

- More changes to comply with R standards (in NAMESPACE - `importFrom`
  statements - and DESCRIPTION - adding plyr to imports) ensuring
  appropriate references.
- Deleted link in documentation that no longer exists
  (gsBinomialExact.Rd).
- Last planned RForge-based release; moving to Github.

## gsDesign 3.0-0 (December 2015)

- Updated xtable extension to meet R standards for extensions.
- Fixed `xtable.gsSurv` and `print.gsSurv` to work with 1-sided designs
- Update to calls to ggplot to replace show_guide (deprecated) with
  `show.legend` arguments where used in
  [`ggplot2::geom_text`](https://ggplot2.tidyverse.org/reference/geom_text.html)
  calls; no user impact
- Minor typo fixed in `sfLogistic` help file
- Cleaned up “imports” and “depends” in an effort to be an R “good
  citizen”
- Registered S3 methods in NAMESPACE

## gsDesign 2.9-4

- Minor edit to package description to comply with R standards

## gsDesign 2.9-3 (November 2014)

CRAN release: 2014-11-10

- Added `sfTrimmed` as likely preferred spending function approach to
  skipping early or all interim efficacy analyses; this also can adjust
  bound when final analysis is performed with less than maximum planned
  information. Updated
  [`help(sfTrimmed)`](https://keaven.github.io/gsDesign/reference/sfSpecial.md)
  to demonstrate these capabilities.
- Added `sfGapped`, which is primarily intended to eliminate futility
  analyses later in a study; see
  [`help(sfGapped)`](https://keaven.github.io/gsDesign/reference/sfSpecial.md)
  for an example
- Added
  [`summary.spendfn()`](https://keaven.github.io/gsDesign/reference/spendingFunction.md)
  to provide textual summary of spending functions; this simplified the
  print function for gsDesign objects
- Added
  [`sfStep()`](https://keaven.github.io/gsDesign/reference/sfLinear.md)
  which can be used to set an interim spend when the exact amount of
  information is unknown; an example of how this can be misused is
  provided in the help file
- Fixed rounding so that `gsBoundSummary`, `xtable.gsSurv` and
  `summary.gsDesign` are consistent for `gsSurv` objects
