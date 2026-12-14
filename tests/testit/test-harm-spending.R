assert("astar defaults to 0.1 and Lan-DeMets Pocock only for harm designs", {
  for (tt in 7:8) {
    x <- gsDesign(test.type = tt)
    (all.equal(x$astar, .1))
    (x$harm$sf %==% sfLDPocock)
    (all.equal(cumsum(x$harm$spend), sfLDPocock(.1, x$timing)$spend))
    explicit <- gsDesign(
      test.type = tt,
      astar = .2,
      sfharm = sfHSD,
      sfharmparam = -3
    )
    (all.equal(explicit$astar, .2))
    (explicit$harm$sf %==% sfHSD)
    (all.equal(explicit$harm$param, -3))
  }
  for (tt in 5:6) {
    x <- gsDesign(test.type = tt)
    (all.equal(x$astar, .1))
    (all.equal(
      cumsum(x$lower$spend),
      x$lower$sf(.1, x$timing, x$lower$param)$spend
    ))
    # The deprecated input 0 keeps the earlier default of 1 - alpha.
    (has_condition(
      legacy <- gsDesign(test.type = tt, astar = 0),
      "gsDesign_astar_zero_deprecated",
      type = "warning"
    ))
    (all.equal(legacy$astar, 1 - legacy$alpha))
    (all.equal(
      legacy$lower$bound,
      gsDesign(test.type = tt, astar = .975)$lower$bound
    ))
  }
})

assert("astar = 0 is deprecated with one warning only where astar is used", {
  count_warnings <- function(expr) {
    n <- 0
    withCallingHandlers(
      expr,
      gsDesign_astar_zero_deprecated = function(w) {
        n <<- n + 1
        invokeRestart("muffleWarning")
      }
    )
    n
  }
  for (tt in 1:4) {
    (!has_warning(gsDesign(test.type = tt, astar = 0)))
  }
  # gsSurv() searches follow-up with repeated gsDesign() calls.
  (all.equal(
    count_warnings(
      x <- gsSurv(
        k = 3,
        test.type = 6,
        astar = 0,
        gamma = 30,
        R = 12,
        T = NULL,
        minfup = NULL
      )
    ),
    1
  ))
  (all.equal(x$astar, .975))
  (all.equal(
    count_warnings(
      y <- gsSurvPower(
        k = 3,
        test.type = 6,
        astar = 0,
        gamma = 30,
        R = 12,
        targetEvents = c(60, 120, 180)
      )
    ),
    1
  ))
  (all.equal(y$astar, .975))
  (all.equal(count_warnings(gsSurvCalendar(test.type = 8, astar = 0)), 1))
  # Stored designs carry a resolved astar, so replays do not warn.
  (!has_warning(toInteger(
    gsDesign(test.type = 5, astar = .975, n.fix = 100),
    ratio = 1
  )))
})

assert("harm designs without interim futility match paired null spending lower bounds", {
  for (test_type in 5:6) {
    for (spending in list(sfLDPocock, sfHSD)) {
      reference <- gsDesign(
        test.type = test_type,
        astar = .1,
        timing = c(.5, .75),
        sfl = spending,
        sflpar = -2,
        tol = 1e-8
      )
      harm <- gsDesign(
        test.type = test_type + 2,
        astar = .1,
        n.I = reference$n.I,
        sfharm = spending,
        sfharmparam = -2,
        testLower = c(rep(FALSE, reference$k - 1), TRUE),
        tol = 1e-8
      )
      (all.equal(harm$n.I, reference$n.I))
      (all.equal(harm$upper$bound, reference$upper$bound, tolerance = 2e-6))
      (all.equal(harm$harm$bound, reference$lower$bound, tolerance = 2e-6))
      (all.equal(harm$harm$spend, reference$lower$spend, tolerance = 1e-8))
    }
  }
})

assert("non-binding harm matches type 6 with active uncapped futility", {
  for (spending in list(sfLDPocock, sfHSD)) {
    reference <- gsDesign(
      test.type = 6,
      astar = .1,
      timing = c(.5, .75),
      sfl = spending,
      sflpar = -2,
      tol = 1e-8
    )
    harm <- gsDesign(
      test.type = 8,
      astar = .1,
      n.I = reference$n.I,
      sfharm = spending,
      sfharmparam = -2,
      tol = 1e-8
    )
    (all(harm$harm$bound < harm$lower$bound))
    (all.equal(harm$upper$bound, reference$upper$bound, tolerance = 2e-6))
    (all.equal(harm$harm$bound, reference$lower$bound, tolerance = 2e-6))
  }
})

assert("harm calibration ignores futility but actual probabilities include it", {
  for (tt in 7:8) {
    for (fun in list(sfLDPocock, sfHSD)) {
      x <- gsDesign(
        test.type = tt,
        timing = c(.5, .75),
        sfharm = fun,
        testUpper = c(FALSE, TRUE, TRUE),
        testLower = c(TRUE, FALSE, FALSE)
      )
      # Independent lower bound construction by reflecting the upper bound solver.
      reference <- gsBound1(
        theta = 0,
        I = x$n.I,
        a = -x$upper$bound,
        probhi = x$harm$spend,
        tol = 1e-10,
        r = x$r
      )
      (all.equal(x$harm$bound, -reference$b, tolerance = 2e-6))
      ignored <- gsProbability(
        k = x$k,
        theta = 0,
        n.I = x$n.I,
        a = x$harm$bound,
        b = x$upper$bound
      )
      (all.equal(
        cumsum(ignored$lower$prob[, 1]),
        cumsum(x$harm$spend),
        tolerance = 1e-6
      ))
      (sum(x$harm$prob[, 1]) < x$astar)
      # Direct bivariate integration of an IA2 harm stop after surviving futility.
      rho <- sqrt(x$n.I[1] / x$n.I[2])
      ia2 <- integrate(
        function(z) {
          dnorm(z) * pnorm((x$harm$bound[2] - rho * z) / sqrt(1 - rho^2))
        },
        lower = x$lower$bound[1],
        upper = Inf,
        rel.tol = 1e-10
      )$value
      (abs(x$harm$prob[2, 1] - ia2) < 1e-7)
      (all.equal(sum(x$upper$prob[, 2]), .9, tolerance = 2e-6))
      if (tt == 7) {
        (all.equal(sum(x$upper$prob[, 1]), .025, tolerance = 2e-6))
      } else {
        (all.equal(sum(x$falseposnb), .025, tolerance = 2e-6))
      }
      summary <- gsBoundSummary(x, digits = 8, exclude = NULL)
      rows <- summary$Value == "P(Cross) if delta=0"
      (max(abs(summary$Harm[rows] - cumsum(x$harm$prob[, 1]))) < 1e-7)
      no_futility <- summary$Value == "P(Cross, no futility) if delta=0"
      (all.equal(
        summary$Harm[no_futility],
        cumsum(ignored$lower$prob[, 1]),
        tolerance = 1e-7
      ))
      (all(is.na(summary$Futility[no_futility])))
      (all(is.na(summary$Efficacy[no_futility])))
      (tail(summary$Harm[no_futility], 1) > sum(x$harm$prob[, 1]))
      (has_match(attr(summary, "footnote"), I("ignoring futility stopping")))
      (has_match(capture.output(print(summary)), I("No-futility rows")))
      default <- gsBoundSummary(x)
      (!any(grepl("no futility", default$Value, fixed = TRUE)))
      (is.null(attr(default, "footnote")))
      (max(abs(summary$Harm[summary$Value == "Spending"] - x$harm$spend)) <
        1e-7)
    }
  }
})

assert("harm spending excludes skipped looks and handles all-active designs", {
  for (tt in 7:8) {
    for (harm in list(rep(TRUE, 4), c(FALSE, TRUE, FALSE, TRUE))) {
      x <- gsDesign(k = 4, test.type = tt, testHarm = harm)
      ignored <- gsProbability(
        k = 4,
        theta = 0,
        n.I = x$n.I,
        a = x$harm$bound,
        b = x$upper$bound
      )
      (all.equal(
        cumsum(ignored$lower$prob[, 1]),
        cumsum(x$harm$spend),
        tolerance = 2e-6
      ))
      (all(x$harm$prob[!harm, ] == 0))
      (all(x$harm$spend[!harm] == 0))
      (all(x$harm$bound[!harm] == -Inf))
      (all(x$harm$bound <= x$lower$bound))
    }
  }
})

assert("final futility does not change interim bounds under cumulative harm spending", {
  for (test_type in 7:8) {
    for (futility_parameter in c(-2, -8)) {
      reference <- gsDesign(
        test.type = test_type,
        astar = .1,
        timing = c(.25, .75),
        sfl = sfHSD,
        sflpar = futility_parameter
      )
      revised <- gsDesign(
        test.type = test_type,
        astar = .1,
        n.I = reference$n.I,
        sfl = sfHSD,
        sflpar = futility_parameter,
        testLower = c(TRUE, TRUE, FALSE)
      )
      for (boundary in c("harm", "lower", "upper")) {
        (all.equal(
          revised[[boundary]]$bound[1:2],
          reference[[boundary]]$bound[1:2],
          tolerance = 2e-6
        ))
      }
      if (futility_parameter == -8) {
        (all.equal(
          reference$harm$bound[1],
          reference$lower$bound[1],
          tolerance = 2e-6
        ))
      }
      probability <- gsProbability(
        k = reference$k,
        theta = 0,
        n.I = reference$n.I,
        a = reference$harm$bound,
        b = reference$upper$bound
      )
      (all.equal(
        sum(probability$lower$prob),
        reference$astar,
        tolerance = 2e-6
      ))
    }
  }
})

assert("interim harm results do not depend on final harm monitoring", {
  sparse_efficacy <- function(alpha, t, param) {
    spending <- sfLDOF(alpha - 1e-10, t, param)
    spending$spend[1:2] <- c(1e-10, 2e-10)
    spending
  }

  for (test_type in 7:8) {
    for (harm_spending in list(sfLDPocock, sfHSD)) {
      arguments <- list(
        k = 5,
        test.type = test_type,
        alpha = .02,
        beta = .32,
        astar = .1,
        timing = c(.42, .5, .64, .83),
        sfu = sparse_efficacy,
        sfupar = 1,
        sfl = sfHSD,
        sflpar = -10,
        sfharm = harm_spending,
        sfharmparam = -2,
        delta1 = log(.65),
        testUpper = c(FALSE, FALSE, TRUE, TRUE, TRUE),
        testLower = c(TRUE, TRUE, TRUE, TRUE, FALSE),
        tol = .Machine$double.eps^.25
      )
      reference <- do.call(gsDesign, arguments)
      arguments$testHarm <- c(TRUE, TRUE, TRUE, TRUE, FALSE)
      resized <- do.call(gsDesign, arguments)
      arguments$n.I <- reference$n.I
      fixed <- do.call(gsDesign, arguments)
      reference_summary <- gsBoundSummary(
        reference,
        deltaname = "HR",
        logdelta = TRUE
      )
      interim_rows <- seq_len(which(reference_summary$Value == "Z")[5] - 1)

      for (design in list(fixed, resized)) {
        (all.equal(design$n.I, reference$n.I, tolerance = 2e-6))
        (all.equal(
          design$upper$bound[1:4],
          reference$upper$bound[1:4],
          tolerance = 2e-6
        ))
        (all.equal(
          design$lower$bound[1:4],
          reference$lower$bound[1:4],
          tolerance = 2e-6
        ))
        (all.equal(
          design$harm$bound[1:4],
          reference$harm$bound[1:4],
          tolerance = 2e-6
        ))
        (all.equal(
          design$harm$prob[1:4, ],
          reference$harm$prob[1:4, ],
          tolerance = 2e-6
        ))
        summary <- gsBoundSummary(design, deltaname = "HR", logdelta = TRUE)
        (all.equal(
          summary$Harm[interim_rows],
          reference_summary$Harm[interim_rows]
        ))
        (design$harm$bound[5] %==% -Inf)
        (all.equal(design$harm$spend[5], 0))
        (all(design$harm$prob[5, ] == 0))
      }
    }
  }
})

if (not_cran) {
  assert("survival harm tables do not depend on final harm monitoring", {
    # Survival replay of #366; the gsDesign() regression above covers it on CRAN.
    for (harm_spending in list(sfLDPocock, sfHSD)) {
      arguments <- list(
        k = 5,
        test.type = 8,
        alpha = .02,
        beta = .32,
        astar = .1,
        timing = c(.42, .5, .64, .83),
        sfu = sfLDOF,
        sfupar = 1,
        sfl = sfHSD,
        sflpar = -10,
        sfharm = harm_spending,
        sfharmparam = -2,
        lambdaC = log(2) / 209,
        hr = .65,
        hr0 = 1,
        eta = -log(.98) / 12,
        gamma = c(5, 10, 15, 20),
        R = c(2, 2, 2, 25),
        T = NULL,
        minfup = NULL,
        ratio = 1,
        testUpper = c(FALSE, FALSE, TRUE, TRUE, TRUE),
        testLower = c(TRUE, TRUE, TRUE, TRUE, FALSE)
      )
      reference <- do.call(gsSurv, arguments)
      arguments$testHarm <- c(TRUE, TRUE, TRUE, TRUE, FALSE)
      revised <- do.call(gsSurv, arguments)
      reference_summary <- gsBoundSummary(reference)
      revised_summary <- gsBoundSummary(revised)
      interim_rows <- seq_len(which(reference_summary$Value == "Z")[5] - 1)

      (all.equal(revised$n.I, reference$n.I, tolerance = 2e-6))
      (all.equal(
        revised$harm$bound[1:4],
        reference$harm$bound[1:4],
        tolerance = 2e-6
      ))
      (all.equal(
        revised$harm$prob[1:4, ],
        reference$harm$prob[1:4, ],
        tolerance = 2e-6
      ))
      (all.equal(
        revised_summary$Harm[interim_rows],
        reference_summary$Harm[interim_rows]
      ))
    }
  })
}

assert("changing futility alone does not reallocate uncapped harm spending", {
  x <- gsDesign(
    test.type = 8,
    timing = c(.5, .75),
    testLower = c(TRUE, FALSE, FALSE)
  )
  y <- x
  y$lower$bound[1] <- 1
  y <- gsHarmBoundUpdate(y)
  (all.equal(y$harm$bound, x$harm$bound, tolerance = 1e-6))
  (sum(gsHarmProbability(theta = 0, d = y)$harm) < sum(x$harm$prob[, 1]))
})

assert("harm capping can underspend without exceeding its target", {
  for (tt in 7:8) {
    x <- gsDesign(test.type = tt, astar = .9, sfharm = sfHSD, sfharmparam = 10)
    ignored <- gsProbability(
      k = x$k,
      theta = 0,
      n.I = x$n.I,
      a = x$harm$bound,
      b = x$upper$bound
    )
    (any(abs(x$harm$bound - x$lower$bound) < 1e-6))
    (all(x$harm$bound <= x$lower$bound))
    (all(cumsum(ignored$lower$prob[, 1]) <= cumsum(x$harm$spend) + 1e-6))
  }
})

assert("harm defaults propagate through survival interfaces and preserve references", {
  for (fun in list(gsSurv, gsSurvCalendar)) {
    x <- fun(test.type = 8)
    (all.equal(x$astar, .1))
    (x$harm$sf %==% sfLDPocock)
  }
  x <- gsSurv(test.type = 8, astar = .2, sfharm = sfHSD, sfharmparam = -3)
  y <- gsSurvPower(x)
  (all.equal(y$astar, x$astar))
  (y$harm$sf %==% x$harm$sf)
  (all.equal(y$harm$param, x$harm$param))
  y <- gsSurvPower(k = 3, test.type = 8, plannedCalendarTime = c(12, 24, 36))
  (all.equal(y$astar, .1))
  (y$harm$sf %==% sfLDPocock)
})

assert("sparse-event type 6 vignette has valid exact non-binding harm bounds", {
  x <- gsSurvPower(
    k = 3,
    test.type = 6,
    alpha = .025,
    sided = 1,
    astar = .1,
    sfl = sfLDPocock,
    targetEvents = c(6, 23, 40),
    lambdaC = .001,
    hr = .8,
    hr0 = 1,
    gamma = 100,
    R = 16,
    ratio = 1,
    eta = 0
  )
  event_fraction <- x$n.I / tail(x$n.I, 1)
  exact <- toBinomialExact(x, usTime = event_fraction, lsTime = event_fraction)
  (all.equal(exact$n.I, c(6, 23, 40)))
  (all.equal(exact$upper$bound, c(6, 16, 26)))
  (is.null(x$harm))
  (all.equal(x$astar, .1))
  (all(cumsum(exact$upper$prob[, 1]) <= sfLDPocock(.1, event_fraction)$spend))
  efficacy <- gsBinomialExact(
    k = exact$k,
    theta = .5,
    n.I = exact$n.I,
    a = exact$lower$bound,
    b = exact$n.I + 1L
  )
  (sum(efficacy$lower$prob) <= .025)
  hr <- c(1, 1.25, 1.5, 2)
  oc <- gsBinomialExact(
    k = exact$k,
    theta = hr / (1 + hr),
    n.I = exact$n.I,
    a = exact$lower$bound,
    b = exact$upper$bound
  )
  (all.equal(
    unname(colSums(oc$upper$prob)),
    c(.07780192, .21005548, .38753376, .70755946),
    tolerance = 1e-7
  ))
  (all(diff(colSums(oc$upper$prob)) > 0))
  p_upper <- binom.test(
    20,
    40,
    alternative = "less",
    conf.level = .95
  )$conf.int[2]
  (p_upper / (1 - p_upper) > 1.5)
})

assert("sparse-event type 8 exact bounds reproduce the harm paper", {
  x <- gsSurvPower(
    k = 3,
    test.type = 8,
    alpha = .025,
    sided = 1,
    astar = .1,
    sfharm = sfLDPocock,
    sfl = sfHSD,
    sflpar = -2,
    testLower = c(TRUE, TRUE, FALSE),
    targetEvents = c(6, 23, 40),
    lambdaC = .001,
    hr = .8,
    hr0 = 1,
    gamma = 100,
    R = 16,
    ratio = 1,
    eta = 0
  )
  event_fraction <- x$n.I / tail(x$n.I, 1)
  exact <- toBinomialExact(x, usTime = event_fraction, lsTime = event_fraction)
  # Reference values: gsHarmSpendingPaper boundaries_and_spending.csv.
  (all.equal(exact$lower$bound, c(-1, 4, 13)))
  (all.equal(exact$futility$bound[1:2], c(6, 12)))
  (all.equal(exact$harm$bound, c(6, 16, 26)))
  (all.equal(sum(exact$harm$prob[, 1]), 0.057488243384796, tolerance = 1e-9))
  (all.equal(
    sum(exact$futility$prob[, 1]),
    0.443840503692627,
    tolerance = 1e-9
  ))
})
