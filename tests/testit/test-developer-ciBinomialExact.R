assert("ciBinomialExact transforms Clopper-Pearson limits to efficacy", {
  result <- ciBinomialExact(x = 16, n = 78, ratio = 3, conf.level = .95)
  probability_ci <- stats::binom.test(16, 78, conf.level = .95)$conf.int
  transform <- function(p) 1 - p / (3 * (1 - p))

  (all.equal(result$estimate, transform(16 / 78)))
  (all.equal(result$conf.low, transform(probability_ci[2])))
  (all.equal(result$conf.high, transform(probability_ci[1])))
  (result$method %==% "Clopper-Pearson")
})

assert("ciBinomialExact supports one-sided efficacy limits", {
  lower <- ciBinomialExact(16, 78, ratio = 3, alternative = "lower")
  upper <- ciBinomialExact(16, 78, ratio = 3, alternative = "upper")

  (all.equal(lower$conf.high, 1))
  (all.equal(upper$conf.low, -Inf))
  (lower$conf.low < lower$estimate)
  (upper$conf.high > upper$estimate)
})

assert("ciBinomialExact validates inputs", {
  (has_error(ciBinomialExact(-1, 10), "non-negative integer"))
  (has_error(ciBinomialExact(11, 10), "cannot exceed"))
  (has_error(ciBinomialExact(1, 0), "positive integer"))
  (has_error(ciBinomialExact(1, 10, ratio = 0), "finite positive scalar"))
  (has_error(ciBinomialExact(1, 10, conf.level = 1), "strictly between"))
})

exact_ci_design <- function() {
  gsSurv(
    k = 3,
    test.type = 4,
    alpha = .025,
    beta = .1,
    timing = c(.45, .7),
    sfu = sfHSD,
    sfupar = -3,
    sfl = sfHSD,
    sflpar = -3,
    ratio = 3,
    hr = .3,
    hr0 = .7
  )
}

assert("repeated exact intervals use equal tails and mirrored ordering", {
  design <- exact_ci_design()
  counts <- toBinomialExact(design)$n.I
  result <- repeatedCIBinomialExact(design, counts, c(12, 23, 38), tol = 1e-6)

  (all.equal(result$tail_alpha, rep(.025, 3)))
  (all(result$conf.low <= result$estimate))
  (all(result$estimate <= result$conf.high))
  (all(is.finite(result$conf.low)))
  (all(result$conf.high <= 1))
})

assert("a one-look repeated interval reduces to Clopper-Pearson", {
  design <- gsSurv(
    k = 1,
    test.type = 1,
    alpha = .025,
    beta = .1,
    ratio = 3,
    hr = .3,
    hr0 = .7
  )
  n <- toInteger(design)$n.I
  x <- 13
  fixed <- ciBinomialExact(x, n, ratio = 3)
  repeated <- repeatedCIBinomialExact(design, n, x, tol = 1e-7)

  (all.equal(repeated$conf.low, fixed$conf.low, tolerance = 1e-6))
  (all.equal(repeated$conf.high, fixed$conf.high, tolerance = 1e-6))
})

assert("sequential exact intervals intersect repeated intervals", {
  design <- exact_ci_design()
  counts <- toBinomialExact(design)$n.I
  repeated <- repeatedCIBinomialExact(design, counts, c(12, 23, 38), tol = 1e-6)
  sequential <- sequentialCIBinomialExact(
    design,
    counts,
    c(12, 23, 38),
    tol = 1e-6
  )

  (all.equal(sequential$conf.low, cummax(repeated$conf.low)))
  (all.equal(sequential$conf.high, cummin(repeated$conf.high)))
  (all(diff(sequential$conf.low) >= 0))
  (all(diff(sequential$conf.high) <= 0))
})

assert("repeated exact confidence intervals validate inputs", {
  design <- exact_ci_design()
  counts <- toBinomialExact(design)$n.I

  (has_error(
    repeatedCIBinomialExact(list(), counts, c(1, 2, 3)),
    "class gsSurv"
  ))
  (has_error(repeatedCIBinomialExact(design, counts, NULL), "must contain"))
  (has_error(
    repeatedCIBinomialExact(design, counts[-1], c(1, 2, 3)),
    "same length"
  ))
  (has_error(
    repeatedCIBinomialExact(design, counts, counts + 1),
    "cannot exceed"
  ))
  (has_error(
    repeatedCIBinomialExact(design, counts, c(1, 2, 3), tol = 0),
    "positive scalar"
  ))
})

doc_ci_design <- function(ratio = 3) {
  gsSurv(
    k = 3,
    test.type = 4,
    timing = c(.45, .7),
    ratio = ratio,
    hr = .3,
    hr0 = .7
  )
}

assert("default repeated exact intervals are unchanged", {
  design <- doc_ci_design()
  result <- repeatedCIBinomialExact(design, c(31, 48, 68), c(12, 23, 38))
  (all.equal(
    result$conf.low,
    c(0.3792904, 0.3477728, 0.2902891),
    tolerance = 1e-6
  ))
  (all.equal(
    result$conf.high,
    c(0.9345737, 0.8562642, 0.7471530),
    tolerance = 1e-6
  ))
})

assert("explicit event time spending reproduces the default and calendar spending differs", {
  design <- doc_ci_design()
  counts <- c(31, 48, 68)
  x <- c(12, 23, 38)
  default <- repeatedCIBinomialExact(
    design,
    counts,
    x,
    conf.level = 0.8,
    tol = 1e-7
  )
  explicit <- repeatedCIBinomialExact(
    design,
    counts,
    x,
    conf.level = 0.8,
    tol = 1e-7,
    usTime = counts / max(design$n.I)
  )
  (all.equal(explicit, default))

  calendar <- repeatedCIBinomialExact(
    design,
    counts,
    x,
    conf.level = 0.8,
    tol = 1e-7,
    usTime = c(0.2, 0.5, 1),
    sfu = sfLDPocock
  )
  (!isTRUE(all.equal(calendar$conf.low, default$conf.low)))

  pocock <- design
  pocock$upper$sf <- sfLDPocock
  pocock$upper$param <- NULL
  original_param <- design$upper$param
  (all.equal(
    repeatedCIBinomialExact(
      design,
      counts,
      x,
      conf.level = 0.8,
      tol = 1e-7,
      sfu = sfLDPocock
    ),
    repeatedCIBinomialExact(pocock, counts, x, conf.level = 0.8, tol = 1e-7)
  ))
  (design$upper$param %==% original_param)
  (all.equal(calendar$tail_alpha, rep(0.1, 3)))
})

assert("scheduled final spending only applies at the identified review", {
  design <- doc_ci_design()
  counts <- c(10, 20, 20)
  x <- c(4, 8, 8)
  clock <- c(0.3, 0.6, 0.9)
  base <- repeatedCIBinomialExact(
    design,
    counts,
    x,
    conf.level = 0.8,
    tol = 1e-7,
    usTime = clock,
    sfu = sfLDPocock
  )
  final <- repeatedCIBinomialExact(
    design,
    counts,
    x,
    conf.level = 0.8,
    tol = 1e-7,
    usTime = clock,
    sfu = sfLDPocock,
    finalReview = 3
  )
  (all.equal(final[1:2, ], base[1:2, ]))
  (final$conf.low[3] >= base$conf.low[3])
  (final$conf.high[3] <= base$conf.high[3])
  (final$conf.low[3] > base$conf.low[3] ||
    final$conf.high[3] < base$conf.high[3])
})

assert("repeated intervals handle zero events, repeated counts and extreme counts", {
  design <- doc_ci_design()
  result <- repeatedCIBinomialExact(
    design,
    n.I = c(0, 0, 12, 12, 12),
    x = c(0, 0, 0, 0, 0),
    conf.level = 0.8,
    usTime = c(0.1, 0.3, 0.6, 1, 1),
    sfu = sfLDPocock,
    finalReview = 4,
    tol = 1e-7
  )
  (all(is.na(result$estimate[1:2])))
  (all.equal(result$conf.low[1:2], c(-Inf, -Inf)))
  (all.equal(result$conf.high[1:2], c(1, 1)))
  (all.equal(result$estimate[3:5], rep(1, 3)))
  (all.equal(result$conf.high[3:5], rep(1, 3)))
  (all(is.finite(result$conf.low[3:5])))
  (all(diff(result$conf.low[3:5]) >= -1e-6))

  all_exp <- repeatedCIBinomialExact(
    design,
    n.I = c(5, 12),
    x = c(5, 12),
    conf.level = 0.8,
    tol = 1e-7,
    usTime = c(0.4, 1),
    sfu = sfLDPocock
  )
  (all.equal(all_exp$estimate, rep(-Inf, 2)))
  (all(is.finite(all_exp$conf.high)))
})

assert("mirrored tails give reciprocal hazard ratio limits", {
  design <- doc_ci_design(ratio = 1)
  counts <- c(20, 35, 50)
  x <- c(5, 12, 17)
  args <- list(
    gsD = design,
    n.I = counts,
    conf.level = 0.8,
    tol = 1e-9,
    usTime = c(0.3, 0.6, 1),
    sfu = sfLDPocock,
    finalReview = 3
  )
  a <- do.call(repeatedCIBinomialExact, c(args, list(x = x)))
  b <- do.call(repeatedCIBinomialExact, c(args, list(x = counts - x)))
  (all.equal(1 / (1 - a$conf.high), 1 - b$conf.low, tolerance = 1e-6))
  (all.equal(1 / (1 - a$conf.low), 1 - b$conf.high, tolerance = 1e-6))
})

assert("inference rejects malformed histories and clocks", {
  design <- doc_ci_design()
  (has_error(
    repeatedCIBinomialExact(design, c(10, 8), c(2, 3)),
    "non-decreasing"
  ))
  (has_error(
    repeatedCIBinomialExact(design, c(10, 20), c(5, 3)),
    "x must be non-decreasing"
  ))
  (has_error(
    repeatedCIBinomialExact(design, c(10, 20), c(2, 15)),
    "increase by more than"
  ))
  (has_error(
    repeatedCIBinomialExact(design, c(10, 20), c(2, 5), usTime = c(0.6, 0.4)),
    "non-decreasing and non-negative"
  ))
  (has_error(
    repeatedCIBinomialExact(design, c(10, 20), c(2, 5), usTime = 0.5),
    "same length"
  ))
  (has_error(
    repeatedCIBinomialExact(design, c(10, 20), c(2, 5), finalReview = 3),
    "finalReview"
  ))
})

assert("exact repeated intervals have simultaneous coverage of at least the nominal level", {
  design <- doc_ci_design(ratio = 1)
  counts <- c(4, 8, 12)
  clock <- c(0.3, 0.6, 1)
  limits <- lapply(seq_along(counts), function(j) {
    lapply(0:counts[j], function(xj) {
      x <- pmin(xj, counts)
      x[seq_len(j)] <- pmin(xj, counts[seq_len(j)])
      x[-seq_len(j)] <- xj
      ci <- repeatedCIBinomialExact(
        design,
        counts,
        x,
        conf.level = 0.8,
        tol = 1e-10,
        usTime = clock,
        sfu = sfLDPocock,
        finalReview = 3
      )
      c(low = ci$conf.low[j], high = ci$conf.high[j])
    })
  })
  paths <- as.matrix(expand.grid(rep(list(0:1), 12)))
  cum <- t(apply(paths, 1, function(z) cumsum(z)[counts]))
  for (hr in c(1, 2)) {
    p <- hr / (1 + hr)
    efficacy <- 1 - hr
    covered <- apply(cum, 1, function(xs) {
      all(vapply(
        seq_along(counts),
        function(j) {
          l <- limits[[j]][[xs[j] + 1]]
          l[["low"]] - 1e-8 <= efficacy && efficacy <= l[["high"]] + 1e-8
        },
        logical(1)
      ))
    })
    weight <- apply(paths, 1, function(z) prod(ifelse(z == 1, p, 1 - p)))
    (sum(weight[covered]) >= 0.8 - 1e-6)
  }
})

assert("repeated intervals are the convex hull of non-rejected values", {
  # Non-monotone cutoffs: 18 of 40 deaths at the final review is not rejected
  # for HR in two separate ranges near the upper limit (0.05 per tail).
  design <- doc_ci_design(ratio = 1)
  counts <- c(6L, 23L, 40L)
  clock <- counts / 40
  ci <- repeatedCIBinomialExact(
    design,
    counts,
    c(3, 10, 18),
    conf.level = 0.9,
    tol = 1e-10,
    usTime = clock,
    sfu = sfLDPocock
  )
  hr_low <- 1 - ci$conf.high[3]
  hr_high <- 1 - ci$conf.low[3]
  rejected <- function(hr) {
    target <- design
    target$ratio <- 1
    target$hr0 <- hr
    too_large <- 18 <=
      binomialExactLowerBound(
        target,
        counts,
        0.05,
        spendingTime = clock,
        sfu = sfLDPocock
      )[3]
    target$hr0 <- 1 / hr
    too_small <- 40 - 18 <=
      binomialExactLowerBound(
        target,
        counts,
        0.05,
        spendingTime = clock,
        sfu = sfLDPocock
      )[3]
    too_large || too_small
  }
  (rejected(1.50))
  (!rejected(1.54))
  (!rejected(0.43))
  (rejected(0.437))
  (!rejected(hr_high * (1 - 1e-6)))
  (!rejected(hr_low * (1 + 1e-6)))
  hr <- c(
    seq(0.2, hr_low * (1 - 1e-6), length.out = 200),
    seq(hr_high * (1 + 1e-6), 4, length.out = 200)
  )
  (all(vapply(hr, rejected, logical(1))))
  (all.equal(c(hr_low, hr_high), c(0.42802, 1.55079), tolerance = 1e-4))
})

assert("the harm paper's repeated 80% interval illustration is reproduced", {
  design <- gsSurvPower(
    k = 3,
    test.type = 6,
    alpha = .025,
    sided = 1,
    astar = .1,
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfLDPocock,
    targetEvents = c(6, 23, 40),
    lambdaC = .001,
    hr = .8,
    hr0 = 1,
    gamma = 100,
    R = 16,
    ratio = 1,
    eta = 0
  )
  ci <- repeatedCIBinomialExact(
    design,
    c(6, 23, 40),
    c(3, 11, 20),
    conf.level = .8,
    tol = 1e-10,
    sfu = sfLDPocock,
    usTime = c(6, 23, 40) / 40
  )
  # Reference values: gsHarmSpendingPaper repeated_ci_80_illustration.csv.
  (all.equal(
    1 - ci$conf.high,
    c(0.129207232480002, 0.440520301284836, 0.605928111833832),
    tolerance = 1e-7
  ))
  (all.equal(
    1 - ci$conf.low,
    c(7.73950483116163, 1.93598737193474, 1.65036079440763),
    tolerance = 1e-7
  ))
})
