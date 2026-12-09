assert("gsSurvCalendar basic functionality works", {
  # Test default parameters
  x <- gsSurvCalendar()
  (inherits(x, c("gsSurv", "gsDesign")))
  (all.equal(x$k, 3)) # Default number of analyses
  (all.equal(x$test.type, 4)) # Default test type

  # Test calendar time input validation
  (has_error(
    gsSurvCalendar(calendarTime = c(24, 12, 36)),
    "calendarTime must be an increasing vector"
  ))

  # Test spending type options
  x_info <- gsSurvCalendar(spending = "information")
  x_cal <- gsSurvCalendar(spending = "calendar")
  (!identical(x_info$n.I, x_cal$n.I))

  # Test minimum follow-up validation
  (has_error(
    gsSurvCalendar(calendarTime = c(12, 24), minfup = 25),
    "nSurv: T must be greater than minfup"
  ))
})

assert("gsSurvCalendar matches gsSurv under specific conditions", {
  # Create comparable designs
  cal_design <- gsSurvCalendar(
    test.type = 4,
    calendarTime = c(12, 24, 36),
    spending = "information",
    minfup = 6
  )

  # Get event counts for timing
  nevents <- sapply(cal_design$T, function(x) {
    xx <- nEventsIA(tIA = x, x = cal_design, simple = FALSE)
    sum(xx$eDC) + sum(xx$eDE)
  })
  timing <- nevents / max(nevents)

  # Create matching gsSurv design
  surv_design <- gsSurv(
    k = 3,
    test.type = 4,
    timing = timing,
    T = max(cal_design$T),
    minfup = 6
  )

  # Compare key outputs
  (all.equal(cal_design$n.I, surv_design$n.I, tolerance = 1e-4))
  (all.equal(cal_design$lower$bound, surv_design$lower$bound, tolerance = 1e-4))
  (all.equal(cal_design$upper$bound, surv_design$upper$bound, tolerance = 1e-4))
})

assert("gsSurvCalendar handles different spending functions", {
  # Test with O'Brien-Fleming spending
  x_of <- gsSurvCalendar(
    sfu = sfLDOF,
    sfl = sfLDOF,
    calendarTime = c(12, 24, 36),
    spending = "information"
  )
  (inherits(x_of, c("gsSurv", "gsDesign")))

  # Test with Pocock spending
  x_pocock <- gsSurvCalendar(
    sfu = sfLDPocock,
    sfl = sfLDPocock,
    calendarTime = c(12, 24, 36),
    spending = "information"
  )
  # Do Pocock spending with calendar time
  x_pocock_cal <- gsSurvCalendar(
    sfu = sfLDPocock,
    sfl = sfLDPocock,
    calendarTime = c(12, 24, 36),
    spending = "calendar"
  )
  (inherits(x_pocock_cal, c("gsSurv", "gsDesign")))

  # Verify different spending functions produce different bounds
  (!identical(x_of$upper$bound, x_pocock$upper$bound))
  (!identical(x_pocock$upper$bound, x_pocock_cal$upper$bound))
  # Verify cumulative spending matches spending function for information spending
  (all.equal(
    cumsum(x_pocock$upper$spend),
    sfLDPocock(
      alpha = x_pocock$alpha,
      t = x_pocock$upper$sTime
    )$spend,
    tolerance = 1e-4
  ))
  # Verify cumulative spending matches spending function for calendar time
  (all.equal(
    cumsum(x_pocock_cal$upper$spend),
    sfLDPocock(
      alpha = x_pocock_cal$alpha,
      t = x_pocock_cal$upper$sTime
    )$spend,
    tolerance = 1e-4
  ))
  # Verify spending time is proportion of full T
  (all.equal(x_pocock_cal$upper$sTime, x_pocock_cal$T / max(x_pocock_cal$T)))
})

assert("gsSurvCalendar output structure is correct", {
  x <- gsSurvCalendar()

  # Check essential components
  expected_names <- c(
    "k",
    "test.type",
    "alpha",
    "beta",
    "astar",
    "delta",
    "n.fix",
    "timing",
    "tol",
    "r",
    "n.I",
    "maxn.IPlan",
    "nFixSurv",
    "nSurv",
    "endpoint",
    "delta1",
    "delta0",
    "overrun",
    "usTime",
    "lsTime",
    "upper",
    "lower",
    "theta",
    "falseposnb",
    "en",
    "hr",
    "hr0",
    "R",
    "minfup",
    "gamma",
    "eDC",
    "eDE",
    "eNC",
    "eNE",
    "ratio",
    "lambdaC",
    "etaC",
    "etaE",
    "variable",
    "T"
  )

  (all(expected_names %in% names(x)))

  # Check dimensions of key components
  (all.equal(length(x$n.I), x$k))
  (all.equal(length(x$upper$bound), x$k))
  (all.equal(length(x$lower$bound), x$k))

  # Check class attributes
  (inherits(x$upper, "spendfn"))
  (inherits(x$lower, "spendfn"))
})
