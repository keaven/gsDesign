check_gsSurv_N <- function(x) {
  assert("gsSurv() reports enrollment N at each analysis", {
    (inherits(x, "gsSurv"))
    (all.equal(x$N, rowSums(x$eNC) + rowSums(x$eNE)))
    (length(x$N) == x$k)
  })
}

assert("nSurv returns identical scalar n and N values", {
  designs <- list(
    nSurv(),
    nSurv(
      lambdaC = matrix(log(2) / c(10, 16), nrow = 1),
      gamma = matrix(c(0.6, 0.4), nrow = 1)
    )
  )

  for (design in designs) {
    (length(design$n) == 1)
    (length(design$N) == 1)
    (design$N %==% design$n)
    (all.equal(design$N, sum(design$eNC + design$eNE)))

    integer <- toInteger(design)
    (integer$N %==% integer$n)
  }
})

assert("all gsSurv construction paths return cumulative total N", {
  fixed <- gsSurv(k = 1)
  sequential <- gsSurv(k = 2)
  calendar <- gsSurvCalendar(calendarTime = c(12, 24))
  power <- gsSurvPower(
    k = 2,
    plannedCalendarTime = c(12, 24)
  )
  integer <- toInteger(sequential)

  lapply(
    list(fixed, sequential, calendar, power, integer),
    check_gsSurv_N
  )
  (all.equal(tail(integer$N, 1), round(tail(integer$N, 1))))
})

assert("gsSurv with fixed rates and follow-up solves enrollment duration", {
  gamma <- 1:4
  R <- rep(1, 4)
  minfup <- 12

  design <- gsSurv(
    k = 2,
    lambdaC = log(2) / 12,
    hr = 0.7,
    T = NULL,
    minfup = minfup,
    gamma = gamma,
    R = R
  )

  (design$variable %==% "Accrual duration")
  (all.equal(as.vector(design$gamma), gamma))
  (all.equal(design$R[seq_len(3)], R[seq_len(3)]))
  (design$R[4] > R[4])
  (all.equal(max(design$T), sum(design$R) + minfup))
})
