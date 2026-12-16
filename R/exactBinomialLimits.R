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
  crossing_lower <- crossing(lower)
  if (crossing_lower >= 0) {
    return(lower)
  }
  crossing_upper <- crossing(upper)
  if (crossing_upper <= 0) {
    return(upper)
  }

  # Round outward within numerical tolerance so reflected limits that
  # should coincide cannot leave a gap in coverage.
  tol <- 1e-15
  root <- gsUniroot(
    crossing,
    c(lower, upper),
    f.lower = crossing_lower,
    f.upper = crossing_upper,
    tol = tol,
    check.conv = TRUE
  )$root
  max(lower, root - 2 * tol)
}

# Casella (1986) refinement with the endpoint rule implemented in rbscCI
# by Shimeng Huang and Keith Winstein. Nan Xiao compared the endpoint
# conventions, provided an R prototype and checked it against StatXact output
# (https://github.com/keaven/gsDesign/pull/393#issuecomment-7688239720).
#
# Start with Clopper-Pearson, then raise each lower limit in descending
# count order and lower the reflected upper limit in tandem. Rows
# correspond to counts 0 through n.
bscBinomialLimits <- function(n, alpha) {
  lower <- c(0, stats::qbeta(alpha / 2, 1:n, n:1))
  upper <- 1 - rev(lower)

  # When count k stops covering p, the remaining counts are j through
  # k - 1 until the next upper limit. Sum excluded tails for small alpha.
  noncoverage <- function(p) {
    stats::pbinom(j - 1, n, p) +
      stats::pbinom(k - 1, n, p, lower.tail = FALSE)
  }

  for (k in n:1) {
    p <- lower[k + 1]
    mirror <- n - k
    j <- findInterval(p, upper)
    while (j < k && noncoverage(p) <= alpha) {
      # The reflected limit moves towards p, so the two meet at 1/2.
      barrier <- if (j == mirror) 0.5 else upper[j + 1]
      if (noncoverage(barrier) > alpha) {
        # The mass of a fixed count band is unimodal. Bisect to the
        # last feasible point, retaining the side that preserves coverage.
        while (barrier - p > 1e-14 * barrier) {
          mid <- (p + barrier) / 2
          if (noncoverage(mid) < alpha) {
            p <- mid
          } else {
            barrier <- mid
          }
        }
        lower[k + 1] <- p
        upper[mirror + 1] <- 1 - p
        break
      }

      # Reuse both existing endpoints exactly to preserve ties under
      # reflection. Advance farther only if coverage holds without j.
      p <- barrier
      lower[k + 1] <- p
      upper[mirror + 1] <- lower[n - j + 1]
      j <- j + 1
    }
  }
  cbind(lower, upper)
}
