surv_design_exact_p <- function(test.type = 4) {
  gsSurv(
    k = 3,
    test.type = test.type,
    alpha = 0.025,
    beta = 0.1,
    timing = c(0.45, 0.7),
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfLDOF,
    sflpar = 0,
    lambdaC = 0.001,
    hr = 0.3,
    hr0 = 0.7,
    eta = 5e-04,
    gamma = 10,
    R = 16,
    T = 24,
    minfup = 8,
    ratio = 3
  )
}

exact_pvalue_counts <- c(10L, 20L, 30L)
exact_pvalue_interval <- if (run_full_stress_tests) {
  c(1e-20, 0.9999)
} else {
  c(1e-6, 0.2)
}
exact_pvalue_tol <- if (run_full_stress_tests) 1e-8 else 1e-3
exact_pvalue_maxiter <- if (run_full_stress_tests) 100L else 15L
surv_design_exact_p_cache <- new.env(parent = emptyenv())

surv_design_exact_p_toy <- function(test.type = 4) {
  key <- as.character(test.type)
  if (exists(key, envir = surv_design_exact_p_cache, inherits = FALSE)) {
    return(get(key, envir = surv_design_exact_p_cache, inherits = FALSE))
  }
  design <- surv_design_exact_p(test.type = test.type)
  design$n.I <- exact_pvalue_counts
  design$timing <- exact_pvalue_counts / max(exact_pvalue_counts)
  design$maxn.IPlan <- max(exact_pvalue_counts)
  assign(key, design, envir = surv_design_exact_p_cache)
  design
}

assert("binomialExactLowerBound validates inputs", {
  design <- surv_design_exact_p_toy()

  (has_error(binomialExactLowerBound(list(), c(10, 20), 0.025), "class gsSurv"))

  bad_design <- design
  bad_design$test.type <- 2
  (has_error(
    binomialExactLowerBound(bad_design, c(10, 20), 0.025),
    "test.type must be 1, 4, 6, or 8"
  ))

  (has_error(
    binomialExactLowerBound(design, c(10.5, 20), 0.025),
    "non-decreasing non-negative integers"
  ))
  (has_error(
    binomialExactLowerBound(design, c(20, 10), 0.025),
    "non-decreasing vector of non-negative integers"
  ))
  (has_error(
    binomialExactLowerBound(design, c(10, 20), 1),
    "strictly between 0 and 1"
  ))
  (has_error(
    binomialExactLowerBound(
      design,
      c(10, 20),
      0.025,
      fullSpendFinal = c(TRUE, FALSE)
    ),
    "TRUE or FALSE"
  ))
  (has_error(
    binomialExactLowerBound(
      design,
      c(10, 20),
      0.025,
      spendingTime = c(0.5)
    ),
    "same length as n.I"
  ))
  (has_error(
    binomialExactLowerBound(
      design,
      c(10, 20),
      0.025,
      spendingTime = c(0.6, 0.4)
    ),
    "non-decreasing and non-negative"
  ))
  (has_error(
    binomialExactLowerBound(
      design,
      c(10, 20),
      0.025,
      finalReview = 3
    ),
    "finalReview"
  ))
})

assert("repeatedPValueBinomialExact validates inputs", {
  design <- surv_design_exact_p_toy()
  counts <- exact_pvalue_counts

  (has_error(
    repeatedPValueBinomialExact(gsD = list(), n.I = counts, x = c(1, 2, 3)),
    "class gsSurv"
  ))

  bad_design <- design
  bad_design$test.type <- 2
  (has_error(
    repeatedPValueBinomialExact(gsD = bad_design, n.I = counts, x = c(1, 2, 3)),
    "test.type must be 1, 4, 6, or 8"
  ))

  (has_error(
    repeatedPValueBinomialExact(gsD = design, n.I = counts, x = NULL),
    "x must contain observed experimental arm event counts"
  ))
  (has_error(
    repeatedPValueBinomialExact(gsD = design, n.I = counts, x = c(1.5, 2, 3)),
    "non-negative integers"
  ))
  (has_error(
    repeatedPValueBinomialExact(gsD = design, n.I = counts, x = c(-1, 2, 3)),
    "non-negative"
  ))

  (has_error(
    repeatedPValueBinomialExact(gsD = design, n.I = c(20, 55), x = c(1, 2, 3)),
    "same length"
  ))
  (has_error(
    repeatedPValueBinomialExact(
      gsD = design,
      n.I = c(20, 10, 55),
      x = c(1, 2, 3)
    ),
    "non-decreasing vector of non-negative integers"
  ))
  (has_error(
    repeatedPValueBinomialExact(gsD = design, n.I = counts, x = c(1, 5, 3)),
    "x must be non-decreasing"
  ))
  (has_error(
    repeatedPValueBinomialExact(gsD = design, n.I = counts, x = c(1, 20, 21)),
    "increase by more than"
  ))
  (has_error(
    repeatedPValueBinomialExact(gsD = design, n.I = counts, x = counts + 1L),
    "x cannot exceed n.I"
  ))

  (has_error(
    repeatedPValueBinomialExact(
      gsD = design,
      n.I = counts,
      x = c(1, 2, 3),
      interval = c(0, 0.9)
    ),
    "strictly between 0 and 1"
  ))
  (has_error(
    repeatedPValueBinomialExact(
      gsD = design,
      n.I = counts,
      x = c(1, 2, 3),
      tol = 0
    ),
    "positive scalar"
  ))
  (has_error(
    repeatedPValueBinomialExact(
      gsD = design,
      n.I = counts,
      x = c(1, 2, 3),
      maxiter = 1.5
    ),
    "positive integer"
  ))
})

assert("repeated and sequential exact p-values are coherent", {
  design <- surv_design_exact_p_toy()
  counts <- exact_pvalue_counts
  bound_at_design_alpha <- binomialExactLowerBound(
    gsD = design,
    n.I = counts,
    alpha = design$alpha
  )

  repeated_at_bound <- repeatedPValueBinomialExact(
    gsD = design,
    n.I = counts,
    x = bound_at_design_alpha,
    interval = exact_pvalue_interval,
    tol = exact_pvalue_tol,
    maxiter = exact_pvalue_maxiter,
    check = run_full_stress_tests
  )

  (all.equal(repeated_at_bound$n.I, counts))
  (all.equal(repeated_at_bound$x, bound_at_design_alpha))
  (all(repeated_at_bound$repeated_p_value <= design$alpha * (1 + 1e-2)))
  (all(repeated_at_bound$bound_at_repeated_p_value >= repeated_at_bound$x))

  harder_counts <- pmin(counts, bound_at_design_alpha + 1L)
  repeated_harder <- repeatedPValueBinomialExact(
    gsD = design,
    n.I = counts,
    x = harder_counts,
    interval = exact_pvalue_interval,
    tol = exact_pvalue_tol,
    maxiter = exact_pvalue_maxiter
  )
  (all(repeated_harder$repeated_p_value >= repeated_at_bound$repeated_p_value))

  repeated_default_ni <- repeatedPValueBinomialExact(
    gsD = design,
    x = rep(0L, design$k),
    interval = exact_pvalue_interval,
    tol = 1e-2,
    maxiter = 5L
  )
  (all.equal(repeated_default_ni$n.I, toInteger(design)$n.I))

  seq_p <- sequentialPValueBinomialExact(
    gsD = design,
    n.I = counts,
    x = harder_counts,
    interval = exact_pvalue_interval,
    tol = exact_pvalue_tol,
    maxiter = exact_pvalue_maxiter
  )
  (all.equal(seq_p, min(repeated_harder$repeated_p_value)))
})

assert("exact efficacy p-values support every non-binding test type", {
  for (test_type in c(1, 4, 6, 8)) {
    design <- surv_design_exact_p_toy(test.type = test_type)
    counts <- exact_pvalue_counts
    efficacy_bound <- binomialExactLowerBound(
      gsD = design,
      n.I = counts,
      alpha = design$alpha
    )
    observed <- pmax(efficacy_bound, 0L)
    repeated <- repeatedPValueBinomialExact(
      gsD = design,
      n.I = counts,
      x = observed,
      interval = exact_pvalue_interval,
      tol = exact_pvalue_tol,
      maxiter = exact_pvalue_maxiter
    )

    (all.equal(repeated$n.I, counts))
    (all(repeated$repeated_p_value >= exact_pvalue_interval[1]))
  }

  design8 <- surv_design_exact_p_toy(test.type = 8)
  counts8 <- toInteger(design8)$n.I
  default_result <- repeatedPValueBinomialExact(
    gsD = design8,
    x = rep(0L, design8$k),
    interval = exact_pvalue_interval,
    tol = 1e-2,
    maxiter = 5L
  )
  (all.equal(default_result$n.I, counts8))
})

# Independent enumeration of cumulative lower crossing probabilities.
exact_cumulative_crossing <- function(n.I, a, p0) {
  n <- max(n.I)
  paths <- as.matrix(expand.grid(rep(list(0:1), n)))
  weight <- apply(paths, 1, function(z) prod(ifelse(z == 1, p0, 1 - p0)))
  cum <- t(apply(paths, 1, function(z) c(0, cumsum(z))[n.I + 1]))
  crossed <- vapply(
    seq_along(n.I),
    function(j) {
      ever <- rep(FALSE, nrow(paths))
      for (i in seq_len(j)) {
        ever <- ever | cum[, i] <= a[i]
      }
      sum(weight[ever])
    },
    numeric(1)
  )
  crossed
}

assert("exact lower bounds with zero events, flat counts and flat spending are maximal", {
  design <- surv_design_exact_p_toy()
  p0 <- design$hr0 * design$ratio / (1 + design$hr0 * design$ratio)
  counts <- c(0L, 5L, 5L, 9L)
  clock <- c(0.1, 0.4, 0.7, 1)
  alpha <- 0.1
  a <- binomialExactLowerBound(
    design,
    counts,
    alpha,
    spendingTime = clock
  )
  spend <- design$upper$sf(alpha, clock, design$upper$param)$spend

  (all.equal(a[1], -1L))
  (all(diff(a) >= 0))
  (all(a <= counts - 1L))
  crossing <- exact_cumulative_crossing(counts, a, p0)
  (all(crossing <= spend * (1 + 1e-9)))
  for (j in 2:4) {
    if (a[j] < counts[j] - 1L) {
      more <- a
      more[j] <- a[j] + 1L
      more[seq_len(4)[-seq_len(j)]] <- more[j]
      (exact_cumulative_crossing(counts, more, p0)[j] > spend[j] * (1 + 1e-9))
    }
  }

  flat <- binomialExactLowerBound(
    design,
    c(10L, 20L, 20L),
    alpha,
    spendingTime = c(0.5, 1, 1)
  )
  (all.equal(flat[3], flat[2]))
})

assert("event time spending times reproduce the default and calendar clocks differ", {
  design <- surv_design_exact_p_toy()
  counts <- exact_pvalue_counts
  event_clock <- counts / max(counts)
  (binomialExactLowerBound(design, counts, 0.025) %==%
    binomialExactLowerBound(design, counts, 0.025, spendingTime = event_clock))
  early <- binomialExactLowerBound(
    design,
    counts,
    0.025,
    spendingTime = c(0.5, 0.8, 1)
  )
  (any(early > binomialExactLowerBound(design, counts, 0.025)))
})

assert("the scheduled final review spends fully and preserves earlier bounds", {
  design <- surv_design_exact_p_toy()
  p0 <- design$hr0 * design$ratio / (1 + design$hr0 * design$ratio)
  alpha <- 0.1
  counts <- c(3L, 6L, 9L)
  clock <- c(0.3, 0.6, 0.9)
  without <- binomialExactLowerBound(
    design,
    counts,
    alpha,
    spendingTime = clock
  )
  last_supplied <- binomialExactLowerBound(
    design,
    counts,
    alpha,
    spendingTime = clock,
    finalReview = NULL
  )
  scheduled <- binomialExactLowerBound(
    design,
    counts,
    alpha,
    spendingTime = clock,
    finalReview = 3
  )
  (last_supplied %==% without)
  (all.equal(scheduled[1:2], without[1:2]))
  (scheduled[3] >= without[3])
  (exact_cumulative_crossing(counts, scheduled, p0)[3] <= alpha * (1 + 1e-9))

  # Appending the scheduled final review leaves earlier bounds unchanged.
  appended <- binomialExactLowerBound(
    design,
    c(counts, 10L),
    alpha,
    spendingTime = c(clock, 0.95),
    finalReview = 4
  )
  (all.equal(appended[1:3], without))
  (appended[4] >= appended[3])

  # Reviews after the clock reaches 1 remain valid with flat spending.
  repeated_final <- binomialExactLowerBound(
    design,
    c(counts, 9L, 12L),
    alpha,
    spendingTime = c(0.3, 0.6, 1, 1, 1)
  )
  (all.equal(repeated_final[4], repeated_final[3]))
})

assert("inference spending can be replaced without modifying the design", {
  design <- surv_design_exact_p_toy()
  original_sf <- design$upper$sf
  counts <- exact_pvalue_counts
  pocock <- design
  pocock$upper$sf <- sfLDPocock
  pocock$upper$param <- NULL
  (binomialExactLowerBound(design, counts, 0.025, sfu = sfLDPocock) %==%
    binomialExactLowerBound(pocock, counts, 0.025))
  (design$upper$sf %==% original_sf)

  p_default <- repeatedPValueBinomialExact(
    design,
    counts,
    c(1, 4, 8),
    interval = exact_pvalue_interval,
    tol = exact_pvalue_tol,
    maxiter = exact_pvalue_maxiter
  )
  p_calendar <- repeatedPValueBinomialExact(
    design,
    counts,
    c(1, 4, 8),
    interval = exact_pvalue_interval,
    tol = exact_pvalue_tol,
    maxiter = exact_pvalue_maxiter,
    usTime = c(0.5, 0.8, 1),
    finalReview = 3,
    sfu = sfLDPocock
  )
  (!isTRUE(all.equal(p_default$repeated_p_value, p_calendar$repeated_p_value)))
  (all.equal(
    sequentialPValueBinomialExact(
      design,
      counts,
      c(1, 4, 8),
      interval = exact_pvalue_interval,
      tol = exact_pvalue_tol,
      maxiter = exact_pvalue_maxiter,
      usTime = c(0.5, 0.8, 1),
      finalReview = 3,
      sfu = sfLDPocock
    ),
    min(p_calendar$repeated_p_value)
  ))
})

assert("repeated p-values are the largest alpha without a crossing", {
  # With 9 of 30 events, the bound crosses for alpha near 0.022, not at
  # 0.025, and again from about 0.0276.
  design <- surv_design_exact_p_toy()
  design$hr0 <- 1
  design$ratio <- 1
  counts <- c(7L, 30L)
  clock <- counts / 30
  crosses <- function(alpha) {
    9 <=
      binomialExactLowerBound(
        design,
        counts,
        alpha,
        spendingTime = clock,
        sfu = sfLDPocock
      )[2]
  }
  result <- repeatedPValueBinomialExact(
    design,
    counts,
    c(3, 9),
    interval = c(1e-4, 0.3),
    tol = 1e-9,
    usTime = clock,
    sfu = sfLDPocock
  )
  p <- result$repeated_p_value[2]
  (crosses(0.022))
  (!crosses(0.025))
  (!crosses(p * (1 - 1e-6)))
  (crosses(p))
  (p > 0.025)
  grid <- exp(seq(log(p * (1 + 1e-8)), log(0.3), length.out = 300))
  (all(vapply(grid, crosses, logical(1))))
  (all.equal(result$bound_at_repeated_p_value[2], 9))
})
