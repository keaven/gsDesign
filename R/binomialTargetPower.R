# Search planned event totals, keeping the original enrollment model and
# information fractions. Never use observedEvents to change a planning target.
binomialTargetPower <- function(x, targetPower, maxEvents, usTime, lsTime, maxSpend,
                                astar_tracks_complement, powerMethod, eventTolerance) {
  if (!is.numeric(targetPower) || length(targetPower) != 1L ||
      !is.finite(targetPower) || targetPower <= 0 || targetPower >= 1) {
    stop("toBinomialExact: targetPower must be a number in (0, 1)", call. = FALSE)
  }
  if (!isTRUE(x$hr > 0 & x$hr < x$hr0) || !is.finite(x$hr0)) {
    stop("toBinomialExact: targetPower requires 0 < hr < hr0", call. = FALSE)
  }
  if (!is.function(x$upper$sf)) {
    stop("toBinomialExact: targetPower requires an efficacy spending function", call. = FALSE)
  }
  if (powerMethod == "repeatedCI" && (x$alpha >= .5 || 1 - 2 * x$alpha == 1)) {
    stop("toBinomialExact: repeatedCI requires 1 - 2 * alpha in (0, 1)", call. = FALSE)
  }
  if (powerMethod == "repeatedPValue" && (x$alpha < 1e-20 || x$alpha >= .9999)) {
    stop("toBinomialExact: repeatedPValue requires alpha in [1e-20, 0.9999)", call. = FALSE)
  }
  k <- x$k
  if (is.null(maxEvents)) maxEvents <- max(100, 2 * ceiling(x$n.I[k]))
  if (!is.numeric(maxEvents) || length(maxEvents) != 1L || !is.finite(maxEvents) ||
      maxEvents != floor(maxEvents) || maxEvents < k || maxEvents > .Machine$integer.max) {
    stop("toBinomialExact: maxEvents must be an integer at least as large as k", call. = FALSE)
  }

  # Explicit spending times stay fixed as the event fractions change.
  if (is.null(usTime)) usTime <- x$usTime
  if (is.null(lsTime)) lsTime <- x$lsTime
  usTime <- resolveSpendingTime(usTime, NULL, k, "usTime")
  lsTime <- resolveSpendingTime(lsTime, usTime, k, "lsTime")
  if (any(c(usTime, lsTime) > 1)) {
    stop("toBinomialExact: planned spending times cannot exceed 1", call. = FALSE)
  }
  if (maxSpend) {
    if (!is.null(usTime)) usTime[k] <- 1
    if (!is.null(lsTime)) lsTime[k] <- 1
  }
  x$usTime <- usTime
  if (x$test.type == 1) lsTime <- NULL
  x$lsTime <- lsTime
  ratio <- if (isInteger(x$ratio)) x$ratio else 0
  p0 <- x$hr0 * x$ratio / (1 + x$hr0 * x$ratio)
  p1 <- x$hr * x$ratio / (1 + x$hr * x$ratio)

  # A failed calibration cannot simply be skipped when claiming a minimum.
  evaluate <- function(counts) {
    tryCatch({
      plan <- integerDesignBounds(x, counts)
      plan$hr <- x$hr
      plan$hr0 <- x$hr0
      plan$ratio <- x$ratio
      exact <- binomialExactDesign(
        plan, NULL, x$alpha, usTime, lsTime, maxSpend,
        astar_tracks_complement, active_upper = plan$testUpper
      )
      if (powerMethod != "boundary") {
        exact <- binomialInferenceDesign(exact, plan, powerMethod, targetPower)
      }
      list(design = exact, plan = plan, power = sum(exact$lower$prob[, 2]))
    }, error = function(e) {
      stop(
        "toBinomialExact: cannot establish the minimum. Calibration failed at ",
        paste(counts, collapse = ", "), " events. ", conditionMessage(e), call. = FALSE
      )
    })
  }

  for (events in seq.int(k, maxEvents)) {
    # Even a most powerful randomized test using all events can reject
    # only up to the null alpha quantile. Including the entire mass at
    # that cutoff gives a conservative upper bound on sequential power.
    cutoff <- stats::qbinom(x$alpha, events, p0)
    if (stats::pbinom(cutoff, events, p1) < targetPower) next

    counts <- integerSurvCounts(x, events)
    planned <- evaluate(counts)
    if (planned$power < targetPower) next
    worst <- binomialTimingMinimum(
      counts, eventTolerance, planned$power, targetPower, evaluate
    )
    if (worst$power < targetPower) next

    exact <- planned$design
    exact$powerMethod <- powerMethod
    exact$eventTolerance <- eventTolerance
    exact$targetPower <- targetPower
    exact$achievedPower <- planned$power
    exact$minimumPower <- worst$power
    exact$worstCaseEvents <- worst$counts
    exact$nSchedules <- worst$n
    exact$tteDesign <- integerDesignEnrollment(x, planned$plan, ratio, roundUpFinal = TRUE)
    return(exact)
  }
  stop(
    "toBinomialExact: no design reached targetPower = ", targetPower,
    " through maxEvents = ", maxEvents, " with powerMethod = ", powerMethod,
    " and eventTolerance = ", eventTolerance, ". Increase maxEvents or revise the design.",
    call. = FALSE
  )
}

# Visit eligible schedules one at a time. The planned schedule was checked
# first. A single failure suffices to rule out a candidate final total.
binomialTimingMinimum <- function(counts, tolerance, planned, target, evaluate) {
  worst <- list(power = planned, counts = counts, n = 1L)
  k <- length(counts)
  if (tolerance == 0 || k == 1L) return(worst)

  visit <- function(i, schedule) {
    if (i == k) {
      if (all(schedule == counts)) return(TRUE)
      power <- evaluate(schedule)$power
      worst$n <<- worst$n + 1L
      if (power < worst$power) {
        worst$counts <<- schedule
        worst$power <<- power
      }
      return(power >= target)
    }
    previous <- if (i == 1L) 0 else schedule[i - 1L]
    first <- max(previous + 1, counts[i] - tolerance)
    last <- min(counts[k] - (k - i), counts[i] + tolerance)
    for (value in seq.int(first, last)) {
      schedule[i] <- value
      if (!visit(i + 1L, schedule)) return(FALSE)
    }
    TRUE
  }
  visit(1L, counts)
  worst
}

# Inference uses only efficacy reviews. Restore skipped looks afterward by
# carrying the preceding count cutoff forward, initially -1.
binomialInferenceDesign <- function(exact, plan, method, targetPower) {
  active <- which(exact$testUpper)
  counts <- exact$n.I[active]
  spend <- exactSpendFunction(plan, counts, spendingTime = exact$usTime[active])
  alpha <- exact$alpha
  if (method == "repeatedCI") alpha <- (1 - (1 - 2 * alpha)) / 2
  target <- exactSpendTarget(spend(alpha))
  theta <- exact$theta[1]
  a <- exactLowerBoundPath(counts, theta, target)$a
  expand <- function(a) c(-1, a)[1L + cumsum(exact$testUpper)]

  # Both inversions can only tighten the point-null cutoffs. If their
  # upper bound on power already fails, avoid the more expensive inversion.
  direct <- binomialReplaceEfficacy(exact, expand(a))
  if (sum(direct$lower$prob[, 2]) < targetPower) return(direct)

  if (method == "repeatedCI") {
    # The confidence limit is monotone in the observed count, even when
    # inversion in the null parameter has gaps.
    for (j in seq_along(a)) {
      while (a[j] >= 0) {
        upper <- exactThetaSup(counts, target, j, a[j], tol = 1e-8, maxiter = 100L)
        if (efficacyFromEventProbability(upper, plan$ratio) > 1 - plan$hr0) break
        a[j] <- a[j] - 1L
      }
    }
  } else {
    a <- exactAlphaSup(
      counts, theta, spend, x = NULL, lo = 1e-20, hi = .9999,
      tol = 1e-8, maxiter = 100L, cutoffAlpha = alpha
    )
  }
  binomialReplaceEfficacy(direct, expand(a))
}

# Retain the original futility and harm decisions. Recompute all crossing
# probabilities and expected event counts for the selected efficacy rule.
binomialReplaceEfficacy <- function(exact, a) {
  if (all(exact$lower$bound == a)) return(exact)
  updated <- if (exact$test.type == 8) {
    gsBinomialExactHarm(
      exact$theta, exact$n.I, a, exact$futility$bound, exact$harm$bound,
      exact$testLower, exact$testHarm
    )
  } else {
    gsBinomialExact(exact$k, exact$theta, exact$n.I, a, exact$upper$bound)
  }
  exact[names(updated)] <- updated
  exact
}
