assert("natural effect targets validate boundary/analysis pairs", {
  x <- gsDesign(k = 3, test.type = 4, n.fix = 100, delta1 = .2)
  (all.equal(
    .gsEffectTargets(x, c(.2, .05), c(1, 1), c("efficacy", "futility"))$i,
    c(1L, 1L)
  ))
  for (args in list(
    list(c(.1, .2), c(1, 1), "futility"),
    list(.1, 3, "futility"),
    list(.1, 1, "harm"),
    list(NA_real_, 1, "efficacy")
  )) {
    (has_condition(
      do.call(.gsEffectTargets, c(list(x), args)),
      "gsEffectSpending_input_error"
    ))
  }
  x$testLower[1] <- FALSE
  (has_error(.gsEffectTargets(x, .1, 1, "futility"), "active"))
})

assert("effect mappings use candidate information and natural ratio metadata", {
  x <- gsDesign(k = 3, test.type = 4, n.fix = 200, delta0 = .1, delta1 = .3)
  z <- x$lower$bound[1]
  effect <- .gsEffectAtBound(x, 1, "futility")
  (all.equal(effect, .1 + z / sqrt(x$n.I[1]) * .2 / x$delta))
  y <- x
  y$n.I <- 4 * x$n.I
  (all.equal(.gsEffectAtBound(y, 1, "futility"), .1 + (effect - .1) / 2))
  x$delta0 <- log(1.1)
  x$delta1 <- log(.7)
  (all.equal(
    .gsEffectAtBound(x, 1, "efficacy", "rr"),
    gsRR(x$upper$bound[1], 1, x)
  ))
  (has_error(.gsEffectAtBound(x, 1, "efficacy", "hr"), "HR metadata"))
  x$n.fix <- 1
  (has_error(.gsEffectAtBound(x, 1, "efficacy"), "metadata"))
})

assert("single-boundary effect calibration is feasible for all three slots", {
  x <- gsDesign(
    k = 3,
    test.type = 8,
    n.fix = nNormal(delta1 = .2, sd = 1),
    delta1 = .2,
    sfu = sfHSD,
    sfupar = 0,
    sflpar = 0,
    sfharm = sfHSD,
    sfharmparam = 0,
    astar = .05
  )
  original <- x
  for (boundary in c("efficacy", "futility", "harm")) {
    build <- function(par) {
      .gsEffectDesign(
        x,
        setNames(list(list(fun = sfHSD, param = par)), boundary)
      )
    }
    value <- function(d) .gsEffectAtBound(d, 1, boundary)
    target <- value(build(1))
    parameter <- uniroot(
      function(par) value(build(par)) - target,
      c(-1, 2),
      tol = 1e-7
    )$root
    fit <- build(parameter)
    (all.equal(value(fit), target, tolerance = 1e-7))
    (all.equal(parameter, 1, tolerance = 1e-4))
    (all.equal(
      sum(gsProbability(d = fit, theta = x$delta)$upper$prob),
      1 - x$beta,
      tolerance = 2e-5
    ))
    (all.equal(fit$timing, x$timing))
  }
  (x %==% original)
})

assert("joint candidate construction changes only requested spending slots", {
  x <- gsDesign(k = 3, test.type = 8, n.fix = 200, delta1 = .2)
  d <- .gsEffectDesign(
    x,
    list(
      efficacy = list(fun = sfHSD, param = 1),
      futility = list(fun = sfPower, param = 2)
    )
  )
  (all.equal(d$upper$param, 1))
  (all.equal(d$lower$param, 2))
  (d$harm$sf %==% x$harm$sf)
  (all.equal(d$harm$param, x$harm$param))
  (all.equal(sum(d$upper$prob[, 2]), 1 - x$beta, tolerance = 2e-5))
})

assert("public function jointly fits effects and replays the complete design", {
  x <- gsDesign(
    k = 3,
    test.type = 8,
    n.fix = 200,
    delta1 = .2,
    sfu = sfHSD,
    sfupar = 1,
    sflpar = 1,
    sfharmparam = 1
  )
  bound <- c("efficacy", "futility", "harm")
  target <- .gsEffectAtBound(x, rep(1, 3), bound)
  fit <- gsEffectSpending(
    x,
    target,
    i = rep(1, 3),
    bound = bound,
    control = list(start = list(efficacy = 0, futility = 0, harm = 0))
  )
  (inherits(fit, "gsEffectSpending"))
  (max(abs(fit$effectSpending$targets$residual)) <= 1e-4)
  replay <- do.call(gsDesign, fit$effectSpending$replay)
  (all.equal(
    .gsEffectAtBound(replay, rep(1, 3), bound),
    target,
    tolerance = 1e-4
  ))
  (all.equal(
    sum(gsProbability(d = replay, theta = x$delta)$upper$prob),
    1 - x$beta,
    tolerance = 2e-5
  ))
  (all.equal(dim(fit$effectSpending$jacobian), c(3L, 3L)))
})

assert("public function supports two parameters and piecewise linear spending", {
  for (family in c("sfLogistic", "sfLinear")) {
    param <- if (family == "sfLinear") c(.4, .75, .2, .6) else c(0, 1)
    initial <- if (family == "sfLinear") c(.19, .59) else c(-.1, 1.1)
    x <- gsDesign(
      k = 3,
      test.type = 4,
      n.fix = 200,
      delta1 = .2,
      timing = c(.4, .75),
      sfl = get(family),
      sflpar = param
    )
    target <- gsDelta(x$lower$bound[1:2], 1:2, x)
    fit <- gsEffectSpending(
      x,
      target,
      spending = family,
      control = list(start = initial)
    )
    (max(abs(fit$effectSpending$targets$residual)) <= 1e-4)
    (all.equal(sum(fit$upper$prob[, 2]), .9, tolerance = 2e-5))
  }
})

assert("HR fits use explicit events, allocation and direction", {
  for (hr1 in c(.7, 1.4)) {
    descriptor <- list(information = "events", ratio = 2, hr0 = 1.1, hr1 = hr1)
    delta <- abs(log(hr1 / 1.1)) * sqrt(2) / 3
    x <- gsDesign(k = 3, test.type = 4, delta = delta, sflpar = 1)
    z <- x$lower$bound[1]
    sign <- if (hr1 < 1.1) -1 else 1
    target <- 1.1 * exp(sign * z / sqrt(x$n.I[1] * 2 / 9))
    fit <- gsEffectSpending(
      x,
      target,
      scale = "hr",
      effect = descriptor,
      control = list(start = 0)
    )
    (all.equal(
      gsHR(fit$lower$bound[1], 1, fit, ratio = 2),
      target,
      tolerance = 1e-4
    ))
    (all.equal(fit$hr, hr1))
    bad <- descriptor
    bad$information <- "patients"
    (has_condition(
      gsEffectSpending(x, target, scale = "hr", effect = bad),
      "gsEffectSpending_input_error"
    ))
    bad <- descriptor
    bad$ratio <- 1
    (has_error(
      gsEffectSpending(x, target, scale = "hr", effect = bad),
      "inconsistent"
    ))
  }
})

assert("public effect validation and failed searches are explicit", {
  x <- gsDesign(k = 3, test.type = 4, n.fix = 200, delta1 = .2)
  (has_error(gsEffectSpending(x, -.1, scale = "rr"), "positive"))
  (has_error(
    gsEffectSpending(x, 2, effect = list(endpoint = "risk_difference")),
    "Risk difference"
  ))
  (has_error(
    gsEffectSpending(x, .1, control = list(cp_tol = 1e-4)),
    "recognized"
  ))
  (has_condition(
    gsEffectSpending(
      x,
      10,
      control = list(start = 0, lower = -.01, upper = .01)
    ),
    "gsEffectSpending_convergence_error"
  ))
  x$delta0 <- log(1.1)
  x$delta1 <- log(.7)
  target <- gsRR(x$lower$bound[1], 1, x)
  fit <- gsEffectSpending(x, target, scale = "rr", control = list(start = 0))
  (all.equal(gsRR(fit$lower$bound[1], 1, fit), target, tolerance = 1e-4))
})
