# At the lower Clopper-Pearson limit, the right tail is alpha/2. The
# opposite tail through k - 1 is the largest no greater than this tail
# (equality at k is handled by the jump below). As p increases, the first
# acceptance occurs either at a crossing of the smooth tail sum or at
# the jump where k enters the opposite tail. Beyond that jump the sum
# may fall again, so searching the full acceptability function can miss
# the outer limit. Reflect this calculation for the upper limit.
blakerLowerLimit <- function(x, n, alpha) {
  if (x == 0) {
    return(0)
  }
  lower <- stats::qbeta(alpha / 2, x, n - x + 1)
  upper <- stats::qbeta(alpha, x, n - x + 1)
  k <- stats::qbinom(alpha / 2, n, lower)
  crossing <- function(p) {
    right <- stats::pbinom(x - 1, n, p, lower.tail = FALSE)
    max(
      right + stats::pbinom(k - 1, n, p) - alpha,
      right - stats::pbinom(k, n, p)
    )
  }
  if (crossing(lower) >= 0) {
    return(lower)
  }
  if (crossing(upper) <= 0) {
    return(upper)
  }

  # Round outward within numerical tolerance so reflected limits that
  # should coincide cannot leave a gap in coverage.
  tol <- 1e-15
  root <- stats::uniroot(
    crossing,
    c(lower, upper),
    tol = tol,
    check.conv = TRUE
  )$root
  max(lower, root - 2 * tol)
}

# For counts a through b, find the left or right endpoint of the set of p
# where the band has coverage >= 1 - alpha. Its mass is unimodal in p.
# Differentiation equates the Bin(n - 1, p) masses at a - 1 and b at the
# mode. Work with the excluded tails for accuracy at small alpha.
bscBandEndpoint <- function(a, b, n, alpha, left) {
  if (a > b) {
    return(Inf)
  }
  if (a == 0) {
    return(if (left) 0 else stats::qbeta(alpha, b + 1, n - b))
  }
  if (b == n) {
    return(
      if (left) stats::qbeta(alpha, a, n - a + 1, lower.tail = FALSE) else 1
    )
  }

  mode <- stats::plogis(
    (lchoose(n - 1, a - 1) - lchoose(n - 1, b)) / (b - a + 1)
  )
  excess <- function(p) {
    stats::pbinom(a - 1, n, p) +
      stats::pbinom(b, n, p, lower.tail = FALSE) -
      alpha
  }
  if (excess(mode) > 0) {
    return(Inf)
  }
  bracket <- if (left) c(0, mode) else c(mode, 1)
  stats::uniroot(excess, bracket, tol = 1e-14, check.conv = TRUE)$root
}

# Construct the Blyth-Still-Casella family directly in order of increasing
# p. The current acceptance band is a:b. Dropping a sets its upper limit,
# adding b + 1 sets its lower limit, and shifting the band sets both.
# Reflect each transition to obtain the other half of the family. Store
# each shared endpoint once per side to preserve ties at machine precision.
bscBinomialLimits <- function(n, alpha) {
  lower <- upper <- numeric(n + 1)
  upper[n + 1] <- 1
  a <- b <- 0
  earliest <- 0
  while (a + b < n) {
    # Shorten the band as soon as the remaining counts suffice.
    drop <- bscBandEndpoint(a + 1, b, n, alpha, left = TRUE)
    if (drop <= 0.5) {
      upper[a + 1] <- drop
      lower[n - a + 1] <- 1 - drop
      earliest <- drop
      a <- a + 1
      next
    }

    end <- bscBandEndpoint(a, b, n, alpha, left = FALSE)
    start <- bscBandEndpoint(a + 1, b + 1, n, alpha, left = TRUE)
    if (end >= 0.5 || start <= end) {
      # Where both bands work, use the midpoint of the overlap subject
      # to count ordering and symmetry. For successive ties, carry the
      # earliest allowed transition forward, not the chosen midpoint.
      earliest <- max(earliest, start)
      point <- if (a + b + 1 == n) 0.5 else (earliest + min(end, 0.5)) / 2
      upper[a + 1] <- point
      lower[n - a + 1] <- 1 - point
      a <- a + 1
    } else {
      # The bands do not overlap. Add a count before dropping one.
      earliest <- point <- end
    }
    b <- b + 1
    lower[b + 1] <- point
    upper[n - b + 1] <- 1 - point
  }
  cbind(lower, upper)
}
