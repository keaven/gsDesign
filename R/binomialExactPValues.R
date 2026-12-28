#' Exact binomial repeated p-values for a group sequential design
#'
#' Computes repeated p-values for the exact binomial design implied by a
#' [gsSurv()] object. The p-value at analysis `j` is the largest local
#' one-sided alpha level at which the observed experimental arm event count
#' does not cross the exact lower efficacy bound at that analysis; the count
#' crosses at every larger level. Non-binding futility and harm bounds are
#' ignored for the Type I error calculation.
#'
#' Because probability left unspent by an integer bound is carried forward,
#' exact bounds need not be monotone in alpha: a count can cross at one level
#' and not at a larger one. The p-value is the upper end of the levels without
#' a crossing, found by tracing every change in the bounds over `interval`.
#' Thus a p-value at or below a level implies a crossing at that level, while
#' a crossing at a level can occur with a larger p-value. The prespecified
#' boundary, not the p-value, governs the decision at the design level.
#'
#' @param gsD A `gsSurv` object with non-binding `test.type` 1, 4, 6, or 8.
#' @param n.I Non-decreasing non-negative integer total event counts at
#'   completed reviews. Zero events and unchanged counts between reviews are
#'   allowed. If `NULL`, the planned integer event counts from
#'   `toInteger(gsD)` are used.
#' @param x Integer experimental arm event counts at the reviews in `n.I`.
#'   These must be non-decreasing and cannot increase by more than `n.I`.
#' @param usTime Optional non-decreasing spending times (length of `n.I`)
#'   in `[0, 1]` (larger values are set to 1) for the upper (efficacy)
#'   spending function, for example elapsed calendar time over the planned
#'   final calendar time. If `NULL` (default), spending uses
#'   `min(n.I / planned final events, 1)`, where planned final events are
#'   `gsD$maxn.IPlan` if available, otherwise `max(gsD$n.I)`. Use the original
#'   planned denominator, not a realized future final count or time.
#' @param finalReview Optional integer index of the scheduled final review.
#'   Spending time is set to 1 at that review and any later ones, so the
#'   remaining spending is a target there (discreteness can leave achieved
#'   spending below it). Only the scheduled final review triggers this; the
#'   last supplied review or an earlier boundary crossing does not. This is
#'   the analog of `maxSpend` in [toBinomialExact()]. If `NULL` (default),
#'   no override is applied.
#' @param sfu,sfupar Optional spending function and parameter for the
#'   inference spending, replacing `gsD$upper$sf` and `gsD$upper$param`
#'   without modifying `gsD`. If `sfu` is given without `sfupar`, the
#'   parameter is `NULL`.
#' @param interval Search interval for the p-values. As in [sequentialPValue()],
#'   values outside this interval are truncated to the nearest endpoint.
#' @param tol Relative tolerance on the alpha scale for locating each change
#'   in the exact bounds.
#' @param maxiter Maximum number of bisection iterations for locating each
#'   change in the exact bounds.
#' @param check Logical. If `TRUE`, checks the monotonicity of the alpha-indexed
#'   integer efficacy bounds on a coarse grid and warns if it is violated.
#'   Non-monotone bounds do not invalidate the p-values (see Details).
#'
#' @return A data frame with one row per completed analysis containing:
#' \describe{
#'   \item{`Analysis`}{Analysis index.}
#'   \item{`n.I`}{Total events at analysis.}
#'   \item{`x`}{Observed experimental arm events.}
#'   \item{`repeated_p_value`}{Repeated p-value for the analysis.}
#'   \item{`bound_at_repeated_p_value`}{Integer efficacy bound at the repeated p-value.}
#' }
#'
#' @seealso [sequentialPValueBinomialExact()], [sequentialPValue()],
#'   [toBinomialExact()], [gsBinomialExact()]
#'
#' @examples
#' x <- gsSurv(
#'   k = 3, test.type = 4, alpha = 0.025, beta = 0.1, timing = c(0.45, 0.7),
#'   sfu = sfHSD, sfupar = -4, sfl = sfLDOF, sflpar = 0,
#'   lambdaC = 0.001, hr = 0.3, hr0 = 0.7, eta = 5e-04,
#'   gamma = 10, R = 16, T = 24, minfup = 8, ratio = 3
#' )
#' counts <- toBinomialExact(x)$n.I
#' \donttest{
#' repeatedPValueBinomialExact(gsD = x, n.I = counts, x = c(12, 23, 38))
#' }
#' @export
repeatedPValueBinomialExact <- function(
    gsD,
    n.I = NULL,
    x = NULL,
    interval = c(1e-20, 0.9999),
    tol = 1e-8,
    maxiter = 100,
    check = FALSE,
    usTime = NULL,
    finalReview = NULL,
    sfu = NULL,
    sfupar = NULL) {
  if (!inherits(gsD, "gsSurv")) {
    stop("gsD must be an object of class gsSurv", call. = FALSE)
  }
  if (!(gsD$test.type %in% c(1, 4, 6, 8))) {
    stop("gsD$test.type must be 1, 4, 6, or 8", call. = FALSE)
  }
  if (is.null(x)) {
    stop("x must contain observed experimental arm event counts", call. = FALSE)
  }
  if (!is.numeric(x) || any(!is.finite(x)) || any(x != floor(x))) {
    stop("x must be a numeric vector of non-negative integers", call. = FALSE)
  }
  x <- as.integer(x)
  if (any(x < 0)) {
    stop("x must be non-negative", call. = FALSE)
  }
  if (length(x) == 0) {
    stop("x must contain at least 1 analysis", call. = FALSE)
  }

  if (is.null(n.I)) {
    n.I <- toInteger(gsD)$n.I
  }
  if (!is.numeric(n.I) || any(!is.finite(n.I)) || any(n.I != floor(n.I))) {
    stop("n.I must be a numeric vector of non-decreasing non-negative integers", call. = FALSE)
  }
  n.I <- as.integer(n.I)
  if (length(n.I) != length(x)) {
    stop("n.I and x must have the same length", call. = FALSE)
  }
  if (length(n.I) == 0 || any(n.I < 0)) {
    stop("n.I must be a non-decreasing vector of non-negative integers", call. = FALSE)
  }
  if (any(x > n.I)) {
    stop("x cannot exceed n.I", call. = FALSE)
  }
  validateExactCountHistory(n.I = n.I, x = x)
  if (!is.numeric(interval) || length(interval) != 2 ||
      any(!is.finite(interval)) || min(interval) <= 0 || max(interval) >= 1 ||
      diff(sort(interval)) <= 0) {
    stop("interval must contain 2 distinct values strictly between 0 and 1", call. = FALSE)
  }
  interval <- sort(interval)
  if (!is.numeric(tol) || length(tol) != 1 || !is.finite(tol) || tol <= 0) {
    stop("tol must be a positive scalar", call. = FALSE)
  }
  if (!is.numeric(maxiter) || length(maxiter) != 1 || !is.finite(maxiter) ||
      maxiter < 1 || maxiter != floor(maxiter)) {
    stop("maxiter must be a positive integer", call. = FALSE)
  }
  maxiter <- as.integer(maxiter)

  cache <- new.env(parent = emptyenv())
  lower_bound <- function(alpha) {
    key <- format(alpha, digits = 17)
    if (exists(key, envir = cache, inherits = FALSE)) {
      return(get(key, envir = cache, inherits = FALSE))
    }
    b <- binomialExactLowerBound(
      gsD = gsD,
      n.I = n.I,
      alpha = alpha,
      spendingTime = usTime,
      finalReview = finalReview,
      sfu = sfu,
      sfupar = sfupar
    )
    assign(key, b, envir = cache)
    b
  }

  if (isTRUE(check)) {
    grid <- sort(unique(c(interval, seq(interval[1], interval[2], length.out = 25))))
    bmat <- t(vapply(grid, lower_bound, numeric(length(n.I))))
    nonmonotone <- apply(bmat, 2, function(z) any(diff(z) < 0))
    if (any(nonmonotone)) {
      warning(
        "Exact binomial efficacy bounds were not monotone in alpha on the check grid ",
        "for analysis/analyses: ",
        paste(which(nonmonotone), collapse = ", "),
        call. = FALSE
      )
    }
  }

  spend_at <- exactSpendFunction(
    gsD = gsD,
    n.I = n.I,
    spendingTime = usTime,
    finalReview = finalReview,
    sfu = sfu,
    sfupar = sfupar
  )
  p0 <- gsD$hr0 * gsD$ratio / (1 + gsD$hr0 * gsD$ratio)
  pval <- exactAlphaSup(
    n.I = n.I,
    theta = p0,
    spend_at = spend_at,
    x = x,
    lo = interval[1],
    hi = interval[2],
    tol = tol,
    maxiter = maxiter
  )

  data.frame(
    Analysis = seq_along(x),
    n.I = n.I,
    x = x,
    repeated_p_value = pval,
    bound_at_repeated_p_value = vapply(pval, lower_bound, numeric(length(n.I)))[
      cbind(seq_along(x), seq_along(x))
    ],
    stringsAsFactors = FALSE
  )
}

#' Exact lower efficacy bounds for a binomial group sequential design
#'
#' Computes the alpha-indexed exact lower tail event count efficacy bounds used
#' by [repeatedPValueBinomialExact()]. This helper intentionally ignores
#' non-binding futility and harm bounds and avoids the normal theory design checks in
#' [gsDesign()], since very small alpha values may be needed while searching
#' for exact p-values. Total event counts may be zero or unchanged between
#' reviews, and spending may be flat.
#'
#' @param gsD A `gsSurv` object with non-binding `test.type` 1, 4, 6, or 8.
#' @param n.I Non-decreasing non-negative integer total event counts at
#'   reviews.
#' @param alpha Local one-sided Type I error level.
#' @param fullSpendFinal Logical scalar. If `TRUE`, force spending time to 1 at
#'   the last review (while keeping earlier timings based on
#'   `n.I / maxn.IPlan`).
#' @param spendingTime Optional upper spending time vector (length equal to
#'   `length(n.I)`) used directly for alpha spending. If `NULL`, spending time
#'   is derived from `n.I / maxn.IPlan`.
#' @param finalReview Optional integer index of the scheduled final review.
#'   Spending time is set to 1 at and after this review only.
#' @param sfu,sfupar Optional spending function and parameter replacing
#'   `gsD$upper$sf` and `gsD$upper$param`.
#'
#' @return Integer lower efficacy bounds.
#' @keywords internal
#' @noRd
binomialExactLowerBound <- function(
    gsD,
    n.I,
    alpha,
    fullSpendFinal = FALSE,
    spendingTime = NULL,
    finalReview = NULL,
    sfu = NULL,
    sfupar = NULL) {
  if (!inherits(gsD, "gsSurv")) {
    stop("gsD must be an object of class gsSurv", call. = FALSE)
  }
  if (!(gsD$test.type %in% c(1, 4, 6, 8))) {
    stop("gsD$test.type must be 1, 4, 6, or 8", call. = FALSE)
  }
  if (!is.numeric(alpha) || length(alpha) != 1 || !is.finite(alpha) ||
      alpha <= 0 || alpha >= 1) {
    stop("alpha must be a scalar strictly between 0 and 1", call. = FALSE)
  }
  if (!is.logical(fullSpendFinal) || length(fullSpendFinal) != 1 || is.na(fullSpendFinal)) {
    stop("fullSpendFinal must be TRUE or FALSE", call. = FALSE)
  }
  if (!is.numeric(n.I) || any(!is.finite(n.I)) || any(n.I != floor(n.I))) {
    stop("n.I must be a numeric vector of non-decreasing non-negative integers", call. = FALSE)
  }
  n.I <- as.integer(n.I)
  if (length(n.I) == 0 || any(n.I < 0) || any(diff(n.I) < 0)) {
    stop("n.I must be a non-decreasing vector of non-negative integers", call. = FALSE)
  }
  p0 <- gsD$hr0 * gsD$ratio / (1 + gsD$hr0 * gsD$ratio)
  spend_at <- exactSpendFunction(
    gsD = gsD,
    n.I = n.I,
    spendingTime = spendingTime,
    finalReview = finalReview,
    sfu = sfu,
    sfupar = sfupar,
    fullSpendFinal = fullSpendFinal
  )
  exactLowerBoundPath(n.I, p0, exactSpendTarget(spend_at(alpha)))$a
}

#' Cumulative inference spending as a function of total alpha
#'
#' @return A function of `alpha` returning cumulative spending, clipped to
#'   `[0, alpha]`, at each review.
#' @keywords internal
#' @noRd
exactSpendFunction <- function(
    gsD,
    n.I,
    spendingTime = NULL,
    finalReview = NULL,
    sfu = NULL,
    sfupar = NULL,
    fullSpendFinal = FALSE) {
  timing <- exactSpendingTime(
    gsD = gsD,
    n.I = n.I,
    spendingTime = spendingTime,
    finalReview = finalReview
  )
  if (isTRUE(fullSpendFinal)) {
    timing[length(timing)] <- 1
  }
  sf <- if (is.null(sfu)) gsD$upper$sf else sfu
  param <- if (is.null(sfu) && is.null(sfupar)) gsD$upper$param else sfupar
  function(alpha) {
    spend <- sf(alpha = alpha, t = timing, param = param)$spend
    pmin(pmax(spend, 0), alpha)
  }
}

# Crossing limits used when selecting integer bounds.
exactSpendTarget <- function(spend) spend * (1 + 1e-10) + .Machine$double.xmin

# Add `dn` binomial(theta) increments to a count distribution.
exactAdvance <- function(dist, dn, theta) {
  if (dn == 0) {
    return(dist)
  }
  step <- stats::dbinom(0:dn, size = dn, prob = theta)
  m <- length(dist)
  out <- numeric(m + dn)
  if (m <= dn + 1) {
    for (y in which(dist > 0)) {
      idx <- y + 0:dn
      out[idx] <- out[idx] + dist[y] * step
    }
  } else {
    for (d in 0:dn) {
      idx <- seq_len(m) + d
      out[idx] <- out[idx] + dist * step[d + 1]
    }
  }
  out
}

#' Exact lower bounds at one null event probability
#'
#' At each review, the bound is the largest count, at least the previous
#' bound, whose cumulative crossing probability is within `target`.
#'
#' @return A list with integer bounds `a` and `nxt`, the cumulative crossing
#'   probability if each bound were one larger (`Inf` if not available).
#' @keywords internal
#' @noRd
exactLowerBoundPath <- function(n.I, theta, target) {
  k <- length(n.I)
  dist <- 1
  n_prev <- 0L
  spent <- 0
  a <- rep(-1L, k)
  nxt <- rep(Inf, k)
  a_prev <- -1L
  for (j in seq_len(k)) {
    dist <- exactAdvance(dist, n.I[j] - n_prev, theta)
    n_prev <- n.I[j]
    amax <- n.I[j] - 1L
    cross <- spent + cumsum(dist)
    candidates <- seq.int(a_prev, amax)
    total <- ifelse(candidates < 0, spent, cross[pmax(candidates, 0) + 1])
    valid <- candidates[total <= target[j]]
    a[j] <- if (length(valid) > 0) max(valid) else a_prev
    if (a[j] + 1L <= amax) {
      nxt[j] <- cross[a[j] + 2L]
    }
    if (a[j] >= 0) {
      crossed <- seq_len(a[j] + 1)
      spent <- spent + sum(dist[crossed])
      dist[crossed] <- 0
    }
    a_prev <- a[j]
  }
  list(a = a, nxt = nxt)
}

# Cumulative crossing probability through the last review for fixed bounds;
# uses the same operations as exactLowerBoundPath().
exactCrossingProb <- function(n.I, a, theta) {
  k <- length(n.I)
  dist <- 1
  n_prev <- 0L
  spent <- 0
  for (j in seq_len(k)) {
    dist <- exactAdvance(dist, n.I[j] - n_prev, theta)
    n_prev <- n.I[j]
    if (j == k) {
      return(if (a[j] < 0) spent else (spent + cumsum(dist))[a[j] + 1])
    }
    if (a[j] >= 0) {
      crossed <- seq_len(a[j] + 1)
      spent <- spent + sum(dist[crossed])
      dist[crossed] <- 0
    }
  }
}

#' Largest null event probability at which a count is not rejected
#'
#' Exact bounds are piecewise constant in the null event probability
#' `theta`, but need not be monotone: probability left unspent by an integer
#' bound is carried forward, so a jump in an earlier bound can lower a later
#' one. This returns `sup{theta : a_j(theta) < count}` (the convex hull
#' endpoint of the non-rejected values) by tracing every bound change between
#' a point below which `count` is never rejected and a point above which it
#' is always rejected.
#'
#' @return Numeric value in `[0, 1]`.
#' @keywords internal
#' @noRd
exactThetaSup <- function(n.I, target, j, count, tol, maxiter) {
  nj <- n.I[j]
  if (count >= nj) {
    return(1)
  }
  eps <- sqrt(.Machine$double.eps)
  nn <- n.I[seq_len(j)]
  tt <- target[seq_len(j)]
  if (exactLowerBoundPath(nn, 1 - eps, tt)$a[j] < count) {
    return(1)
  }
  # Below `from`, P(X_j <= count) exceeds the cumulative limit at review j.
  from <- stats::qbeta(tt[j], count + 1, nj - count, lower.tail = FALSE)
  from <- min(max(from * (1 - 1e-8), eps), 1 - eps)
  # Above `to`, count is a valid bound at some review i <= j using only that
  # review's incremental limit, so the bound at review j is at least count.
  inc <- diff(c(0, tt))
  to <- 1 - eps
  for (i in seq_len(j)) {
    if (inc[i] > 0 && count <= nn[i] - 1) {
      bi <- stats::qbeta(inc[i], count + 1, nn[i] - count, lower.tail = FALSE)
      to <- min(to, bi * (1 + 1e-8))
    }
  }
  to <- min(max(to, from), 1 - eps)

  theta <- from
  a <- exactLowerBoundPath(nn, theta, tt)$a
  sup <- from
  events <- rep(NA_real_, j)
  for (step in seq_len(100L * (sum(nn) + j))) {
    for (i in which(is.na(events))) {
      events[i] <- exactThetaEvent(nn, a, i, tt, theta, to, tol, maxiter)
    }
    nxt <- min(events)
    if (a[j] < count) {
      sup <- if (is.finite(nxt)) nxt else to
    }
    if (!is.finite(nxt) || nxt <= theta) {
      break
    }
    theta <- nxt
    a_new <- exactLowerBoundPath(nn, theta, tt)$a
    changed <- which(a_new != a)
    if (length(changed) > 0) {
      events[seq.int(min(changed), j)] <- NA_real_
    }
    events[!is.na(events) & events <= theta] <- NA_real_
    a <- a_new
  }
  sup
}

# Smallest theta in (from, to] at which bound i increases, given bounds a at
# from (Inf if none); crossing probabilities decrease in theta.
exactThetaEvent <- function(n.I, a, i, target, from, to, tol, maxiter) {
  cand <- a[i] + 1L
  if (cand > n.I[i] - 1L) {
    return(Inf)
  }
  ni <- n.I[seq_len(i)]
  ai <- c(a[seq_len(i - 1)], cand)
  invalid <- function(theta) exactCrossingProb(ni, ai, theta) > target[i]
  if (invalid(to)) {
    return(Inf)
  }
  lo <- from
  hi <- to
  if (!invalid(lo)) {
    return(min(to, lo + tol))
  }
  for (iter in seq_len(maxiter)) {
    if (hi - lo <= tol) {
      break
    }
    mid <- (lo + hi) / 2
    if (invalid(mid)) lo <- mid else hi <- mid
  }
  hi
}

#' Largest alpha at which counts are not rejected
#'
#' Traces every change of the exact bounds as total alpha increases from
#' `lo` to `hi` at null event probability `theta`. Bounds need not be
#' monotone in alpha. For each review `j`, returns the supremum of alpha in
#' `[lo, hi]` with `x[j]` above the bound (or `lo` if there is none).
#'
#' With `cutoffAlpha`, return the largest count at each review whose
#' repeated p-value is at most that level. This uses the same path as the
#' p-values and avoids repeating the search for different counts.
#'
#' @return Numeric vector of repeated p-values or count cutoffs.
#' @keywords internal
#' @noRd
exactAlphaSup <- function(n.I, theta, spend_at, x, lo, hi, tol, maxiter,
                          cutoffAlpha = NULL) {
  k <- length(n.I)
  target_at <- function(alpha) exactSpendTarget(spend_at(alpha))
  target_hi <- target_at(hi)
  event <- function(i, need, from) {
    if (!is.finite(need) || target_hi[i] < need) {
      return(Inf)
    }
    left <- log(from)
    right <- log(hi)
    for (iter in seq_len(maxiter)) {
      if ((right - left) <= log1p(tol)) {
        break
      }
      mid <- (left + right) / 2
      if (target_at(exp(mid))[i] >= need) right <- mid else left <- mid
    }
    exp(right)
  }
  alpha <- lo
  path <- exactLowerBoundPath(n.I, theta, target_at(alpha))
  pval <- rep(lo, k)
  if (!is.null(cutoffAlpha)) cutoff <- n.I
  events <- rep(NA_real_, k)
  for (step in seq_len(100L * (sum(n.I) + k))) {
    for (i in which(is.na(events))) {
      events[i] <- event(i, path$nxt[i], alpha)
    }
    nxt <- min(events)
    if (is.null(cutoffAlpha)) {
      accepted <- x > path$a
      pval[accepted] <- if (is.finite(nxt)) nxt else hi
    } else if (nxt > cutoffAlpha) {
      # A count must cross throughout every interval above cutoffAlpha.
      cutoff <- pmin(cutoff, path$a)
    }
    if (!is.finite(nxt) || nxt <= alpha) {
      break
    }
    alpha <- nxt
    path_new <- exactLowerBoundPath(n.I, theta, target_at(alpha))
    changed <- which(path_new$a != path$a)
    if (length(changed) > 0) {
      events[seq.int(min(changed), k)] <- NA_real_
    }
    events[!is.na(events) & events <= alpha] <- NA_real_
    path <- path_new
  }
  if (is.null(cutoffAlpha)) pval else cutoff
}

#' Spending times for exact binomial inference
#'
#' Event-based by default (`n.I` over planned final events, capped at 1).
#' An explicit non-decreasing clock is capped at 1. The optional scheduled
#' final review sets time 1 at and after that review only.
#'
#' @return Numeric spending times in `[0, 1]`.
#' @keywords internal
#' @noRd
exactSpendingTime <- function(gsD, n.I, spendingTime = NULL, finalReview = NULL) {
  k <- length(n.I)
  if (is.null(spendingTime)) {
    planned <- if (!is.null(gsD$maxn.IPlan)) gsD$maxn.IPlan else max(gsD$n.I)
    if (!is.numeric(planned) || length(planned) != 1 ||
        !is.finite(planned) || planned <= 0) {
      planned <- max(gsD$n.I)
    }
    timing <- pmin(n.I / planned, 1)
  } else {
    if (!is.numeric(spendingTime) || any(!is.finite(spendingTime))) {
      stop("spendingTime must be a numeric vector", call. = FALSE)
    }
    if (length(spendingTime) != k) {
      stop("spendingTime must have the same length as n.I", call. = FALSE)
    }
    if (any(spendingTime < 0) || any(diff(spendingTime) < 0)) {
      stop("spendingTime must be non-decreasing and non-negative", call. = FALSE)
    }
    timing <- pmin(as.numeric(spendingTime), 1)
  }
  if (!is.null(finalReview)) {
    if (!is.numeric(finalReview) || length(finalReview) != 1 ||
        !is.finite(finalReview) || finalReview != floor(finalReview) ||
        finalReview < 1 || finalReview > k) {
      stop("finalReview must be NULL or an integer from 1 to the number of reviews",
           call. = FALSE)
    }
    timing[seq.int(finalReview, k)] <- 1
  }
  timing
}

#' Check that experimental counts form a feasible history
#' @noRd
validateExactCountHistory <- function(n.I, x) {
  if (any(diff(n.I) < 0)) {
    stop("n.I must be a non-decreasing vector of non-negative integers", call. = FALSE)
  }
  if (any(diff(x) < 0)) {
    stop("x must be non-decreasing", call. = FALSE)
  }
  if (any(diff(x) > diff(n.I))) {
    stop("x cannot increase by more than the increase in n.I", call. = FALSE)
  }
  invisible(TRUE)
}

#' Exact binomial sequential p-value for a group sequential design
#'
#' Computes the sequential p-value as the minimum repeated p-value over
#' completed analyses, using [repeatedPValueBinomialExact()].
#'
#' @inheritParams repeatedPValueBinomialExact
#'
#' @return A single numeric one-sided sequential p-value.
#' @seealso [repeatedPValueBinomialExact()], [sequentialPValue()]
#'
#' @examples
#' x <- gsSurv(
#'   k = 3, test.type = 4, alpha = 0.025, beta = 0.1, timing = c(0.45, 0.7),
#'   sfu = sfHSD, sfupar = -4, sfl = sfLDOF, sflpar = 0,
#'   lambdaC = 0.001, hr = 0.3, hr0 = 0.7, eta = 5e-04,
#'   gamma = 10, R = 16, T = 24, minfup = 8, ratio = 3
#' )
#' counts <- toBinomialExact(x)$n.I
#' \donttest{
#' sequentialPValueBinomialExact(gsD = x, n.I = counts, x = c(12, 23, 38))
#' }
#' @export
sequentialPValueBinomialExact <- function(
    gsD,
    n.I = NULL,
    x = NULL,
    interval = c(1e-20, 0.9999),
    tol = 1e-8,
    maxiter = 100,
    check = FALSE,
    usTime = NULL,
    finalReview = NULL,
    sfu = NULL,
    sfupar = NULL) {
  min(
    repeatedPValueBinomialExact(
      gsD = gsD,
      n.I = n.I,
      x = x,
      interval = interval,
      tol = tol,
      maxiter = maxiter,
      check = check,
      usTime = usTime,
      finalReview = finalReview,
      sfu = sfu,
      sfupar = sfupar
    )$repeated_p_value
  )
}
