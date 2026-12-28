ve_design <- function() {
  tte <- gsSurv(
    k = 2,
    test.type = 4,
    alpha = .025,
    beta = .1,
    timing = .6,
    sfu = sfHSD,
    sfupar = -3,
    sfl = sfHSD,
    sflpar = -3,
    lambdaC = .002,
    eta = .0001,
    gamma = 10,
    R = 8,
    T = 24,
    minfup = 16,
    hr = .3,
    hr0 = .7,
    ratio = 3
  )
  list(tte = tte, exact = toBinomialExact(tte))
}

assert("VEtable reproduces the approximate and exact tables from one vaccine plan", {
  plan <- toInteger(gsSurv(
    k = 4, test.type = 4, alpha = .025, beta = .17,
    timing = c(.2, .4, .6), ratio = 3, hr0 = .70, hr = .35,
    sfu = sfExponential, sfupar = .4, sfl = sfHSD, sflpar = 2.5,
    R = c(1, 1, 1, 3), gamma = c(2.5, 5, 7.5, 10),
    T = 12, minfup = 6, lambdaC = -log(.985) / 12, eta = -log(.95) / 12
  ))
  approx <- VEtable(plan, ve = .65)
  exact <- VEtable(toBinomialExact(plan), ve = c(.65, .75, .85), tteDesign = plan)

  (inherits(approx, "gsVETable"))
  (attr(approx, "method") %==% "approximate")
  (attr(exact, "method") %==% "exact")
  (names(approx) %==% c(
    "Analysis", "Time", "N", "Cases", "ve_efficacy", "ve_futility",
    "alpha", "beta", "65%"
  ))
  for (tab in list(approx, exact)) {
    (tab$Analysis %==% 1:4)
    (tab$Time %==% plan$T)
    (all.equal(tab$N, c(17176, 21144, 21144, 21144)))
    (all.equal(tab$Cases, c(22, 45, 67, 112)))
  }
  (all.equal(round(approx$ve_efficacy, 2), c(.85, .72, .64, .56)))
  (all.equal(round(approx$ve_futility, 2), c(.33, .47, .51, .56)))
  (approx$ve_efficacy %==% (1 - gsHR(plan$upper$bound, 1:4, plan, ratio = 3)))
  (approx$ve_futility %==% (1 - gsHR(plan$lower$bound, 1:4, plan, ratio = 3)))
  (approx$alpha %==% cumsum(plan$falseposnb))
  (approx$beta %==% cumsum(plan$lower$prob[, 2]))
  (approx$`65%` %==% cumsum(plan$upper$prob[, 2]))
  (approx$alpha[4] > sum(plan$upper$prob[, 1]))
  final <- c(approx$alpha[4], approx$beta[4], approx$`65%`[4])
  (all.equal(round(final, 4), c(.025, .1692, .8308)))
  (exact$Success[1] == 7 && exact$Futility[1] == 16)
  (round(exact$ve_efficacy[1], 2) == .84)
  (round(exact$ve_futility[1], 2) == .11)
  (all(c("65%", "75%", "85%") %in% names(exact)))
})

assert("VEtable totals enrollment across strata and handles missing plan summaries", {
  plan <- gsSurv(
    k = 2, test.type = 4,
    lambdaC = matrix(log(2) / c(10, 16), nrow = 1),
    gamma = matrix(c(.6, .4), nrow = 1)
  )
  tab <- VEtable(plan, ve = .4)
  (tab$N %==% as.vector(round(rowSums(plan$eNC + plan$eNE))))
  plan$N <- plan$falseposnb <- NULL
  (all.equal(VEtable(plan, ve = .4), tab))
})

assert("VEtable respects skipped analyses and keeps fractional case targets", {
  plan <- gsSurv(
    test.type = 4, testUpper = c(TRUE, FALSE, TRUE),
    testLower = c(FALSE, TRUE, FALSE)
  )
  tab <- VEtable(plan, ve = .4)
  (tab$Cases %==% plan$n.I)
  (any(tab$Cases != round(tab$Cases)))
  (is.na(tab$ve_efficacy) %==% !plan$testUpper)
  (is.na(tab$ve_futility) %==% !plan$testLower)
  (tab$alpha[1] == tab$alpha[2])
  (tab$`40%`[1] == tab$`40%`[2])
  (tab$beta[1] == 0 && tab$beta[2] == tab$beta[3])
  (abs(tab$alpha[3] - plan$alpha) < plan$tol)
})

assert("VEtable formats approximate VE and PE without exact case cutoffs", {
  plan <- ve_design()$tte
  tab <- VEtable(plan, ve = .7)
  for (label in c("VE", "PE")) {
    table <- lt(tab, efficacy_label = label)
    spanners <- vapply(table$spanners, `[[`, character(1), "label")
    notes <- vapply(table$footnotes, `[[`, character(1), "text")
    (inherits(table, "lt_tbl"))
    (has_match(table$header$subtitle, "Approximate"))
    (any(grepl(if (label == "VE") "Vaccine" else "Prevention", spanners)))
    (!any(grepl("Experimental Cases", spanners)))
    (!any(grepl("discreteness|Experimental case counts|Exact", notes)))
    (any(grepl("non-binding futility", notes)))
  }
  (lt(tab, subtitle = "My plan")$header$subtitle %==% "My plan")
  (has_match(lt(VEtable(ve_design()$exact, .7))$header$subtitle, "Exact"))
})

assert("VEtable rejects incompatible survival assumptions and misleading HR labels", {
  plan <- ve_design()$tte
  (has_error(VEtable(plan, .5), "design alternative"))
  (has_error(VEtable(plan, c(.7, .8)), "design alternative"))
  (has_error(VEtable(plan, .7, tteDesign = plan), "tteDesign"))
  (has_error(VEtable(plan, .7, ratio = 1), "ratio"))
  (all.equal(VEtable(plan, .7, ratio = 3), VEtable(plan, .7)))
  other_hr <- gsSurvPower(plan, hr = .4, targetEvents = plan$n.I)
  (has_error(VEtable(other_hr, .6), "design alternative"))
  for (type in c(1, 3, 6, 8)) {
    (has_error(VEtable(gsSurv(test.type = type), .4), "test.type = 4"))
  }
  for (label in c("VE", "PE")) {
    (has_error(gsBoundSummary(plan, deltaname = label), "VEtable"))
  }
  summary_hr <- gsBoundSummary(plan)
  hr <- as.numeric(summary_hr$Efficacy[summary_hr$Value == "~HR at bound"])
  (all.equal(hr, round(1 - VEtable(plan, .7)$ve_efficacy, 4)))
  (all.equal(summary_hr, gsBoundSummary(plan, deltaname = "HR")))
})

assert("VEtable summarizes planned vaccine efficacy designs", {
  design <- ve_design()
  result <- VEtable(design$exact, ve = c(.5, .7), tteDesign = design$tte)

  (inherits(result, "gsVETable"))
  (inherits(result, "tbl_df"))
  (inherits(design$exact, "gsBinomialExactSpending"))
  (names(result) %==%
    c(
      "Analysis",
      "Time",
      "N",
      "Cases",
      "Success",
      "Futility",
      "ve_efficacy",
      "ve_futility",
      "alpha",
      "beta",
      "50%",
      "70%"
    ))
  (all.equal(result$Analysis, seq_len(design$exact$k)))
  (all.equal(result$Time, design$tte$T))
  (all.equal(result$Cases, design$exact$n.I))
  (all.equal(
    tail(result$alpha, 1),
    sum(
      gsBinomialExact(
        k = design$exact$k,
        theta = design$exact$theta[1],
        n.I = design$exact$n.I,
        a = design$exact$lower$bound,
        b = design$exact$n.I + 1
      )$lower$prob
    )
  ))
  (all(diff(result$`70%`) >= 0))
  (all.equal(attr(result, "ve"), c(.5, .7)))
  (all.equal(attr(result, "alpha"), design$exact$alpha))
})

assert("VEtable supports observed event tables without timing columns", {
  design <- ve_design()
  updated <- toBinomialExact(design$tte, observedEvents = c(20, 78))
  result <- VEtable(updated, ve = .7)

  (!any(c("Time", "N") %in% names(result)))
  (names(result) %==%
    c(
      "Analysis",
      "Cases",
      "Success",
      "Futility",
      "ve_efficacy",
      "ve_futility",
      "alpha",
      "beta",
      "70%"
    ))
  (all.equal(updated$ratio, design$tte$ratio))
})

assert("VEtable handles one-look designs and inactive bounds", {
  one_look <- ve_design()$exact
  one_look$k <- 1L
  one_look$n.I <- one_look$n.I[1]
  one_look$lower$bound <- one_look$lower$bound[1]
  one_look$upper$bound <- one_look$upper$bound[1]
  one_look$upper$prob <- one_look$upper$prob[1, , drop = FALSE]
  one_look_result <- VEtable(one_look, ve = c(.5, .7))

  (all.equal(dim(one_look_result), c(1, 10)))
  (names(one_look_result) %==%
    c(
      "Analysis",
      "Cases",
      "Success",
      "Futility",
      "ve_efficacy",
      "ve_futility",
      "alpha",
      "beta",
      "50%",
      "70%"
    ))

  one_look$lower$bound <- -1L
  one_look$upper$bound <- one_look$n.I + 1L
  result <- VEtable(one_look, ve = .7)

  (is.na(result$ve_efficacy[1]))
  (is.na(result$ve_futility[1]))
})

assert("lt formats VE tables with standard annotations", {
  design <- ve_design()
  result <- VEtable(design$exact, ve = c(.5, .7), tteDesign = design$tte) |>
    lt(efficacy_label = "PE")

  (inherits(result, "lt_tbl"))
  (result$header$title %==% "Design Bounds and Operating Characteristics")
  (all.equal(
    vapply(result$spanners, `[[`, character(1), "label"),
    c(
      "Experimental Cases at Bound",
      "Power by Prevention Efficacy",
      "Error Spending",
      "Prevention Efficacy at Bound"
    )
  ))
  (all.equal(length(result$footnotes), 5))
  (has_match(
    result$footnotes[[5]]$text,
    I("final value <= 0.025 and may be smaller due to discreteness")
  ))
  (any(vapply(
    result$ops,
    function(op) identical(op$type, "fmt_number") && "Time" %in% op$columns,
    logical(1)
  )))
})

assert("lt formats observed event VE tables without requiring timing", {
  design <- ve_design()
  updated <- toBinomialExact(design$tte, observedEvents = c(20, 78))
  result <- VEtable(updated, ve = .7) |>
    lt(title = "Updated design")

  (result$header$title %==% "Updated design")
  (!any(vapply(
    result$ops,
    function(op) identical(op$type, "fmt_number") && "Time" %in% op$columns,
    logical(1)
  )))
})

assert("VEtable validates inputs", {
  design <- ve_design()

  (has_error(VEtable(list(), .7), "class gsBinomialExact"))
  (has_error(VEtable(design$exact, c(.7, .7)), "unique finite values"))
  (has_error(VEtable(design$exact, 1), "strictly between 0 and 1"))
  (has_error(VEtable(design$exact, .7, tteDesign = list()), "class gsSurv"))
  (has_error(
    VEtable(design$exact, .7, tteDesign = gsSurv(k = 3)),
    "same number of analyses"
  ))

  no_ratio <- design$exact
  no_ratio$ratio <- NULL
  (has_error(VEtable(no_ratio, .7), "ratio must be a finite positive scalar"))
  (inherits(VEtable(no_ratio, .7, ratio = 3), "tbl_df"))
})
