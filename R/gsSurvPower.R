#' Compute power for a group sequential survival design
#'
#' \code{gsSurvPower()} computes power for a group sequential survival design
#' with specified enrollment, dropout, treatment effect, and analysis timing.
#' Unlike \code{gsSurv()} and \code{gsSurvCalendar()} which solve for sample
#' size to achieve target power, \code{gsSurvPower()} takes fixed design
#' assumptions and computes the resulting power. Its two primary uses are
#' computing achieved power when sample size is not being derived and
#' evaluating alternative enrollment, failure, treatment effect, and analysis
#' timing scenarios. It computes one set of assumptions at a time; scenario
#' grids are evaluated with separate calls.
#' For \code{k = 1}, power is computed through the fixed design
#' \code{nSurv(beta = NULL)} path. The returned object is normalized as a
#' single-analysis \code{gsSurv} object so it can be passed to
#' \code{\link{toInteger}} and \code{\link{gsBoundSummary}}.
#'
#' @details
#' \strong{Accepting a gsSurv object:}
#' An optional \code{gsSurv}-class object \code{x} provides defaults for all
#' parameters. This includes output from \code{gsSurv()} and
#' \code{gsSurvCalendar()}. User-specified parameters override these defaults,
#' enabling "what-if" analyses: e.g., \code{gsSurvPower(x = design, hr = 0.8)}
#' evaluates power under HR = 0.8 using all other parameters from the design.
#' When \code{x} is not provided, all design parameters must be specified
#' directly.
#'
#' \strong{Interpretation and limitations:}
#' Enrollment, dropout, event accumulation, and analysis timing are represented
#' by their expected values under the supplied assumptions. Consequently,
#' event- and enrollment-triggered analysis times are expected analysis times,
#' not simulated realizations. The calculation does not represent
#' trial-to-trial variation in enrollment, failure, dropout, or operational
#' timing. Use simulation when that variation may materially affect operating
#' characteristics or the probability that combined timing rules are met; see,
#' for example, the \href{https://merck.github.io/simtrial/}{simtrial package}.
#'
#' \strong{Hazard ratio roles:}
#' Two distinct hazard ratios serve different purposes. \code{hr} is the
#' assumed treatment effect under which power is evaluated.
#' \code{hr1} is the design alternative used to calibrate futility bounds
#' (for \code{test.type} 3, 4, 7, 8). It is not used for \code{test.type}
#' 5 or 6 (which use H0 spending for the lower bound) or for harm bounds.
#' When \code{x} is provided, \code{hr1} defaults
#' to \code{x$hr}, so futility bounds remain calibrated to the original design
#' even when power is evaluated under a different \code{hr}.
#'
#' \strong{Beta spending in scenario analyses:}
#' For beta spending test types 3, 4, 7, and 8, \code{x$beta} is the design
#' beta used with \code{hr1}, \code{sfl}, and \code{sflpar} to calibrate
#' futility bounds. The \code{beta} returned by \code{gsSurvPower()} instead
#' equals \code{1 - power} under the scenario assumptions and can differ
#' substantially from the design beta.
#' \itemize{
#'   \item When information fractions and spending inputs are unchanged,
#'     futility bounds are reused from \code{x}.
#'   \item When information fractions or spending times change, futility
#'     bounds are recomputed on the new schedule using the design beta and
#'     \code{hr1}; achieved beta is then evaluated under \code{hr}.
#'   \item When only alpha or upper bound spending changes with timing fixed,
#'     futility bounds from \code{x} are preserved, apart from clipping a
#'     lower bound that exceeds the new efficacy bound.
#' }
#' Test types 5 and 6 spend lower bound probability under the null rather than
#' beta under the alternative. Harm spending for test types 7 and 8 is also a
#' separate null-based calculation. For fixed size overall survival harm
#' monitoring, \code{\link{toBinomialExact}} converts the design to integer
#' event count bounds, and \code{\link{repeatedCIBinomialExact}} computes exact
#' repeated confidence intervals with event- or calendar-based spending.
#'
#' \strong{Analysis timing:}
#' Analysis times are determined by per-analysis criteria. The scalar
#' \code{minfup} applies only to the final analysis. Each other timing rule
#' parameter can be a scalar (recycled to all \code{k} analyses), a vector of
#' length \code{k}, or \code{NA} at position \code{i} to indicate that the rule
#' does not apply to analysis \code{i}. For the per-stratum matrix arguments,
#' \code{NA} deactivates only that analysis-by-stratum requirement.
#'
#' The choice between \code{plannedCalendarTime} and overall
#' \code{targetEvents} has an important consequence for sensitivity analyses:
#' \itemize{
#'   \item Used alone, \code{plannedCalendarTime} fixes calendar times;
#'     when combined with other criteria, it supplies a timing floor. Expected
#'     events are recomputed under the assumed HR. A worse HR produces more
#'     events at the same calendar time (the experimental arm fails faster).
#'     This gives an "unconditional" power.
#'   \item \code{targetEvents} fixes overall event counts; calendar times
#'     adjust. Since events are held constant, information fractions do not
#'     change with HR, and results match the \code{gsDesign} power plot
#'     (\code{plot(x, plottype = 2)}) to numerical precision.
#' }
#'
#' \strong{How criteria combine within a single analysis:}
#' For analysis \code{i}, the analysis time \code{T[i]} is determined as:
#' \enumerate{
#'   \item Compute floor times from applicable criteria:
#'     \code{plannedCalendarTime[i]},
#'     \code{T[i-1] + minTimeFromPreviousAnalysis[i]}, and
#'     time when \code{minN[i]} enrolled + \code{minFollowUp[i]}, and the
#'     corresponding time for every active column of
#'     \code{minNPerStratum[i, ]}. When \code{minfup} is explicitly supplied,
#'     the final analysis also has a floor at the end of enrollment plus
#'     \code{minfup}.
#'   \item \code{floor_time = max(all applicable floor times)}.
#'   \item Find the expected time for the overall \code{targetEvents[i]} and
#'     for every active column of \code{targetEventsPerStratum[i, ]}. Their
#'     maximum is \code{t_events}, so all active requirements use AND logic.
#'     If \code{t_events <= floor_time}, analysis at \code{floor_time}. If
#'     \code{t_events > floor_time} and
#'     \code{maxExtension[i]} is set, analysis at
#'     \code{min(t_events, floor_time + maxExtension[i])}. Otherwise, analysis
#'     at \code{t_events}.
#'   \item If no event requirement is active: analysis at \code{floor_time}.
#'   \item \code{maxExtension} defines a hard deadline: the analysis time
#'     is never pushed
#'     beyond \code{plannedCalendarTime[i] + maxExtension[i]} (or
#'     \code{T[i-1] + maxExtension[i]} when no calendar time is specified),
#'     even if other criteria such as \code{minTimeFromPreviousAnalysis}
#'     or \code{minN + minFollowUp} would require a later time. Each analysis
#'     using \code{maxExtension} must have a floor timing criterion such as
#'     \code{plannedCalendarTime}, \code{minTimeFromPreviousAnalysis},
#'     \code{minN}, \code{minNPerStratum}, or explicit final analysis
#'     \code{minfup}.
#'   \item Finally, \code{maxCalendarTime[i]} applies an absolute calendar time
#'     cap. If both cap types are supplied, the earlier cap applies. This
#'     mirrors the realized cut grammar in \pkg{simtrial}, where the argument
#'     named \code{max_extension_for_target_event} is applied as an absolute
#'     analysis date.
#' }
#'
#' \strong{Schedule diagnostics:}
#' When \code{diagnostics = TRUE}, \code{gsSurvPower()} attaches a
#' \code{schedule} list constructed directly from the solver state without
#' recomputing expected counts or root searches. \code{schedule$analyses}
#' summarizes each analysis (chosen time, binding reason(s) including ties,
#' target attainment, cap status, and expected enrollment and events).
#' \code{schedule$criteria} records each active timing rule (overall and
#' per-stratum) with its candidate time, attainment, binding flag, and target.
#'
#' \strong{Normalization and consistency:}
#' When \code{x} is provided, \code{x$n.fix} is used for the
#' \code{gsDesign::gsDesign()} call to ensure the internal drift parameter
#' \eqn{\theta} and bounds match the original design exactly.
#' The assumed HR's drift is obtained by scaling:
#' \eqn{\theta_{\mathrm{assumed}} = \theta_{\mathrm{design}} \times
#' |\log(\mathrm{hr}/\mathrm{hr}_0)| / |\log(\mathrm{hr}_1/\mathrm{hr}_0)|}.
#' Power is computed via \code{gsDesign::gsProbability()} with actual expected
#' events as \code{n.I}. At the design HR, this reproduces the design power
#' exactly.
#'
#' \strong{Stratified timing requirements:}
#' \code{targetEvents} accepts a scalar (recycled) or a vector of length
#' \code{k} for overall event targets. Use \code{targetEventsPerStratum} for a
#' \code{k}-by-\code{nstrata} matrix of per-stratum event requirements and
#' \code{minNPerStratum} for per-stratum enrollment requirements. Overall and
#' per-stratum requirements may be combined and all active requirements must
#' be met unless a cap intervenes. \code{NA} omits a requirement. A matrix
#' passed through \code{targetEvents} is a deprecated alias for
#' \code{targetEventsPerStratum}; unlike the earlier row sum interpretation,
#' its entries are enforced by stratum.
#'
#' \strong{Bound recalculation when parameters change:}
#' When \code{x} is provided, the handling of bounds depends on which
#' parameters change relative to the original design:
#' \itemize{
#'   \item \strong{No bound parameters changed} (same \code{alpha}, \code{sfu},
#'     \code{sfupar}) and timing matches: both bounds are reused from \code{x}
#'     exactly.
#'   \item \strong{Upper bound parameters changed} (\code{alpha}, \code{sfu},
#'     or \code{sfupar}) but timing matches: new efficacy bounds are computed
#'     using the non-binding efficacy convention at the new alpha while
#'     preserving the original \code{testUpper} schedule and futility bounds
#'     from \code{x}. Any futility bound that exceeds the new efficacy bound
#'     is clipped. This follows the same convention as
#'     \code{gsBoundSummary()}. Lower bound spending settings from \code{x}
#'     are intentionally kept in this branch, which avoids complications with
#'     \code{astar} validation for binding types.
#'     For non-binding test types 1, 4, 6, and 8, this calculation can be used
#'     to evaluate alpha propagated by a graphical multiple testing procedure.
#'     For binding test types 2, 3, 5, and 7, it is a planning sensitivity
#'     calculation only; it is not a Maurer--Bretz sequential p-value or
#'     graphical alpha recycling procedure.
#'   \item \strong{Timing changed} (different target events or calendar
#'     times): both bounds are recomputed from scratch using the full
#'     \code{test.type} and all spending parameters.
#' }
#'
#' @param x Optional \code{gsSurv} or \code{gsSurvCalendar} object providing
#'   defaults for all parameters. When provided, any user-specified parameter
#'   overrides the corresponding value from \code{x}.
#' @param k Number of analyses planned, including interim and final.
#' @param test.type \code{1} = one-sided, \code{2} = two-sided symmetric,
#'   \code{3} = two-sided, asymmetric, beta-spending with binding lower bound,
#'   \code{4} = two-sided, asymmetric, beta-spending with non-binding lower bound,
#'   \code{5} = two-sided, asymmetric, lower bound spending under the null
#'   hypothesis with binding lower bound,
#'   \code{6} = two-sided, asymmetric, lower bound spending under the null
#'   hypothesis with non-binding lower bound,
#'   \code{7} = two-sided, asymmetric, with binding futility and binding harm
#'   bounds,
#'   \code{8} = two-sided, asymmetric, with non-binding futility and
#'   non-binding harm bounds.
#' @param alpha Type I error rate. Default is 0.025 since 1-sided testing
#'   is default. Internally divided by \code{sided} before passing to
#'   \code{gsDesign()}, matching the convention used by \code{gsSurv()} and
#'   \code{gsSurvCalendar()}.
#' @param sided 1 for 1-sided, 2 for 2-sided testing. Used to convert
#'   \code{alpha} to one-sided via \code{alpha / sided} for internal
#'   calculations, matching the convention of \code{gsSurv()} and
#'   \code{nSurv()}. When \code{x} is provided and \code{sided} is omitted,
#'   \code{gsSurvPower()} reuses the stored sided value from the design call
#'   when available.
#' @param astar Total lower bound spending for types 5 or 6, or harm spending
#'   for types 7 or 8. Without a reference design, the default is \code{0.1}.
#'   The input 0 is deprecated: it selects \code{1 - alpha / sided} for types
#'   5 or 6 and \code{0.1} for types 7 or 8 with a warning, and is planned to
#'   become an error in a future release. Harm calibration ignores
#'   futility stopping; reported stopping probabilities include it. With a
#'   reference design, its stored value is used unless overridden.
#' @param sfu Upper bound spending function (default \code{sfHSD}).
#' @param sfupar Parameter for \code{sfu} (default -4).
#' @param sfl Lower bound spending function (default \code{sfHSD}).
#' @param sflpar Parameter for \code{sfl} (default -2).
#' @param sfharm Spending function for the harm bound, used with
#'   \code{test.type = 7} or \code{test.type = 8}. Default \code{sfLDPocock}
#'   without a reference design; otherwise uses its stored harm spending function.
#' @param sfharmparam Real value, default \eqn{-2}. Parameter for the harm
#'   bound spending function \code{sfharm}; ignored by \code{sfLDPocock}.
#' @param testUpper Indicator of which analyses include an efficacy test.
#'   \code{TRUE} (default) for all analyses. A logical vector of length
#'   \code{k} may be specified. Missing values are not allowed; use
#'   \code{FALSE} to omit the test at an analysis.
#' @param testLower Indicator of which analyses include a futility test.
#'   \code{TRUE} (default) for all analyses. A logical vector of length
#'   \code{k} may be specified. Missing values are not allowed; use
#'   \code{FALSE} to omit the test at an analysis.
#' @param testHarm Indicator of which analyses include a harm bound.
#'   \code{TRUE} (default) for all analyses. A logical vector of length
#'   \code{k} may be specified. Missing values are not allowed; use
#'   \code{FALSE} to omit the test at an analysis. Only used for
#'   \code{test.type} 7 or 8.
#' @param r Integer grid parameter for numerical integration (default 18).
#' @param usTime Upper spending time override; vector of length \code{k}
#'   without missing values, or \code{NULL} (default) to use information
#'   fractions. Ignored when
#'   \code{spending = "calendar"}, because realized analysis times determine
#'   the spending fractions.
#' @param lsTime Lower spending time override; vector of length \code{k}
#'   without missing values, or \code{NULL} (default) to use information
#'   fractions. Ignored when \code{spending = "calendar"}.
#' @param lambdaC Scalar, vector, or matrix of control event hazard rates.
#'   Rows = time periods, columns = strata.
#' @param hr Assumed hazard ratio (experimental/control) for power computation.
#'   This is the "what-if" treatment effect.
#' @param hr0 Null hazard ratio. Set \code{hr0 > 1} for non-inferiority.
#' @param hr1 Design alternative hazard ratio used to calibrate futility bounds
#'   (\code{test.type} 3, 4, 7, 8 only; not used for 5, 6 or harm bounds).
#'   Defaults to \code{x$hr} when \code{x} is provided, otherwise \code{hr}.
#' @param eta Scalar, vector, or matrix of control dropout hazard rates.
#' @param etaE Experimental dropout hazard rates; if \code{NULL}, set to
#'   \code{eta}.
#' @param gamma Scalar, vector, or matrix of enrollment rates by period (rows)
#'   and strata (columns).
#' @param R Scalar or vector of enrollment period durations.
#' @param targetN Target total sample size. When specified, \code{R} is
#'   uniformly rescaled so that \code{sum(gamma * R) == targetN}, preserving
#'   the relative duration of each enrollment period. This changes enrollment
#'   duration rather than the enrollment rates. Cannot be used together with
#'   an explicit non-\code{NULL} \code{R}; to keep a fixed enrollment duration,
#'   specify \code{R} and scale \code{gamma} directly.
#' @param S Scalar or vector of piecewise failure period durations; \code{NULL}
#'   for exponential failure.
#' @param ratio Randomization ratio (experimental/control). Default 1.
#' @param minfup Minimum follow-up time. When explicitly supplied,
#'   event-driven analyses cannot place the final analysis before the end of
#'   enrollment plus \code{minfup}.
#' @param method Sample size variance formulation. One of
#'   \code{"LachinFoulkes"} (default), \code{"Schoenfeld"},
#'   \code{"Freedman"}, or \code{"BernsteinLagakos"}. Affects \code{n.fix}
#'   computation when \code{x} is not provided.
#' @param spending One of \code{"information"} (default), \code{"calendar"},
#'   or \code{"min_planned_actual"}. Information spending tracks expected
#'   event fractions within the scenario. Calendar spending uses
#'   \code{T / max(T)}. With a reference design \code{x},
#'   \code{"min_planned_actual"} uses
#'   \code{pmin(x$n.I, actual events) / x$n.I[k]}, matching the planned-versus-
#'   actual spending convention in \pkg{simtrial}. The latter two modes derive
#'   \code{usTime} and \code{lsTime} and ignore user-supplied overrides.
#' @param plannedCalendarTime Calendar times for analyses (time 0 = start of
#'   randomization). Scalar (recycled) or vector of length \code{k}. Use
#'   \code{NA} for analyses not determined by calendar time.
#' @param targetEvents Overall target number of events at each analysis.
#'   Scalar (recycled) or vector of length \code{k}. Use \code{NA} for
#'   analyses without an overall event requirement. A matrix is accepted as a
#'   deprecated alias for \code{targetEventsPerStratum}.
#' @param targetEventsPerStratum Per-stratum event requirements. Numeric matrix
#'   with \code{k} rows and one column per stratum; \code{NA} omits a stratum
#'   requirement at an analysis. The analysis waits until every active stratum
#'   requirement and any overall \code{targetEvents} requirement are met.
#' @param maxExtension Maximum time extension beyond the floor time to wait
#'   for \code{targetEvents}. Scalar or vector of length \code{k}. Requires a
#'   floor timing criterion for the affected analysis, most commonly
#'   \code{plannedCalendarTime}. Use \code{NA} for analyses without a relative
#'   extension cap.
#' @param maxCalendarTime Absolute calendar time cap for each analysis. Scalar
#'   or vector of length \code{k}. When supplied with \code{maxExtension}, the
#'   earlier cap applies. This corresponds to
#'   \code{max_extension_for_target_event} in \pkg{simtrial}. Use \code{NA}
#'   for analyses without an absolute calendar time cap.
#' @param minTimeFromPreviousAnalysis Minimum elapsed time since the previous
#'   analysis. Scalar or vector of length \code{k}. Ignored for the first
#'   analysis. Use \code{NA} for later analyses without a spacing requirement.
#' @param minN Minimum total sample size enrolled before analysis can proceed.
#'   Scalar or vector of length \code{k}. Can be used with
#'   \code{minFollowUp} as the primary timing criterion; the resulting
#'   analysis times and expected event totals must be strictly increasing. Use
#'   \code{NA} for analyses without an overall enrollment requirement.
#'   If total or stratum enrollment cannot reach its minimum by the end
#'   of accrual, the calculation stops. With a hard calendar deadline
#'   (\code{maxCalendarTime} or \code{maxExtension} relative to a planned
#'   or previous analysis time), it warns and uses the deadline instead.
#' @param minNPerStratum Per-stratum minimum enrollment requirements. Numeric
#'   matrix with \code{k} rows and one column per stratum; \code{NA} omits a
#'   stratum requirement at an analysis. See \code{minN} for the behavior
#'   when a requirement is unreachable.
#' @param minFollowUp Minimum follow-up time after all active \code{minN} and
#'   \code{minNPerStratum} requirements are reached. Scalar or vector of
#'   length \code{k}. Must be >= 0. Use \code{NA} for no additional follow-up
#'   at an analysis. Each non-missing value requires an active \code{minN} or
#'   \code{minNPerStratum} requirement at the same analysis.
#' @param informationRates Numeric vector of length \code{k} specifying
#'   planned information fraction caps, with no missing values. At each
#'   analysis, the effective upper and lower spending time is
#'   \code{pmin(informationRates, actual_timing)}, where
#'   \code{actual_timing} is expected events divided by maximum expected
#'   events. This prevents spending ahead of either the planned information
#'   schedule or the information actually accumulated. When supplied,
#'   \code{informationRates} takes precedence over \code{spending},
#'   \code{usTime}, and \code{lsTime}; upper and lower spending use the same
#'   effective spending time vector. Default \code{NULL} uses actual
#'   information fractions (or calendar fractions when
#'   \code{spending = "calendar"}).
#' @param fullSpendingAtFinal Logical. When \code{TRUE}, the final element of
#'   the effective upper and lower spending time vectors is forced to 1 after
#'   applying
#'   \code{informationRates}, calendar or planned-versus-actual spending, or
#'   user-supplied \code{usTime}/\code{lsTime}. This ensures full upper and lower
#'   bound spending whenever a selected spending time vector would otherwise
#'   end below 1.
#'   Default \code{FALSE}.
#' @param tol A single positive, finite numeric tolerance passed to
#'   \code{\link[stats]{uniroot}} when solving for analysis times.
#' @param diagnostics Logical. When \code{TRUE}, attaches a \code{schedule}
#'   list with \code{analyses} and \code{criteria} data frames summarizing
#'   timing decisions from the solver state. Default \code{FALSE} omits
#'   schedule diagnostics and avoids building those tables.
#'
#' @return An object of class
#'   \code{c("gsSurvPower", "gsSurv", "gsDesign")} containing:
#' \item{k}{Number of analyses.}
#' \item{n.I}{Total expected events at each analysis.}
#' \item{timing}{Information fractions at each analysis.}
#' \item{T}{Calendar times of analyses.}
#' \item{eDC, eDE}{Expected events by stratum (control, experimental).}
#' \item{eNC, eNE}{Expected sample sizes by stratum (control, experimental).}
#' \item{N}{Cumulative total expected enrollment at each analysis.}
#' \item{upper, lower}{Bounds and crossing probabilities.}
#' \item{harm}{Harm bound information when \code{test.type} is 7 or 8.}
#' \item{en, theta}{Expected sample size summary and drift values returned by
#'   \code{gsDesign::gsProbability()}.}
#' \item{hr, hr0, hr1}{Assumed, null, and design hazard ratios.}
#' \item{power}{Overall power (sum of upper bound crossing probabilities
#'   under the assumed HR).}
#' \item{beta}{Type II error (\code{1 - power}).}
#' \item{variable}{Always \code{"Power"}.}
#' \item{test.type, alpha, sided, method, spending, call}{Design settings and
#'   the original call used for the power calculation.}
#' \item{inputs}{Evaluated arguments supplied to \code{gsSurvPower()}. The
#'   calculation can be reproduced under the same package version with
#'   \code{do.call(gsSurvPower, inputs)}. When \code{x} is supplied, the
#'   evaluated reference design is retained so that inherited design settings
#'   and planned-versus-actual spending can be reproduced.}
#' \item{informationRates, fullSpendingAtFinal}{Planned information fraction
#'   caps and final effective spending time setting used for bound spending.}
#' \item{testUpper, testLower, testHarm}{Logical indicators of which analyses
#'   include each bound type, when relevant.}
#' \item{lambdaC, etaC, etaE, gamma, R, S, ratio, minfup}{Rate and timing inputs
#'   used in the calculation.}
#' \item{schedule}{Included when \code{diagnostics = TRUE}. A list with two
#'   data frames derived directly from the solver state:
#'   \itemize{
#'     \item \code{analyses}: One row per analysis (\code{1:k}) with columns
#'       \code{analysis}, \code{time}, \code{binding_reason}
#'       (semicolon-separated labels when criteria tie),
#'       \code{all_targets_attained}, \code{capped}, \code{expected_n}, and
#'       \code{expected_events}.
#'     \item \code{criteria}: One row per active timing criterion per analysis
#'       with columns \code{analysis}, \code{criterion}, \code{stratum}
#'       (\code{NA} for overall criteria), \code{label}, \code{candidate_time},
#'       \code{target}, \code{attained}, and \code{binding}.
#'   }}
#'
#' @examples
#' # Create a design, then evaluate power at the design HR
#' design <- gsSurv(
#'   k = 3, test.type = 4, alpha = 0.025, sided = 1, beta = 0.1,
#'   lambdaC = log(2) / 12, hr = 0.7, eta = 0.01,
#'   gamma = 10, R = 16, minfup = 12, T = 28
#' )
#' pwr <- gsSurvPower(x = design, plannedCalendarTime = design$T)
#' pwr$power  # should be 0.9
#'
#' # Request timing details only when needed
#' review <- gsSurvPower(x = design, targetEvents = design$n.I, diagnostics = TRUE)
#' review$schedule$analyses[, c("time", "binding_reason")]
#' subset(review$schedule$criteria, analysis == 1 & binding)
#'
#' # Power under a worse HR
#' gsSurvPower(x = design, hr = 0.8, plannedCalendarTime = design$T)$power
#'
#' # Event-driven timing (matches gsDesign power plot)
#' design_events <- design$n.I
#' gsSurvPower(x = design, hr = 0.8, targetEvents = design_events)$power
#'
#' # Without a reference design
#' gsSurvPower(
#'   k = 2, test.type = 4, alpha = 0.025, sided = 1,
#'   lambdaC = log(2) / 6, hr = 0.65, eta = 0.01,
#'   gamma = 8, R = 18, ratio = 1,
#'   plannedCalendarTime = c(24, 36)
#' )$power
#'
#' # Use targetN without R to solve enrollment duration from relative rates
#' pwr_target_n <- gsSurvPower(
#'   k = 2, test.type = 1, alpha = 0.025, sided = 1,
#'   lambdaC = log(2) / 15, hr = 0.7, eta = 0.001,
#'   gamma = c(10, 20, 30, 40), targetN = 500,
#'   ratio = 1.5, plannedCalendarTime = c(24, 36),
#'   testLower = FALSE
#' )
#' sum(rowSums(pwr_target_n$gamma) * pwr_target_n$R)
#'
#' # Require event counts within each stratum
#' pwr_stratified <- gsSurvPower(
#'   k = 2, test.type = 1, alpha = 0.025, sided = 1,
#'   lambdaC = matrix(log(2) / c(6, 12), ncol = 2),
#'   hr = 0.7, eta = 0.01,
#'   gamma = matrix(c(5, 5), ncol = 2), R = 12, ratio = 1,
#'   targetEventsPerStratum = matrix(
#'     c(20, 10, 40, 20), nrow = 2, byrow = TRUE
#'   )
#' )
#' pwr_stratified$eDC + pwr_stratified$eDE
#'
#' @seealso \code{vignette("gsSurvPower", package = "gsDesign")} for
#'   worked examples including calendar spending, stratified event targets,
#'   and biomarker subgroup analyses.
#'
#'   \code{vignette("gsSurvBasicExamples", package = "gsDesign")} for deriving
#'   survival sample size designs and \code{vignette("SeqDesignSurvival",
#'   package = "gsDesign")} for reproducing SAS PROC SEQDESIGN survival output.
#'
#'   \code{\link{gsSurv}}, \code{\link{gsSurvCalendar}},
#'   \code{\link[gsDesign]{gsDesign}}, \code{\link[gsDesign]{gsProbability}}
#'
#' @aliases gsSurvPower-class
#' @export
gsSurvPower <- function(
    x = NULL,
    k = NULL,
    test.type = NULL, alpha = NULL, sided = NULL, astar = NULL,
    sfu = NULL, sfupar = NULL, sfl = NULL, sflpar = NULL,
    sfharm = NULL, sfharmparam = NULL,
    r = NULL, usTime = NULL, lsTime = NULL,
    testUpper = NULL, testLower = NULL, testHarm = NULL,
    lambdaC = NULL, hr = NULL, hr0 = NULL, hr1 = NULL,
    eta = NULL, etaE = NULL,
    gamma = NULL, R = NULL, targetN = NULL, S = NULL,
    ratio = NULL, minfup = NULL,
    method = NULL,
    spending = c("information", "calendar", "min_planned_actual"),
    plannedCalendarTime = NULL,
    targetEvents = NULL,
    maxExtension = NULL,
    minTimeFromPreviousAnalysis = NULL,
    minN = NULL,
    minFollowUp = NULL,
    informationRates = NULL,
    fullSpendingAtFinal = FALSE,
    tol = .Machine$double.eps^0.25,
    targetEventsPerStratum = NULL,
    maxCalendarTime = NULL,
    minNPerStratum = NULL,
    diagnostics = FALSE) {
  spending <- match.arg(spending)
  .followUpCheckVector(tol, "tol", scalar = TRUE)
  if (!is.logical(diagnostics) || length(diagnostics) != 1L ||
      is.na(diagnostics)) {
    stop("diagnostics must be TRUE or FALSE")
  }
  call_object <- match.call()
  call_args <- as.list(call_object)
  input_arguments <- mget(
    names(call_object)[-1],
    envir = environment(),
    inherits = FALSE
  )

  # Track whether user explicitly provided alpha; used below to decide
  # whether the gsSurv alpha/sided convention applies.
  alpha_provided_by_user <- !is.null(alpha)
  minfup_provided_by_user <- !is.null(minfup)
  if (!is.null(x)) {
    if (!inherits(x, "gsSurv")) stop("x must be a gsSurv object")

    if (is.null(test.type)) test.type <- x$test.type
    if (is.null(k)) k <- x$k
    if (is.null(sided)) {
      design_sided <- .gsSurvPower_extract_sided_from_design_call(x)
      sided <- if (!is.null(x$sided)) {
        x$sided
      } else if (!is.null(design_sided)) {
        design_sided
      } else {
        1L
      }
    }
    if (is.null(alpha)) alpha <- x$alpha
    if (is.null(astar)) astar <- x$astar
    if (is.null(sfu)) sfu <- x$upper$sf
    if (is.null(sfupar)) sfupar <- x$upper$param
    if (is.null(sfl)) sfl <- x$lower$sf
    if (is.null(sflpar)) sflpar <- x$lower$param
    if (is.null(sfharm)) {
      sfharm <- if (!is.null(x$harm) && is.function(x$harm$sf)) x$harm$sf else gsDesign::sfLDPocock
    }
    if (is.null(sfharmparam)) {
      sfharmparam <- if (!is.null(x$harm) && !is.null(x$harm$param)) x$harm$param else -2
    }
    if (is.null(testUpper)) testUpper <- if (!is.null(x$testUpper)) x$testUpper else TRUE
    if (is.null(testLower)) testLower <- if (!is.null(x$testLower)) x$testLower else TRUE
    if (is.null(testHarm)) testHarm <- if (!is.null(x$testHarm)) x$testHarm else TRUE
    if (is.null(r)) r <- x$r
    if (is.null(lambdaC)) lambdaC <- x$lambdaC
    if (is.null(hr)) hr <- x$hr
    if (is.null(hr0)) hr0 <- x$hr0
    if (is.null(hr1)) hr1 <- x$hr
    if (is.null(eta)) eta <- x$etaC
    if (is.null(etaE)) etaE <- x$etaE
    if (is.null(gamma)) gamma <- x$gamma
    if (is.null(R)) R <- x$R
    if (is.null(S)) S <- x$S
    if (is.null(ratio)) ratio <- x$ratio
    if (is.null(minfup)) minfup <- x$minfup
    if (is.null(method)) method <- if (!is.null(x$method)) x$method else "LachinFoulkes"
    beta_design <- x$beta
  } else {
    if (is.null(k)) stop("k must be specified when x is not provided")
    if (is.null(test.type)) test.type <- 4L
    if (is.null(sided)) sided <- 1L
    if (is.null(alpha)) alpha <- 0.025
    if (is.null(astar)) astar <- 0.1
    if (is.null(sfu)) sfu <- gsDesign::sfHSD
    if (is.null(sfupar)) sfupar <- -4
    if (is.null(sfl)) sfl <- gsDesign::sfHSD
    if (is.null(sflpar)) sflpar <- -2
    if (is.null(sfharm)) sfharm <- gsDesign::sfLDPocock
    if (is.null(sfharmparam)) sfharmparam <- -2
    if (is.null(testUpper)) testUpper <- TRUE
    if (is.null(testLower)) testLower <- TRUE
    if (is.null(testHarm)) testHarm <- TRUE
    if (is.null(r)) r <- 18
    if (is.null(lambdaC)) lambdaC <- log(2) / 6
    if (is.null(hr)) hr <- 0.6
    if (is.null(hr0)) hr0 <- 1
    if (is.null(hr1)) hr1 <- hr
    if (is.null(eta)) eta <- 0
    if (is.null(gamma)) gamma <- 1
    if (is.null(ratio)) ratio <- 1
    if (is.null(R)) R <- 12
    if (is.null(minfup)) minfup <- 18
    if (is.null(method)) method <- "LachinFoulkes"
    beta_design <- 0.1
  }

  # Apply gsSurv/gsSurvCalendar convention: user-facing alpha is divided
  # by sided to obtain the one-sided alpha used by gsDesign(). When
  # inheriting from x, x$alpha is already one-sided (stored by gsDesign),
  # so conversion is skipped.
  if (is.null(x) || alpha_provided_by_user) {
    alpha <- alpha / sided
  }
  # Resolve once so repeated gsDesign() calls do not repeat the warning.
  astar <- resolveAstarZero(astar, test.type, alpha)

  method <- match.arg(
    method,
    c("LachinFoulkes", "Schoenfeld", "Freedman", "BernsteinLagakos")
  )

  # targetN: rescale R so that sum(gamma * R) == targetN
  if (!is.null(targetN)) {
    if (length(targetN) != 1 || !is.numeric(targetN) ||
        !is.finite(targetN) || targetN <= 0) {
      stop("targetN must be a single positive finite numeric value")
    }
    if ("R" %in% names(call_args) && !is.null(call_args$R)) {
      stop("Cannot specify both R and targetN")
    }
    gamma_vec <- if (is.matrix(gamma)) rowSums(gamma) else as.numeric(gamma)
    if (is.null(x) && length(R) == 1 && length(gamma_vec) > 1) {
      R <- rep(R, length(gamma_vec))
    }
    if (length(R) != length(gamma_vec)) {
      stop("R must have length 1 or match the number of enrollment periods in gamma")
    }
    current_N <- sum(gamma_vec * R)
    if (!is.finite(current_N) || current_N <= 0) {
      stop("gamma and R must imply a positive total enrollment before targetN rescaling")
    }
    R <- R * targetN / current_N
  }

  normalized_rates <- .gsSurvPower_normalize_rate_inputs(
    control_hazard = lambdaC,
    control_dropout = eta,
    experimental_dropout = etaE,
    enrollment_rate = gamma,
    allocation_ratio = ratio
  )

  timing_inputs <- .gsSurvPower_resolve_timing_inputs(
    default_k = k,
    plannedCalendarTime = plannedCalendarTime,
    targetEvents = targetEvents,
    targetEventsPerStratum = targetEventsPerStratum,
    maxExtension = maxExtension,
    maxCalendarTime = maxCalendarTime,
    minTimeFromPreviousAnalysis = minTimeFromPreviousAnalysis,
    minFollowUp = minFollowUp,
    minN = minN,
    minNPerStratum = minNPerStratum,
    finalMinFollowUp = if (minfup_provided_by_user) minfup else NULL,
    nStrata = ncol(normalized_rates$lambdaC),
    x = x
  )
  k <- timing_inputs$k

  .gsSurvPower_validate_test_flag(testUpper, "testUpper", k)
  .gsSurvPower_validate_test_flag(testLower, "testLower", k)
  .gsSurvPower_validate_test_flag(testHarm, "testHarm", k)

  if (spending == "min_planned_actual" && is.null(informationRates)) {
    if (is.null(x)) {
      stop("spending = 'min_planned_actual' requires a reference design x")
    }
    if (length(x$n.I) != k || any(!is.finite(x$n.I)) || any(x$n.I <= 0)) {
      stop("x must provide k positive finite planned event totals in n.I")
    }
  }

  # Validate informationRates
  if (!is.null(informationRates)) {
    .gsSurvPower_validate_spending_time(
      informationRates, "informationRates", k
    )
  } else if (spending == "information") {
    .gsSurvPower_validate_spending_time(usTime, "usTime", k)
    .gsSurvPower_validate_spending_time(lsTime, "lsTime", k)
  }

  expected_counts_at_time <- .gsSurvPower_build_expected_counts_at_time(
    control_hazard = normalized_rates$lambdaC,
    control_dropout = normalized_rates$etaC,
    experimental_dropout = normalized_rates$etaE,
    enrollment_rate = normalized_rates$gamma,
    control_fraction = normalized_rates$Qc,
    experimental_fraction = normalized_rates$Qe,
    hr = hr,
    R = R,
    S = S
  )
  analysis_schedule <- .gsSurvPower_solve_analysis_schedule(
    timing_inputs = timing_inputs,
    gamma = normalized_rates$gamma,
    expected_counts_at_time = expected_counts_at_time,
    R = R,
    tol = tol,
    diagnostics = diagnostics
  )

  settings <- list(
    x = x,
    k = k,
    test.type = test.type,
    alpha = alpha,
    sided = sided,
    astar = astar,
    sfu = sfu,
    sfupar = sfupar,
    sfl = sfl,
    sflpar = sflpar,
    sfharm = sfharm,
    sfharmparam = sfharmparam,
    r = r,
    usTime = usTime,
    lsTime = lsTime,
    testUpper = testUpper,
    testLower = testLower,
    testHarm = testHarm,
    hr = hr,
    hr0 = hr0,
    hr1 = hr1,
    ratio = ratio,
    minfup = minfup,
    method = method,
    spending = spending,
    informationRates = informationRates,
    fullSpendingAtFinal = fullSpendingAtFinal,
    tol = tol,
    beta_design = beta_design,
    R = R,
    S = S
  )
  rate_inputs <- list(lambdaC = lambdaC, eta = eta, etaE = etaE, gamma = gamma)

  fixed_design_events <- .gsSurvPower_resolve_fixed_design_events(
    analysis_time = analysis_schedule$analysis_time,
    rate_inputs = rate_inputs,
    settings = settings
  )
  spending_times <- .gsSurvPower_resolve_spending_times(
    analysis_time = analysis_schedule$analysis_time,
    actual_timing = analysis_schedule$timing,
    actual_events = analysis_schedule$total_events,
    settings = settings
  )

  if (k == 1) {
    fixed_power_fit <- nSurv(
      lambdaC = rate_inputs$lambdaC,
      hr = settings$hr,
      hr0 = settings$hr0,
      eta = rate_inputs$eta,
      etaE = rate_inputs$etaE,
      gamma = rate_inputs$gamma,
      R = settings$R,
      S = settings$S,
      T = analysis_schedule$analysis_time[1],
      minfup = max(0, analysis_schedule$analysis_time[1] - sum(settings$R)),
      ratio = settings$ratio,
      alpha = settings$alpha,
      beta = NULL,
      sided = 1,
      tol = settings$tol,
      method = settings$method
    )
    settings$minfup <- fixed_power_fit$minfup
    bound_result <- .gsSurvPower_build_fixed_design_result(
      total_events = analysis_schedule$total_events,
      n_fix = fixed_design_events,
      settings = settings,
      power = fixed_power_fit$power
    )
  } else {
    bound_result <- .gsSurvPower_compute_group_sequential_result(
      n_fix = fixed_design_events,
      current_timing = analysis_schedule$timing,
      total_events = analysis_schedule$total_events,
      spending_times = spending_times,
      settings = settings
    )
  }

  .gsSurvPower_assemble_power_output(
    design_result = bound_result$design_object,
    analysis_schedule = analysis_schedule,
    bound_result = bound_result,
    normalized_rates = normalized_rates,
    settings = settings,
    call_object = call_object,
    input_arguments = input_arguments
  )
}

.gsSurvPower_extract_sided_from_design_call <- function(design_object) {
  if (is.null(design_object$call) || is.null(design_object$call$sided)) {
    return(NULL)
  }

  sided_value <- suppressWarnings(as.integer(design_object$call$sided))
  if (length(sided_value) == 1 && !is.na(sided_value)) sided_value else NULL
}

.gsSurvPower_recycle_to_k <- function(value, name, analysis_count) {
  if (is.null(value)) return(rep(NA_real_, analysis_count))
  if (length(value) == 1) return(rep(value, analysis_count))
  if (length(value) == analysis_count) return(value)
  stop(paste(name, "must have length 1 or", analysis_count))
}

.gsSurvPower_validate_timing_vector <- function(value, name) {
  active <- !is.na(value)
  if ((any(active) && !is.numeric(value)) ||
      any(!is.finite(value[active])) || any(value[active] < 0)) {
    stop(name, " values must be non-negative finite numbers or NA")
  }
  as.numeric(value)
}

.gsSurvPower_validate_test_flag <- function(value, name, analysis_count) {
  if (!is.logical(value) || !(length(value) %in% c(1, analysis_count)) ||
      anyNA(value)) {
    stop(
      name, " must be TRUE or FALSE, or a logical vector of length ",
      analysis_count, " without NA"
    )
  }
  invisible(value)
}

.gsSurvPower_validate_spending_time <- function(value, name, analysis_count) {
  if (is.null(value)) return(invisible(value))
  if (!is.numeric(value) || length(value) != analysis_count || anyNA(value) ||
      any(!is.finite(value)) || any(value <= 0 | value > 1)) {
    stop(
      name, " must be a numeric vector of length ", analysis_count,
      " with values in (0, 1] and without NA"
    )
  }
  invisible(value)
}

.gsSurvPower_normalize_stratum_timing_matrix <- function(
    value,
    name,
    analysis_count,
    n_strata) {
  if (is.null(value)) {
    return(matrix(NA_real_, nrow = analysis_count, ncol = n_strata))
  }
  all_missing_logical <- is.logical(value) && all(is.na(value))
  if (!is.matrix(value) || (!is.numeric(value) && !all_missing_logical)) {
    stop(name, " must be a numeric matrix")
  }
  if (all_missing_logical) storage.mode(value) <- "double"
  if (nrow(value) != analysis_count || ncol(value) != n_strata) {
    stop(
      name, " must have k rows (", analysis_count,
      ") and one column per stratum (", n_strata, ")"
    )
  }
  active <- !is.na(value)
  if (any(!is.finite(value[active])) || any(value[active] < 0)) {
    stop(name, " values must be non-negative finite numbers or NA")
  }
  value
}

.gsSurvPower_normalize_rate_inputs <- function(
    control_hazard,
    control_dropout,
    experimental_dropout,
    enrollment_rate,
    allocation_ratio) {
  if (is.null(experimental_dropout)) experimental_dropout <- control_dropout
  if (!is.matrix(control_hazard)) {
    control_hazard <- matrix(
      if (is.vector(control_hazard)) control_hazard else as.vector(control_hazard)
    )
  }
  n_strata <- ncol(control_hazard)
  n_hazard_periods <- nrow(control_hazard)

  control_dropout <- if (is.matrix(control_dropout)) {
    control_dropout
  } else {
    matrix(control_dropout, nrow = n_hazard_periods, ncol = n_strata)
  }
  experimental_dropout <- if (is.matrix(experimental_dropout)) {
    experimental_dropout
  } else {
    matrix(experimental_dropout, nrow = n_hazard_periods, ncol = n_strata)
  }
  if (!is.matrix(enrollment_rate)) enrollment_rate <- matrix(enrollment_rate)

  experimental_fraction <- allocation_ratio / (1 + allocation_ratio)
  control_fraction <- 1 - experimental_fraction

  list(
    lambdaC = control_hazard,
    etaC = control_dropout,
    etaE = experimental_dropout,
    gamma = enrollment_rate,
    Qc = control_fraction,
    Qe = experimental_fraction
  )
}

.gsSurvPower_resolve_timing_inputs <- function(
    default_k,
    plannedCalendarTime,
    targetEvents,
    targetEventsPerStratum,
    maxExtension,
    maxCalendarTime,
    minTimeFromPreviousAnalysis,
    minFollowUp,
    minN,
    minNPerStratum,
    finalMinFollowUp,
    nStrata,
    x) {
  planned_time_input <- plannedCalendarTime
  target_event_input <- targetEvents

  if (is.matrix(target_event_input)) {
    if (!is.null(targetEventsPerStratum)) {
      stop(
        "Supply per-stratum event requirements through only one of ",
        "targetEvents or targetEventsPerStratum"
      )
    }
    if (nStrata > 1) {
      warning(
        "A matrix targetEvents is deprecated; use targetEventsPerStratum. ",
        "Matrix values are now enforced as per-stratum requirements."
      )
    }
    targetEventsPerStratum <- target_event_input
    target_event_input <- NULL
  }

  if (is.null(planned_time_input) && is.null(target_event_input) &&
      is.null(targetEventsPerStratum) && is.null(minN) &&
      is.null(minNPerStratum)) {
    if (!is.null(x)) {
      planned_time_input <- x$T
    } else {
      stop(
        "At least one timing criterion must be specified: ",
        "plannedCalendarTime, targetEvents, targetEventsPerStratum, ",
        "minN, or minNPerStratum"
      )
    }
  }

  analysis_count <- default_k
  if (is.null(analysis_count)) {
    if (!is.null(planned_time_input)) {
      analysis_count <- length(planned_time_input)
    } else if (!is.null(target_event_input)) {
      analysis_count <- length(target_event_input)
    } else if (!is.null(targetEventsPerStratum)) {
      analysis_count <- nrow(targetEventsPerStratum)
    } else if (!is.null(minN)) {
      analysis_count <- length(minN)
    } else if (!is.null(minNPerStratum)) {
      analysis_count <- nrow(minNPerStratum)
    }
  }
  if (is.null(analysis_count) || analysis_count < 1) {
    stop("Could not determine number of analyses (k)")
  }

  planned_time <- .gsSurvPower_validate_timing_vector(
    .gsSurvPower_recycle_to_k(
      planned_time_input, "plannedCalendarTime", analysis_count
    ),
    "plannedCalendarTime"
  )
  max_extension <- .gsSurvPower_validate_timing_vector(
    .gsSurvPower_recycle_to_k(
      maxExtension, "maxExtension", analysis_count
    ),
    "maxExtension"
  )
  max_calendar_time <- .gsSurvPower_validate_timing_vector(
    .gsSurvPower_recycle_to_k(
      maxCalendarTime, "maxCalendarTime", analysis_count
    ),
    "maxCalendarTime"
  )
  min_time_from_previous <- .gsSurvPower_validate_timing_vector(
    .gsSurvPower_recycle_to_k(
      minTimeFromPreviousAnalysis,
      "minTimeFromPreviousAnalysis",
      analysis_count
    ),
    "minTimeFromPreviousAnalysis"
  )
  min_follow_up <- .gsSurvPower_validate_timing_vector(
    .gsSurvPower_recycle_to_k(
      minFollowUp, "minFollowUp", analysis_count
    ),
    "minFollowUp"
  )
  min_enrolled <- .gsSurvPower_validate_timing_vector(
    .gsSurvPower_recycle_to_k(minN, "minN", analysis_count),
    "minN"
  )
  target_events_per_stratum <- .gsSurvPower_normalize_stratum_timing_matrix(
    targetEventsPerStratum,
    "targetEventsPerStratum",
    analysis_count,
    nStrata
  )
  min_enrolled_per_stratum <- .gsSurvPower_normalize_stratum_timing_matrix(
    minNPerStratum,
    "minNPerStratum",
    analysis_count,
    nStrata
  )
  final_min_follow_up <- if (is.null(finalMinFollowUp)) {
    NA_real_
  } else {
    if (length(finalMinFollowUp) != 1 || !is.numeric(finalMinFollowUp) ||
        !is.finite(finalMinFollowUp) || finalMinFollowUp < 0) {
      stop("minfup must be a single non-negative finite numeric value")
    }
    finalMinFollowUp
  }

  if (is.null(target_event_input)) {
    total_event_targets <- rep(NA_real_, analysis_count)
  } else {
    total_event_targets <- .gsSurvPower_validate_timing_vector(
      .gsSurvPower_recycle_to_k(
        target_event_input, "targetEvents", analysis_count
      ),
      "targetEvents"
    )
  }

  for (analysis_index in seq_len(analysis_count)) {
    has_enrollment_criterion <- !is.na(min_enrolled[analysis_index]) ||
      any(!is.na(min_enrolled_per_stratum[analysis_index, ]))
    if (!is.na(min_follow_up[analysis_index]) &&
        !has_enrollment_criterion) {
      stop(
        "minFollowUp at analysis ", analysis_index,
        " requires minN or minNPerStratum at the same analysis"
      )
    }

    has_floor_criterion <- !is.na(planned_time[analysis_index]) ||
      (analysis_index > 1 && !is.na(min_time_from_previous[analysis_index])) ||
      has_enrollment_criterion ||
      (analysis_index == analysis_count && !is.na(final_min_follow_up))
    if (!is.na(max_extension[analysis_index]) && !has_floor_criterion) {
      stop(
        "maxExtension requires a floor timing criterion such as ",
        "plannedCalendarTime, minTimeFromPreviousAnalysis, minN, ",
        "minNPerStratum, or minfup"
      )
    }

    has_event_criterion <- !is.na(total_event_targets[analysis_index]) ||
      any(!is.na(target_events_per_stratum[analysis_index, ]))
    if (!has_floor_criterion && !has_event_criterion) {
      stop(
        "Analysis ", analysis_index,
        " has no active timing criterion; supply plannedCalendarTime, ",
        "targetEvents, targetEventsPerStratum, minTimeFromPreviousAnalysis, ",
        "minN, minNPerStratum, or final analysis minfup"
      )
    }
  }

  list(
    k = analysis_count,
    planned_time = planned_time,
    max_extension = max_extension,
    max_calendar_time = max_calendar_time,
    min_time_from_previous = min_time_from_previous,
    min_follow_up = min_follow_up,
    min_enrolled = min_enrolled,
    min_enrolled_per_stratum = min_enrolled_per_stratum,
    final_min_follow_up = final_min_follow_up,
    total_event_targets = total_event_targets,
    target_events_per_stratum = target_events_per_stratum
  )
}

.gsSurvPower_build_expected_counts_at_time <- function(
    control_hazard,
    control_dropout,
    experimental_dropout,
    enrollment_rate,
    control_fraction,
    experimental_fraction,
    hr,
    R,
    S) {
  function(current_time) {
    control_counts <- eEventsDN(
      lambda = control_hazard,
      eta = control_dropout,
      gamma = enrollment_rate * control_fraction,
      R = R,
      S = S,
      T = current_time,
      minfup = 0
    )
    experimental_counts <- eEventsDN(
      lambda = control_hazard * hr,
      eta = experimental_dropout,
      gamma = enrollment_rate * experimental_fraction,
      R = R,
      S = S,
      T = current_time,
      minfup = 0
    )

    list(
      eDC = control_counts$d,
      eDE = experimental_counts$d,
      eNC = control_counts$n,
      eNE = experimental_counts$n,
      total_d = sum(control_counts$d + experimental_counts$d),
      total_n = sum(control_counts$n + experimental_counts$n)
    )
  }
}

.gsSurvPower_find_time_for_enrollment <- function(
    target,
    gamma,
    R,
    analysis_index,
    has_deadline,
    stratum_index = NULL) {
  if (length(R) != nrow(gamma)) {
    stop("R must match the number of enrollment periods in gamma")
  }
  if (target == 0) return(0)
  rate <- if (is.null(stratum_index)) rowSums(gamma) else gamma[, stratum_index]
  enrolled <- cumsum(rate * R)
  capacity <- enrolled[length(enrolled)]
  # Count tolerance is independent of the time tolerance. Never forgive
  # a missing participant, even in a very large study.
  count_tol <- min(1e-4, sqrt(.Machine$double.eps) * target)
  if (target - capacity > count_tol) {
    label <- if (is.null(stratum_index)) {
      "minN"
    } else {
      paste0("minNPerStratum in stratum ", stratum_index)
    }
    msg <- paste0(
      label, " at analysis ", analysis_index, " requires ", target,
      " participants but attainable enrollment is ", capacity
    )
    if (!has_deadline) stop(msg, call. = FALSE)
    warning(msg, ". Using the calendar deadline.", call. = FALSE)
    return(Inf)
  }
  # Enrollment is linear within each accrual period. Use count tolerance
  # only at the end of accrual or before a pause. A small positive rate
  # still contributes time, even if it adds very few participants.
  plateau <- c(rate[-1L] == 0, TRUE)
  period <- which(enrolled >= target | (plateau & target - enrolled <= count_tol))[1]
  previous <- seq_len(period - 1L)
  remaining <- target - sum(rate[previous] * R[previous])
  sum(R[previous]) + min(R[period], remaining / rate[period])
}

.gsSurvPower_solve_analysis_schedule <- function(
    timing_inputs,
    gamma,
    expected_counts_at_time,
    R,
    tol,
    diagnostics = FALSE) {
  planned_time <- timing_inputs$planned_time
  max_extension <- timing_inputs$max_extension
  max_calendar_time <- timing_inputs$max_calendar_time
  min_time_from_previous <- timing_inputs$min_time_from_previous
  min_follow_up <- timing_inputs$min_follow_up
  min_enrolled <- timing_inputs$min_enrolled
  min_enrolled_per_stratum <- timing_inputs$min_enrolled_per_stratum
  final_min_follow_up <- timing_inputs$final_min_follow_up
  total_event_targets <- timing_inputs$total_event_targets
  target_events_per_stratum <- timing_inputs$target_events_per_stratum
  analysis_count <- timing_inputs$k

  planned_time_max <- if (any(!is.na(planned_time))) {
    max(planned_time[!is.na(planned_time)])
  } else {
    0
  }
  search_upper_bound <- max(sum(R) * 5, planned_time_max * 2, 200)

  find_time_for_events <- function(target, stratum_index = NULL) {
    objective <- function(current_time) {
      counts <- expected_counts_at_time(current_time)
      events <- if (is.null(stratum_index)) {
        counts$total_d
      } else {
        counts$eDC[stratum_index] + counts$eDE[stratum_index]
      }
      events - target
    }
    if (objective(search_upper_bound) < 0) {
      target_label <- if (is.null(stratum_index)) {
        " events"
      } else {
        paste0(" events in stratum ", stratum_index)
      }
      warning("Target ", round(target), target_label, " may not be achievable")
      return(list(time = search_upper_bound, achievable = FALSE))
    }
    if (objective(0.001) >= 0) {
      return(list(time = 0.001, achievable = TRUE))
    }
    list(
      time = uniroot(
        objective, c(0.001, search_upper_bound), tol = tol
      )$root,
      achievable = TRUE
    )
  }

  analysis_time <- numeric(analysis_count)
  target_determines_analysis <- rep(FALSE, analysis_count)
  if (diagnostics) {
    uncapped_time <- rep(NA_real_, analysis_count)
    cap_time <- rep(NA_real_, analysis_count)
    crit <- list()
  }
  add_criterion <- function(
      criterion, label, target, candidate_time,
      stratum = NA_integer_, achievable = NA) {
    if (!diagnostics) return(invisible(NULL))
    crit[[length(crit) + 1L]] <<- list(
      analysis = as.integer(analysis_index),
      criterion = criterion,
      stratum = as.integer(stratum),
      label = label,
      candidate_time = as.numeric(candidate_time),
      target = as.numeric(target),
      achievable = achievable
    )
  }

  for (analysis_index in seq_len(analysis_count)) {
    floor_times <- numeric(0)
    if (!is.na(planned_time[analysis_index])) {
      floor_times <- c(floor_times, planned_time[analysis_index])
      add_criterion(
        "plannedCalendarTime", "plannedCalendarTime",
        planned_time[analysis_index], planned_time[analysis_index]
      )
    }
    if (analysis_index > 1 && !is.na(min_time_from_previous[analysis_index])) {
      spacing_time <- analysis_time[analysis_index - 1] +
        min_time_from_previous[analysis_index]
      floor_times <- c(floor_times, spacing_time)
      add_criterion(
        "minTimeFromPreviousAnalysis", "minTimeFromPreviousAnalysis",
        min_time_from_previous[analysis_index], spacing_time
      )
    }
    follow_up_time <- if (!is.na(min_follow_up[analysis_index])) {
      min_follow_up[analysis_index]
    } else {
      0
    }
    ext_base <- if (!is.na(planned_time[analysis_index])) {
      planned_time[analysis_index]
    } else if (analysis_index > 1) {
      analysis_time[analysis_index - 1]
    } else {
      NA_real_
    }
    has_deadline <- !is.na(max_calendar_time[analysis_index]) ||
      (!is.na(max_extension[analysis_index]) && !is.na(ext_base))
    fup_suffix <- if (follow_up_time > 0) " + minFollowUp" else ""
    if (!is.na(min_enrolled[analysis_index])) {
      enrollment_time <- .gsSurvPower_find_time_for_enrollment(
        target = min_enrolled[analysis_index],
        gamma = gamma,
        R = R,
        analysis_index = analysis_index,
        has_deadline = has_deadline
      )
      min_n_time <- enrollment_time + follow_up_time
      floor_times <- c(floor_times, min_n_time)
      add_criterion(
        "minN", paste0("minN", fup_suffix),
        min_enrolled[analysis_index], min_n_time
      )
    }
    active_enrollment_strata <- which(
      !is.na(min_enrolled_per_stratum[analysis_index, ])
    )
    for (stratum_index in active_enrollment_strata) {
      enrollment_time <- .gsSurvPower_find_time_for_enrollment(
        target = min_enrolled_per_stratum[analysis_index, stratum_index],
        gamma = gamma,
        R = R,
        analysis_index = analysis_index,
        has_deadline = has_deadline,
        stratum_index = stratum_index
      )
      min_n_stratum_time <- enrollment_time + follow_up_time
      floor_times <- c(floor_times, min_n_stratum_time)
      add_criterion(
        "minNPerStratum",
        paste0("minNPerStratum[", stratum_index, "]", fup_suffix),
        min_enrolled_per_stratum[analysis_index, stratum_index],
        min_n_stratum_time,
        stratum = stratum_index
      )
    }
    if (analysis_index == analysis_count && !is.na(final_min_follow_up)) {
      minfup_time <- sum(R) + final_min_follow_up
      floor_times <- c(floor_times, minfup_time)
      add_criterion("minfup", "minfup", final_min_follow_up, minfup_time)
    }
    floor_time <- if (length(floor_times) > 0) max(floor_times) else 0.001
    # Zero enrollment needs no wait. Only the analysis itself must be positive.
    if (floor_time == 0) {
      floor_time <- 0.001
      add_criterion("positiveTime", "positiveTime", floor_time, floor_time)
    }

    overall_event_solution <- NULL
    event_times <- numeric(0)
    if (!is.na(total_event_targets[analysis_index])) {
      overall_event_solution <- find_time_for_events(
        total_event_targets[analysis_index]
      )
      event_times <- c(event_times, overall_event_solution$time)
      add_criterion(
        "targetEvents", "targetEvents",
        total_event_targets[analysis_index], overall_event_solution$time,
        achievable = overall_event_solution$achievable
      )
    }
    active_event_strata <- which(
      !is.na(target_events_per_stratum[analysis_index, ])
    )
    for (stratum_index in active_event_strata) {
      stratum_solution <- find_time_for_events(
        target_events_per_stratum[analysis_index, stratum_index],
        stratum_index = stratum_index
      )
      event_times <- c(event_times, stratum_solution$time)
      add_criterion(
        "targetEventsPerStratum",
        paste0("targetEventsPerStratum[", stratum_index, "]"),
        target_events_per_stratum[analysis_index, stratum_index],
        stratum_solution$time,
        stratum = stratum_index,
        achievable = stratum_solution$achievable
      )
    }

    uncapped_i <- max(c(floor_time, event_times))
    cap_times <- numeric(0)
    if (!is.na(max_extension[analysis_index])) {
      max_ext_time <- min(floor_time, ext_base, na.rm = TRUE) +
        max_extension[analysis_index]
      cap_times <- c(cap_times, max_ext_time)
      add_criterion(
        "maxExtension", "maxExtension",
        max_extension[analysis_index], max_ext_time
      )
    }
    if (!is.na(max_calendar_time[analysis_index])) {
      cap_times <- c(cap_times, max_calendar_time[analysis_index])
      add_criterion(
        "maxCalendarTime", "maxCalendarTime",
        max_calendar_time[analysis_index], max_calendar_time[analysis_index]
      )
    }
    if (diagnostics) {
      uncapped_time[analysis_index] <- uncapped_i
      cap_time[analysis_index] <- if (length(cap_times) > 0) {
        min(cap_times)
      } else {
        NA_real_
      }
    }
    analysis_time[analysis_index] <- min(c(uncapped_i, cap_times))
    target_determines_analysis[analysis_index] <-
      !is.null(overall_event_solution) &&
      overall_event_solution$achievable &&
      abs(analysis_time[analysis_index] - overall_event_solution$time) <= tol
  }

  control_events <- experimental_events <- NULL
  control_enrollment <- experimental_enrollment <- NULL

  for (analysis_index in seq_len(analysis_count)) {
    expected_counts <- expected_counts_at_time(analysis_time[analysis_index])
    control_events <- rbind(control_events, expected_counts$eDC)
    experimental_events <- rbind(experimental_events, expected_counts$eDE)
    control_enrollment <- rbind(control_enrollment, expected_counts$eNC)
    experimental_enrollment <- rbind(experimental_enrollment, expected_counts$eNE)
  }

  # Retain exact event targets instead of exposing small root solver residuals.
  # Adjust one component so component counts remain consistent with the total.
  target_rows <- which(target_determines_analysis)
  if (length(target_rows) > 0) {
    last_stratum <- ncol(experimental_events)
    for (analysis_index in target_rows) {
      residual <- total_event_targets[analysis_index] -
        sum(control_events[analysis_index, ]) -
        sum(experimental_events[analysis_index, ])
      experimental_events[analysis_index, last_stratum] <-
        experimental_events[analysis_index, last_stratum] + residual
    }
  }

  control_enrollment <- gsRoundNearInteger(control_enrollment)
  experimental_enrollment <- gsRoundNearInteger(experimental_enrollment)
  total_events <- rowSums(control_events) + rowSums(experimental_events)
  total_events[target_rows] <- total_event_targets[target_rows]

  if (analysis_count > 1) {
    if (any(diff(analysis_time) <= tol)) {
      stop(
        "Analysis times must be strictly increasing; add later overall or ",
        "per-stratum event targets, plannedCalendarTime, ",
        "minTimeFromPreviousAnalysis, or later enrollment/follow-up criteria"
      )
    }
    if (any(diff(total_events) <= tol)) {
      stop(
        "Expected event totals must be strictly increasing across analyses"
      )
    }
  }

  schedule <- NULL
  if (diagnostics) {
    stratum_events <- as.matrix(control_events) + as.matrix(experimental_events)
    stratum_n <- as.matrix(control_enrollment) + as.matrix(experimental_enrollment)
    total_n <- unname(rowSums(stratum_n))
    total_ev <- unname(as.numeric(total_events))

    rules <- as.data.frame(dplyr::bind_rows(crit))
    is_cap <- rules$criterion %in% c("maxExtension", "maxCalendarTime")
    chosen <- analysis_time[rules$analysis]
    count_tol <- sqrt(.Machine$double.eps) * pmax(1, abs(rules$target))
    # Root-finding tolerance applies to event dates only. A hard deadline
    # can precede an exact enrollment or follow-up date by less than tol.
    date_tol <- 8 * .Machine$double.eps * pmax(1, chosen)
    date_tol[!is.na(rules$achievable)] <- tol
    rules$attained <- chosen + date_tol >= rules$candidate_time
    rules$attained[is_cap] <- chosen[is_cap] <= rules$candidate_time[is_cap] + date_tol[is_cap]
    for (j in which(!is_cap)) {
      i <- rules$analysis[j]
      stratum <- rules$stratum[j]
      if (rules$criterion[j] %in% c("targetEvents", "targetEventsPerStratum")) {
        events <- if (is.na(stratum)) total_ev[i] else stratum_events[i, stratum]
        rules$attained[j] <- (rules$achievable[j] && rules$attained[j]) ||
          events + count_tol[j] >= rules$target[j]
      } else if (rules$criterion[j] %in% c("minN", "minNPerStratum")) {
        n <- if (is.na(stratum)) total_n[i] else stratum_n[i, stratum]
        rules$attained[j] <- rules$attained[j] &&
          n + min(1e-4, count_tol[j]) >= rules$target[j]
      }
    }
    capped <- !is.na(cap_time) & (cap_time < uncapped_time)
    # A deadline binds only if it shortens the otherwise selected date.
    # A numerical event root can coincide with an exact calendar floor.
    root_wins <- unique(rules$analysis[!is.na(rules$achievable) &
      rules$candidate_time == chosen])
    rules$achievable <- NULL
    date_tol[!is_cap & rules$analysis %in% root_wins] <- tol
    rules$binding <- is_cap == capped[rules$analysis] &
      abs(rules$candidate_time - chosen) <= date_tol
    binding_reason <- character(analysis_count)
    all_targets_attained <- logical(analysis_count)
    for (i in seq_len(analysis_count)) {
      here <- rules$analysis == i
      binding_reason[i] <- paste(rules$label[here & rules$binding], collapse = "; ")
      all_targets_attained[i] <- all(rules$attained[here & !is_cap])
    }

    schedule <- list(
      analyses = data.frame(
        analysis = seq_len(analysis_count),
        time = unname(as.numeric(analysis_time)),
        binding_reason = binding_reason,
        all_targets_attained = all_targets_attained,
        capped = capped,
        expected_n = total_n,
        expected_events = total_ev,
        stringsAsFactors = FALSE
      ),
      criteria = rules
    )
  }

  list(
    analysis_time = analysis_time,
    eDC = control_events,
    eDE = experimental_events,
    eNC = control_enrollment,
    eNE = experimental_enrollment,
    total_events = total_events,
    timing = total_events / max(total_events),
    schedule = schedule
  )
}

.gsSurvPower_compute_delta_ratio <- function(hr_num, hr_denom, settings) {
  if (settings$method == "Freedman") {
    delta_num <- (hr_num - 1) / (hr_num + 1 / settings$ratio)
    delta_den <- (hr_denom - 1) / (hr_denom + 1 / settings$ratio)
    abs(delta_num) / abs(delta_den)
  } else {
    abs(log(hr_num) - log(settings$hr0)) / abs(log(hr_denom) - log(settings$hr0))
  }
}

.gsSurvPower_resolve_fixed_design_events <- function(
    analysis_time,
    rate_inputs,
    settings) {
  if (!is.null(settings$x) && !is.null(settings$x$n.fix)) {
    return(settings$x$n.fix)
  }

  final_analysis_time <- analysis_time[settings$k]
  min_follow_up_for_nfix <- max(0, final_analysis_time - sum(settings$R))

  nSurv(
    lambdaC = rate_inputs$lambdaC,
    hr = settings$hr1,
    hr0 = settings$hr0,
    eta = rate_inputs$eta,
    etaE = rate_inputs$etaE,
    gamma = rate_inputs$gamma,
    R = settings$R,
    S = settings$S,
    T = final_analysis_time,
    minfup = min_follow_up_for_nfix,
    ratio = settings$ratio,
    alpha = settings$alpha,
    beta = settings$beta_design,
    sided = 1,
    tol = settings$tol,
    method = settings$method
  )$d
}

.gsSurvPower_resolve_spending_times <- function(
    analysis_time,
    actual_timing,
    actual_events,
    settings) {
  if (!is.null(settings$informationRates)) {
    effective_spending_time <- pmin(settings$informationRates, actual_timing)
    if (isTRUE(settings$fullSpendingAtFinal)) {
      effective_spending_time[length(effective_spending_time)] <- 1
    }
    return(list(
      usTime = effective_spending_time,
      lsTime = effective_spending_time
    ))
  }

  if (settings$spending == "min_planned_actual") {
    effective_spending_time <- pmin(settings$x$n.I, actual_events) /
      settings$x$n.I[settings$k]
    if (isTRUE(settings$fullSpendingAtFinal)) {
      effective_spending_time[length(effective_spending_time)] <- 1
    }
    return(list(
      usTime = effective_spending_time,
      lsTime = effective_spending_time
    ))
  } else if (settings$spending == "calendar") {
    upper_spending_time <- analysis_time / max(analysis_time)
    lower_spending_time <- upper_spending_time
  } else {
    upper_spending_time <- settings$usTime
    lower_spending_time <- settings$lsTime
  }

  if (isTRUE(settings$fullSpendingAtFinal)) {
    if (is.null(upper_spending_time)) upper_spending_time <- actual_timing
    if (is.null(lower_spending_time)) lower_spending_time <- actual_timing
    upper_spending_time[length(upper_spending_time)] <- 1
    lower_spending_time[length(lower_spending_time)] <- 1
  }

  list(usTime = upper_spending_time, lsTime = lower_spending_time)
}

.gsSurvPower_build_fixed_design_result <- function(
    total_events,
    n_fix,
    settings,
    power = NULL) {
  z_alpha <- qnorm(1 - settings$alpha)
  theta_design <- (z_alpha + qnorm(1 - settings$beta_design)) / sqrt(n_fix)
  if (is.null(power)) {
    theta_assumed <- theta_design * .gsSurvPower_compute_delta_ratio(
      settings$hr,
      settings$hr1,
      settings
    )
    drift <- theta_assumed * sqrt(total_events[1])
    power_value <- pnorm(drift - z_alpha)
  } else {
    power_value <- power
    theta_assumed <- (z_alpha + qnorm(power_value)) / sqrt(total_events[1])
  }

  design_object <- gsSurvFixedDesignObject(
    alpha = settings$alpha,
    design_beta = settings$beta_design,
    n_fix = n_fix,
    event_count = total_events[1],
    delta0 = log(settings$hr0),
    delta1 = log(settings$hr1),
    theta_alt = theta_assumed,
    power = power_value,
    sfu = settings$sfu,
    sfupar = settings$sfupar,
    sided = settings$sided,
    tol = settings$tol,
    r = settings$r
  )

  list(
    design_object = design_object,
    upper_bounds = design_object$upper$bound,
    lower_bounds = numeric(0),
    probabilities = list(
      upper = list(prob = design_object$upper$prob),
      lower = NULL,
      en = design_object$en,
      theta = design_object$theta
    )
  )
}

.gsSurvPower_choose_bound_strategy <- function(
    current_timing,
    spending_times,
    settings) {
  x <- settings$x

  timing_matches <- !is.null(x) && !is.null(x$timing) &&
    length(x$timing) == settings$k &&
    isTRUE(all.equal(current_timing, x$timing, tolerance = 1e-4))

  has_custom_spending <- !is.null(spending_times$usTime) ||
    !is.null(spending_times$lsTime)

  upper_params_match <- !is.null(x) &&
    isTRUE(all.equal(settings$alpha, x$alpha, tolerance = 1e-7)) &&
    identical(settings$sfu, x$upper$sf) &&
    isTRUE(all.equal(settings$sfupar, x$upper$param, tolerance = 1e-7))

  if (timing_matches && upper_params_match && !has_custom_spending) return("reuse")
  if (timing_matches && !is.null(x) && !has_custom_spending) return("update_upper")
  "recompute_all"
}

.gsSurvPower_compute_group_sequential_result <- function(
    n_fix,
    current_timing,
    total_events,
    spending_times,
    settings) {
  bound_strategy <- .gsSurvPower_choose_bound_strategy(
    current_timing,
    spending_times,
    settings
  )

  if (bound_strategy == "reuse") {
    design_object <- settings$x
    upper_bounds <- settings$x$upper$bound
    lower_bounds <- settings$x$lower$bound
  } else if (bound_strategy == "update_upper") {
    design_object <- gsAlternateAlphaDesign(
      x = settings$x,
      alpha = settings$alpha,
      r = settings$r,
      sfu = settings$sfu,
      sfupar = settings$sfupar,
      usTime = settings$x$upper$sTime
    )
    upper_bounds <- design_object$upper$bound
    if (!is.null(settings$x$lower$bound)) {
      lower_bounds <- pmin(settings$x$lower$bound, upper_bounds)
      design_object$lower <- settings$x$lower
      design_object$lower$bound <- lower_bounds
    } else {
      lower_bounds <- numeric(0)
    }
    if (settings$test.type %in% c(7, 8) && !is.null(settings$x$harm)) {
      design_object$harm <- settings$x$harm
    }
  } else {
    design_object <- gsDesign::gsDesign(
      k = settings$k,
      test.type = settings$test.type,
      alpha = settings$alpha,
      beta = settings$beta_design,
      astar = settings$astar,
      n.fix = n_fix,
      timing = current_timing,
      sfu = settings$sfu,
      sfupar = settings$sfupar,
      sfl = settings$sfl,
      sflpar = settings$sflpar,
      sfharm = settings$sfharm,
      sfharmparam = settings$sfharmparam,
      tol = settings$tol,
      delta1 = log(settings$hr1),
      delta0 = log(settings$hr0),
      usTime = spending_times$usTime,
      lsTime = spending_times$lsTime,
      testUpper = settings$testUpper,
      testLower = settings$testLower,
      testHarm = settings$testHarm,
      r = settings$r
    )
    upper_bounds <- design_object$upper$bound
    lower_bounds <- design_object$lower$bound
  }

  if (length(lower_bounds) == 0) lower_bounds <- rep(-Inf, settings$k)

  theta_assumed <- design_object$delta * .gsSurvPower_compute_delta_ratio(
    settings$hr,
    settings$hr1,
    settings
  )
  probability_design <- design_object
  probability_design$test.type <- settings$test.type
  probability_design$n.I <- total_events
  probability_design$upper$bound <- upper_bounds
  probability_design$lower$bound <- lower_bounds
  probability_design$testUpper <- .gsSurvPower_format_test_flag(
    settings$testUpper, settings$k
  )
  probability_design$testLower <- .gsSurvPower_format_test_flag(
    settings$testLower, settings$k
  )
  if (settings$test.type %in% c(7, 8)) {
    probability_design$testHarm <- .gsSurvPower_format_test_flag(
      settings$testHarm, settings$k
    )
    both_active <- probability_design$testLower & probability_design$testHarm
    probability_design$harm$bound[both_active] <- pmin(
      probability_design$harm$bound[both_active],
      probability_design$lower$bound[both_active]
    )
  }
  probabilities <- gsDProb(
    theta = c(0, theta_assumed),
    d = probability_design
  )

  list(
    design_object = design_object,
    upper_bounds = upper_bounds,
    lower_bounds = lower_bounds,
    probabilities = probabilities
  )
}

.gsSurvPower_format_test_flag <- function(flag, analysis_count) {
  if (length(flag) == 1 && isTRUE(flag)) rep(TRUE, analysis_count) else flag
}

.gsSurvPower_label_output_matrices <- function(result) {
  accrual_period_names <- nameperiod(cumsum(result$R))
  stratum_names <- paste("Stratum", seq_len(ncol(result$lambdaC)))
  event_period_names <- if (is.null(result$S)) {
    "0-Inf"
  } else {
    nameperiod(cumsum(c(result$S, Inf)))
  }

  rownames(result$lambdaC) <- event_period_names
  colnames(result$lambdaC) <- stratum_names
  rownames(result$etaC) <- event_period_names
  colnames(result$etaC) <- stratum_names
  rownames(result$etaE) <- event_period_names
  colnames(result$etaE) <- stratum_names
  rownames(result$gamma) <- accrual_period_names
  colnames(result$gamma) <- stratum_names

  result
}

.gsSurvPower_assemble_power_output <- function(
    design_result,
    analysis_schedule,
    bound_result,
    normalized_rates,
    settings,
    call_object,
    input_arguments) {
  result <- design_result
  result$n.I <- analysis_schedule$total_events
  result$T <- analysis_schedule$analysis_time
  result$eDC <- analysis_schedule$eDC
  result$eDE <- analysis_schedule$eDE
  result$eNC <- analysis_schedule$eNC
  result$eNE <- analysis_schedule$eNE
  result$hr <- settings$hr
  result$hr0 <- settings$hr0
  result$hr1 <- settings$hr1
  result$R <- settings$R
  result$S <- settings$S
  result$minfup <- settings$minfup
  result$gamma <- normalized_rates$gamma
  result$ratio <- settings$ratio
  result$lambdaC <- normalized_rates$lambdaC
  result$etaC <- normalized_rates$etaC
  result$etaE <- normalized_rates$etaE
  result$variable <- "Power"
  result$test.type <- if (settings$k == 1) 1L else settings$test.type
  result$alpha <- settings$alpha
  result$sided <- settings$sided
  result$tol <- settings$tol
  result$method <- settings$method
  result$spending <- settings$spending
  result$informationRates <- settings$informationRates
  result$fullSpendingAtFinal <- settings$fullSpendingAtFinal
  result$call <- call_object
  result$inputs <- input_arguments
  result$timing <- analysis_schedule$timing
  result$testUpper <- .gsSurvPower_format_test_flag(settings$testUpper, settings$k)
  result$testLower <- if (settings$k == 1) {
    FALSE
  } else {
    .gsSurvPower_format_test_flag(settings$testLower, settings$k)
  }
  if (result$test.type %in% c(7, 8)) {
    result$testHarm <- .gsSurvPower_format_test_flag(settings$testHarm, settings$k)
  } else {
    result$testHarm <- FALSE
    result$harm <- NULL
  }

  result$upper$prob <- bound_result$probabilities$upper$prob
  result$upper$bound <- bound_result$upper_bounds
  if (result$test.type > 1) {
    result$lower$prob <- bound_result$probabilities$lower$prob
    result$lower$bound <- bound_result$lower_bounds
  } else {
    result$lower <- NULL
  }
  if (result$test.type %in% c(7, 8)) {
    result$harm$prob <- bound_result$probabilities$harm$prob
  }
  result$en <- bound_result$probabilities$en
  result$theta <- bound_result$probabilities$theta
  result$power <- sum(bound_result$probabilities$upper$prob[, 2])
  result$beta <- 1 - result$power

  if (!is.null(analysis_schedule$schedule)) {
    result$schedule <- analysis_schedule$schedule
  }

  class(result) <- c("gsSurvPower", "gsSurv", "gsDesign")
  gsSurvAddN(.gsSurvPower_label_output_matrices(result))
}
