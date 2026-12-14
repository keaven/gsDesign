cpos_targets <- function(x, i, prior) {
  vapply(
    i,
    function(j) {
      gsCPOS(i = j, x = x, theta = prior$z, wgts = prior$wgts / sum(prior$wgts))
    },
    numeric(1)
  )
}

assert("conditional assurance fitting recovers parameters and preserves power", {
  for (type in c(3, 4)) {
    x <- gsDesign(k = 3, test.type = type, timing = c(.4, .75), sflpar = 1)
    prior <- list(z = c(0, x$delta), wgts = c(.2, .8))
    target <- cpos_targets(x, 1, prior)
    fit <- gsCPOSFutilitySpending(
      x,
      target,
      prior = prior,
      control = list(start = 0, cpos_tol = 1e-6)
    )
    meta <- fit$cposFutilitySpending
    (inherits(fit, "gsCPOSFutilitySpending"))
    (is.null(fit$cpFutilitySpending))
    (all.equal(cpos_targets(fit, 1, prior), target, tolerance = 1e-6))
    (all.equal(fit$lower$param, 1, tolerance = 1e-3))
    (all.equal(sum(fit$upper$prob[, 2]), 1 - x$beta, tolerance = 2e-5))
    (all.equal(
      meta$joint_future_efficacy / meta$continuation_probability,
      meta$achieved_cpos
    ))
    (all.equal(meta$unconditional_pos, gsPOS(fit, prior$z, prior$wgts)))
    (all.equal(meta$solver$cpos_tol, 1e-6))
    (all.equal(fit$call[[1]], quote(gsCPOSFutilitySpending)))
    rebuilt <- gsDesign(
      k = 3,
      test.type = type,
      timing = c(.4, .75),
      sflpar = meta$sflpar
    )
    (all.equal(cpos_targets(rebuilt, 1, prior), target, tolerance = 1e-6))
    # Earlier efficacy must be excluded from future success.
    (meta$joint_future_efficacy < meta$unconditional_pos)
  }
})

assert("multiple conditional assurance targets fit in analysis order", {
  x <- gsDesign(
    k = 3,
    test.type = 4,
    timing = c(.4, .75),
    sfl = sfLogistic,
    sflpar = c(0, 1)
  )
  prior <- list(z = c(0, x$delta), wgts = c(.2, .8))
  targets <- cpos_targets(x, 1:2, prior)
  fit <- gsCPOSFutilitySpending(
    x,
    rev(targets),
    i = 2:1,
    sfl = sfLogistic,
    prior = prior,
    control = list(start = c(-.1, 1.1))
  )
  (all.equal(fit$cposFutilitySpending$i, 1:2))
  (all.equal(fit$cposFutilitySpending$target_cpos, targets))
  (max(abs(cpos_targets(fit, 1:2, prior) - targets)) <= 1e-4)
  (length(fit$cposFutilitySpending$solver$backward_cpos) == 2)
})

if (not_cran) {
  assert("piecewise linear conditional assurance supports three targets", {
    # The shared piecewise linear solver is covered on CRAN by the CP tests.
    times <- c(.3, .5, .7)
    x <- gsDesign(
      k = 4,
      test.type = 4,
      timing = times,
      sfl = sfLinear,
      sflpar = c(times, .05, .25, .65)
    )
    prior <- list(z = c(0, x$delta), wgts = c(.2, .8))
    target <- cpos_targets(x, 1:3, prior)
    fit <- gsCPOSFutilitySpending(
      x,
      target,
      sfl = sfLinear,
      prior = prior,
      control = list(start = c(.045, .24, .64))
    )
    (max(abs(cpos_targets(fit, 1:3, prior) - target)) <= 1e-4)
    (all.equal(fit$lower$param[1:3], times))
  })
}

assert("prior weights normalize and zero mass support is ignored", {
  x <- gsDesign(k = 3, test.type = 4)
  target <- cpos_targets(x, 1, list(z = x$delta, wgts = 1))
  fit <- gsCPOSFutilitySpending(
    x,
    target,
    prior = list(z = c(x$delta, 1e300), wgts = c(1e300, 0))
  )
  (all.equal(fit$cposFutilitySpending$prior$wgts, c(1, 0)))
  (all.equal(fit$cposFutilitySpending$achieved_cpos, target))
  cp <- gsCP(x, i = 1, zi = x$lower$bound[1], theta = x$delta)
  (abs(target - sum(cp$upper$prob)) > .01)
})

assert("CPOS inputs and controls use dedicated errors", {
  x <- gsDesign(k = 3, test.type = 4)
  prior <- list(z = x$delta, wgts = 1)
  (has_condition(
    gsCPOSFutilitySpending(x, .8),
    "gsCPOSFutilitySpending_input_error"
  ))
  (has_condition(
    gsCPOSFutilitySpending(x, .8, prior = list(z = 0, wgts = 0)),
    "gsCPOSFutilitySpending_input_error"
  ))
  for (control in list(
    list(cp_tol = 1e-5),
    list(pp_tol = 1e-5),
    list(cpos_tol = 0),
    list(1),
    list(maxit = -1)
  )) {
    (has_condition(
      gsCPOSFutilitySpending(x, .8, prior = prior, control = control),
      "gsCPOSFutilitySpending_input_error"
    ))
  }
  for (type in c(7, 8)) {
    harm <- gsDesign(k = 3, test.type = type)
    (has_condition(
      gsCPOSFutilitySpending(harm, .8, prior = prior),
      "gsCPOSFutilitySpending_input_error",
      "harm bound"
    ))
  }
  (has_condition(
    gsCPOSFutilitySpending(x, 1, prior = prior),
    "gsCPOSFutilitySpending_input_error",
    "target_cpos"
  ))
  (has_condition(
    gsCPOSFutilitySpending(
      x,
      .01,
      prior = prior,
      control = list(start = 0, lower = -.01, upper = .01)
    ),
    "gsCPOSFutilitySpending_error"
  ))
})

assert("near-zero continuation is rejected explicitly", {
  x <- gsDesign(k = 2, test.type = 4)
  (has_error(
    .gsCPOSFProbabilities(x, 1, list(z = 1e4, wgts = 1)),
    "continuation probability"
  ))
})

if (requireNamespace("mvtnorm", quietly = TRUE)) {
  assert("conditional assurance agrees with independent bivariate integration", {
    x <- gsDesign(k = 2, test.type = 4, timing = .5, r = 32)
    prior <- list(z = c(0, x$delta / 2, x$delta), wgts = c(.1, .3, .6))
    rho <- sqrt(x$n.I[1] / x$n.I[2])
    covariance <- matrix(c(1, rho, rho, 1), 2)
    continuation <- future <- numeric(3)
    for (h in seq_along(prior$z)) {
      mu <- prior$z[h] * sqrt(x$n.I)
      continuation[h] <- pnorm(x$upper$bound[1] - mu[1]) -
        pnorm(x$lower$bound[1] - mu[1])
      future[h] <- as.numeric(mvtnorm::pmvnorm(
        lower = c(x$lower$bound[1], x$upper$bound[2]),
        # Twelve standard deviations omit negligible normal tail mass.
        upper = c(x$upper$bound[1], mu[2] + 12),
        mean = mu,
        sigma = covariance,
        algorithm = mvtnorm::Miwa()
      ))
    }
    probabilities <- .gsCPOSFProbabilities(x, 1, prior)
    (all.equal(
      probabilities$continuation,
      sum(continuation * prior$wgts),
      tolerance = 1e-6
    ))
    (all.equal(
      probabilities$future_efficacy,
      sum(future * prior$wgts),
      tolerance = 1e-6
    ))
    (all.equal(
      probabilities$conditional_assurance,
      sum(future * prior$wgts) / sum(continuation * prior$wgts),
      tolerance = 1e-6
    ))
  })
}
