assert("method preserves positional calls and one-sided Clopper-Pearson bounds", {
  default <- ciBinomialExact(16, 78, 3, .95, "two.sided")
  (default %==% ciBinomialExact(16, 78, 3, method = "clopper-pearson"))
  (has_error(ciBinomialExact(1, 10, method = "bad"), "arg"))
  (has_error(
    ciBinomialExact(1, 10, alternative = "lower", method = "bad"),
    "arg"
  ))

  for (side in c("lower", "upper")) {
    (is_silent(bound <- ciBinomialExact(16, 78, 3, .975, side)))
    (bound$method %==% "Clopper-Pearson")
    (bound %==% ciBinomialExact(16, 78, 3, .975, side, "clopper-pearson"))
    for (method in c("blaker", "bsc")) {
      (has_warning(
        result <- ciBinomialExact(16, 78, 3, .975, side, method),
        "only to two-sided intervals"
      ))
      (result %==% bound)
    }
  }
})

assert("two-sided limits match independent binomial probability references", {
  # BlakerCI 1.0-6, binom.blaker.limits(tol = 1e-13)
  # BlythStillCasellaCI 1.1.0, blyth.still.casella(digits = 11)
  cases <- rbind(
    # x, n, level, Blaker lower, Blaker upper, BSC lower, BSC upper
    c(0, 1, .95, 0, .95, 0, .95),
    c(0, 10, .95, 0, .282934707786, 0, .28529298251),
    c(5, 11, .99, .134387535291, .806023279422, .13438753529, .80602327943),
    c(6, 21, .90, .132664647202, .475654003888, .13032630727, .47573401922),
    c(6, 21, .95, .132448185587, .506051831124, .13244818558, .50605183113),
    c(16, 78, .95, .123903760625, .308015376732, .12384549484, .30801537674),
    c(39, 78, .999, .319695118798, .680304881202, .32071402208, .67928597792)
  )
  for (i in seq_len(nrow(cases))) {
    x <- cases[i, 1]
    n <- cases[i, 2]
    level <- cases[i, 3]
    default <- ciBinomialExact(x, n, 3, level)
    for (method in c("blaker", "bsc")) {
      result <- ciBinomialExact(x, n, 3, level, method = method)
      (result[1:4] %==% default[1:4])
      (result$conf.level %==% level)
      label <- if (method == "blaker") "Blaker" else "Blyth-Still-Casella"
      (result$method %==% label)
      p <- cases[i, if (method == "blaker") 4:5 else 6:7]
      ve <- 1 - p / (3 * (1 - p))
      (max(abs(c(result$conf.high, result$conf.low) - ve)) < 1e-9)
    }
  }
})

assert("the efficacy transformation preserves zero and all-event limits", {
  for (method in c("clopper-pearson", "blaker", "bsc")) {
    zero <- ciBinomialExact(0, 10, ratio = 2, method = method)
    all_events <- ciBinomialExact(10, 10, ratio = .5, method = method)
    (zero$estimate %==% 1)
    (zero$conf.high %==% 1)
    (all_events$estimate %==% -Inf)
    (all_events$conf.low %==% -Inf)
    (all.equal(
      1 - all_events$conf.high,
      1 / (1 - zero$conf.low),
      tolerance = 1e-12
    ))
  }
})

# Rows correspond to counts 0 through n, columns to probability limits.
probability_limits <- function(n, level, method) {
  alpha <- 1 - level
  if (method == "bsc") {
    return(bscBinomialLimits(n, alpha))
  }
  lower <- if (method == "blaker") {
    vapply(0:n, blakerLowerLimit, numeric(1), n = n, alpha = alpha)
  } else {
    c(0, stats::qbeta(alpha / 2, 1:n, n:1))
  }
  cbind(lower, upper = 1 - rev(lower))
}

assert("Blaker handles tail ties and BSC need not nest across levels", {
  # At the upper endpoint for X = 0 the opposite tail gains X = 6.
  p <- probability_limits(10, .95, "blaker")[1, 2]
  tie <- stats::dbinom(0, 10, p) - stats::pbinom(5, 10, p, lower.tail = FALSE)
  (abs(tie) < 1e-12)
  (probability_limits(21, .95, "bsc")[7, 1] >
    probability_limits(21, .90, "bsc")[7, 1])
  (probability_limits(21, .95, "blaker")[7, 1] <
    probability_limits(21, .90, "blaker")[7, 1])
})

# Between endpoints the acceptance band is fixed and its mass is unimodal.
# Check both one-sided limits with exact membership, including shared
# endpoints. A grid alone could miss a narrow gap between two limits.
minimum_coverage <- function(limits) {
  n <- nrow(limits) - 1L
  lo <- limits[, 1]
  hi <- limits[, 2]
  min(vapply(
    unique(c(lo, hi)),
    function(p) {
      mass <- stats::dbinom(0:n, n, p)
      min(
        sum(mass[lo <= p & hi >= p]),
        if (p > 0) sum(mass[lo < p & hi >= p]) else 1,
        if (p < 1) sum(mass[lo <= p & hi > p]) else 1
      )
    },
    numeric(1)
  ))
}

if (not_cran) {
  assert("exact intervals maintain coverage and symmetry over count families", {
    for (n in c(1, 2, 3, 10, 21, 78, 100)) {
      previous <- NULL
      for (level in c(.1, .5, .90, .95, .99, .999)) {
        blaker <- probability_limits(n, level, "blaker")
        bsc <- probability_limits(n, level, "bsc")
        cp <- probability_limits(n, level, "clopper-pearson")
        for (limits in list(cp, blaker, bsc)) {
          (all(diff(limits[, 1]) >= 0))
          (all(limits[, 1] <= limits[, 2]))
          (max(abs(limits[, 1] + rev(limits[, 2]) - 1)) < 1e-13)
          (minimum_coverage(limits) >= level - 1e-12)
        }
        (all(blaker[, 1] >= cp[, 1] - 1e-13))
        if (!is.null(previous)) {
          (all(blaker[, 1] <= previous + 1e-13))
        }
        previous <- blaker[, 1]
      }
    }
  })
}
