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
