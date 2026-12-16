assert("survival calculations require a positive finite numeric tolerance", {
  design <- gsSurv(k = 2, test.type = 1)
  invalid <- list(
    -1,
    0,
    Inf,
    -Inf,
    NA_real_,
    NaN,
    NULL,
    numeric(0),
    c(1e-6, 1e-5),
    matrix(1e-6),
    TRUE,
    "1e-6"
  )
  msg <- "tol must contain finite, positive numeric values"
  for (tol in invalid) {
    (has_error(nSurv(T = NULL, tol = tol), msg))
    (has_error(gsSurv(k = 1, tol = tol), msg))
    (has_error(gsSurvPower(design, targetEvents = design$n.I, tol = tol), msg))
    (has_error(tEventsIA(design, tol = tol), msg))
    (has_error(gsDesign(tol = tol), msg))
    (has_error(gsSurvCalendar(calendarTime = c(12, 24, 36), tol = tol), msg))
  }
})

assert("survival calculations agree on analysis times with a custom tolerance", {
  tol <- 1e-6
  fixed <- nSurv(T = NULL, tol = tol)
  design <- gsSurv(k = 2, test.type = 1, tol = tol)
  power <- gsSurvPower(design, targetEvents = design$n.I, tol = tol)
  interim <- tEventsIA(design, timing = design$timing[1], tol = tol)

  (fixed$tol %==% tol)
  (design$tol %==% tol)
  (power$tol %==% tol)
  (all(abs(power$T - design$T) <= tol))
  (abs(interim$T - design$T[1]) <= tol)
})
