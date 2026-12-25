assert("gsSurvPower omits schedule by default and appends simplified diagnostics", {
  design <- gsSurv(k = 3, test.type = 4, alpha = 0.025, sided = 1, beta = 0.1,
    lambdaC = log(2) / 12, hr = 0.7, eta = 0.01, gamma = 10, R = 16, minfup = 12, T = 28)
  p_def <- gsSurvPower(x = design)
  p_off <- gsSurvPower(x = design, diagnostics = FALSE)
  p_inh <- gsSurvPower(x = design, diagnostics = TRUE)
  p_on <- gsSurvPower(x = design, targetEvents = c(120, 240, 300), minfup = 14, diagnostics = TRUE)
  p_k1 <- gsSurvPower(k = 1, test.type = 1, lambdaC = log(2) / 12, hr = 0.7,
    gamma = 10, R = 16, plannedCalendarTime = 28, diagnostics = TRUE)
  ana <- p_on$schedule$analyses
  crit <- p_on$schedule$criteria
  (!"schedule" %in% names(p_def) && is.null(p_def$schedule))
  (!"schedule" %in% names(p_off) && is.null(p_off$schedule))
  (names(p_on$schedule) %==% c("analyses", "criteria"))
  (is.data.frame(ana) && is.data.frame(crit) && nrow(p_k1$schedule$analyses) %==% 1L)
  (sort(names(ana)) %==% sort(c("analysis", "time", "binding_reason",
    "all_targets_attained", "capped", "expected_n", "expected_events")))
  (sort(names(crit)) %==% sort(c("analysis", "criterion", "stratum", "label",
    "candidate_time", "attained", "binding", "target")))
  (ana$analysis %==% 1:3 && ana$binding_reason %==% c("targetEvents", "targetEvents", "minfup"))
  (all.equal(ana$time, p_on$T, tolerance = 1e-12))
  (all.equal(ana$expected_n, unname(p_on$N), tolerance = 1e-12))
  (all.equal(ana$expected_events, unname(p_on$n.I), tolerance = 1e-12))
  (!any(p_inh$schedule$criteria$criterion == "minfup"))
  (crit$analysis[crit$criterion == "minfup"] %==% 3L)
})

assert("gsSurvPower diagnostics report stratified enrollment and event criteria", {
  p <- gsSurvPower(k = 2, test.type = 1, alpha = 0.025, sided = 1,
    lambdaC = matrix(log(2) / c(6, 18), ncol = 2), hr = 0.7, eta = 0.01,
    gamma = matrix(c(6, 4), ncol = 2), R = 15, ratio = 1,
    minNPerStratum = matrix(c(36, 48, NA, NA), nrow = 2, byrow = TRUE),
    minFollowUp = c(4, NA), targetEvents = c(40, 90),
    targetEventsPerStratum = matrix(c(15, 10, 40, 30), nrow = 2, byrow = TRUE), diagnostics = TRUE)
  ana <- p$schedule$analyses
  crit <- p$schedule$criteria
  c1 <- crit[which(crit$analysis == 1L & crit$criterion == "minNPerStratum" & crit$stratum == 2L), ]
  c2 <- crit[which(crit$analysis == 2L & crit$criterion == "targetEventsPerStratum" & crit$stratum == 1L), ]
  (all.equal(ana$time[1L], 16, tolerance = 1e-6))
  (ana$capped %==% c(FALSE, FALSE) && ana$all_targets_attained %==% c(TRUE, TRUE))
  (nrow(c1) %==% 1L && c1$binding && c1$attained && c1$target == 48)
  (all.equal(c1$candidate_time, 16, tolerance = 1e-6))
  (ana$binding_reason %==% c(c1$label, "targetEventsPerStratum[2]"))
  (!any(crit$analysis == 2L & crit$criterion == "minNPerStratum"))
  (all(is.na(crit$stratum[crit$criterion == "targetEvents"])))
  (sort(unique(crit$stratum[crit$criterion == "targetEventsPerStratum"])) %==% 1:2)
  (nrow(c2) %==% 1L && c2$attained && !c2$binding)
})

assert("gsSurvPower diagnostics join tied binding criteria with semicolons", {
  base <- gsSurvPower(k = 3, test.type = 1, lambdaC = log(2) / 15, hr = 0.7, eta = 0.01,
    gamma = 10, R = 12, plannedCalendarTime = c(12, 20, 30))
  p <- gsSurvPower(k = 3, test.type = 1, lambdaC = log(2) / 15, hr = 0.7, eta = 0.01,
    gamma = 10, R = 12, plannedCalendarTime = c(12, 20, 24),
    minN = c(120, NA, NA), minTimeFromPreviousAnalysis = c(NA, 8, NA),
    targetEvents = c(NA, base$n.I[2L], 80), maxExtension = c(NA, NA, 6),
    maxCalendarTime = c(NA, NA, 30), diagnostics = TRUE)
  ana <- p$schedule$analyses
  crit <- p$schedule$criteria
  p_sym <- gsSurvPower(k = 2, test.type = 1, lambdaC = matrix(log(2) / c(8, 8), ncol = 2),
    hr = 0.7, eta = 0.01, gamma = matrix(c(5, 5), ncol = 2), R = 12,
    targetEventsPerStratum = matrix(c(20, 20, 40, 40), nrow = 2, byrow = TRUE), diagnostics = TRUE)
  (ana$capped %==% c(FALSE, FALSE, TRUE) && ana$all_targets_attained %==% c(TRUE, TRUE, FALSE))
  (ana$binding_reason[1L] %==% paste(crit$label[crit$analysis == 1L & crit$binding], collapse = "; "))
  (ana$binding_reason[2L] %==% paste(crit$label[crit$analysis == 2L & crit$binding], collapse = "; "))
  (ana$binding_reason[3L] %==% paste(crit$label[crit$analysis == 3L & crit$binding], collapse = "; "))
  (sort(strsplit(ana$binding_reason[1L], "; ", fixed = TRUE)[[1L]]) %==% c("minN", "plannedCalendarTime"))
  (sort(strsplit(ana$binding_reason[2L], "; ", fixed = TRUE)[[1L]]) %==%
    c("minTimeFromPreviousAnalysis", "plannedCalendarTime", "targetEvents"))
  (sort(strsplit(ana$binding_reason[3L], "; ", fixed = TRUE)[[1L]]) %==% c("maxCalendarTime", "maxExtension"))
  (!crit$attained[crit$analysis == 3L & crit$criterion == "targetEvents"])
  (p_sym$schedule$analyses$binding_reason %==%
    rep("targetEventsPerStratum[1]; targetEventsPerStratum[2]", 2L))
})

assert("gsSurvPower diagnostics flag caps cutting off enrollment or follow-up", {
  p <- gsSurvPower(k = 3, test.type = 1, lambdaC = log(2) / 12, hr = 0.7, eta = 0.01,
    gamma = 10, R = 12, minN = c(100, 100, 120), minFollowUp = c(2, 8, 10),
    maxCalendarTime = c(6, 15, 30), diagnostics = TRUE)
  crit_n <- p$schedule$criteria[p$schedule$criteria$criterion == "minN", ]
  (all.equal(p$schedule$analyses$time, c(6, 15, 22), tolerance = 1e-6))
  (all.equal(p$schedule$analyses$expected_n, c(60, 120, 120), tolerance = 1e-6))
  (p$schedule$analyses$capped %==% c(TRUE, TRUE, FALSE))
  (p$schedule$analyses$all_targets_attained %==% c(FALSE, FALSE, TRUE))
  (p$schedule$analyses$binding_reason[1:2] %==% c("maxCalendarTime", "maxCalendarTime"))
  (crit_n$attained %==% c(FALSE, FALSE, TRUE) && crit_n$binding %==% c(FALSE, FALSE, TRUE))
  (all.equal(crit_n$candidate_time, c(12, 18, 22), tolerance = 1e-6))
  (has_warning(p_cap <- gsSurvPower(k = 2, test.type = 1, lambdaC = matrix(log(2) / c(6, 12), ncol = 2),
    hr = 0.7, gamma = matrix(c(4, 0, 6, 6), nrow = 2), R = c(8, 4),
    minNPerStratum = matrix(c(33, NA, NA, NA), nrow = 2),
    plannedCalendarTime = c(1, 24), maxExtension = c(5, NA), diagnostics = TRUE),
    "attainable enrollment is 32"))
  c_s1 <- p_cap$schedule$criteria[p_cap$schedule$criteria$criterion == "minNPerStratum", ]
  (all.equal(p_cap$schedule$analyses$expected_n, c(60, 104), tolerance = 1e-6))
  (p_cap$schedule$analyses$capped %==% c(TRUE, FALSE) && p_cap$schedule$analyses$all_targets_attained %==% c(FALSE, TRUE))
  (p_cap$schedule$analyses$binding_reason %==% c("maxExtension", "plannedCalendarTime"))
  (c_s1$stratum %==% 1L && c_s1$target == 33 && !c_s1$attained && !c_s1$binding && !is.finite(c_s1$candidate_time))
})

assert("gsSurvPower diagnostics reinstate via inputs, ignore custom spending, and keep numerics", {
  d <- gsSurv(k = 2, test.type = 4, alpha = 0.025, sided = 1, beta = 0.1, timing = 0.6,
    usTime = c(0.4, 1), lsTime = c(0.5, 1), lambdaC = log(2) / 12, hr = 0.7,
    eta = 0.01, gamma = 10, R = 16, minfup = 12, T = 28)
  ev <- 0.9 * d$n.I
  p0 <- gsSurvPower(x = d, hr = 0.8, targetEvents = ev)
  p1 <- gsSurvPower(x = d, hr = 0.8, targetEvents = ev, diagnostics = TRUE)
  inp <- p0$inputs; inp$diagnostics <- TRUE
  r0 <- do.call(gsSurvPower, p0$inputs); r1 <- do.call(gsSurvPower, p1$inputs); r_on <- do.call(gsSurvPower, inp)
  p_us <- gsSurvPower(x = d, hr = 0.8, targetEvents = ev, usTime = c(0.35, 1), lsTime = c(0.55, 1), diagnostics = TRUE)
  p_cal <- gsSurvPower(x = d, hr = 0.8, targetEvents = ev, spending = "calendar", diagnostics = TRUE)
  p_mpa <- gsSurvPower(x = d, hr = 0.8, targetEvents = ev, spending = "min_planned_actual", diagnostics = TRUE)
  p_ir0 <- gsSurvPower(x = d, hr = 0.8, targetEvents = ev, informationRates = c(0.5, 0.9), fullSpendingAtFinal = TRUE)
  p_ir1 <- gsSurvPower(x = d, hr = 0.8, targetEvents = ev, informationRates = c(0.5, 0.9), fullSpendingAtFinal = TRUE, diagnostics = TRUE)
  keep <- setdiff(names(p0), c("call", "inputs"))
  (!"schedule" %in% names(r0) && p1$inputs[["diagnostics"]] %==% TRUE)
  (isTRUE(all.equal(r1$schedule, p1$schedule, tolerance = 1e-12)) && isTRUE(all.equal(r_on$schedule, p1$schedule, tolerance = 1e-12)))
  (isTRUE(all.equal(p_us$schedule, p1$schedule, tolerance = 1e-12)) && isTRUE(all.equal(p_cal$schedule, p1$schedule, tolerance = 1e-12)))
  (isTRUE(all.equal(p_mpa$schedule, p1$schedule, tolerance = 1e-12)) && isTRUE(all.equal(p_ir1$schedule, p1$schedule, tolerance = 1e-12)))
  (abs(p_cal$power - p1$power) > 1e-3 && abs(p_mpa$power - p1$power) > 1e-2)
  (setdiff(names(p1), c("call", "inputs", "schedule")) %==% keep)
  (isTRUE(all.equal(p1[keep], p0[keep], tolerance = 1e-15)) && isTRUE(all.equal(p_ir1[keep], p_ir0[keep], tolerance = 1e-15)))
  (max(abs(p1$upper$prob - p0$upper$prob)) == 0 && max(abs(p1$lower$prob - p0$lower$prob)) == 0)
})
