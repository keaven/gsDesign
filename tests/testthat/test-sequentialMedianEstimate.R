mue_survival_design <- function(test.type = 6, events = c(12, 26, 40)) {
  args <- list(
    k = length(events), test.type = test.type, alpha = .025, sided = 1,
    astar = .1, targetEvents = events, lambdaC = .001, hr = .8, hr0 = 1,
    gamma = 100, R = 16, ratio = 1, eta = 0
  )
  if (test.type == 6) args$sfl <- sfLDPocock
  if (test.type == 8) {
    args <- c(args, list(sfharm = sfLDPocock, sfl = sfHSD, sflpar = -2))
  }
  do.call(gsSurvPower, args)
}

test_that("the harm paper's median unbiased estimates are reproduced", {
  # Reference values: gsHarmSpendingPaper, analysis/results/revision-median-estimate
  # (Liu and Anderson estimate, linear spending of one half, information D/4).
  design <- mue_survival_design()
  deaths <- c(12, 26, 40)
  experimental <- c(10, 18, 25)
  z <- (deaths / 2 - experimental) / sqrt(deaths / 4)
  out <- sequentialMedianEstimate(
    design, n.I = deaths, Z = z, sf = sfPower, sfpar = 1,
    spendingTime = deaths / 40
  )
  expect_equal(attr(out, "scale"), "HR")
  expect_equal(out$critical_value, c(1.03643338949379, 0.570261721718166, 0.142035859887185),
               tolerance = 1e-7)
  expect_equal(out$estimate, c(3.79366789468318, 2.15810553394845, 1.64872127070013),
               tolerance = 1e-7)
  expect_equal(out$lower, rep(2.08537404431097, 3), tolerance = 1e-7)
  expect_equal(out$upper, c(6.9013595591697, 2.69906608570564, 1.72446297412644),
               tolerance = 1e-7)
  expect_equal(out$median_unbiased, c(3.79366789468318, 2.37245913747962, 1.89635184673588),
               tolerance = 1e-7)

  balanced <- sequentialMedianEstimate(
    design, n.I = deaths, Z = rep(0, 3), sf = sfPower, sfpar = 1,
    spendingTime = deaths / 40
  )
  expect_equal(balanced$lower[1], 0.549698629981191, tolerance = 1e-7)
  expect_equal(balanced$upper[1], 1.81917862890475, tolerance = 1e-7)
  expect_equal(balanced$median_unbiased, rep(1, 3))
})

test_that("sequential bounds have the spending function's coverage", {
  design <- gsDesign(k = 4, test.type = 4, sfu = sfHSD, sfupar = -2)
  n.I <- design$n.I * c(.9, 1, 1.1, 1.05)
  out <- sequentialMedianEstimate(
    design, n.I = n.I, Z = c(.5, 1, 1.5, 2), conf.level = .9, scale = "theta"
  )
  timing <- pmin(n.I / max(design$n.I), 1)
  # L_j(mu) >= theta exactly when Z_i - theta sqrt(I_i) >= c_i(mu) at some i <= j.
  crossing <- gsProbability(
    k = 4, theta = 0, n.I = n.I, a = rep(-Inf, 4), b = out$critical_value
  )
  expect_equal(cumsum(crossing$upper$prob[, 1]), sfHSD(.5, timing, -2)$spend, tolerance = 1e-7)
  expect_equal(out$spending_time, timing)
  expect_equal(out$conf.level, rep(.9, 4))
  expect_true(all(out$conf.low <= out$lower + 1e-12))
  expect_true(all(out$conf.high >= out$upper - 1e-12))
})

test_that("the estimate is shift equivariant and antisymmetric", {
  # Together these give median unbiasedness at an analysis fixed in advance.
  design <- gsDesign(k = 3, test.type = 4, sfu = sfLDOF)
  n.I <- design$n.I
  z <- c(1.2, .4, 2.3)
  base <- sequentialMedianEstimate(design, n.I = n.I, Z = z, scale = "theta")
  for (theta in c(-.3, .2, 1)) {
    shifted <- sequentialMedianEstimate(
      design, n.I = n.I, Z = z + theta * sqrt(n.I), scale = "theta"
    )
    expect_equal(shifted$median_unbiased, base$median_unbiased + theta, tolerance = 1e-12)
    expect_equal(shifted$lower, base$lower + theta, tolerance = 1e-12)
  }
  mirrored <- sequentialMedianEstimate(design, n.I = n.I, Z = -z, scale = "theta")
  expect_equal(mirrored$median_unbiased, -base$median_unbiased, tolerance = 1e-12)
  expect_equal(mirrored$lower, -base$upper, tolerance = 1e-12)

  expect_equal(base$median_unbiased[1], base$estimate[1])
  expect_true(all(diff(base$lower) >= 0))
  expect_true(all(diff(base$upper) <= 0))
  # This path carries evidence from earlier analyses forward.
  expect_false(isTRUE(all.equal(base$median_unbiased, base$estimate)))
})

test_that("efficacy, harm and futility spending functions are selected", {
  design8 <- mue_survival_design(test.type = 8)
  args <- list(gsD = design8, n.I = c(12, 26, 40), Z = c(-1, -.5, -.8), scale = "theta")
  upper <- do.call(sequentialMedianEstimate, args)
  expect_equal(
    upper,
    do.call(sequentialMedianEstimate, c(args, list(sf = design8$upper$sf, sfpar = design8$upper$param)))
  )
  harm <- do.call(sequentialMedianEstimate, c(args, list(bound = "harm")))
  expect_equal(harm, do.call(sequentialMedianEstimate, c(args, list(sf = sfLDPocock))))
  expect_false(isTRUE(all.equal(harm$critical_value, upper$critical_value)))
  lower <- do.call(sequentialMedianEstimate, c(args, list(bound = "lower")))
  expect_equal(lower, do.call(sequentialMedianEstimate, c(args, list(sf = sfHSD, sfpar = -2))))

  # For type 6, harm uses the null spending lower bound.
  design6 <- mue_survival_design(test.type = 6)
  args6 <- list(gsD = design6, n.I = c(12, 26, 40), Z = c(-1, -.5, -.8))
  expect_equal(
    do.call(sequentialMedianEstimate, c(args6, list(bound = "harm"))),
    do.call(sequentialMedianEstimate, c(args6, list(bound = "lower")))
  )

  # Overriding the spending function does not modify the design.
  before <- design8
  do.call(sequentialMedianEstimate, c(args, list(sf = sfLDOF)))
  expect_identical(design8, before)

  wt <- gsDesign(k = 3, test.type = 2, sfu = "OF")
  expect_error(sequentialMedianEstimate(wt, Z = c(1, 2, 3)), "supply sf")
  expect_s3_class(sequentialMedianEstimate(wt, Z = c(1, 2, 3), sf = sfLDOF), "data.frame")
  expect_error(
    sequentialMedianEstimate(gsDesign(k = 3, test.type = 4), Z = 1, bound = "harm"),
    "test.type 5, 6, 7 or 8"
  )
  expect_error(
    sequentialMedianEstimate(gsDesign(k = 3, test.type = 1), Z = 1, bound = "lower"),
    "lower bound"
  )
})

test_that("analyses without new spending leave the bounds unchanged", {
  design <- gsDesign(k = 3, test.type = 1, sfu = sfLDPocock)
  out <- sequentialMedianEstimate(
    design, n.I = design$n.I, Z = c(1, 2.5, .5), spendingTime = c(.5, 1, 1.2),
    scale = "theta"
  )
  expect_equal(out$spending_time, c(.5, 1, 1))
  expect_equal(out$critical_value[3], Inf)
  expect_equal(out$lower[3], out$lower[2])
  expect_equal(out$upper[3], out$upper[2])
  expect_equal(out$median_unbiased[3], out$median_unbiased[2])

  none <- sequentialMedianEstimate(
    design, n.I = design$n.I[1:2], Z = c(1, 2), spendingTime = c(0, .5), scale = "theta"
  )
  expect_equal(c(none$lower[1], none$upper[1]), c(-Inf, Inf))
  expect_true(is.na(none$median_unbiased[1]))
  expect_true(is.finite(none$median_unbiased[2]))
})

test_that("natural scales follow gsBoundSummary()", {
  surv <- gsSurv(
    k = 3, test.type = 4, timing = c(.5, .75), lambdaC = log(2) / 12,
    hr = .7, eta = .01, gamma = 10, R = 12, T = 36, minfup = 24, ratio = 2
  )
  z <- c(1.5, 2, 2.4)
  hr <- sequentialMedianEstimate(surv, Z = z)
  expect_equal(hr$n.I, surv$n.I)
  expect_equal(hr$estimate, gsHR(z = z, i = 1:3, x = surv, ratio = 2))
  theta <- sequentialMedianEstimate(surv, Z = z, scale = "theta")
  # The hazard ratio decreases in theta, so the bounds exchange.
  expect_equal(hr$lower, gsHR(z = theta$upper * sqrt(surv$n.I), i = 1:3, x = surv, ratio = 2))
  expect_equal(hr$upper, gsHR(z = theta$lower * sqrt(surv$n.I), i = 1:3, x = surv, ratio = 2))

  rates <- gsDesign(k = 3, test.type = 4, n.fix = 400, delta1 = .1, delta0 = 0)
  delta <- sequentialMedianEstimate(rates, Z = z)
  expect_equal(attr(delta, "scale"), "delta")
  expect_equal(delta$estimate, gsDelta(z = z, i = 1:3, x = rates))
  delta_theta <- sequentialMedianEstimate(rates, Z = z, scale = "theta")
  expect_equal(delta$median_unbiased, gsDelta(z = delta_theta$median_unbiased * sqrt(rates$n.I), i = 1:3, x = rates))
})

test_that("inputs are validated", {
  design <- gsDesign(k = 3, test.type = 4)
  expect_error(sequentialMedianEstimate(list(), Z = 1), "class gsDesign")
  expect_error(sequentialMedianEstimate(design), "Z must be")
  expect_error(sequentialMedianEstimate(design, Z = c(1, NA)), "Z must be")
  expect_error(sequentialMedianEstimate(design, Z = 1:4), "n.I must be supplied")
  expect_error(sequentialMedianEstimate(design, n.I = c(20, 10), Z = 1:2), "increasing positive")
  expect_error(sequentialMedianEstimate(design, n.I = 10, Z = 1:2), "same length")
  expect_error(sequentialMedianEstimate(design, Z = 1, conf.level = 1), "conf.level")
  expect_error(sequentialMedianEstimate(design, Z = 1:2, spendingTime = c(.6, .4)), "non-decreasing")
  expect_error(sequentialMedianEstimate(design, Z = 1, sf = "sfLDOF"), "spending function")
  expect_equal(sequentialMedianEstimate(design, Z = 1:2)$n.I, design$n.I[1:2])
})

test_that("repeated estimates are the conventional estimate and give the sequential bounds", {
  design <- gsDesign(k = 4, test.type = 4, sfu = sfHSD, sfupar = -2)
  n.I <- design$n.I
  z <- c(1.2, .4, 2.3, 1.9)
  rep_theta <- repeatedMedianEstimate(design, Z = z, conf.level = .9, scale = "theta")
  seq_theta <- sequentialMedianEstimate(design, Z = z, conf.level = .9, scale = "theta")
  expect_equal(rep_theta$median_unbiased, rep_theta$estimate)
  expect_equal(rep_theta$upper - rep_theta$estimate, rep_theta$estimate - rep_theta$lower)
  expect_equal(seq_theta$lower, cummax(rep_theta$lower))
  expect_equal(seq_theta$upper, cummin(rep_theta$upper))
  expect_equal(seq_theta$conf.low, cummax(rep_theta$conf.low))
  expect_equal(seq_theta$conf.high, cummin(rep_theta$conf.high))

  # Repeated confidence bounds have simultaneous one-sided coverage equal to
  # the spending: some repeated lower bound exceeds theta exactly when
  # Z_i - theta sqrt(I_i) >= c_i(mu) for some i.
  c_level <- (rep_theta$estimate - rep_theta$conf.low) * sqrt(n.I)
  crossing <- gsProbability(k = 4, theta = 0, n.I = n.I, a = rep(-Inf, 4), b = c_level)
  expect_equal(cumsum(crossing$upper$prob[, 1]), sfHSD(.05, n.I / max(n.I), -2)$spend,
               tolerance = 1e-7)

  surv <- gsSurv(
    k = 3, test.type = 4, timing = c(.5, .75), lambdaC = log(2) / 12,
    hr = .7, eta = .01, gamma = 10, R = 12, T = 36, minfup = 24
  )
  hr <- repeatedMedianEstimate(surv, Z = c(1.5, 2, 2.4), conf.level = .9)
  expect_equal(attr(hr, "scale"), "HR")
  expect_true(all(hr$conf.low < hr$lower & hr$lower < hr$estimate))
  expect_true(all(hr$estimate < hr$upper & hr$upper < hr$conf.high))
})

test_that("repeated estimates are undefined at analyses without new spending", {
  design <- gsDesign(k = 3, test.type = 1, sfu = sfLDPocock)
  out <- repeatedMedianEstimate(
    design, Z = c(1, 2.5, .5), spendingTime = c(.5, 1, 1.2), scale = "theta"
  )
  expect_equal(c(out$lower[3], out$upper[3]), c(-Inf, Inf))
  expect_true(is.na(out$median_unbiased[3]))
  expect_equal(out$median_unbiased[1:2], out$estimate[1:2])
})
