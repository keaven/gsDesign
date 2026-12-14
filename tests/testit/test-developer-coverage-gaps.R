assert("nameperiod formats single and multiple periods", {
  (nameperiod(3) %==% "0-3")
  (nameperiod(c(1, 2, 3)) %==% c("0-1", "1-2", "2-3"))
})

assert("periods builds period endpoints and names", {
  out <- periods(S = c(1, 2), T = 10, minfup = 3, digits = 1)
  (all.equal(out[[1]], c(1, 3, 7)))
  (out[[2]] %==% c("0-1", "1-3", "3-7"))

  out_empty <- periods(S = numeric(0), T = 5, minfup = 2, digits = 1)
  (all.equal(out_empty[[1]], 3))
  (out_empty[[2]] %==% c("0-3", "3-3"))
})

assert("eEvents1 returns detailed output when simple = FALSE", {
  res <- eEvents1(
    lambda = c(0.2, 0.1),
    eta = 0.05,
    gamma = c(1, 1),
    R = c(1, 1),
    S = 1,
    T = 2,
    minfup = 0,
    simple = FALSE
  )
  (all(c("d", "n", "q", "Q", "p", "P", "A") %in% names(res)))
  (is.numeric(res$d))
  (is.numeric(res$n))
})

assert("KT and KTZ validate inputs and return numeric results", {
  (has_error(
    KT(R = Inf, minfup = NULL),
    "Enrollment duration must be specified as finite"
  ))
  (has_error(
    KTZ(x = 1, minfup = NULL, R = Inf),
    "If minimum follow-up is sought, enrollment duration must be finite"
  ))

  val <- KTZ(x = 2, minfup = 1, R = 1, simple = TRUE)
  (is.numeric(val))
})

assert("LFPWE validates method constraints", {
  (has_error(
    LFPWE(method = "Schoenfeld", hr0 = 1.2),
    "Schoenfeld method only supports superiority testing"
  ))
  (has_error(
    LFPWE(method = "Freedman", lambdaC = matrix(c(0.1, 0.2), ncol = 2)),
    "Stratified method not available for Freedman method"
  ))
})

assert("gsnSurv scales outputs based on variable type", {
  base_design <- nSurv(lambdaC = 0.2, hr = 0.7, eta = 0.1, T = 2, minfup = 1)
  gs_scaled <- gsnSurv(base_design, nEvents = base_design$d * 1.1)
  (inherits(gs_scaled, "gsSize"))
  (all.equal(gs_scaled$d, base_design$d * 1.1))
  (gs_scaled$n > base_design$n)

  dur_design <- nSurv(
    lambdaC = 0.2,
    hr = 0.7,
    eta = 0.1,
    R = 1,
    T = NULL,
    minfup = 1
  )
  gs_dur <- gsnSurv(dur_design, nEvents = dur_design$d * 1.05)
  (inherits(gs_dur, "gsSize"))
  (all.equal(gs_dur$d, dur_design$d * 1.05))

  pwr_design <- nSurv(
    lambdaC = 0.2,
    hr = 0.7,
    eta = 0.1,
    T = 2,
    minfup = 1,
    beta = NULL
  )
  pwr_design$tol <- .Machine$double.eps^0.25
  gs_pwr <- gsnSurv(pwr_design, nEvents = pwr_design$d * 1.05)
  (inherits(gs_pwr, "gsSize"))
  (all.equal(gs_pwr$d, pwr_design$d * 1.05))
})

assert("LFPWE runs across supported methods", {
  lf_power <- LFPWE(beta = NULL, T = 6, minfup = 2, R = 2)
  (is.list(lf_power))
  (is.numeric(lf_power$power))

  lf_ss <- LFPWE(beta = 0.2, T = 6, minfup = 2, R = 2)
  (is.list(lf_ss))

  freed <- LFPWE(
    method = "Freedman",
    lambdaC = 0.2,
    hr = 0.7,
    hr0 = 1,
    R = 2,
    T = 6
  )
  (is.list(freed))

  strat <- LFPWE(
    method = "Schoenfeld",
    lambdaC = matrix(c(0.2, 0.1), ncol = 2),
    hr = 0.7,
    hr0 = 1,
    R = 2,
    T = 6
  )
  (is.list(strat))

  bl <- LFPWE(
    method = "BernsteinLagakos",
    hr0 = 1.2,
    R = c(1, 1, 1),
    T = 5,
    minfup = 1
  )
  (is.list(bl))

  bl_sup <- LFPWE(
    method = "BernsteinLagakos",
    hr0 = 1,
    R = c(3, 3),
    T = 4,
    minfup = 1
  )
  (is.list(bl_sup))

  r_adjust <- LFPWE(
    T = 4,
    minfup = 1,
    R = c(3, 3),
    gamma = c(1, 2)
  )
  (is.list(r_adjust))

  r_single <- LFPWE(T = 4, minfup = 1, R = 1, gamma = 2)
  (is.list(r_single))

  r_matrix <- LFPWE(
    T = 5,
    minfup = 1,
    R = c(2, 2, 2),
    gamma = matrix(c(1, 2, 3, 4), nrow = 2)
  )
  (is.list(r_matrix))

  strat_power <- LFPWE(
    method = "Schoenfeld",
    lambdaC = matrix(c(0.2, 0.1), ncol = 2),
    hr = 0.7,
    hr0 = 1,
    R = 2,
    T = 6,
    beta = NULL
  )
  (is.list(strat_power))

  freed_power <- LFPWE(
    method = "Freedman",
    lambdaC = 0.2,
    hr = 0.7,
    hr0 = 1,
    R = 2,
    T = 6,
    beta = NULL
  )
  (is.list(freed_power))
})

assert("KTZ and KT cover additional branches", {
  ktz_val <- KTZ(minfup = 1, R = 1, beta = NULL, simple = TRUE)
  (is.numeric(ktz_val))

  ktz_target <- KTZ(minfup = 1, R = 1, n1Target = 1, simple = TRUE)
  (is.numeric(ktz_target))

  ktz_ratio <- KTZ(
    minfup = 1,
    R = 1,
    simple = TRUE,
    ratio = c(1, 2),
    lambdaC = matrix(c(0.2, 0.1), ncol = 2),
    gamma = matrix(1, nrow = 1, ncol = 2),
    etaC = 0,
    etaE = 0
  )
  (is.numeric(ktz_ratio))

  ktz_full <- KTZ(minfup = 1, R = 1, beta = .2, simple = FALSE)
  (is.list(ktz_full))
  (all(c("n", "d", "T") %in% names(ktz_full)))

  ktz_accrual <- KTZ(
    x = 5,
    minfup = 1,
    R = c(1, 2, 3),
    gamma = matrix(c(1, 2, 3), ncol = 1),
    beta = 0.2,
    simple = FALSE
  )
  (is.list(ktz_accrual))

  kt_full <- KT(minfup = 1, R = 1, n1Target = 10)
  (is.list(kt_full))

  (has_error(
    KT(minfup = NULL, R = 2, gamma = 1, beta = 0.2),
    "With minfup = NULL, trial is under-powered for any follow-up duration"
  ))

  (has_error(
    KT(minfup = 1, R = 0.5, gamma = 1e6, beta = 0.2),
    "With T = NULL, trial is over-powered for any accrual duration"
  ))
})

assert("nEventsIA and print methods are exercised", {
  design <- nSurv(lambdaC = 0.2, hr = 0.7, eta = 0.1, T = 2, minfup = 1)
  ia <- nEventsIA(tIA = 1, x = design, simple = FALSE)
  (all(c("eDC", "eDE", "eNC", "eNE") %in% names(ia)))

  ia_simple <- nEventsIA(tIA = 1, x = design, target = 0.5, simple = TRUE)
  (is.numeric(ia_simple))

  strat_design <- gsSurv(
    k = 3,
    lambdaC = matrix(c(0.2, 0.1), ncol = 2),
    gamma = matrix(1, ncol = 2),
    hr = 0.7,
    eta = 0.1,
    T = 2,
    minfup = 1
  )
  ia_matrix <- nEventsIA(tIA = 1, x = strat_design, target = 0.5, simple = TRUE)
  (is.numeric(ia_matrix))

  gs_size <- gsnSurv(design, nEvents = design$d * 1.1)
  ia_gs <- nEventsIA(tIA = 1, x = gs_size, target = 0.5, simple = TRUE)
  (is.numeric(ia_gs))

  (is_silent(capture.output(print.nSurv(design))))
  (is_silent(capture.output(print.nSurv(design, show_strata = FALSE))))
  (has_error(print.nSurv(list()), "Primary argument must have class nSurv"))

  strat_nsurv <- nSurv(
    lambdaC = matrix(c(0.2, 0.1), ncol = 2),
    gamma = matrix(1, ncol = 2),
    R = 1,
    hr = 0.7,
    eta = 0.1,
    T = 2,
    minfup = 1
  )
  (is_silent(capture.output(print.nSurv(strat_nsurv))))

  no_call <- strat_nsurv
  no_call$call <- NULL
  (is_silent(capture.output(print.nSurv(no_call))))

  gs_design <- gsSurv(
    k = 3,
    lambdaC = 0.2,
    hr = 0.7,
    eta = 0.1,
    T = 2,
    minfup = 1
  )
  (is_silent(capture.output(print.gsSurv(gs_design))))
  (is_silent(capture.output(print.gsSurv(gs_design, show_gsDesign = TRUE))))
  (has_error(print.gsSurv(list()), "Primary argument must have class gsSurv"))

  multi_strata <- gsSurv(
    k = 3,
    lambdaC = matrix(c(0.2, 0.1), ncol = 2),
    gamma = matrix(1, ncol = 2),
    hr = 0.7,
    eta = 0.1,
    T = 2,
    minfup = 1
  )
  (is_silent(capture.output(print.gsSurv(multi_strata, show_strata = TRUE))))

  power_design <- nSurv(
    lambdaC = 0.2,
    hr = 0.7,
    eta = 0.1,
    T = 2,
    minfup = 1,
    beta = NULL
  )
  (is_silent(capture.output(print.nSurv(power_design))))
})
