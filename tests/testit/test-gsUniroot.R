# Tests of gsUniroot(), the root finder used throughout the package.

eps <- .Machine$double.eps

# Width within which f changes sign around the root returned. The factor
# allows for rounding in the test of convergence itself.
root_width <- function(root, tol) 1.0001 * (4 * eps * abs(root) + tol)

# Run gsUniroot() and record the points at which f is evaluated
traced_root <- function(f, ...) {
  points <- numeric(0)
  result <- gsUniroot(
    function(x) {
      points <<- c(points, x)
      f(x)
    },
    ...
  )
  list(result = result, points = points)
}

# All functions but `cosine` and `normal` use only correctly rounded
# arithmetic, so that they give the same values on every platform
problems <- list(
  cubic = list(
    f = function(x) x * x * x - 2 * x - 5,
    interval = c(2, 3),
    root = 2.0945514815423265
  ),
  rational = list(
    f = function(x) 1 / x - 2 * x,
    interval = c(0.1, 4),
    root = sqrt(0.5)
  ),
  # A root of multiplicity five, where interpolation is slow
  quintic = list(
    f = function(x) {
      d <- x - 1
      d * d * d * d * d
    },
    interval = c(0, 3),
    root = 1
  ),
  # A jump, where only bisection makes progress
  step = list(
    f = function(x) floor(10 * x) - 3.5,
    interval = c(0, 1),
    root = 0.4
  ),
  # A steep rise between flat tails, as for a power curve
  sigmoid = list(
    f = function(x) {
      x2 <- x * x
      0.5 - 1 / (1 + x2 * x2 * x2)
    },
    interval = c(0, 100),
    root = 1
  ),
  cosine = list(
    f = function(x) cos(x) - x,
    interval = c(0, 1),
    root = 0.7390851332151607
  ),
  normal = list(
    f = function(x) stats::pnorm(x, mean = 1.3) - 0.025,
    interval = c(-20, 20),
    root = 1.3 + stats::qnorm(0.025)
  ),
  # A large root, where the relative part of the tolerance matters
  square = list(
    f = function(x) x * x - 532900,
    interval = c(1, 10000),
    root = 730
  )
)
tolerances <- c(.Machine$double.eps^0.25, 1e-8, 1e-13)

assert("gsUniroot() brackets the root within the tolerance", {
  for (problem in problems) {
    for (tol in tolerances) {
      x <- gsUniroot(problem$f, problem$interval, tol = tol)
      width <- root_width(x$root, tol)
      (abs(x$root - problem$root) <= width)
      (x$f.root == 0 || x$upper - x$lower <= width)
      (x$lower <= x$upper)
      (x$root == x$lower || x$root == x$upper)
      (x$estim.prec %==% (x$upper - x$lower))
      # A zero or a change of sign between the ends of the bracket
      (sign(x$f.lower) * sign(x$f.upper) <= 0)
      (x$f.root %==% problem$f(x$root))
      (x$f.lower %==% problem$f(x$lower))
      (x$f.upper %==% problem$f(x$upper))
      (abs(x$f.root) %==% min(abs(x$f.lower), abs(x$f.upper)))
      (x$iter < 1000L)
    }
  }
})

assert("gsUniroot() returns the components that are documented", {
  x <- gsUniroot(problems$cubic$f, c(2, 3))
  (names(x) %==%
    c(
      "root",
      "f.root",
      "iter",
      "estim.prec",
      "lower",
      "upper",
      "f.lower",
      "f.upper"
    ))
  (is.integer(x$iter))
  (all(vapply(x[names(x) != "iter"], is.double, logical(1))))
  (all(lengths(x) == 1L))
})

# The points below are those visited by stats::uniroot() in R 4.6.2. They pin
# the iteration: a change of the arithmetic in src/gsroot.c shows here.
assert("gsUniroot() visits the points of the zeroin iteration of R 4.6", {
  pinned <- 1e-12

  x <- traced_root(problems$cubic$f, c(2, 3), tol = 1e-8)
  (all.equal(
    x$points,
    c(
      2,
      3,
      2.05882352941176,
      2.52941176470588,
      2.08705176647015,
      2.09460224010413,
      2.09455126658414,
      2.09455148153618,
      2.09455148653619
    ),
    tolerance = pinned
  ))
  (all.equal(x$result$root, 2.0945514815361843, tolerance = pinned))
  (x$result$iter %==% 7L)

  x <- traced_root(problems$rational$f, c(0.1, 4), tol = 1e-8)
  (all.equal(
    x$points,
    c(
      0.1,
      4,
      2.27777777777778,
      1.18888888888889,
      0.688502639539628,
      0.711913488411342,
      0.707170642732103,
      0.707106781158005,
      0.707106786158005
    ),
    tolerance = pinned
  ))
  (all.equal(x$result$root, 0.70710678115800507, tolerance = pinned))
  (x$result$iter %==% 7L)

  x <- traced_root(problems$step$f, c(0, 1), tol = 1e-4)
  (all.equal(
    x$points,
    c(
      0,
      1,
      0.35,
      0.404166666666667,
      0.377083333333333,
      0.390625,
      0.397395833333333,
      0.40078125,
      0.399088541666667,
      0.399934895833333,
      0.400358072916667,
      0.400146484375,
      0.400040690104167,
      0.39998779296875
    ),
    tolerance = pinned
  ))
  (all.equal(x$result$root, 0.39998779296874998, tolerance = pinned))
  (x$result$iter %==% 12L)

  x <- traced_root(problems$sigmoid$f, c(0, 100), tol = 1e-8)
  (all.equal(
    x$points,
    c(
      0,
      100,
      50.00000000005,
      25.000000000025,
      12.5000000000125,
      6.25000000000625,
      3.12500000000312,
      1.56250000000156,
      0.781250000000781,
      1.10891698464039,
      1.00302341546756,
      0.999780383367254,
      1.0000003374172,
      1.000000000037,
      0.999999995037003
    ),
    tolerance = pinned
  ))
  (all.equal(x$result$root, 1.0000000000370037, tolerance = pinned))
  (x$result$iter %==% 13L)

  iterations <- function(problem, tol) {
    gsUniroot(problem$f, problem$interval, tol = tol)$iter
  }
  (vapply(c(1e-4, 1e-8, 1e-13), iterations, 1L, problem = problems$cubic) %==%
    c(5L, 7L, 8L))
  (vapply(c(1e-4, 1e-8, 1e-13), iterations, 1L, problem = problems$quintic) %==%
    c(28L, 52L, 84L))
  (vapply(c(1e-4, 1e-8, 1e-13), iterations, 1L, problem = problems$step) %==%
    c(12L, 25L, 41L))
})

assert("gsUniroot() agrees with stats::uniroot() within the tolerance", {
  for (problem in problems) {
    for (tol in tolerances) {
      x <- gsUniroot(problem$f, problem$interval, tol = tol)
      y <- stats::uniroot(problem$f, problem$interval, tol = tol)
      (abs(x$root - y$root) <= 2 * root_width(x$root, tol))
    }
  }
})

assert("gsUniroot() evaluates f once per iteration and not again at the root", {
  x <- traced_root(problems$cubic$f, c(2, 3), tol = 1e-8)
  (length(x$points) %==% (x$result$iter + 2L))
  (x$points[1:2] %==% c(2, 3))
  (x$result$root %in% x$points)
  # The search ends with a step past the root to close the bracket, so the
  # last point evaluated is not the root
  (x$points[length(x$points)] != x$result$root)
  (x$result$f.root %==% problems$cubic$f(x$result$root))
})

assert("gsUniroot() uses the values at the end points that are given", {
  f <- problems$cubic$f
  x <- traced_root(f, c(2, 3), tol = 1e-8)
  y <- traced_root(f, c(2, 3), f.lower = f(2), f.upper = f(3), tol = 1e-8)
  (y$result %==% x$result)
  (y$points %==% x$points[-(1:2)])
  (length(y$points) %==% y$result$iter)

  # One value given: the other end point is evaluated
  y <- traced_root(f, c(2, 3), f.upper = f(3), tol = 1e-8)
  (y$result %==% x$result)
  (y$points %==% x$points[-2])
})

assert("gsUniroot() accepts the interval as lower and upper", {
  f <- problems$cubic$f
  x <- gsUniroot(f, c(2, 3))
  (gsUniroot(f, lower = 2, upper = 3) %==% x)
  (gsUniroot(f, interval = c(3, 2)) %==% x)
  (gsUniroot(f, c(0, 1), lower = 2, upper = 3) %==% x)
})

assert("gsUniroot() passes further arguments to f", {
  f <- function(x, a, i = 0) x * x - a + i
  (abs(gsUniroot(f, c(0, 3), a = 2, tol = 1e-10)$root - sqrt(2)) < 1e-9)
  # `i` abbreviates `interval`, so `interval` has to be named, as in gsPI()
  x <- gsUniroot(f = f, interval = c(0, 3), i = 1, a = 2, tol = 1e-10)
  (abs(x$root - 1) < 1e-9)
  x <- gsUniroot(f, lower = 0, upper = 3, a = 4, tol = 1e-10)
  (abs(x$root - 2) < 1e-9)
})

assert("gsUniroot() returns an end point at which f is zero", {
  f <- function(x) x * (x - 2)
  x <- traced_root(f, c(0, 1))
  (x$result$root %==% 0)
  (x$result$f.root %==% 0)
  (x$result$iter %==% 0L)
  (x$result$estim.prec %==% 0)
  (c(x$result$lower, x$result$upper) %==% c(0, 0))
  (x$points %==% c(0, 1))
  (gsUniroot(f, c(1, 2))$root %==% 2)
  # The lower end point if f is zero at both
  (gsUniroot(f, c(0, 2))$root %==% 0)
  (gsUniroot(f, c(1, 2), f.lower = -1, f.upper = 0)$root %==% 2)
})

assert("gsUniroot() stops at a point where f is exactly zero", {
  x <- gsUniroot(function(x) x - 0.5, c(0, 2), tol = 1e-13)
  (x$root %==% 0.5)
  (x$f.root %==% 0)
  (x$iter %==% 1L)
})

assert("gsUniroot() converges for the smallest tolerance", {
  for (problem in problems[c("cubic", "cosine", "normal", "square")]) {
    x <- gsUniroot(problem$f, problem$interval, tol = .Machine$double.xmin)
    (x$iter < 100L)
    (x$f.root == 0 || x$upper - x$lower <= 1.0001 * 4 * eps * abs(x$root))
    (abs(x$root - problem$root) <= 1e-13 * abs(problem$root))
  }
})

assert("gsUniroot() rejects an invalid interval", {
  f <- problems$cubic$f
  (has_error(gsUniroot(f, c(2, 2.5, 3)), "'interval' must be a vector"))
  (has_error(gsUniroot(f, 2), "'interval' must be a vector"))
  (has_error(gsUniroot(f, c(2, 2)), "lower < upper"))
  (has_error(gsUniroot(f, lower = 3, upper = 2), "lower < upper"))
  not_finite <- "end points of the interval must be single finite numbers"
  (has_error(gsUniroot(f, c(2, Inf)), not_finite))
  (has_error(gsUniroot(f, c(-Inf, 3)), not_finite))
  (has_error(gsUniroot(f, c(2, NA)), not_finite))
  (has_error(gsUniroot(f, c("2", "3")), not_finite))
  (has_error(gsUniroot(f, lower = c(2, 2.5), upper = 3), not_finite))
  (has_error(gsUniroot(f, lower = numeric(0), upper = 3), not_finite))
  (has_error(gsUniroot(f, c(3, 4)), "not of opposite sign"))
  (has_error(gsUniroot(f, c(2, 3), f.lower = 1, f.upper = 16), "opposite sign"))
})

assert("gsUniroot() requires a single positive finite tolerance", {
  evaluations <- 0L
  f <- function(x) {
    evaluations <<- evaluations + 1L
    x * x * x - 2 * x - 5
  }
  invalid <- list(
    0,
    -1,
    -1e-8,
    Inf,
    -Inf,
    NA_real_,
    NaN,
    NA,
    NULL,
    numeric(0),
    c(1e-6, 1e-5),
    TRUE,
    "1e-6",
    list(1e-6)
  )
  for (tol in invalid) {
    (has_error(
      gsUniroot(f, c(2, 3), tol = tol),
      "'tol' must be a single positive finite number"
    ))
  }
  # The tolerance is checked before f is evaluated
  (evaluations %==% 0L)
  (!has_error(gsUniroot(f, c(2, 3), tol = 1L)))
  (!has_error(gsUniroot(f, c(2, 3), tol = matrix(1e-6))))
})

assert("gsUniroot() rejects values at the end points that are not numbers", {
  f <- problems$cubic$f
  (has_error(
    gsUniroot(function(x) NA_real_, c(2, 3)),
    "f.lower = f(lower) is NA",
    fixed = TRUE
  ))
  (has_error(
    gsUniroot(function(x) if (x > 2) NaN else -1, c(2, 3)),
    "f.upper = f(upper) is NA",
    fixed = TRUE
  ))
  (has_error(gsUniroot(f, c(2, 3), f.lower = NA), "must be a single number"))
  (has_error(
    gsUniroot(function(x) c(x, x) - 2.5, c(2, 3)),
    "f.lower = f(lower) must be a single number",
    fixed = TRUE
  ))
  (has_error(
    gsUniroot(f, c(2, 3), f.upper = c(16, 16)),
    "f.upper = f(upper) must be a single number",
    fixed = TRUE
  ))
  (has_error(gsUniroot(function(x) NULL, c(2, 3)), "must be a single number"))
  (has_error(gsUniroot(function(x) "a", c(2, 3)), "must be a single number"))
  (has_error(gsUniroot(function(x) x > 2.5, c(2, 3)), "single number"))
})

assert("gsUniroot() keeps the sign of infinite values at the end points", {
  f <- function(x) if (x == 0) -Inf else log(x)
  (is_silent(x <- gsUniroot(f, c(0, 3), tol = 1e-10)))
  (abs(x$root - 1) <= root_width(1, 1e-10))
  # No root: the search ends at the pole, where the sign changes
  (is_silent(x <- gsUniroot(function(x) 1 / (x - 1), c(-1, 1), tol = 1e-10)))
  (abs(x$root - 1) <= root_width(1, 1e-10))
})

assert("gsUniroot() replaces values that are not finite with a warning", {
  minus_inf <- function(x) if (x < 0.7) -Inf else x - 0.9
  (has_warning(
    x <- gsUniroot(minus_inf, c(0, 1), tol = 1e-8),
    "-Inf replaced by maximally negative value"
  ))
  (abs(x$root - 0.9) <= root_width(0.9, 1e-8))

  plus_inf <- function(x) if (x > 0.3) Inf else x - 0.1
  (has_warning(
    x <- gsUniroot(plus_inf, c(0, 1), tol = 1e-8),
    "Inf replaced by maximum positive value"
  ))
  (abs(x$root - 0.1) <= root_width(0.1, 1e-8))

  # A missing value counts as positive
  missing_between <- function(x) if (x > 0.25 && x < 0.4) NaN else x^3 - 0.3
  (has_warning(
    x <- gsUniroot(missing_between, c(0, 1), tol = 1e-8),
    "NA/NaN replaced by maximum positive value"
  ))
  (abs(x$root - 0.25) <= root_width(0.25, 1e-8))

  integer_na <- function(x) {
    if (x > 0.2 && x < 0.9) NA_integer_ else as.integer(sign(x - 0.5))
  }
  (has_warning(
    gsUniroot(integer_na, c(0, 1)),
    "NA replaced by maximum positive value"
  ))

  # With check.conv = TRUE such a value is an error
  (has_error(
    gsUniroot(missing_between, c(0, 1), tol = 1e-8, check.conv = TRUE),
    "convergence problem in zero finding: NA/NaN replaced"
  ))
  (!has_error(gsUniroot(problems$cubic$f, c(2, 3), check.conv = TRUE)))
})

assert("gsUniroot() rejects values of f that are not single numbers", {
  invalid <- "invalid function value in 'zeroin'"
  vector_between <- function(x) if (x > 2 && x < 3) c(x, x) else x - 2.5
  (has_error(gsUniroot(vector_between, c(2, 3)), invalid))
  character_between <- function(x) if (x > 2 && x < 3) "a" else x - 2.5
  (has_error(gsUniroot(character_between, c(2, 3)), invalid))
  logical_between <- function(x) if (x > 2 && x < 3) x > 2.5 else x - 2.5
  (has_error(gsUniroot(logical_between, c(2, 3)), invalid))
  null_between <- function(x) if (x > 2 && x < 3) NULL else x - 2.5
  (has_error(gsUniroot(null_between, c(2, 3)), invalid))
})

assert("gsUniroot() accepts integer values of f", {
  x <- gsUniroot(function(x) as.integer(floor(10 * x)) - 3L, c(0, 1))
  (x$f.root %==% 0)
  (x$root >= 0.3 && x$root < 0.4)
})

assert("gsUniroot() reports a search that does not converge", {
  f <- problems$cosine$f
  (has_warning(
    x <- gsUniroot(f, c(0, 1), tol = 1e-13, maxiter = 2),
    "_NOT_ converged in 2 iterations"
  ))
  (x$iter %==% 2L)
  # The best point so far is returned with its bracket
  (x$lower <= problems$cosine$root && problems$cosine$root <= x$upper)
  (x$estim.prec > root_width(x$root, 1e-13))
  (has_warning(
    gsUniroot(f, c(0, 1), tol = 1e-13, maxiter = 1),
    "_NOT_ converged in 1 iteration"
  ))
  (has_error(
    gsUniroot(f, c(0, 1), tol = 1e-13, maxiter = 2, check.conv = TRUE),
    "_NOT_ converged in 2 iterations"
  ))
  # maxiter iterations are enough if the last one meets the tolerance
  needed <- gsUniroot(f, c(0, 1), tol = 1e-13)$iter
  (!has_warning(gsUniroot(f, c(0, 1), tol = 1e-13, maxiter = needed)))
  (has_warning(gsUniroot(f, c(0, 1), tol = 1e-13, maxiter = needed - 1L)))
  (has_error(gsUniroot(f, c(0, 1), maxiter = 0), "'maxiter' must be positive"))
  (has_error(gsUniroot(f, c(0, 1), maxiter = -1), "must be positive"))
})

assert("gsUniroot() passes on an error of f and can be used again", {
  f <- function(x) if (x > 2.2 && x < 2.9) stop("no value here") else x - 2.5
  (has_error(gsUniroot(f, c(2, 3)), "no value here"))
  x <- gsUniroot(problems$cubic$f, c(2, 3), tol = 1e-8)
  (abs(x$root - problems$cubic$root) <= root_width(x$root, 1e-8))
})

assert("gsUniroot() can be nested", {
  square_root <- function(a) {
    gsUniroot(function(x) x * x - a, c(0, 10), tol = 1e-12)$root
  }
  x <- gsUniroot(function(a) square_root(a) - 1.5, c(1, 4), tol = 1e-10)
  (abs(x$root - 2.25) <= 1e-9)
})
