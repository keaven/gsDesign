#' Exact confidence intervals for vaccine or prevention efficacy
#'
#' Computes an exact confidence interval for vaccine or prevention efficacy
#' at a fixed look, conditional on the total number of events.
#'
#' @param x Number of events in the experimental group.
#' @param n Total number of events.
#' @param ratio Experimental-to-control randomization ratio.
#' @param conf.level Confidence level.
#' @param alternative Character string specifying a two-sided interval, a
#'   lower confidence bound, or an upper confidence bound for efficacy.
#' @param method Two-sided interval method. Choose \code{"clopper-pearson"}
#'   (default), \code{"blaker"}, or \code{"bsc"} (Blyth--Still--Casella).
#'   One-sided bounds always use Clopper--Pearson. Requesting another method
#'   for a one-sided bound gives a warning.
#'
#' @return A one-row data frame containing the observed counts, randomization
#'   ratio, efficacy estimate, confidence limits, confidence level and the
#'   \code{method} used.
#'
#' @details
#' Conditional on \code{n}, \code{x} is binomial with event probability
#' \code{p} in the experimental group. The limits for \code{p}
#' are transformed using
#' \code{efficacy = 1 - p / (ratio * (1 - p))}. Because this transformation is
#' decreasing, the probability limits are reversed on the efficacy scale.
#' The same calculation applies to vaccine efficacy (VE) and prevention
#' efficacy (PE).
#'
#' At confidence level \eqn{1-\alpha}, all three two-sided methods bound
#' total noncoverage by \eqn{\alpha}. Clopper--Pearson bounds each
#' tail by \eqn{\alpha/2}. The other methods can give shorter intervals by
#' allowing unequal tail probabilities.
#'
#' Blaker's exact test adds the smaller tail probability to the largest
#' opposite tail probability no greater than it. The interval spans the
#' outer limits of the accepted set and may fill gaps in that set. Intervals
#' are nested across confidence levels, though an endpoint may stay fixed.
#'
#' Blyth--Still--Casella (BSC) uses Casella's (1986) refinement with the
#' endpoint selection rule implemented in the open-source \pkg{rbscCI}
#' package (Huang and Winstein, 2024). The algorithm starts with the
#' Clopper--Pearson intervals for all counts at fixed \code{n}. In descending
#' count order, it raises each lower probability limit as far as coverage
#' permits and lowers the upper limit for the complementary count by the
#' same amount.
#' If two limits meet and coverage prevents them from passing each other,
#' they remain together at that point. The midpoint convention used by
#' \pkg{BlythStillCasellaCI} can give different limits.
#'
#' Both Blaker and this BSC construction give intervals contained in the
#' corresponding Clopper--Pearson interval. BSC intervals need not be
#' nested across confidence levels or shortest for each observed count.
#'
#' For both examples in Garner (2015, p. 4), the 95\% BSC limits for
#' \eqn{p} agree with the published StatXact\enc{®}{(R)} results to four
#' decimal places. StatXact is a registered trademark of Cytel Inc.
#'
#' These are marginal intervals. In closed testing, use prespecified valid
#' local tests for every intersection containing the hypothesis, including
#' the hypothesis itself. For a one-sided efficacy test at level \eqn{a},
#' use the corresponding one-sided bound at confidence level \eqn{1-a}.
#' A two-sided Blaker or BSC interval at \eqn{1-2a} does not guarantee
#' one-sided error control at \eqn{a}. See the Vaccine efficacy trial design
#' vignette for a worked example and a coverage comparison.
#'
#' @section Acknowledgments:
#' Nan Xiao compared the BSC endpoint conventions, contributed an R
#' prototype for the refinement and independently checked the results.
#'
#' @references
#' Clopper, C. J. and Pearson, E. S. (1934). The use of confidence or
#' fiducial limits illustrated in the case of the binomial.
#' \emph{Biometrika}, 26, 404--413.
#'
#' Blaker, H. (2000). Confidence curves and improved exact confidence intervals
#' for discrete distributions. \emph{Canadian Journal of Statistics}, 28, 783--798.
#' \doi{10.2307/3315916}
#'
#' Blyth, C. R. and Still, H. A. (1983). Binomial confidence intervals.
#' \emph{Journal of the American Statistical Association}, 78, 108--116.
#' \doi{10.1080/01621459.1983.10477938}
#'
#' Casella, G. (1986). Refining binomial confidence intervals.
#' \emph{Canadian Journal of Statistics}, 14, 113--129. \doi{10.2307/3314658}
#'
#' Huang, S. and Winstein, K. (2024). \emph{rbscCI: Blyth--Still--Casella
#' Confidence Interval}. R package version 0.1.1. \doi{10.32614/CRAN.package.rbscCI}
#'
#' Garner, W. (2015). Constructing confidence intervals for a single binomial
#' proportion in SAS. \emph{Western Users of SAS Software}, paper 81.
#' \url{https://www.wuss.org/proceedings/2015/wuss2015.081.st.pdf}
#'
#' Marcus, R., Peritz, E. and Gabriel, K. R. (1976). On closed testing
#' procedures with special reference to ordered analysis of variance.
#' \emph{Biometrika}, 63, 655--660. \doi{10.1093/biomet/63.3.655}
#'
#' @seealso \code{\link{repeatedCIBinomialExact}},
#'   \code{\link{sequentialCIBinomialExact}}
#'
#' @export
#'
#' @examples
#' ciBinomialExact(x = 16, n = 78, ratio = 3)
#' ciBinomialExact(16, 78, ratio = 3, method = "blaker")
#' ciBinomialExact(16, 78, ratio = 3, method = "bsc")
#' ciBinomialExact(16, 78, ratio = 3, conf.level = .975, alternative = "lower")
ciBinomialExact <- function(
  x,
  n,
  ratio = 1,
  conf.level = 0.95,
  alternative = c("two.sided", "lower", "upper"),
  method = c("clopper-pearson", "blaker", "bsc")
) {
  alternative <- match.arg(alternative)
  method <- match.arg(method)
  validateExactCIInputs(x = x, n = n, ratio = ratio, conf.level = conf.level)
  if (alternative != "two.sided" && method != "clopper-pearson") {
    warning(
      "Blaker and BSC apply only to two-sided intervals. ",
      "Using Clopper-Pearson for the one-sided bound.",
      call. = FALSE
    )
    method <- "clopper-pearson"
  }

  alpha <- 1 - conf.level
  p_hat <- x / n
  if (method == "blaker") {
    p_lower <- blakerLowerLimit(x, n, alpha)
    p_upper <- 1 - blakerLowerLimit(n - x, n, alpha)
  } else if (method == "bsc") {
    limits <- bscBinomialLimits(n, alpha)
    p_lower <- limits[[x + 1, 1]]
    p_upper <- limits[[x + 1, 2]]
  } else if (alternative == "two.sided") {
    p_lower <- if (x == 0) 0 else stats::qbeta(alpha / 2, x, n - x + 1)
    p_upper <- if (x == n) 1 else stats::qbeta(1 - alpha / 2, x + 1, n - x)
  } else if (alternative == "lower") {
    p_lower <- 0
    p_upper <- if (x == n) 1 else stats::qbeta(conf.level, x + 1, n - x)
  } else {
    p_lower <- if (x == 0) 0 else stats::qbeta(1 - conf.level, x, n - x + 1)
    p_upper <- 1
  }

  data.frame(
    x = as.integer(x),
    n = as.integer(n),
    ratio = ratio,
    estimate = efficacyFromEventProbability(p_hat, ratio),
    conf.low = efficacyFromEventProbability(p_upper, ratio),
    conf.high = efficacyFromEventProbability(p_lower, ratio),
    conf.level = conf.level,
    method = switch(
      method,
      "clopper-pearson" = "Clopper-Pearson",
      blaker = "Blaker",
      bsc = "Blyth-Still-Casella"
    ),
    stringsAsFactors = FALSE
  )
}

#' Exact repeated confidence intervals for vaccine or prevention efficacy
#'
#' Inverts exact binomial efficacy tests at each completed analysis to obtain
#' repeated confidence intervals for vaccine or prevention efficacy.
#'
#' @param gsD A \code{gsSurv} object with non-binding \code{test.type} 1, 4,
#'   6, or 8.
#' @param n.I Non-decreasing non-negative integer total event counts at
#'   completed reviews. Zero events and unchanged counts between reviews are
#'   allowed. If \code{NULL}, planned integer event counts from
#'   \code{toInteger(gsD)} are used.
#' @param x Integer experimental arm event counts at the reviews in
#'   \code{n.I}. These must be non-decreasing and cannot increase by more than
#'   \code{n.I}.
#' @param conf.level Two-sided confidence level.
#' @param tol Absolute tolerance on the conditional binomial event
#'   probability scale for locating each change in the exact bounds.
#' @param maxiter Maximum bisection iterations for locating each change in the
#'   exact bounds.
#' @param usTime Optional non-decreasing spending times (length of \code{n.I})
#'   in \eqn{[0, 1]} (larger values are set to 1) for the inference spending
#'   function, for example elapsed calendar time over the planned final
#'   calendar time. If \code{NULL} (default), spending uses
#'   \code{min(n.I / planned final events, 1)}, where planned final events are
#'   \code{gsD$maxn.IPlan} if available, otherwise \code{max(gsD$n.I)}. Use
#'   the original planned denominator, never a realized future final count or
#'   time.
#' @param finalReview Optional integer index of the scheduled final review.
#'   Spending time is set to 1 at that review and any later ones, so the
#'   remaining spending is a target there; discreteness can leave achieved
#'   spending below it. Only the scheduled final review triggers this: neither
#'   the last supplied review nor an earlier boundary crossing does, and
#'   earlier spending is unchanged. This is the analog of \code{maxSpend} in
#'   \code{\link{toBinomialExact}}. If \code{NULL} (default), no override is
#'   applied.
#' @param sfu,sfupar Optional spending function and parameter used for both
#'   confidence interval tails, replacing \code{gsD$upper$sf} and
#'   \code{gsD$upper$param} without modifying \code{gsD}. For example,
#'   \code{sfu = sfLDPocock} gives Pocock spending. If \code{sfu} is given
#'   without \code{sfupar}, the parameter is \code{NULL}.
#'
#' @return A data frame with one row per completed review containing the
#'   observed counts, efficacy estimate, repeated confidence limits, confidence
#'   level, and one-sided tail level. The scale is efficacy, which equals
#'   \code{1 - HR} for the experimental-to-control hazard ratio \code{HR};
#'   hazard ratio limits are \code{1 - conf.high} (lower) and
#'   \code{1 - conf.low} (upper). With no events, the estimate is \code{NA}
#'   and the interval is uninformative (\code{-Inf} to 1).
#'
#' @details
#' A two-sided interval with confidence level \code{1 - alpha} uses the same
#' spending function, spending times, and count path ordering in both
#' directions, with \code{alpha / 2} in each tail. The lower efficacy limit inverts
#' the usual lower event count efficacy test. The upper efficacy limit inverts
#' its mirror image after exchanging experimental and control arm event
#' counts. This mirrored test is not the design's futility boundary.
#'
#' Non-binding futility and harm are ignored in both directions. Coverage is
#' generally conservative because the exact rejection regions are discrete.
#'
#' Because probability left unspent by an integer bound is carried forward,
#' the exact bounds are not monotone in the candidate efficacy, and the values
#' not rejected can contain small gaps. The limits are the smallest and
#' largest values not rejected (the convex hull), found by tracing every
#' change in the bounds. This can only widen the interval and increase
#' coverage. An interval that excludes a value therefore implies that the
#' sequential test at that value rejects it. However, the test can reject a
#' value inside the interval, so the prespecified test governs a claim about a
#' particular value. Gaps tend to be largest at reviews with little or no new
#' spending, where the bound uses only probability left unspent earlier; the
#' interval can then be much wider than the main range of values not rejected.
#' By default, spending time remains relative to the planned final event count.
#' With \code{conf.level = 0.8}, each tail has 0.10, so \code{sfu = sfLDPocock}
#' gives the central 80\% interval with Pocock spending, without changing the
#' monitoring design's separate efficacy and harm specifications. Matching a
#' harm total of \code{astar = 0.1} is a nominal budget interpretation; the
#' numerical cutoffs differ from the design's because stopping conventions
#' differ.
#'
#' Reviews with no events, no new events, or spending time already at 1 are
#' supported. Spending is then flat and previously computed bounds carry
#' forward.
#'
#' This follows the repeated confidence interval construction of Jennison and
#' Turnbull (1984), using exact Bernoulli ordering as in Coe and Tamhane (1993).
#'
#' @references
#' Jennison, C. and Turnbull, B. W. (1984). Repeated confidence intervals for
#' group sequential clinical trials. \emph{Controlled Clinical Trials}, 5,
#' 33--45.
#'
#' Coe, P. R. and Tamhane, A. C. (1993). Exact repeated confidence intervals
#' for Bernoulli parameters in a group sequential clinical trial.
#' \emph{Controlled Clinical Trials}, 14, 19--29.
#'
#' @seealso \code{\link{ciBinomialExact}},
#'   \code{\link{sequentialCIBinomialExact}},
#'   \code{\link{repeatedPValueBinomialExact}}
#'
#' @export
#'
#' @examples
#' design <- gsSurv(
#'   k = 3, test.type = 4, timing = c(.45, .7), ratio = 3,
#'   hr = .3, hr0 = .7
#' )
#' counts <- toBinomialExact(design)$n.I
#' \donttest{
#' repeatedCIBinomialExact(design, counts, x = c(12, 23, 38))
#'
#' # Central 80% interval with Pocock spending (0.10 per tail) on a calendar
#' # clock at fixed reviews; full remaining spending at the scheduled final one
#' repeatedCIBinomialExact(
#'   design, n.I = c(0, 20, 31, 31), x = c(0, 8, 12, 12),
#'   conf.level = 0.8, sfu = sfLDPocock,
#'   usTime = c(0.15, 0.575, 0.9, 0.95), finalReview = 4
#' )
#' }
repeatedCIBinomialExact <- function(
  gsD,
  n.I = NULL,
  x = NULL,
  conf.level = 0.95,
  tol = 1e-8,
  maxiter = 100,
  usTime = NULL,
  finalReview = NULL,
  sfu = NULL,
  sfupar = NULL
) {
  observed <- validateExactSequentialCIInputs(
    gsD = gsD,
    n.I = n.I,
    x = x,
    conf.level = conf.level,
    tol = tol,
    maxiter = maxiter
  )
  n.I <- observed$n.I
  x <- observed$x
  ratio <- gsD$ratio
  tail_alpha <- (1 - conf.level) / 2

  # Both tails use the lower count test at null event probability theta:
  # theta = p for experimental counts and theta = 1 - p for control counts.
  spend_at <- exactSpendFunction(
    gsD = gsD,
    n.I = n.I,
    spendingTime = usTime,
    finalReview = finalReview,
    sfu = sfu,
    sfupar = sfupar
  )
  target <- exactSpendTarget(spend_at(tail_alpha))
  p_upper <- vapply(
    seq_along(x),
    function(j) {
      exactThetaSup(n.I, target, j, x[j], tol = tol, maxiter = maxiter)
    },
    numeric(1)
  )
  p_lower <- vapply(
    seq_along(x),
    function(j) {
      1 -
        exactThetaSup(
          n.I,
          target,
          j,
          n.I[j] - x[j],
          tol = tol,
          maxiter = maxiter
        )
    },
    numeric(1)
  )

  data.frame(
    Analysis = seq_along(x),
    n.I = n.I,
    x = x,
    estimate = efficacyFromEventProbability(
      ifelse(n.I > 0, x / n.I, NA_real_),
      ratio
    ),
    conf.low = efficacyFromEventProbability(p_upper, ratio),
    conf.high = efficacyFromEventProbability(p_lower, ratio),
    conf.level = conf.level,
    tail_alpha = tail_alpha,
    stringsAsFactors = FALSE
  )
}

#' Exact sequential confidence intervals for vaccine or prevention efficacy
#'
#' Forms a sequential confidence interval after each completed analysis by
#' intersecting the exact repeated confidence intervals through that analysis.
#'
#' @inheritParams repeatedCIBinomialExact
#'
#' @return A data frame with one row per completed analysis containing the
#'   observed counts, efficacy estimate, sequential confidence limits,
#'   confidence level, and one-sided tail level.
#'
#' @details
#' The interval is the inversion of
#' \code{\link{sequentialPValueBinomialExact}} applied
#' in both directions: a candidate efficacy remains in the confidence set only
#' when neither one-sided repeated test has rejected it at any completed
#' analysis. Thus the sequential interval through analysis \code{j} is the
#' intersection of repeated intervals 1 through \code{j}.
#'
#' @seealso \code{\link{ciBinomialExact}},
#'   \code{\link{repeatedCIBinomialExact}},
#'   \code{\link{sequentialPValueBinomialExact}}
#'
#' @export
#'
#' @examples
#' design <- gsSurv(
#'   k = 3, test.type = 4, timing = c(.45, .7), ratio = 3,
#'   hr = .3, hr0 = .7
#' )
#' counts <- toBinomialExact(design)$n.I
#' \donttest{
#' sequentialCIBinomialExact(design, counts, x = c(12, 23, 38))
#' }
sequentialCIBinomialExact <- function(
  gsD,
  n.I = NULL,
  x = NULL,
  conf.level = 0.95,
  tol = 1e-8,
  maxiter = 100,
  usTime = NULL,
  finalReview = NULL,
  sfu = NULL,
  sfupar = NULL
) {
  out <- repeatedCIBinomialExact(
    gsD = gsD,
    n.I = n.I,
    x = x,
    conf.level = conf.level,
    tol = tol,
    maxiter = maxiter,
    usTime = usTime,
    finalReview = finalReview,
    sfu = sfu,
    sfupar = sfupar
  )
  out$conf.low <- cummax(out$conf.low)
  out$conf.high <- cummin(out$conf.high)
  out
}

efficacyFromEventProbability <- function(p, ratio) {
  out <- 1 - p / (ratio * (1 - p))
  out[p == 1] <- -Inf
  out
}

validateExactCIInputs <- function(x, n, ratio, conf.level) {
  if (
    !is.numeric(x) || length(x) != 1 || !is.finite(x) || x != floor(x) || x < 0
  ) {
    stop("x must be a non-negative integer", call. = FALSE)
  }
  if (
    !is.numeric(n) || length(n) != 1 || !is.finite(n) || n != floor(n) || n < 1
  ) {
    stop("n must be a positive integer", call. = FALSE)
  }
  if (x > n) {
    stop("x cannot exceed n", call. = FALSE)
  }
  if (
    !is.numeric(ratio) || length(ratio) != 1 || !is.finite(ratio) || ratio <= 0
  ) {
    stop("ratio must be a finite positive scalar", call. = FALSE)
  }
  if (
    !is.numeric(conf.level) ||
      length(conf.level) != 1 ||
      !is.finite(conf.level) ||
      conf.level <= 0 ||
      conf.level >= 1
  ) {
    stop("conf.level must be a scalar strictly between 0 and 1", call. = FALSE)
  }
}

validateExactSequentialCIInputs <- function(
  gsD,
  n.I,
  x,
  conf.level,
  tol,
  maxiter
) {
  if (!inherits(gsD, "gsSurv")) {
    stop("gsD must be an object of class gsSurv", call. = FALSE)
  }
  if (!(gsD$test.type %in% c(1, 4, 6, 8))) {
    stop("gsD$test.type must be 1, 4, 6, or 8", call. = FALSE)
  }
  if (
    is.null(x) ||
      !is.numeric(x) ||
      length(x) < 1 ||
      any(!is.finite(x)) ||
      any(x != floor(x)) ||
      any(x < 0)
  ) {
    stop(
      "x must contain non-negative integer experimental arm event counts",
      call. = FALSE
    )
  }
  if (is.null(n.I)) {
    n.I <- toInteger(gsD)$n.I
  }
  if (
    !is.numeric(n.I) ||
      length(n.I) != length(x) ||
      any(!is.finite(n.I)) ||
      any(n.I != floor(n.I)) ||
      any(n.I < 0)
  ) {
    stop(
      "n.I must contain non-negative integers with the same length as x",
      call. = FALSE
    )
  }
  if (any(x > n.I)) {
    stop("x cannot exceed n.I", call. = FALSE)
  }
  validateExactCountHistory(n.I = n.I, x = x)
  validateExactCIInputs(
    x = 0,
    n = 1,
    ratio = gsD$ratio,
    conf.level = conf.level
  )
  if (!is.numeric(tol) || length(tol) != 1 || !is.finite(tol) || tol <= 0) {
    stop("tol must be a positive scalar", call. = FALSE)
  }
  if (
    !is.numeric(maxiter) ||
      length(maxiter) != 1 ||
      !is.finite(maxiter) ||
      maxiter < 1 ||
      maxiter != floor(maxiter)
  ) {
    stop("maxiter must be a positive integer", call. = FALSE)
  }
  list(n.I = as.integer(n.I), x = as.integer(x))
}
