exact_cp_design <- function(test.type = 4) {
  gsSurv(
    k = 2,
    test.type = test.type,
    alpha = .025,
    beta = .1,
    timing = .5,
    sfu = sfHSD,
    sfupar = -3,
    sfl = sfHSD,
    sflpar = -3,
    ratio = 3,
    hr = .3,
    hr0 = .7
  ) |>
    toBinomialExact()
}

assert("exact conditional power agrees with a direct one-look calculation", {
  design <- exact_cp_design()
  i <- 1
  observed <- design$lower$bound[i] + 1L
  p <- .3
  result <- gsCPBinomialExact(design, i = i, x.i = observed, theta = p)
  increment <- design$n.I[2] - design$n.I[1]

  expected_efficacy <- stats::pbinom(
    design$lower$bound[2] - observed,
    increment,
    p
  )
  expected_futility <- stats::pbinom(
    design$upper$bound[2] - observed - 1L,
    increment,
    p,
    lower.tail = FALSE
  )
  (all.equal(result$lower$prob[1, 1], expected_efficacy))
  (all.equal(result$upper$prob[1, 1], expected_futility))
  (all.equal(
    result$continuation[1, 1],
    1 - expected_efficacy - expected_futility
  ))
  (all.equal(result$conditional_power, expected_efficacy))
})

assert("VE assumptions are converted using the retained randomization ratio", {
  design <- exact_cp_design()
  observed <- design$lower$bound[1] + 1L
  result <- gsCPBinomialExact(design, x.i = observed, ve = c(.5, .7))

  (all.equal(result$theta, 3 * (1 - c(.5, .7)) / (1 + 3 * (1 - c(.5, .7)))))
  (all.equal(result$efficacy, c(.5, .7)))
  (result$conditional_power[2] > result$conditional_power[1])
})

assert("non-binding conditional power ignores future futility", {
  design <- gsSurv(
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
  ) |>
    toBinomialExact()
  observed <- design$lower$bound[1] + 1L
  binding <- gsCPBinomialExact(design, x.i = observed, ve = .7)
  nonbinding <- gsCPBinomialExact(
    design,
    x.i = observed,
    ve = .7,
    binding = FALSE
  )

  (all.equal(nonbinding$upper$bound, design$n.I[2:3] + 1L))
  (all.equal(nonbinding$conditional_futility, 0))
  (binding$conditional_futility > 0)
  (nonbinding$conditional_power > binding$conditional_power)
})

assert("current boundary crossing does not prevent conditioning", {
  design <- exact_cp_design()
  below_efficacy <- max(0L, design$lower$bound[1] - 1L)
  above_futility <- min(design$n.I[1], design$upper$bound[1] + 1L)

  efficacy_result <- gsCPBinomialExact(design, x.i = below_efficacy, ve = .7)
  futility_result <- gsCPBinomialExact(design, x.i = above_futility, ve = .7)

  (all.equal(efficacy_result$x.i, below_efficacy))
  (all.equal(futility_result$x.i, above_futility))
  (all(
    efficacy_result$conditional_power >= 0 &
      efficacy_result$conditional_power <= 1
  ))
  (all(
    futility_result$conditional_power >= 0 &
      futility_result$conditional_power <= 1
  ))
})

assert("default assumptions include observed, null, and alternative probabilities", {
  design <- exact_cp_design(test.type = 1)
  observed <- design$lower$bound[1] + 1L
  result <- gsCPBinomialExact(design, x.i = observed)

  (all.equal(result$theta, unique(c(observed / design$n.I[1], design$theta))))
  (length(result$conditional_power) == length(result$theta))
})

assert("exact conditional power validates inputs", {
  design <- exact_cp_design()
  observed <- design$lower$bound[1] + 1L

  (has_error(gsCPBinomialExact(list(), x.i = observed), "toBinomialExact"))
  (has_error(gsCPBinomialExact(design, i = 2, x.i = observed), "x$k - 1"))
  (has_error(gsCPBinomialExact(design, x.i = 1.5), "integer"))
  (has_error(
    gsCPBinomialExact(design, x.i = observed, theta = .3, ve = .7),
    "at most one"
  ))
  (has_error(
    gsCPBinomialExact(design, x.i = observed, theta = -.1),
    "between 0 and 1"
  ))
  (has_error(
    gsCPBinomialExact(design, x.i = observed, binding = NA),
    "TRUE or FALSE"
  ))
})

assert("updated observed event designs have stable activity flags", {
  scaffold <- gsSurv(
    k = 3,
    test.type = 4,
    alpha = .025,
    beta = .1,
    timing = c(.45, .7),
    ratio = 3,
    hr = .3,
    hr0 = .7
  )
  design <- toBinomialExact(scaffold, observedEvents = c(20, 78))
  observed <- design$lower$bound[1] + 1L

  (!has_warning(
    result <- gsCPBinomialExact(design, x.i = observed, ve = c(.3, .7))
  ))
  (all.equal(dim(result$lower$prob), c(1, 2)))
})
