exact_median_design <- function(ratio = 1) {
  gsSurv(
    k = 3,
    test.type = 4,
    timing = c(.45, .7),
    ratio = ratio,
    hr = .3,
    hr0 = .7
  )
}

assert("a single analysis gives the midpoint of the beta medians", {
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
  hr <- function(p) p / (3 * (1 - p))
  low <- hr(stats::qbeta(.5, x, n - x + 1))
  high <- hr(stats::qbeta(.5, x + 1, n - x))
  for (f in list(
    repeatedMedianEstimateBinomialExact,
    sequentialMedianEstimateBinomialExact
  )) {
    out <- f(design, n, x, scale = "HR", tol = 1e-10)
    (all.equal(c(out$lower, out$upper), c(low, high), tolerance = 1e-7))
    (all.equal(out$median_unbiased, sqrt(low * high), tolerance = 1e-7))
  }
})

if (not_cran) {
  assert("exact sequential bounds keep their one-sided guarantees", {
    # Enumerates all 216 outcome paths twice.
    design <- exact_median_design()
    counts <- c(5L, 10L, 15L)
    clock <- c(.3, .6, 1)
    increments <- as.matrix(expand.grid(0:5, 0:5, 0:5))
    paths <- t(apply(increments, 1, cumsum))
    fits <- lapply(seq_len(nrow(paths)), function(i) {
      sequentialMedianEstimateBinomialExact(
        design,
        counts,
        paths[i, ],
        usTime = clock,
        sfu = sfLDPocock,
        scale = "HR"
      )
    })
    column <- function(name) t(vapply(fits, function(f) f[[name]], numeric(3)))
    lower <- column("lower")
    upper <- column("upper")
    spend <- sfLDPocock(.5, clock)$spend
    for (hr in c(.5, 1, 2)) {
      p <- hr / (1 + hr)
      weight <- apply(increments, 1, function(d) prod(stats::dbinom(d, 5, p)))
      (all(colSums(weight * (lower > hr)) <= spend + 1e-9))
      (all(colSums(weight * (upper < hr)) <= spend + 1e-9))
    }

    # Swapping arms (ratio 1) inverts the hazard ratio estimate on every path.
    swapped <- t(vapply(
      seq_len(nrow(paths)),
      function(i) {
        sequentialMedianEstimateBinomialExact(
          design,
          counts,
          counts - paths[i, ],
          usTime = clock,
          sfu = sfLDPocock,
          scale = "HR"
        )$median_unbiased
      },
      numeric(3)
    ))
    product <- column("median_unbiased") * swapped
    finite <- is.finite(product)
    (all.equal(product[finite], rep(1, sum(finite)), tolerance = 1e-6))
  })
}

assert("sequential exact bounds are running extremes of the repeated bounds", {
  design <- exact_median_design(ratio = 2)
  counts <- c(10, 22, 35)
  x <- c(2, 9, 14)
  repeated <- repeatedMedianEstimateBinomialExact(
    design,
    counts,
    x,
    usTime = c(.25, .6, .9),
    finalReview = 3,
    sfu = sfLDPocock,
    scale = "HR"
  )
  sequential <- sequentialMedianEstimateBinomialExact(
    design,
    counts,
    x,
    usTime = c(.25, .6, .9),
    finalReview = 3,
    sfu = sfLDPocock,
    scale = "HR"
  )
  (all.equal(sequential$lower, cummax(repeated$lower)))
  (all.equal(sequential$upper, cummin(repeated$upper)))
  (all.equal(
    sequential$median_unbiased,
    sqrt(sequential$lower * sequential$upper)
  ))
  (all.equal(sequential$median_unbiased[1], repeated$median_unbiased[1]))
  (all.equal(repeated$estimate, x / (2 * (counts - x))))
  # The exact repeated estimate is not the conventional estimate.
  (!isTRUE(all.equal(repeated$median_unbiased, repeated$estimate)))
  (all.equal(sequential$spending_time, c(.25, .6, 1)))

  efficacy <- sequentialMedianEstimateBinomialExact(
    design,
    counts,
    x,
    usTime = c(.25, .6, .9),
    finalReview = 3,
    sfu = sfLDPocock
  )
  (attr(efficacy, "scale") %==% "efficacy")
  (all.equal(efficacy$median_unbiased, 1 - sequential$median_unbiased))
  (all.equal(efficacy$lower, 1 - sequential$upper))
  (all.equal(efficacy$upper, 1 - sequential$lower))
})

assert("zero events and all events in one arm are handled", {
  design <- exact_median_design()
  out <- sequentialMedianEstimateBinomialExact(
    design,
    c(0, 6, 12),
    c(0, 0, 6),
    usTime = c(.1, .5, 1),
    sfu = sfLDPocock,
    scale = "HR"
  )
  (is.na(out$estimate[1]))
  (is.na(out$median_unbiased[1]))
  (all.equal(out$median_unbiased[2], 0))
  (is.finite(out$median_unbiased[3]) && out$median_unbiased[3] > 0)
  all_experimental <- sequentialMedianEstimateBinomialExact(
    design,
    c(5, 10),
    c(5, 10),
    usTime = c(.5, 1),
    sfu = sfLDPocock,
    scale = "HR"
  )
  (all.equal(all_experimental$median_unbiased, c(Inf, Inf)))
  (has_error(
    sequentialMedianEstimateBinomialExact(design, c(10, 20), c(5, 3)),
    "x must be non-decreasing"
  ))
  (has_error(sequentialMedianEstimateBinomialExact(
    design,
    c(10, 20),
    c(2, 5),
    scale = "log"
  )))
})
