assert("schedule captures enrollment plus followup, spacing, and event targets", {
  plan <- gsSurv(
    k = 2, test.type = 4, alpha = 0.025, beta = 0.1,
    timing = 0.6, sfu = sfLDOF, sfl = sfHSD, sflpar = -2,
    lambdaC = log(2) / 12, hr = 0.75, eta = -log(1 - 0.012) / 12,
    gamma = c(15, 30, 30), R = c(3, 3, 18), T = NULL, minfup = NULL
  )
  pwr <- gsSurvPower(
    x = plan, diagnostics = TRUE,
    gamma = c(15, 30, 30),
    targetEvents = plan$n.I,
    minN = c(675, NA),
    minFollowUp = c(6, NA),
    minTimeFromPreviousAnalysis = c(NA, 18)
  )
  ana <- pwr$schedule$analyses
  crit <- pwr$schedule$criteria

  (all.equal(ana$time, c(30, 48), tolerance = 1e-3))
  (ana$binding_reason %==% c("minN + minFollowUp", "minTimeFromPreviousAnalysis"))
  (ana$capped %==% c(FALSE, FALSE))
  (ana$all_targets_attained %==% c(TRUE, TRUE))

  c1_minn <- crit[crit$analysis == 1L & crit$criterion == "minN", ]
  c1_ev <- crit[crit$analysis == 1L & crit$criterion == "targetEvents", ]
  c2_sp <- crit[crit$analysis == 2L & crit$criterion == "minTimeFromPreviousAnalysis", ]
  c2_ev <- crit[crit$analysis == 2L & crit$criterion == "targetEvents", ]

  (c1_minn$label %==% "minN + minFollowUp")
  (c1_minn$target %==% 675)
  (all.equal(c1_minn$candidate_time, 30, tolerance = 1e-3))
  (isTRUE(c1_minn$binding) && isTRUE(c1_minn$attained))

  (c1_ev$candidate_time < 29)
  (!isTRUE(c1_ev$binding) && isTRUE(c1_ev$attained))

  (c2_sp$target %==% 18)
  (all.equal(c2_sp$candidate_time, ana$time[1L] + 18, tolerance = 1e-12))
  (isTRUE(c2_sp$binding) && isTRUE(c2_sp$attained))

  (c2_ev$candidate_time < 47)
  (!isTRUE(c2_ev$binding) && isTRUE(c2_ev$attained))
})

assert("gsSurvPower builds schedule details only when requested", {
  args <- list(
    k = 1, test.type = 1, alpha = 0.025, hr = 0.7,
    lambdaC = 0.06, gamma = 10, R = 16, plannedCalendarTime = 26
  )
  plain <- do.call(gsSurvPower, args)
  (is.null(plain[["schedule"]]))
  detailed <- do.call(gsSurvPower, c(args, list(diagnostics = TRUE)))
  (detailed$power %==% plain$power)
  (detailed$schedule$analyses$binding_reason %==% "plannedCalendarTime")
  (detailed$schedule$criteria$binding %==% TRUE)
  (has_error(do.call(gsSurvPower, c(args, list(diagnostics = NA))), "diagnostics"))
  (has_error(do.call(gsSurvPower, c(args, list(diagnostics = 1))), "diagnostics"))
})

assert("hard cutoffs and the positive time floor retain their own dates", {
  fit <- function(n) gsSurvPower(
    k = 1, test.type = 1, lambdaC = 0.06, hr = 0.7, gamma = 10,
    R = 12, minN = n, maxCalendarTime = 9.99995, diagnostics = TRUE
  )
  early <- fit(100)$schedule$analyses
  (early$capped && !early$all_targets_attained)
  (early$binding_reason %==% "maxCalendarTime")
  (fit(0)$schedule$analyses$binding_reason %==% "positiveTime")
})
