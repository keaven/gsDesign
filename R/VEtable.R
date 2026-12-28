#' Summarize a vaccine or prevention efficacy design
#'
#' Reports approximate time-to-event or exact conditional binomial bounds,
#' cumulative error spending and cumulative power for vaccine efficacy (VE)
#' or prevention efficacy (PE).
#'
#' @param x A \code{\link{gsSurv}} plan with \code{test.type = 4}, or a
#'   \code{gsBinomialExact} design, usually from \code{\link{toBinomialExact}}.
#' @param ve Numeric vector of vaccine or prevention efficacy assumptions
#'   strictly between 0 and 1. Supply only the design alternative
#'   (\code{1 - x$hr}) for a survival plan. Exact designs accept one or
#'   more distinct values.
#' @param tteDesign For an exact table, an optional \code{gsSurv} plan
#'   with the same number of analyses, supplying time and enrollment.
#'   Defaults to the revised plan in \code{x$tteDesign} when
#'   \code{toBinomialExact()} searched for a target power.
#'   Omit when \code{x} is itself a survival plan.
#' @param ratio Experimental-to-control randomization ratio. For an exact
#'   table, defaults to the ratio in \code{tteDesign} if supplied, otherwise
#'   to \code{x$ratio}. For a survival plan, must match \code{x$ratio}.
#'
#' @return A \code{gsVETable} tibble with one row per analysis and a
#'   \code{method} attribute of \code{"approximate"} or \code{"exact"}.
#'   Both tables report total cases, efficacy at each bound, cumulative
#'   alpha and beta, and a cumulative power column for each value of
#'   \code{ve}. A survival plan supplies analysis times and expected
#'   enrollment rounded to the nearest participant. Only exact tables
#'   include experimental case cutoffs (\code{Success} and \code{Futility}).
#'   Use \code{\link[lt]{lt}()} to format the table.
#'
#' @details
#' The approximate table uses the supplied event counts and Z bounds
#' for a preventive effect (\code{0 < hr < hr0}).
#' Efficacy at each active bound is one minus the hazard ratio from
#' \code{\link{gsHR}}, using the plan's null hazard ratio and allocation.
#' Inactive bounds are shown as \code{NA}. Type 4 spends beta on
#' non-binding futility. Alpha ignores futility, while beta and power use
#' the plan's futility and efficacy crossing probabilities, respectively,
#' at the design alternative. Other survival test types and power evaluations
#' at a different hazard ratio are unsupported.
#'
#' The exact table converts each efficacy assumption to the probability
#' that a case occurs in the experimental group. Alpha ignores non-binding
#' futility. The \code{beta} column gives the cumulative probability of
#' crossing the upper case-count bound at the alternative. For exact types
#' 6 and 8 this is distinct from null spending on the lower or harm bound.
#' For a \code{targetPower} search the table uses the selected efficacy
#' rule at the planned event counts. See \code{x$minimumPower} and
#' \code{x$worstCaseEvents} for sensitivity to interim timing.
#'
#' To compare methods on the same schedule, call \code{\link{toInteger}}
#' once and use that plan for both tables. \code{VEtable()} itself does
#' not round event counts or recalculate boundaries.
#'
#' @seealso \code{\link{toBinomialExact}},
#'   \code{vignette("VaccineEfficacy")}
#'
#' @export
#'
#' @examples
#' plan <- toInteger(gsSurv(
#'   k = 4, test.type = 4, alpha = .025, beta = .17,
#'   timing = c(.2, .4, .6), ratio = 3, hr0 = .70, hr = .35,
#'   sfu = sfExponential, sfupar = .4, sfl = sfHSD, sflpar = 2.5,
#'   R = c(1, 1, 1, 3), gamma = c(2.5, 5, 7.5, 10),
#'   T = 12, minfup = 6, lambdaC = -log(.985) / 12, eta = -log(.95) / 12
#' ))
#' # Both tables use 22, 45, 67 and 112 cases.
#' VEtable(plan, ve = .65)
#' VEtable(toBinomialExact(plan), ve = c(.65, .75, .85), tteDesign = plan)
VEtable <- function(x, ve, tteDesign = NULL, ratio = NULL) {
  survival <- inherits(x, "gsSurv")
  if (!survival && !inherits(x, "gsBinomialExact")) {
    stop("VEtable: x must have class gsBinomialExact or gsSurv", call. = FALSE)
  }
  if (!is.numeric(ve) || length(ve) < 1 || any(!is.finite(ve)) ||
      any(ve <= 0 | ve >= 1) || anyDuplicated(ve)) {
    stop("VEtable: ve must contain unique finite values strictly between 0 and 1", call. = FALSE)
  }

  if (!survival && is.null(tteDesign)) tteDesign <- x$tteDesign
  if (survival) {
    if (!is.null(tteDesign)) {
      stop("VEtable: omit tteDesign when x is a gsSurv plan", call. = FALSE)
    }
    tteDesign <- x
  } else if (!is.null(tteDesign)) {
    if (!inherits(tteDesign, "gsSurv")) {
      stop("VEtable: tteDesign must have class gsSurv", call. = FALSE)
    }
    if (tteDesign$k != x$k) {
      stop("VEtable: tteDesign and x must have the same number of analyses", call. = FALSE)
    }
  }

  if (is.null(ratio)) {
    ratio <- if (!is.null(tteDesign)) tteDesign$ratio else x$ratio
  }
  if (!is.numeric(ratio) || length(ratio) != 1 || !is.finite(ratio) || ratio <= 0) {
    stop(
      "VEtable: ratio must be a finite positive scalar or available from x or tteDesign",
      call. = FALSE
    )
  }

  if (survival && !isTRUE(ratio == x$ratio)) {
    stop("VEtable: ratio must match the gsSurv plan", call. = FALSE)
  }

  plan <- tibble::tibble(Analysis = seq_len(x$k))
  if (!is.null(tteDesign)) {
    # Older gsSurv objects may store enrollment only by arm and stratum.
    if (is.null(tteDesign$N)) tteDesign <- gsSurvAddN(tteDesign)
    plan$Time <- tteDesign$T
    plan$N <- as.vector(round(tteDesign$N))
  }
  plan$Cases <- x$n.I

  bounds <- if (survival) veTableSurv(x, ve) else veTableExact(x, ve, ratio)
  out <- dplyr::bind_cols(plan, bounds)
  class(out) <- c("gsVETable", class(out))
  attr(out, "method") <- if (survival) "approximate" else "exact"
  if (!is.null(x$powerMethod)) attr(out, "powerMethod") <- x$powerMethod
  attr(out, "ve") <- ve
  attr(out, "alpha") <- x$alpha
  out
}

veTableSurv <- function(x, ve) {
  if (!isTRUE(x$test.type == 4)) {
    stop(
      "VEtable: gsSurv plans require test.type = 4 (non-binding beta spending)",
      call. = FALSE
    )
  }
  if (!isTRUE(x$hr0 > 0) || !is.finite(x$hr0) || !isTRUE(x$hr > 0 & x$hr < x$hr0)) {
    stop("VEtable: a survival plan requires 0 < hr < hr0", call. = FALSE)
  }
  if (length(ve) != 1L || abs(ve - (1 - x$hr)) > 1e-12 ||
      !isTRUE(all.equal(x$theta[2], x$delta)) ||
      (!is.null(x$hr1) && x$hr1 != x$hr)) {
    stop(
      "VEtable: gsSurv requires ve = 1 - x$hr and probabilities at the design alternative",
      call. = FALSE
    )
  }

  efficacy <- function(z) {
    active <- is.finite(z)
    value <- rep(NA_real_, x$k)
    value[active] <- 1 - gsHR(z[active], which(active), x, ratio = x$ratio)
    value
  }

  # The stored null probabilities can predate selective efficacy testing
  # or a change of bounds in gsSurvPower(). Evaluate the supplied bounds then.
  alpha <- x$falseposnb
  if (is.null(alpha) || any(!is.finite(x$upper$bound)) || inherits(x, "gsSurvPower")) {
    alpha <- gsprob(0, x$n.I, rep(-Inf, x$k), x$upper$bound, r = x$r)$probhi
  }
  out <- tibble::tibble(
    ve_efficacy = efficacy(x$upper$bound),
    ve_futility = efficacy(x$lower$bound),
    alpha = cumsum(alpha),
    beta = cumsum(x$lower$prob[, 2])
  )
  out[[paste0(ve * 100, "%")]] <- cumsum(x$upper$prob[, 2])
  out
}

veTableExact <- function(x, ve, ratio) {
  prob_experimental <- ratio / (ratio + 1 / (1 - ve))
  if (x$k == 1) {
    power <- stats::pbinom(x$lower$bound, x$n.I, prob_experimental)
    alpha <- stats::pbinom(x$lower$bound, x$n.I, x$theta[1])
  } else {
    power <- gsBinomialExact(
      k = x$k,
      theta = prob_experimental,
      n.I = x$n.I,
      a = x$lower$bound,
      b = x$upper$bound
    )$lower$prob
    power <- apply(power, 2, cumsum)

    alpha <- gsBinomialExact(
      k = x$k,
      theta = x$theta[1],
      n.I = x$n.I,
      a = x$lower$bound,
      b = x$n.I + 1
    )$lower$prob
  }
  power <- matrix(power, nrow = x$k, ncol = length(ve))
  colnames(power) <- paste0(ve * 100, "%")

  efficacy_at_bound <- function(bound) {
    value <- 1 - 1 / (ratio * (x$n.I / bound - 1))
    value[bound < 0 | bound > x$n.I] <- NA_real_
    value
  }

  out <- tibble::tibble(
    Success = x$lower$bound,
    Futility = x$upper$bound,
    ve_efficacy = efficacy_at_bound(x$lower$bound),
    ve_futility = efficacy_at_bound(x$upper$bound),
    alpha = as.vector(cumsum(alpha)),
    beta = as.vector(cumsum(x$upper$prob[, 2]))
  )

  if (!is.null(x$targetPower) && !is.null(x$testUpper)) {
    out$Success[!x$testUpper] <- NA_integer_
    out$ve_efficacy[!x$testUpper] <- NA_real_
  }

  # At skipped futility looks (testLower = FALSE) the exact futility bound is a
  # non-crossable carry-forward, so blank the futility bound and the efficacy at
  # that bound. lt() renders NA as an em dash. Beta spending stays numeric: it
  # is flat (no incremental spend) but still defined at a skipped look.
  if (!is.null(x$testLower)) {
    skip <- !x$testLower
    if (any(skip)) {
      out$Futility[skip] <- NA_integer_
      out$ve_futility[skip] <- NA_real_
    }
  }

  dplyr::bind_cols(out, tibble::as_tibble(power, .name_repair = "minimal"))
}
