assert("gsSurv k=1 uses fixed nSurv sizing", {
  args <- list(
    lambdaC = log(2) / 8,
    hr = 0.7,
    eta = 0.01,
    gamma = 12,
    R = 10,
    T = 22,
    minfup = 12,
    ratio = 1.5,
    alpha = 0.025,
    beta = 0.1
  )

  fixed <- do.call(nSurv, args)
  design <- do.call(gsSurv, c(list(k = 1, sfu = sfPower, sfupar = 3), args))

  (inherits(design, "gsSurv"))
  (inherits(design, "gsDesign"))
  (all.equal(design$k, 1))
  (all.equal(design$test.type, 1))
  (all.equal(design$n.I, fixed$d))
  (all.equal(design$n.fix, fixed$d))
  (all.equal(design$beta, fixed$beta))
  (all.equal(design$upper$spend, args$alpha))
  (all.equal(design$upper$prob[1, ], c(0.025, fixed$power)))
  (is.null(design$lower))
  (all.equal(dim(design$eDC), c(1, ncol(fixed$lambdaC))))
  (has_match(summary(design), I("fixed design with 1 analysis")))
  (!grepl("spending function", summary(design), fixed = TRUE))
})

assert("gsSurv k=1 supports fixed power calculations", {
  args <- list(
    lambdaC = log(2) / 8,
    hr = 0.7,
    gamma = 12,
    R = 10,
    T = 22,
    minfup = 12,
    beta = NULL
  )

  fixed <- do.call(nSurv, args)
  design <- do.call(gsSurv, c(list(k = 1), args))

  (all.equal(design$power, fixed$power))
  (all.equal(design$beta, 1 - fixed$power))
  (all.equal(design$n.I, fixed$d))
})

assert("gsSurvPower k=1 agrees with nSurv fixed power", {
  power_design <- gsSurvPower(
    k = 1,
    lambdaC = log(2) / 8,
    hr = 0.7,
    eta = 0.01,
    gamma = 12,
    R = 10,
    ratio = 1.5,
    plannedCalendarTime = 22,
    minfup = 12
  )
  fixed <- nSurv(
    lambdaC = log(2) / 8,
    hr = 0.7,
    eta = 0.01,
    gamma = 12,
    R = 10,
    T = 22,
    minfup = 12,
    ratio = 1.5,
    beta = NULL
  )

  (inherits(power_design, "gsSurv"))
  (all.equal(power_design$test.type, 1))
  (all.equal(power_design$n.I, fixed$d))
  (all.equal(power_design$power, fixed$power))
  (all.equal(power_design$beta, 1 - fixed$power))
  (is.null(power_design$lower))
  (!power_design$testLower)
})

assert("gsSurvPower k=1 has usable defaults", {
  design <- gsSurvPower(k = 1, plannedCalendarTime = 18)

  (inherits(design, "gsSurv"))
  (all.equal(unname(design$gamma), matrix(1)))
  (all.equal(design$minfup, 6))
  (design$power > 0 && design$power < 1)
})

assert("toInteger supports single-analysis survival designs", {
  designs <- list(
    gsSurv(k = 1),
    gsSurvPower(k = 1, gamma = 10, R = 12, plannedCalendarTime = 18)
  )

  for (design in designs) {
    integer_design <- toInteger(design)

    (inherits(integer_design, "gsSurv"))
    (all.equal(integer_design$k, 1))
    (all.equal(integer_design$test.type, 1))
    (all.equal(integer_design$n.I, round(integer_design$n.I)))
    (integer_design$n.I >= round(design$n.I))
    (all.equal(nrow(integer_design$eDC), 1))
    (inherits(gsBoundSummary(integer_design), "gsBoundSummary"))
  }
})

assert("gsBoundSummary omits interim-only rows for k=1", {
  design <- gsSurv(k = 1)

  summary_default <- gsBoundSummary(design)
  summary_full <- gsBoundSummary(design, exclude = NULL)
  summary_alpha <- gsBoundSummary(design, alpha = c(0.01, 0.05))
  summary_pos <- gsBoundSummary(design, POS = TRUE)

  (inherits(summary_default, "gsBoundSummary"))
  (inherits(summary_pos, "gsBoundSummary"))
  (any(grepl("Trial POS:", summary_pos$Analysis, fixed = TRUE)))
  (!any(c("CP", "CP H1", "PP") %in% summary_full$Value))
  (names(summary_alpha) %==%
    c("Analysis", "Value", "\u03b1=0.025", "\u03b1=0.01", "\u03b1=0.05"))
  (all.equal(
    unname(as.numeric(summary_alpha[summary_alpha$Value == "Z", 3:5])),
    qnorm(1 - c(0.025, 0.01, 0.05)),
    tolerance = 1e-4
  ))
})
