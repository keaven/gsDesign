#' Exact binomial median unbiased estimation for group sequential designs
#'
#' \code{sequentialMedianEstimateBinomialExact()} computes a sequential
#' median unbiased estimate of vaccine or prevention efficacy, or of the
#' hazard ratio, for the exact binomial representation of a \code{gsSurv}
#' design. It is the exact binomial analog of
#' \code{\link{sequentialMedianEstimate}()}.
#' \code{repeatedMedianEstimateBinomialExact()} computes the corresponding
#' repeated bounds and estimate at each analysis, from which the sequential
#' versions are derived.
#'
#' @inheritParams repeatedCIBinomialExact
#' @param scale \code{"efficacy"} (default) reports estimates and bounds as
#'   efficacy, \code{1 - HR}, as in \code{\link{repeatedCIBinomialExact}()};
#'   \code{"HR"} reports the experimental-to-control hazard ratio.
#' @param usTime Optional non-decreasing spending times (length of
#'   \code{n.I}) in \eqn{[0, 1]} (larger values are set to 1), as in
#'   \code{\link{repeatedCIBinomialExact}()}. If \code{NULL} (default),
#'   spending uses \code{min(n.I / planned final events, 1)}.
#' @param sfu,sfupar Optional spending function and parameter used in both
#'   tails, replacing \code{gsD$upper$sf} and \code{gsD$upper$param} without
#'   modifying \code{gsD}. For harm monitoring, supply the harm spending
#'   function, for example \code{sfu = sfLDPocock}.
#'
#' @return A data frame with one row per completed analysis containing
#'   \code{Analysis}, \code{n.I}, \code{x}, \code{spending_time}, the
#'   conventional \code{estimate}, the sequential (or repeated) bounds
#'   \code{lower} and \code{upper} with one half in each tail, and their
#'   midpoint \code{median_unbiased}. Values are on the scale given by the
#'   attribute \code{"scale"}: \code{"efficacy"} or \code{"HR"}.
#'
#' @details
#' Conditional on the total number of events, the experimental arm count is
#' binomial with event probability \eqn{p = HR\,r/(1 + HR\,r)} for
#' randomization ratio \eqn{r}. At each analysis, the repeated bounds with
#' one half in each tail are the smallest and largest values not rejected by
#' the exact sequential tests used by \code{\link{repeatedCIBinomialExact}()}:
#' the lower event count test and its mirror image, each with spending
#' function total one half. Exact bounds are not monotone in the candidate
#' value, so the bounds are convex hull endpoints. The sequential bounds are
#' the running maximum of the repeated lower bounds and the running minimum of
#' the repeated upper bounds, the values not rejected at any analysis so far,
#' as in \code{\link{sequentialCIBinomialExact}()}.
#'
#' The estimate is the midpoint of the bounds on the log hazard ratio scale,
#' following Liu and Anderson (2008). Under the binomial model the
#' probability that the sequential lower bound exceeds the true value, or the
#' upper bound falls below it, is at most the spending through that analysis
#' (at most one half). Because the data are discrete, the estimate is
#' approximately, not exactly, median unbiased.
#'
#' Unlike the normal case, the repeated estimate is not the conventional
#' estimate. With a single analysis it is the midpoint, on the log hazard
#' ratio scale, of the medians of the Beta\eqn{(x, n - x + 1)} and
#' Beta\eqn{(x + 1, n - x)} distributions. The repeated estimate does not
#' adjust for stopping that depends on the data; the sequential estimate
#' retains evidence from earlier analyses.
#'
#' With no events the estimate is \code{NA}. With all events in the control
#' arm (\code{x = 0}) the estimated hazard ratio is 0, and with all events in
#' the experimental arm it is infinite, as for the conventional estimate.
#' The estimate is intended for reporting; use the group sequential bounds for
#' decisions.
#'
#' @references
#' Liu Q and Anderson KM (2008). On adaptive extensions of group sequential
#' trials for clinical investigations. \emph{Journal of the American
#' Statistical Association}, 103(484), 1621--1630.
#'
#' @seealso \code{\link{sequentialMedianEstimate}()},
#'   \code{\link{repeatedCIBinomialExact}()},
#'   \code{\link{sequentialCIBinomialExact}()}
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
#' sequentialMedianEstimateBinomialExact(design, counts, x = c(12, 23, 38))
#' repeatedMedianEstimateBinomialExact(design, counts, x = c(12, 23, 38))
#'
#' # Hazard ratio scale with Pocock spending, as for harm monitoring
#' sequentialMedianEstimateBinomialExact(
#'   design, counts, x = c(12, 23, 38), sfu = sfLDPocock, scale = "HR"
#' )
#' }
sequentialMedianEstimateBinomialExact <- function(
    gsD,
    n.I = NULL,
    x = NULL,
    scale = c("efficacy", "HR"),
    tol = 1e-8,
    maxiter = 100,
    usTime = NULL,
    finalReview = NULL,
    sfu = NULL,
    sfupar = NULL) {
  scale <- match.arg(scale)
  out <- exactMedianEstimateRepeated(
    gsD = gsD, n.I = n.I, x = x, tol = tol, maxiter = maxiter,
    usTime = usTime, finalReview = finalReview, sfu = sfu, sfupar = sfupar
  )
  out$lower <- cummax(out$lower)
  out$upper <- cummin(out$upper)
  out$median_unbiased <- medianEstimateMidpoint(out$lower, out$upper)
  exactMedianEstimateToScale(out, scale)
}

#' @rdname sequentialMedianEstimateBinomialExact
#' @export
repeatedMedianEstimateBinomialExact <- function(
    gsD,
    n.I = NULL,
    x = NULL,
    scale = c("efficacy", "HR"),
    tol = 1e-8,
    maxiter = 100,
    usTime = NULL,
    finalReview = NULL,
    sfu = NULL,
    sfupar = NULL) {
  scale <- match.arg(scale)
  out <- exactMedianEstimateRepeated(
    gsD = gsD, n.I = n.I, x = x, tol = tol, maxiter = maxiter,
    usTime = usTime, finalReview = finalReview, sfu = sfu, sfupar = sfupar
  )
  exactMedianEstimateToScale(out, scale)
}

# Repeated bounds with one half in each tail, and their midpoint, on the log
# hazard ratio scale.
exactMedianEstimateRepeated <- function(
    gsD, n.I, x, tol, maxiter, usTime, finalReview, sfu, sfupar) {
  # Only the design, counts and search settings are validated here; the
  # confidence level of the bounds is fixed at one half per tail.
  observed <- validateExactSequentialCIInputs(
    gsD = gsD, n.I = n.I, x = x, conf.level = .5, tol = tol, maxiter = maxiter
  )
  n.I <- observed$n.I
  x <- observed$x
  log_hr <- function(p) stats::qlogis(p) - log(gsD$ratio)
  spend_at <- exactSpendFunction(
    gsD = gsD, n.I = n.I, spendingTime = usTime, finalReview = finalReview,
    sfu = sfu, sfupar = sfupar
  )
  target <- exactSpendTarget(spend_at(1 / 2))
  p_upper <- vapply(seq_along(x), function(j) {
    exactThetaSup(n.I, target, j, x[j], tol = tol, maxiter = maxiter)
  }, numeric(1))
  p_lower <- vapply(seq_along(x), function(j) {
    1 - exactThetaSup(n.I, target, j, n.I[j] - x[j], tol = tol, maxiter = maxiter)
  }, numeric(1))
  lower <- log_hr(p_lower)
  upper <- log_hr(p_upper)
  data.frame(
    Analysis = seq_along(x),
    n.I = n.I,
    x = x,
    spending_time = exactSpendingTime(
      gsD = gsD, n.I = n.I, spendingTime = usTime, finalReview = finalReview
    ),
    estimate = log_hr(ifelse(n.I > 0, x / n.I, NA_real_)),
    lower = lower,
    upper = upper,
    median_unbiased = medianEstimateMidpoint(lower, upper),
    stringsAsFactors = FALSE
  )
}

# Map log hazard ratios to the hazard ratio or efficacy (1 - HR) scale;
# efficacy decreases in the hazard ratio, so the bounds are exchanged.
exactMedianEstimateToScale <- function(out, scale) {
  if (scale == "HR") {
    out$estimate <- exp(out$estimate)
    out$lower <- exp(out$lower)
    out$upper <- exp(out$upper)
    out$median_unbiased <- exp(out$median_unbiased)
  } else {
    lower <- 1 - exp(out$upper)
    out$upper <- 1 - exp(out$lower)
    out$lower <- lower
    out$estimate <- 1 - exp(out$estimate)
    out$median_unbiased <- 1 - exp(out$median_unbiased)
  }
  attr(out, "scale") <- scale
  out
}
