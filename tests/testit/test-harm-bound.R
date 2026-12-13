# ---- gsDesign with test.type 7 (binding harm bound) ----

assert("gsDesign test.type=7 creates valid design", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  (inherits(x, "gsDesign"))
  (all.equal(x$test.type, 7L))
  (all.equal(x$k, 3L))
  # Should have harm component

  (!is.null(x$harm))
  (!is.null(x$harm$bound))
  (!is.null(x$harm$prob))
  (!is.null(x$harm$spend))
  # Harm bound should be below futility bound
  (all(x$harm$bound <= x$lower$bound))
  # Should have lower (futility) bound
  (!is.null(x$lower))
  (!is.null(x$lower$bound))
  # Upper bound should exist
  (!is.null(x$upper))
  (!is.null(x$upper$bound))
  # Prob matrices should have correct dimensions
  (all.equal(nrow(x$harm$prob), x$k))
  (all.equal(nrow(x$upper$prob), x$k))
  (all.equal(nrow(x$lower$prob), x$k))
})

assert("gsDesign test.type=7 has correct alpha", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  # Type I error should be controlled
  (all.equal(sum(x$upper$prob[, 1]), x$alpha, tolerance = x$tol))
})

assert("gsDesign test.type=7 with custom spending functions", {
  x <- gsDesign(
    k = 4,
    test.type = 7,
    alpha = 0.025,
    beta = 0.1,
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfHSD,
    sflpar = -2,
    sfharm = sfHSD,
    sfharmparam = -3
  )
  (inherits(x, "gsDesign"))
  (all.equal(x$test.type, 7L))
  (!is.null(x$harm))
  (all(x$harm$bound <= x$lower$bound))
})

assert("gsDesign test.type=7 with n.fix", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1, n.fix = 800)
  (inherits(x, "gsDesign"))
  (max(x$n.I) > 0)
  (!is.null(x$harm$bound))
})

assert("gsDesign test.type=7 with fixed n.I (via timing)", {
  x0 <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1, n.fix = 800)
  # Verify the design created with n.fix is valid
  (inherits(x0, "gsDesign"))
  (!is.null(x0$harm$bound))
  (all(x0$harm$bound <= x0$lower$bound))
  (all.equal(length(x0$n.I), 3))
})

# ---- gsDesign with test.type 8 (non-binding harm bound) ----

assert("gsDesign test.type=8 creates valid design", {
  x <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1)
  (inherits(x, "gsDesign"))
  (all.equal(x$test.type, 8L))
  # Should have harm component
  (!is.null(x$harm))
  (!is.null(x$harm$bound))
  (!is.null(x$harm$prob))
  (!is.null(x$harm$spend))
  # Harm bound should be below futility bound
  (all(x$harm$bound <= x$lower$bound))
  # Should have lower and upper
  (!is.null(x$lower))
  (!is.null(x$upper))
})

assert("gsDesign test.type=8 has correct alpha (non-binding)", {
  x <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1)
  # For non-binding (test.type=8), falseposnb gives alpha under non-binding assumption
  (all.equal(sum(x$falseposnb), x$alpha, tolerance = x$tol))
})

assert("gsDesign test.type=8 with custom spending functions", {
  x <- gsDesign(
    k = 4,
    test.type = 8,
    alpha = 0.025,
    beta = 0.1,
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfHSD,
    sflpar = -2,
    sfharm = sfHSD,
    sfharmparam = -4
  )
  (inherits(x, "gsDesign"))
  (all.equal(x$test.type, 8L))
  (!is.null(x$harm))
  (all(x$harm$bound <= x$lower$bound))
})

assert("gsDesign test.type=8 with n.fix", {
  x <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1, n.fix = 800)
  (inherits(x, "gsDesign"))
  (max(x$n.I) > 0)
  (!is.null(x$harm$bound))
})

assert("gsDesign test.type=8 with n.fix produces valid harm bounds", {
  x0 <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1, n.fix = 800)
  (inherits(x0, "gsDesign"))
  (!is.null(x0$harm$bound))
  (all(x0$harm$bound <= x0$lower$bound))
  (all.equal(length(x0$harm$bound), 3))
})

# ---- Error handling for harm bound ----

assert("gsDesign test.type=7 errors with non-function sfharm", {
  (has_error(
    gsDesign(k = 3, test.type = 7, sfharm = "not_a_function"),
    "Harm spending function must return object with class spendfn"
  ))
})

assert("gsDesign test.type=8 errors with non-function sfharm", {
  (has_error(
    gsDesign(k = 3, test.type = 8, sfharm = "not_a_function"),
    "Harm spending function must return object with class spendfn"
  ))
})

# ---- summary.gsDesign for test.type 7 and 8 ----

assert("summary.gsDesign for test.type=7", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  s <- summary(x)
  (grepl("binding futility and harm bounds", s))
  (grepl("Harm bounds derived using a", s))
  (grepl("Futility bounds derived using a", s))
})

assert("summary.gsDesign for test.type=8", {
  x <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1)
  s <- summary(x)
  (grepl("non-binding futility and harm bounds", s))
  (grepl("Harm bounds derived using a", s))
})

# ---- print.gsDesign for test.type 7 and 8 ----

assert("print.gsDesign for test.type=7", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  output <- capture.output(print(x))
  (any(grepl("Asymmetric two-sided", output)))
  (any(grepl("Harm bounds", output) | grepl("Harm bound", output)))
  (any(grepl("Futility bound", output) | grepl("Futility bounds", output)))
  (any(grepl("harm bound spending", output)))
  (any(grepl("futility bound beta spending", output)))
  (any(grepl("Harm boundary", output)))
  (any(grepl("Futility boundary", output)))
  (any(grepl("Spending", output) | grepl("Spend", output)))
})

assert("print.gsDesign for test.type=8", {
  x <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1)
  output <- capture.output(print(x))
  (any(grepl("Asymmetric two-sided", output)))
  (any(grepl("trial continues if lower bound is crossed", output)))
  (any(grepl("Harm boundary", output)))
  (any(grepl("Futility boundary", output)))
})

# ---- gsBoundSummary for test.type 7 and 8 ----

assert("gsBoundSummary for test.type=7", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  bs <- gsBoundSummary(x)
  (inherits(bs, "gsBoundSummary"))
  # Should have Harm column
  ("Harm" %in% names(bs))
  ("Futility" %in% names(bs))
  ("Efficacy" %in% names(bs))
  # Should contain expected rows (default exclude removes B-value, Spending, CP, CP H1, PP)
  (any(bs$Value == "Z"))
  (any(bs$Value == "p (1-sided)"))
  (any(grepl("P\\(Cross\\)", bs$Value)))
  (any(grepl("~delta at bound", bs$Value)))
})

assert("gsBoundSummary for test.type=7 with no exclusions", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  bs <- gsBoundSummary(x, exclude = c())
  (inherits(bs, "gsBoundSummary"))
  ("Harm" %in% names(bs))
  # With no exclusions, should contain all rows
  (any(bs$Value == "Z"))
  (any(bs$Value == "Spending"))
  (any(bs$Value == "B-value"))
  (any(bs$Value == "CP"))
  (any(bs$Value == "CP H1"))
  (any(bs$Value == "PP"))
  (any(grepl("P\\(Cross\\)", bs$Value)))
  (any(grepl("~delta at bound", bs$Value)))
})

assert("gsBoundSummary for test.type=8", {
  x <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1)
  bs <- gsBoundSummary(x)
  (inherits(bs, "gsBoundSummary"))
  ("Harm" %in% names(bs))
  ("Futility" %in% names(bs))
  ("Efficacy" %in% names(bs))
})

assert("gsBoundSummary for test.type=7 with exclude", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  bs <- gsBoundSummary(x, exclude = c("Spending", "B-value", "PP"))
  (inherits(bs, "gsBoundSummary"))
  (!any(bs$Value == "Spending"))
  (!any(bs$Value == "B-value"))
  (!any(bs$Value == "PP"))
})

assert("print.gsBoundSummary for test.type=7", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  bs <- gsBoundSummary(x)
  output <- capture.output(print(bs))
  (length(output) > 0)
})

# ---- gsProbability for test.type 7 and 8 ----

assert("gsProbability works with test.type=7 design", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  y <- gsProbability(d = x, theta = x$delta * seq(0, 2, 0.5))
  (inherits(y, "gsDesign"))
  (!is.null(y$harm))
  (!is.null(y$harm$prob))
  # Harm prob should have correct dimensions
  (all.equal(nrow(y$harm$prob), y$k))
  (all.equal(ncol(y$harm$prob), length(y$theta)))
})

assert("gsProbability works with test.type=8 design", {
  x <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1)
  y <- gsProbability(d = x, theta = x$delta * seq(0, 2, 0.5))
  (inherits(y, "gsDesign"))
  (!is.null(y$harm))
  (!is.null(y$harm$prob))
})

# ---- gsLegendText for test.type 7 and 8 ----

assert("gsLegendText for test.type=7", {
  lt <- gsLegendText(7)
  (all.equal(length(lt), 4))
  (lt[[3]] %==% "Futility")
  (lt[[4]] %==% "Harm")
})

assert("gsLegendText for test.type=8", {
  lt <- gsLegendText(8)
  (all.equal(length(lt), 4))
  (lt[[3]] %==% "Futility")
  (lt[[4]] %==% "Harm")
})

# ---- gsDErrorCheck for test.type 7 and 8 ----

assert("gsDErrorCheck sets astar for test.type=7", {
  (has_condition(
    x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1, astar = 0),
    "gsDesign_astar_zero_deprecated",
    type = "warning"
  ))
  # Zero selects the harm-specific default, not the type 5/6 default.
  (all.equal(x$astar, 0.1))
})

assert("gsDErrorCheck sets astar for test.type=8", {
  (has_condition(
    x <- gsDesign(k = 3, test.type = 8, alpha = 0.025, beta = 0.1, astar = 0),
    "gsDesign_astar_zero_deprecated",
    type = "warning"
  ))
  (all.equal(x$astar, 0.1))
})

# ---- Test with different k values ----

assert("gsDesign test.type=7 with k=2", {
  x <- gsDesign(k = 2, test.type = 7, alpha = 0.025, beta = 0.1)
  (inherits(x, "gsDesign"))
  (!is.null(x$harm$bound))
  (all.equal(length(x$harm$bound), 2))
})

assert("gsDesign test.type=8 with k=5", {
  x <- gsDesign(k = 5, test.type = 8, alpha = 0.025, beta = 0.1)
  (inherits(x, "gsDesign"))
  (!is.null(x$harm$bound))
  (all.equal(length(x$harm$bound), 5))
})

# ---- gsBoundSummary with test.type 7/8 and Nname/Information ----

assert("gsBoundSummary for test.type=7 with Nname=Information", {
  x <- gsDesign(k = 3, test.type = 7, alpha = 0.025, beta = 0.1)
  bs <- gsBoundSummary(x, Nname = "Information")
  (inherits(bs, "gsBoundSummary"))
  ("Harm" %in% names(bs))
})

# ---- gsBound/gsBound1 with 0 final spend (produces EXTREMEZ bounds) ----

assert("gsBound handles 0 final futility spend (returns EXTREMEZ)", {
  # With 0 final futility spend, the C code returns -EXTREMEZ lower bound
  result <- gsBound(
    I = c(1, 2, 3),
    trueneg = c(0.1, 0.1, 0),
    falsepos = c(0.01, 0.01, 0.005)
  )
  (result$a[3] <= -19) # near -EXTREMEZ
})

assert("gsBound handles 0 final efficacy spend (returns EXTREMEZ)", {
  result <- gsBound(
    I = c(1, 2, 3),
    trueneg = c(0.1, 0.1, 0.1),
    falsepos = c(0.01, 0.01, 0)
  )
  (result$b[3] >= 19) # near +EXTREMEZ
})

assert("gsBound1 handles 0 final spend (returns EXTREMEZ)", {
  result <- gsBound1(
    theta = 0,
    I = c(1, 2, 3),
    a = c(-3, -3, -3),
    probhi = c(0.01, 0.01, 0)
  )
  (result$b[3] >= 19) # near +EXTREMEZ
})
