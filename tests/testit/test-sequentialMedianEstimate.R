mue_survival_design <- function(test.type = 6, events = c(12, 26, 40)) {
  args <- list(
    k = length(events),
    test.type = test.type,
    alpha = .025,
    sided = 1,
    astar = .1,
    targetEvents = events,
    lambdaC = .001,
    hr = .8,
    hr0 = 1,
    gamma = 100,
    R = 16,
    ratio = 1,
    eta = 0
  )
  if (test.type == 6) {
    args$sfl <- sfLDPocock
  }
  if (test.type == 8) {
    args <- c(args, list(sfharm = sfLDPocock, sfl = sfHSD, sflpar = -2))
  }
  do.call(gsSurvPower, args)
}

assert("the harm paper's median unbiased estimates are reproduced", {
  # Reference values: gsHarmSpendingPaper, analysis/results/revision-median-estimate
  # (Liu and Anderson estimate, linear spending of one half, information D/4).
  design <- mue_survival_design()
  deaths <- c(12, 26, 40)
  experimental <- c(10, 18, 25)
  z <- (deaths / 2 - experimental) / sqrt(deaths / 4)
  out <- sequentialMedianEstimate(
    design,
    n.I = deaths,
    Z = z,
    sf = sfPower,
    sfpar = 1,
    spendingTime = deaths / 40
  )
  (attr(out, "scale") %==% "HR")
  (all.equal(
    out$critical_value,
    c(1.03643338949379, 0.570261721718166, 0.142035859887185),
    tolerance = 1e-7
  ))
  (all.equal(
    out$estimate,
    c(3.79366789468318, 2.15810553394845, 1.64872127070013),
    tolerance = 1e-7
  ))
  (all.equal(out$lower, rep(2.08537404431097, 3), tolerance = 1e-7))
  (all.equal(
    out$upper,
    c(6.9013595591697, 2.69906608570564, 1.72446297412644),
    tolerance = 1e-7
  ))
  (all.equal(
    out$median_unbiased,
    c(3.79366789468318, 2.37245913747962, 1.89635184673588),
    tolerance = 1e-7
  ))

  balanced <- sequentialMedianEstimate(
    design,
    n.I = deaths,
    Z = rep(0, 3),
    sf = sfPower,
    sfpar = 1,
    spendingTime = deaths / 40
  )
  (all.equal(balanced$lower[1], 0.549698629981191, tolerance = 1e-7))
  (all.equal(balanced$upper[1], 1.81917862890475, tolerance = 1e-7))
  (all.equal(balanced$median_unbiased, rep(1, 3)))
})

assert("sequential bounds have the spending function's coverage", {
  design <- gsDesign(k = 4, test.type = 4, sfu = sfHSD, sfupar = -2)
  n.I <- design$n.I * c(.9, 1, 1.1, 1.05)
  out <- sequentialMedianEstimate(
    design,
    n.I = n.I,
    Z = c(.5, 1, 1.5, 2),
    conf.level = .9,
    scale = "theta"
  )
  timing <- pmin(n.I / max(design$n.I), 1)
  # L_j(mu) >= theta exactly when Z_i - theta sqrt(I_i) >= c_i(mu) at some i <= j.
  crossing <- gsProbability(
    k = 4,
    theta = 0,
    n.I = n.I,
    a = rep(-Inf, 4),
    b = out$critical_value
  )
  (all.equal(
    cumsum(crossing$upper$prob[, 1]),
    sfHSD(.5, timing, -2)$spend,
    tolerance = 1e-7
  ))
  (all.equal(out$spending_time, timing))
  (all.equal(out$conf.level, rep(.9, 4)))
  (all(out$conf.low <= out$lower + 1e-12))
  (all(out$conf.high >= out$upper - 1e-12))
})

assert("the estimate is shift equivariant and antisymmetric", {
  # Together these give median unbiasedness at an analysis fixed in advance.
  design <- gsDesign(k = 3, test.type = 4, sfu = sfLDOF)
  n.I <- design$n.I
  z <- c(1.2, .4, 2.3)
  base <- sequentialMedianEstimate(design, n.I = n.I, Z = z, scale = "theta")
  for (theta in c(-.3, .2, 1)) {
    shifted <- sequentialMedianEstimate(
      design,
      n.I = n.I,
      Z = z + theta * sqrt(n.I),
      scale = "theta"
    )
    (all.equal(
      shifted$median_unbiased,
      base$median_unbiased + theta,
      tolerance = 1e-12
    ))
    (all.equal(shifted$lower, base$lower + theta, tolerance = 1e-12))
  }
  mirrored <- sequentialMedianEstimate(
    design,
    n.I = n.I,
    Z = -z,
    scale = "theta"
  )
  (all.equal(
    mirrored$median_unbiased,
    -base$median_unbiased,
    tolerance = 1e-12
  ))
  (all.equal(mirrored$lower, -base$upper, tolerance = 1e-12))

  (all.equal(base$median_unbiased[1], base$estimate[1]))
  (all(diff(base$lower) >= 0))
  (all(diff(base$upper) <= 0))
  # This path carries evidence from earlier analyses forward.
  (!isTRUE(all.equal(base$median_unbiased, base$estimate)))
})

assert("efficacy, harm and futility spending functions are selected", {
  design8 <- mue_survival_design(test.type = 8)
  args <- list(
    gsD = design8,
    n.I = c(12, 26, 40),
    Z = c(-1, -.5, -.8),
    scale = "theta"
  )
  upper <- do.call(sequentialMedianEstimate, args)
  (all.equal(
    upper,
    do.call(
      sequentialMedianEstimate,
      c(args, list(sf = design8$upper$sf, sfpar = design8$upper$param))
    )
  ))
  harm <- do.call(sequentialMedianEstimate, c(args, list(bound = "harm")))
  (all.equal(
    harm,
    do.call(sequentialMedianEstimate, c(args, list(sf = sfLDPocock)))
  ))
  (!isTRUE(all.equal(harm$critical_value, upper$critical_value)))
  lower <- do.call(sequentialMedianEstimate, c(args, list(bound = "lower")))
  (all.equal(
    lower,
    do.call(sequentialMedianEstimate, c(args, list(sf = sfHSD, sfpar = -2)))
  ))

  # For type 6, harm uses the null spending lower bound.
  design6 <- mue_survival_design(test.type = 6)
  args6 <- list(gsD = design6, n.I = c(12, 26, 40), Z = c(-1, -.5, -.8))
  (all.equal(
    do.call(sequentialMedianEstimate, c(args6, list(bound = "harm"))),
    do.call(sequentialMedianEstimate, c(args6, list(bound = "lower")))
  ))

  # Overriding the spending function does not modify the design.
  before <- design8
  do.call(sequentialMedianEstimate, c(args, list(sf = sfLDOF)))
  (design8 %==% before)

  wt <- gsDesign(k = 3, test.type = 2, sfu = "OF")
  (has_error(sequentialMedianEstimate(wt, Z = c(1, 2, 3)), "supply sf"))
  (inherits(
    sequentialMedianEstimate(wt, Z = c(1, 2, 3), sf = sfLDOF),
    "data.frame"
  ))
  (has_error(
    sequentialMedianEstimate(
      gsDesign(k = 3, test.type = 4),
      Z = 1,
      bound = "harm"
    ),
    "test.type 5, 6, 7 or 8"
  ))
  (has_error(
    sequentialMedianEstimate(
      gsDesign(k = 3, test.type = 1),
      Z = 1,
      bound = "lower"
    ),
    "lower bound"
  ))
})

assert("analyses without new spending leave the bounds unchanged", {
  design <- gsDesign(k = 3, test.type = 1, sfu = sfLDPocock)
  out <- sequentialMedianEstimate(
    design,
    n.I = design$n.I,
    Z = c(1, 2.5, .5),
    spendingTime = c(.5, 1, 1.2),
    scale = "theta"
  )
  (all.equal(out$spending_time, c(.5, 1, 1)))
  (all.equal(out$critical_value[3], Inf))
  (all.equal(out$lower[3], out$lower[2]))
  (all.equal(out$upper[3], out$upper[2]))
  (all.equal(out$median_unbiased[3], out$median_unbiased[2]))

  none <- sequentialMedianEstimate(
    design,
    n.I = design$n.I[1:2],
    Z = c(1, 2),
    spendingTime = c(0, .5),
    scale = "theta"
  )
  (all.equal(c(none$lower[1], none$upper[1]), c(-Inf, Inf)))
  (is.na(none$median_unbiased[1]))
  (is.finite(none$median_unbiased[2]))
})

assert("natural scales follow gsBoundSummary()", {
  surv <- gsSurv(
    k = 3,
    test.type = 4,
    timing = c(.5, .75),
    lambdaC = log(2) / 12,
    hr = .7,
    eta = .01,
    gamma = 10,
    R = 12,
    T = 36,
    minfup = 24,
    ratio = 2
  )
  z <- c(1.5, 2, 2.4)
  hr <- sequentialMedianEstimate(surv, Z = z)
  (all.equal(hr$n.I, surv$n.I))
  (all.equal(hr$estimate, gsHR(z = z, i = 1:3, x = surv, ratio = 2)))
  theta <- sequentialMedianEstimate(surv, Z = z, scale = "theta")
  # The hazard ratio decreases in theta, so the bounds exchange.
  (all.equal(
    hr$lower,
    gsHR(z = theta$upper * sqrt(surv$n.I), i = 1:3, x = surv, ratio = 2)
  ))
  (all.equal(
    hr$upper,
    gsHR(z = theta$lower * sqrt(surv$n.I), i = 1:3, x = surv, ratio = 2)
  ))

  rates <- gsDesign(k = 3, test.type = 4, n.fix = 400, delta1 = .1, delta0 = 0)
  delta <- sequentialMedianEstimate(rates, Z = z)
  (attr(delta, "scale") %==% "delta")
  (all.equal(delta$estimate, gsDelta(z = z, i = 1:3, x = rates)))
  delta_theta <- sequentialMedianEstimate(rates, Z = z, scale = "theta")
  (all.equal(
    delta$median_unbiased,
    gsDelta(
      z = delta_theta$median_unbiased * sqrt(rates$n.I),
      i = 1:3,
      x = rates
    )
  ))
})

assert("inputs are validated", {
  design <- gsDesign(k = 3, test.type = 4)
  (has_error(sequentialMedianEstimate(list(), Z = 1), "class gsDesign"))
  (has_error(sequentialMedianEstimate(design), "Z must be"))
  (has_error(sequentialMedianEstimate(design, Z = c(1, NA)), "Z must be"))
  (has_error(sequentialMedianEstimate(design, Z = 1:4), "n.I must be supplied"))
  (has_error(
    sequentialMedianEstimate(design, n.I = c(20, 10), Z = 1:2),
    "increasing positive"
  ))
  (has_error(
    sequentialMedianEstimate(design, n.I = 10, Z = 1:2),
    "same length"
  ))
  (has_error(
    sequentialMedianEstimate(design, Z = 1, conf.level = 1),
    "conf.level"
  ))
  (has_error(
    sequentialMedianEstimate(design, Z = 1:2, spendingTime = c(.6, .4)),
    "non-decreasing"
  ))
  (has_error(
    sequentialMedianEstimate(design, Z = 1, sf = "sfLDOF"),
    "spending function"
  ))
  (all.equal(sequentialMedianEstimate(design, Z = 1:2)$n.I, design$n.I[1:2]))
})

assert("repeated estimates are the conventional estimate and give the sequential bounds", {
  design <- gsDesign(k = 4, test.type = 4, sfu = sfHSD, sfupar = -2)
  n.I <- design$n.I
  z <- c(1.2, .4, 2.3, 1.9)
  rep_theta <- repeatedMedianEstimate(
    design,
    Z = z,
    conf.level = .9,
    scale = "theta"
  )
  seq_theta <- sequentialMedianEstimate(
    design,
    Z = z,
    conf.level = .9,
    scale = "theta"
  )
  (all.equal(rep_theta$median_unbiased, rep_theta$estimate))
  (all.equal(
    rep_theta$upper - rep_theta$estimate,
    rep_theta$estimate - rep_theta$lower
  ))
  (all.equal(seq_theta$lower, cummax(rep_theta$lower)))
  (all.equal(seq_theta$upper, cummin(rep_theta$upper)))
  (all.equal(seq_theta$conf.low, cummax(rep_theta$conf.low)))
  (all.equal(seq_theta$conf.high, cummin(rep_theta$conf.high)))

  # Repeated confidence bounds have simultaneous one-sided coverage equal to
  # the spending: some repeated lower bound exceeds theta exactly when
  # Z_i - theta sqrt(I_i) >= c_i(mu) for some i.
  c_level <- (rep_theta$estimate - rep_theta$conf.low) * sqrt(n.I)
  crossing <- gsProbability(
    k = 4,
    theta = 0,
    n.I = n.I,
    a = rep(-Inf, 4),
    b = c_level
  )
  (all.equal(
    cumsum(crossing$upper$prob[, 1]),
    sfHSD(.05, n.I / max(n.I), -2)$spend,
    tolerance = 1e-7
  ))

  surv <- gsSurv(
    k = 3,
    test.type = 4,
    timing = c(.5, .75),
    lambdaC = log(2) / 12,
    hr = .7,
    eta = .01,
    gamma = 10,
    R = 12,
    T = 36,
    minfup = 24
  )
  hr <- repeatedMedianEstimate(surv, Z = c(1.5, 2, 2.4), conf.level = .9)
  (attr(hr, "scale") %==% "HR")
  (all(hr$conf.low < hr$lower & hr$lower < hr$estimate))
  (all(hr$estimate < hr$upper & hr$upper < hr$conf.high))
})

assert("repeated estimates are undefined at analyses without new spending", {
  design <- gsDesign(k = 3, test.type = 1, sfu = sfLDPocock)
  out <- repeatedMedianEstimate(
    design,
    Z = c(1, 2.5, .5),
    spendingTime = c(.5, 1, 1.2),
    scale = "theta"
  )
  (all.equal(c(out$lower[3], out$upper[3]), c(-Inf, Inf)))
  (is.na(out$median_unbiased[3]))
  (all.equal(out$median_unbiased[1:2], out$estimate[1:2]))
})
