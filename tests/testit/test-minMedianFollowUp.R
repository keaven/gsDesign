assert("follow-up uses all planned enrollment and inverts uniform enrollment", {
  times <- c(0, 3, 6, 8, 12, 18)
  (all.equal(
    medianFollowUp(T = times, gamma = 10, R = 12),
    pmax(0, times - 6),
    tolerance = 1e-8
  ))
  for (target in c(0, .1, 3, 6, 20)) {
    cutoff <- minMedianFollowUp(target = target, gamma = 10, R = 12)
    (all.equal(cutoff, if (target == 0) 0 else target + 6, tolerance = 1e-8))
    (abs(medianFollowUp(T = cutoff, gamma = 10, R = 12) - target) <= 1e-8)
  }
  eps <- 1e-6
  (all.equal(
    medianFollowUp(T = 12 + c(-eps, 0, eps), gamma = 1, R = 12),
    6 + c(-eps, 0, eps),
    tolerance = 1e-8
  ))
})

assert("enrollment pauses use the lower median and earliest inverse cutoff", {
  (all.equal(
    medianFollowUp(T = c(4, 6, 8, 10, 12), gamma = c(1, 0, 1), R = c(4, 4, 4)),
    c(0, 0, 0, 2, 4),
    tolerance = 1e-8
  ))
  (all.equal(
    minMedianFollowUp(target = 4, gamma = c(1, 0, 1), R = c(4, 4, 4)),
    12,
    tolerance = 1e-8
  ))
  (all.equal(
    minMedianFollowUp(target = 3, gamma = c(0, 1, 0), R = c(4, 4, 4)),
    9,
    tolerance = 1e-8
  ))
  (all.equal(
    medianFollowUp(T = c(5, 8, 12), gamma = c(2, 4), R = c(4, 4)),
    c(0, 3, 7),
    tolerance = 1e-8
  ))
})

assert("dropout and event stopping match independent exponential calculations", {
  (all.equal(
    medianFollowUp(T = 20, gamma = 10, R = 4, eta = .2),
    log(2) / .2,
    tolerance = 1e-8
  ))
  (all.equal(
    medianFollowUp(
      T = 20,
      gamma = 10,
      R = 4,
      eta = .1,
      lambdaC = .2,
      hr = 1,
      stopAtEvent = TRUE
    ),
    log(2) / .3,
    tolerance = 1e-8
  ))
  expected <- uniroot(
    function(u) (.25 * exp(-.1 * u) + .75 * exp(-.3 * u)) - .5,
    c(0, 20),
    tol = 1e-11
  )$root
  (all.equal(
    medianFollowUp(T = 30, gamma = 10, R = 4, eta = .1, etaE = .3, ratio = 3),
    expected,
    tolerance = 1e-8
  ))
  # Before enrollment completes, S(u) = (T-u)/12 * exp(-.1*u).
  cutoff <- minMedianFollowUp(target = 2, gamma = 10, R = 12, eta = .1)
  (all.equal(cutoff, 2 + 6 * exp(.2), tolerance = 1e-8))
  (has_error(
    minMedianFollowUp(target = 8, gamma = 10, R = 12, eta = .1),
    "unattainable"
  ))
  (all.equal(
    minMedianFollowUp(target = log(2) / .1, gamma = 10, R = 12, eta = .1),
    12 + log(2) / .1,
    tolerance = 1e-8
  ))
  # Exactly half never drops out: a tiny positive tail must not round away.
  (all.equal(
    medianFollowUp(T = 101, gamma = 1, R = 1, eta = 0, etaE = 1),
    100,
    tolerance = 1e-8
  ))
  (all.equal(
    medianFollowUp(T = 1001, gamma = 1, R = 1, eta = 0, etaE = 1),
    1000,
    tolerance = 1e-8
  ))
})

assert("piecewise participant time hazards and flat hazard intervals work", {
  expected <- 2 + (log(2) - .2) / .3
  (all.equal(
    medianFollowUp(
      T = 20,
      gamma = c(1, 2, 1),
      R = c(1, 1, 1),
      eta = c(.1, .3),
      S = 2
    ),
    expected,
    tolerance = 1e-8
  ))
  (all.equal(
    medianFollowUp(T = 20, gamma = 1, R = 1, eta = c(log(2) / 2, 0), S = 2),
    2,
    tolerance = 1e-8
  ))
  (has_error(
    minMedianFollowUp(
      target = 3,
      gamma = 1,
      R = 1,
      eta = c(log(2) / 2, 0),
      S = 2
    ),
    "unattainable"
  ))
})

assert("stratum and arm weights follow planned enrollment and allocation", {
  # Control enrollment weights: 1 and 3; experimental: 1 and 9.
  eta <- matrix(c(.1, .2), nrow = 1)
  etaE <- matrix(c(.3, .4), nrow = 1)
  expected <- uniroot(
    function(u) sum(c(1, 3, 1, 9) * exp(-c(.1, .2, .3, .4) * u)) / 14 - .5,
    c(0, 20),
    tol = 1e-11
  )$root
  (all.equal(
    medianFollowUp(
      T = 30,
      gamma = matrix(c(1, 3), nrow = 1),
      R = 4,
      eta = eta,
      etaE = etaE,
      ratio = c(1, 3)
    ),
    expected,
    tolerance = 1e-8
  ))
})

assert("design defaults, explicit inputs, NULL semantics and plots agree", {
  for (make in list(nSurv, gsSurv, function(T, ...) {
    gsSurvCalendar(calendarTime = c(12, 24, T), ...)
  })) {
    x <- make(
      lambdaC = c(.08, .04),
      hr = .7,
      S = 6,
      eta = c(.01, .02),
      etaE = c(.02, .03),
      gamma = 10,
      R = 12,
      T = 30,
      minfup = 18
    )
    for (events in c(FALSE, TRUE)) {
      expected <- medianFollowUp(
        T = x$T,
        gamma = x$gamma,
        R = x$R,
        eta = x$etaC,
        etaE = x$etaE,
        lambdaC = x$lambdaC,
        hr = x$hr,
        S = x$S,
        ratio = x$ratio,
        stopAtEvent = events
      )
      (all.equal(medianFollowUp(x, stopAtEvent = events), expected))
      p <- plotMinMedianFollowUp(x, stopAtEvent = events)
      (all.equal(p$layers[[2]]$data$minimumMedianFollowUp, expected))
      (all.equal(p$layers[[2]]$data$calendarTime, x$T))
    }
    (all.equal(
      medianFollowUp(x, eta = 0, etaE = 0),
      pmax(0, x$T - 6),
      tolerance = 1e-8
    ))
    (all.equal(
      medianFollowUp(x, etaE = NULL),
      medianFollowUp(x, etaE = x$etaC)
    ))
    (has_error(medianFollowUp(x, S = NULL), "incompatible interval"))
    (all.equal(
      medianFollowUp(x, eta = .1, etaE = NULL, S = NULL),
      medianFollowUp(T = x$T, gamma = x$gamma, R = x$R, eta = .1)
    ))
    (all.equal(medianFollowUp(x, lambdaC = NA, hr = NA), medianFollowUp(x)))
  }
})

assert("invalid inputs and old positional inverse calls fail clearly", {
  (has_error(medianFollowUp(list(), 1), "nSurv or gsSurv"))
  (has_error(minMedianFollowUp(NULL, 12, gamma = 10, R = 12), "named target"))
  (has_error(
    minMedianFollowUp(gamma = 10, R = 12, calendarTime = 12),
    "named target"
  ))
  for (bad in list(-1, NA_real_, Inf, numeric(), "1")) {
    (has_error(
      medianFollowUp(T = bad, gamma = 10, R = 12),
      "finite, nonnegative"
    ))
    (has_error(
      minMedianFollowUp(target = bad, gamma = 10, R = 12),
      "finite, nonnegative"
    ))
  }
  (has_error(
    medianFollowUp(T = 10, gamma = 1, R = 12, stopAtEvent = TRUE),
    "lambdaC and hr"
  ))
  (has_error(
    medianFollowUp(T = 10, gamma = 1, R = 12, stopAtEvent = NA),
    "TRUE or FALSE"
  ))
  (has_error(
    medianFollowUp(T = 10, gamma = 0, R = 12),
    "positive, finite planned enrollment"
  ))
  (has_error(
    medianFollowUp(T = 10, gamma = 1:3, R = c(4, 4)),
    "incompatible interval"
  ))
  (has_error(
    medianFollowUp(T = 10, gamma = 1, R = 12, eta = c(.1, .2)),
    "incompatible interval"
  ))
  (has_error(
    medianFollowUp(T = 10, gamma = 1, R = 12, eta = -.1),
    "nonnegative rates"
  ))
  (has_error(medianFollowUp(T = 10, gamma = 1, R = 12, tol = 0), "positive"))
  (has_error(
    medianFollowUp(
      T = 10,
      gamma = matrix(1, 1, 2),
      R = 12,
      eta = matrix(.1, 1, 3)
    ),
    "stratum dimensions"
  ))
})

assert("plots retain calendar grids and time unit controls", {
  x <- nSurv(gamma = 10, R = 12, T = 30, minfup = 18)
  p <- plotMinMedianFollowUp(x)
  (inherits(p, "ggplot"))
  (all.equal(p$scales$get_scales("x")$breaks, seq(0, 30, 6)))
  (p$labels$y %==% "Median follow-up (Months)")
  p <- plotMinMedianFollowUp(
    x,
    calendarTime = seq(0, 18),
    showAnalysisTimes = FALSE
  )
  (length(p$layers) == 1)
  (all.equal(max(p$data$calendarTime), 18))
  p <- plotMinMedianFollowUp(x, timename = "Weeks")
  (is.null(p$scales$get_scales("x")))
  p <- plotMinMedianFollowUp(
    calendarTime = c(0, 1, 2),
    gamma = 1,
    R = 1,
    timename = "Years"
  )
  (all.equal(p$scales$get_scales("x")$breaks, seq(0, 2, .5)))
  (has_error(plotMinMedianFollowUp(x, showAnalysisTimes = NA), "TRUE or FALSE"))
  (has_error(plotMinMedianFollowUp(x, timename = ""), "nonempty character"))
})
