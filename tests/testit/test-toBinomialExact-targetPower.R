# Vaccine design in #408.
vaccine_power_plan <- function() {
  gsSurv(
    k = 4, test.type = 4, alpha = .025, beta = .17,
    timing = c(.2, .4, .6), ratio = 3, hr0 = .70, hr = .35,
    sfu = sfExponential, sfupar = .4, sfl = sfHSD, sflpar = 2.5,
    R = c(1, 1, 1, 3), gamma = c(2.5, 5, 7.5, 10),
    T = 12, minfup = 6, lambdaC = -log(.985) / 12, eta = -log(.95) / 12
  )
}

assert("targetPower revises the exact event schedule and the matching enrollment plan", {
  x <- vaccine_power_plan()
  original <- toInteger(x)
  exact <- toBinomialExact(x, targetPower = 1 - x$beta)
  plan <- exact$tteDesign
  (inherits(exact, "gsBinomialExactSpending"))
  (inherits(plan, "gsSurv"))
  (all.equal(original$n.I, c(22, 45, 67, 112)))
  (all.equal(round(original$N[4]), 21144))
  (all.equal(exact$n.I, c(21, 41, 62, 103)))
  (exact$maxn.IPlan == 103)
  (all.equal(exact$usTime, exact$n.I / 103))
  (exact$lsTime %==% exact$usTime)
  (exact$targetPower == .83)
  (abs(exact$achievedPower - .83467805) < 1e-8)
  (exact$achievedPower == sum(exact$lower$prob[, 2]))
  (plan$n.I %==% exact$n.I)
  (plan$ratio == 3 && plan$T[4] == 12 && plan$minfup == 6)
  (all.equal(as.vector(plan$R), as.vector(x$R)))
  (all.equal(plan$gamma / sum(plan$gamma), x$gamma / sum(x$gamma)))
  (abs(plan$N[4] - 19448) < 1e-6)
  (all(diff(plan$T) > 0))
  expected <- rowSums(plan$eDC + plan$eDE)
  (expected[4] + .01 >= 103)
  (expected[4] * (plan$N[4] - 4) / plan$N[4] + .01 < 103)
  (max(abs(expected / expected[4] - exact$n.I / 103)) < x$tol)
  tbl <- VEtable(exact, ve = .65)
  (tbl$Time %==% plan$T)
  (tbl$N %==% as.vector(round(plan$N)))
  (tbl$Cases %==% plan$n.I)
  (all(tbl$alpha <= sfExponential(.025, exact$usTime, .4)$spend + 1e-12))
  (abs(tbl$alpha[4] - .02099142) < 1e-8)
  (all.equal(tbl, VEtable(exact, .65, tteDesign = plan)))
  (all.equal(toBinomialExact(plan)$lower, exact$lower))
})

# Independent reference for this type 4 example. Propagate the whole count
# distribution by convolution, dropping only efficacy stops under H0 and
# dropping both kinds of stops under H1. No asymptotic starting cutoffs.
vaccine_reference_power <- function(total) {
  counts <- c(round(c(.2, .4, .6) * total), total)
  for (i in 1:3) counts[i] <- min(total - 4 + i, max(i, counts[i]))
  alpha <- sfExponential(.025, counts / total, .4)$spend
  beta <- sfHSD(.17, counts / total, 2.5)$spend
  null <- alt <- 1
  spent <- futile <- power <- 0
  for (i in 1:4) {
    n <- counts[i]
    m <- n + 1 - length(null)
    advance <- function(mass, p) {
      convolve(mass, rev(dbinom(0:m, m, p)), type = "open")
    }
    null <- advance(null, 2.1 / 3.1)
    alt <- advance(alt, 1.05 / 2.05)
    success <- spent + cumsum(null) <= alpha[i]
    stop_high <- !success & (futile + rev(cumsum(rev(alt))) <= beta[i])
    power <- power + sum(alt[success])
    spent <- spent + sum(null[success])
    futile <- futile + sum(alt[stop_high])
    null[success] <- 0
    alt[success | stop_high] <- 0
  }
  power
}

if (not_cran) assert("no smaller feasible event count achieves 83% despite nonmonotone power", {
  totals <- 4:112
  power <- vapply(totals, vaccine_reference_power, numeric(1))
  (min(totals[power >= .83]) == 103)
  (max(power[totals < 103]) < .83)
  (abs(power[totals == 103] - .83467805) < 1e-8)
  (power[totals == 96] > power[totals == 97])
  (power[totals == 104] > power[totals == 105])
  (has_error(toBinomialExact(vaccine_power_plan(), targetPower = .83, maxEvents = 102),
             "maxEvents = 102"))
})

assert("fixed exact planning increases an underpowered event target", {
  x <- gsSurv(k = 1, hr = .3, hr0 = .7, ratio = 1)
  original <- toBinomialExact(x)
  (sum(original$lower$prob[, 2]) < .9)
  exact <- toBinomialExact(x, targetPower = .9, maxEvents = 69)
  n <- 1:69
  a <- qbinom(x$alpha, n, .7 / 1.7) - 1
  powers <- pbinom(a, n, .3 / 1.3)
  (exact$n.I == 69 && exact$n.I == min(n[powers >= .9]))
  (abs(exact$achievedPower - powers[69]) < 1e-12)
  (exact$tteDesign$N > toInteger(x)$N)
  (has_error(toBinomialExact(x, targetPower = .9, maxEvents = 68), "maxEvents = 68"))
})

assert("planning retains spending overrides and active looks", {
  x <- gsSurv(
    k = 3, test.type = 4, testUpper = c(TRUE, FALSE, TRUE),
    testLower = c(FALSE, TRUE, TRUE), hr = .3, hr0 = .7, ratio = 3
  )
  exact <- toBinomialExact(x, targetPower = .8, usTime = c(.2, .6), lsTime = c(.4, .7))
  (all.equal(exact$usTime, c(.2, .6, 1)))
  (all.equal(exact$lsTime, c(.4, .7, 1)))
  (exact$tteDesign$upper$sTime %==% exact$usTime)
  (exact$tteDesign$lower$sTime %==% exact$lsTime)
  (exact$upper$prob[1, 2] == 0)
  (exact$lower$prob[2, 2] == 0)
  tbl <- VEtable(exact, .7)
  (is.na(tbl$Success[2]) && is.na(tbl$Futility[1]))
  (tbl$alpha[1] == tbl$alpha[2])
  (tbl$beta[1] == 0)
  (exact$achievedPower >= .8)
})

assert("planning respects nonbinding test types, the null and the allocation", {
  for (type in c(1, 4, 6, 8)) {
    x <- gsSurv(k = 2, test.type = type, hr = .2, hr0 = .7, ratio = 3)
    exact <- toBinomialExact(x, targetPower = .9)
    (exact$test.type == type)
    (all.equal(exact$theta, c(2.1 / 3.1, .6 / 1.6)))
    (exact$achievedPower >= .9)
    (exact$achievedPower == sum(exact$lower$prob[, 2]))
    (all(diff(exact$n.I) > 0))
    (all.equal(exact$lower, toBinomialExact(exact$tteDesign)$lower))
  }
})

assert("small candidate totals allow a one-case stop and no paths after adjacent cutoffs", {
  y <- gsBinomialExact(k = 2, theta = .2, n.I = c(2, 4), a = c(0, 1), b = c(1, 2))
  (max(abs(y$lower$prob[, 1] - c(.64, 0))) < 1e-14)
  (max(abs(y$upper$prob[, 1] - c(.36, 0))) < 1e-14)
  (abs(y$en - 2) < 1e-14)
  x <- gsSurv(k = 2, ratio = .5, hr = .05, hr0 = .7)
  exact <- toBinomialExact(x, targetPower = .9)
  (all.equal(exact$n.I, c(10, 20)))
  (exact$achievedPower >= .9)
})

assert("planning preserves specified spending times and accepts a new alpha", {
  x <- gsSurv(k = 2, hr = .2, hr0 = .7, ratio = 3, usTime = .3, lsTime = .4)
  y <- toBinomialExact(x, targetPower = .9, alpha = .02)
  (all.equal(y$usTime, c(.3, 1)))
  (all.equal(y$lsTime, c(.4, 1)))
  (y$alpha == .02 && y$tteDesign$alpha == .02)
  (all(VEtable(y, .8)$alpha <= sfHSD(.02, y$usTime, x$upper$param)$spend + 1e-12))
  (all.equal(toBinomialExact(y$tteDesign, usTime = .3, lsTime = .4)$lower, y$lower))
})

assert("targetPower is opt-in and separate from analysis-time updates", {
  x <- gsSurv(k = 2, hr = .2, hr0 = .7, ratio = 3)
  for (events in list(NULL, c(10, 30))) {
    old <- toBinomialExact(x, observedEvents = events)
    explicit <- toBinomialExact(x, observedEvents = events, targetPower = NULL)
    (is.null(old$tteDesign) && is.null(old$achievedPower))
    old$call <- explicit$call <- NULL
    (old %==% explicit)
  }
  for (p in list(0, 1, NA_real_, Inf, TRUE, c(.8, .9))) {
    (has_error(toBinomialExact(x, targetPower = p), "targetPower"))
  }
  for (m in list(1, 3.5, Inf, NA_real_, c(2, 5))) {
    (has_error(toBinomialExact(x, targetPower = .9, maxEvents = m), "maxEvents"))
  }
  (has_error(toBinomialExact(x, maxEvents = 20), "requires targetPower"))
  (has_error(toBinomialExact(x, observedEvents = c(10, 30), targetPower = .9), "observedEvents"))
  (has_error(toBinomialExact(x, usTime = c(.7, .5), targetPower = .9), "usTime"))
  (has_error(toBinomialExact(gsSurv(hr = 1.5), targetPower = .9), "hr0"))
})

assert("timing tolerance checks all eligible schedules at the same final total", {
  x <- gsSurv(k = 2, hr = .2, hr0 = .7, ratio = 3)
  for (method in c("boundary", "repeatedCI", "repeatedPValue")) {
    fit <- toBinomialExact(x, targetPower = .8, powerMethod = method, eventTolerance = 1)
    (fit$powerMethod %==% method)
    (fit$eventTolerance == 1 && fit$nSchedules == 3)
    (all.equal(fit$n.I, c(12, 24)))
    (all.equal(fit$worstCaseEvents, c(11, 24)))
    (fit$minimumPower >= .8 && fit$minimumPower < fit$achievedPower)
    (abs(fit$minimumPower - .8506482) < 1e-7)
    (abs(fit$achievedPower - .8530292) < 1e-7)
    (fit$achievedPower == sum(fit$lower$prob[, 2]))
  }
  # Even an interval wider than the whole trial cannot duplicate a look
  # or move the final analysis.
  wide <- toBinomialExact(x, targetPower = .5, eventTolerance = 50)
  (wide$nSchedules == wide$n.I[2] - 1)
  (wide$worstCaseEvents[2] == wide$n.I[2])
  fixed <- toBinomialExact(gsSurv(k = 1, hr = .3), targetPower = .8,
                           eventTolerance = 1, powerMethod = "repeatedCI")
  (fixed$nSchedules == 1 && fixed$minimumPower == fixed$achievedPower)
})

assert("the two inversion rules can require different final event counts", {
  x <- gsSurv(k = 3, hr = .3, hr0 = .7, ratio = 3, timing = c(.6, .9),
              sfu = sfExponential, sfupar = .4)
  ci <- toBinomialExact(x, targetPower = .38, powerMethod = "repeatedCI")
  pv <- toBinomialExact(x, targetPower = .38, powerMethod = "repeatedPValue")
  (all.equal(ci$n.I, c(10, 15, 17)))
  (all.equal(pv$n.I, c(11, 17, 19)))
  (has_match(lt(VEtable(ci, .7))$header$subtitle, "repeated confidence intervals"))
  (has_match(lt(VEtable(pv, .7))$header$subtitle, "repeated p-values"))
  (ci$lower$bound[3] == 7)
  path <- c(5, 6, 7)
  (repeatedCIBinomialExact(ci$tteDesign, ci$n.I, path)$conf.low[3] > .30)
  (repeatedPValueBinomialExact(ci$tteDesign, ci$n.I, path)$repeated_p_value[3] > .025)
  (has_error(toBinomialExact(x, targetPower = .38, powerMethod = "repeatedPValue",
                             maxEvents = 18), "maxEvents = 18"))
})

assert("the power rule uses active efficacy reviews and explicit spending times", {
  x <- gsSurv(k = 3, hr = .2, hr0 = .7, ratio = 3,
              testUpper = c(FALSE, TRUE, TRUE), testLower = c(TRUE, FALSE, TRUE))
  fit <- toBinomialExact(x, targetPower = .7, eventTolerance = 1,
                         powerMethod = "repeatedCI", usTime = c(.2, .5))
  (fit$nSchedules == 9)
  (all.equal(fit$usTime, c(.2, .5, 1)))
  (fit$lower$prob[1, 2] == 0 && fit$upper$prob[2, 2] == 0)
  active <- fit$testUpper
  limits <- repeatedCIBinomialExact(fit$tteDesign, fit$n.I[active],
                                    fit$lower$bound[active], usTime = fit$usTime[active])
  (all(limits$conf.low > .3))
})

if (not_cran) assert("the four-look vaccine plan protects all 27 timing combinations", {
  x <- vaccine_power_plan()
  nominal <- toBinomialExact(x, targetPower = .83)
  (nominal$nSchedules == 1 && nominal$minimumPower == nominal$achievedPower)
  (nominal$powerMethod %==% "boundary")
  (nominal$worstCaseEvents %==% nominal$n.I)
  (has_error(toBinomialExact(x, targetPower = .83, eventTolerance = 1, maxEvents = 105),
             "maxEvents = 105"))
  safe <- toBinomialExact(x, targetPower = .83, eventTolerance = 1)
  (all.equal(safe$n.I, c(21, 42, 64, 106)))
  (safe$nSchedules == 27)
  (round(safe$tteDesign$N[4]) == 20012)
  (abs(safe$achievedPower - .8457741) < 1e-7)
  (abs(safe$minimumPower - .8330599) < 1e-7)
  schedules <- as.matrix(expand.grid(20:22, 41:43, 63:65, 106))
  powers <- apply(schedules, 1, function(events) {
    design <- toBinomialExact(safe$tteDesign, observedEvents = unname(events))
    sum(design$lower$prob[, 2])
  })
  (abs(min(powers) - safe$minimumPower) < 1e-12)
  (all.equal(safe$worstCaseEvents, unname(schedules[which.min(powers), ])))
  ci <- toBinomialExact(x, targetPower = .83, eventTolerance = 1, powerMethod = "repeatedCI")
  (ci$n.I %==% safe$n.I)
  (abs(ci$minimumPower - safe$minimumPower) < 1e-12)
})

if (not_cran) assert("local alpha .005 requires an extra case with repeated inference", {
  x <- vaccine_power_plan()
  raw <- toBinomialExact(x, alpha = .005, targetPower = .83)
  (raw$n.I[4] == 136 && raw$lower$bound[4] == 77)
  (abs(raw$achievedPower - .8308624) < 1e-7)
  path <- c(13, 25, 42, 77)
  ci <- repeatedCIBinomialExact(raw$tteDesign, raw$n.I, path, conf.level = .99)
  pv <- repeatedPValueBinomialExact(raw$tteDesign, raw$n.I, path)
  (abs(ci$conf.low[4] - .2986364) < 1e-6)
  (abs(pv$repeated_p_value[4] - .00515416) < 1e-8)
  tighter <- gsBinomialExact(4, raw$theta[2], raw$n.I, c(7, 24, 41, 76), raw$upper$bound)
  (abs(sum(tighter$lower$prob) - .8125239) < 1e-7)
  for (method in c("repeatedCI", "repeatedPValue")) {
    fit <- toBinomialExact(x, alpha = .005, targetPower = .83, powerMethod = method)
    (all.equal(fit$n.I, c(27, 55, 82, 137)))
    (all.equal(fit$lower$bound, c(7, 24, 41, 77)))
    (abs(fit$achievedPower - .8308806) < 1e-7)
    (abs(VEtable(fit, .65)$`65%`[4] - fit$achievedPower) < 1e-12)
    direct <- toBinomialExact(fit$tteDesign)
    (direct$upper$bound %==% fit$upper$bound)
    (direct$lower$bound[3] == 42)
    for (extra in 0:1) {
      path <- fit$lower$bound + extra
      reject <- if (method == "repeatedCI") {
        repeatedCIBinomialExact(fit$tteDesign, fit$n.I, path, conf.level = .99)$conf.low > .3
      } else {
        repeatedPValueBinomialExact(fit$tteDesign, fit$n.I, path)$repeated_p_value <= .005
      }
      (all(reject == (extra == 0)))
    }
  }
})

assert("the additional planning options require a target and valid inputs", {
  x <- gsSurv(k = 2, hr = .2, hr0 = .7)
  (has_error(toBinomialExact(x, eventTolerance = 1), "targetPower"))
  (has_error(toBinomialExact(x, powerMethod = "repeatedCI"), "targetPower"))
  (has_error(toBinomialExact(x, targetPower = .8, powerMethod = "invalid")))
  (has_error(toBinomialExact(x, targetPower = .8, powerMethod = "repeatedCI", alpha = .5),
             "repeatedCI"))
  (has_error(toBinomialExact(x, targetPower = .8, powerMethod = "repeatedPValue", alpha = 1e-21),
             "repeatedPValue"))
  for (value in list(-1, .5, NA_real_, Inf, TRUE, "1", c(1, 2))) {
    (has_error(toBinomialExact(x, targetPower = .8, eventTolerance = value), "eventTolerance"))
  }
})
