assert("one CPOS interface supports both constraints and legacy results", {
  x <- gsDesign(k = 2, test.type = 4, sflpar = 0)
  prior <- list(z = c(0, x$delta), wgts = c(.2, .8))
  target <- gsCPOS(1, x, prior$z, prior$wgts) + .015
  fixed <- gsCPOSFutilitySpending(
    x,
    target,
    prior = prior,
    mode = "fixed_information",
    control = list(cpos_tol = 1e-6)
  )
  legacy <- gsCAFutilitySpending(
    x,
    target,
    prior = prior,
    control = list(ca_tol = 1e-6)
  )
  powered <- gsCPOSFutilitySpending(x, target, prior = prior)
  (inherits(fixed, "gsCPOSFutilitySpending"))
  (fixed$n.I %==% x$n.I)
  (fixed$upper$bound %==% x$upper$bound)
  (all.equal(fixed$lower, legacy$lower))
  (all.equal(fixed$beta, legacy$beta))
  (fixed$beta > x$beta)
  (all.equal(powered$beta, x$beta))
  (!isTRUE(all.equal(powered$n.I, x$n.I)))
  for (fit in list(fixed, powered)) {
    (all.equal(gsCPOS(1, fit, prior$z, prior$wgts), target, tolerance = 1e-4))
    (all.equal(fit$cposFutilitySpending$achieved_beta, fit$beta))
    (all.equal(
      fit$cposFutilitySpending$achieved_type1,
      sum(fit$upper$prob[, 1])
    ))
  }
  (fixed$cposFutilitySpending$mode %==% "fixed_information")
  (fixed$cposFutilitySpending$fixed_information)
  (powered$cposFutilitySpending$mode %==% "preserve_power")
  (!powered$cposFutilitySpending$fixed_information)
  (all.equal(fixed$cposFutilitySpending$solver$cpos_tol, 1e-6))
  replay <- gsCPOSFutilitySpending(
    x,
    target,
    prior = prior,
    mode = "fixed_information",
    control = list(start = fixed$cposFutilitySpending$free_parameters)
  )
  (all.equal(replay$lower$bound, fixed$lower$bound, tolerance = 1e-5))
})

assert("mode and controls have typed input errors", {
  x <- gsDesign(k = 2)
  prior <- list(z = x$delta, wgts = 1)
  for (mode in list(
    NULL,
    NA_character_,
    "fixed",
    TRUE,
    c("preserve_power", "fixed_information")
  )) {
    (has_condition(
      gsCPOSFutilitySpending(x, .8, prior = prior, mode = mode),
      "gsCPOSFutilitySpending_input_error"
    ))
  }
  (has_condition(
    gsCPOSFutilitySpending(
      x,
      .8,
      prior = prior,
      mode = "fixed_information",
      control = list(ca_tol = 1e-4)
    ),
    "gsCPOSFutilitySpending_input_error"
  ))
  (has_condition(
    gsCPOSFutilitySpending(x, .8, mode = "fixed_information"),
    "gsCPOSFutilitySpending_input_error"
  ))
})
