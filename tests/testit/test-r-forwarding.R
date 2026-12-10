# Regression tests for forwarding the numerical integration grid parameter r
# from the survival design interfaces and design conversions to gsDesign()
# (#369). The checks record the r received by every internal gsDesign() call
# and replay the group sequential calculation directly at that r.

with_quadrature <- function(method, expr) {
  old <- options(gsDesign.quadrature = method)
  on.exit(options(old), add = TRUE)
  force(expr)
}

# Evaluate expr while recording the r supplied to each gsDesign() call
record_gsDesign_r <- function(expr) {
  seen <- integer()
  real_gsDesign <- gsDesign
  restore <- mock(gsDesign = function(..., r = 18) {
    seen <<- c(seen, r)
    real_gsDesign(..., r = r)
  })
  on.exit(restore(), add = TRUE)
  list(value = force(expr), r = seen)
}

# Direct gsDesign() call with the inputs stored in a survival design
replay_gsDesign <- function(x, r) {
  gsDesign(
    k = x$k,
    test.type = x$test.type,
    alpha = x$alpha,
    beta = x$beta,
    astar = x$astar,
    n.fix = x$n.fix,
    timing = x$timing,
    sfu = x$upper$sf,
    sfupar = x$upper$param,
    sfl = if (is.null(x$lower$sf)) sfHSD else x$lower$sf,
    sflpar = if (is.null(x$lower$param)) -2 else x$lower$param,
    tol = x$tol,
    r = r,
    delta1 = x$delta1,
    delta0 = x$delta0
  )
}

check_bounds_equal <- function(x, y) {
  assert("information and bounds agree", {
    (all.equal(x$n.I, y$n.I, tolerance = 1e-12))
    (all.equal(x$upper$bound, y$upper$bound, tolerance = 1e-12))
    (all.equal(x$lower$bound, y$lower$bound, tolerance = 1e-12))
  })
}

# Fixed accrual example that solves the follow-up duration
followup_args <- list(
  k = 4,
  test.type = 2,
  alpha = 0.025,
  beta = 0.1,
  sfu = sfLDOF,
  timing = c(0.25, 0.5, 0.75, 1),
  lambdaC = 0.03466,
  hr = 0.5,
  eta = 0,
  gamma = 15,
  R = 18,
  T = NULL,
  minfup = NULL,
  ratio = 1,
  method = "Schoenfeld"
)

for (method in c("jt", "gl")) {
  assert(
    paste("gsSurv() forwards r to gsDesign() for multi-look designs:", method),
    {
      for (r in c(4L, 40L)) {
        rec <- with_quadrature(method, record_gsDesign_r(gsSurv(k = 3, r = r)))
        design <- rec$value
        (design$r %==% r)
        (length(rec$r) >= 1)
        (all(rec$r == r))
        check_bounds_equal(
          design,
          with_quadrature(method, replay_gsDesign(design, r))
        )
      }
    }
  )

  assert(
    paste("gsSurv() forwards r when solving the follow-up duration:", method),
    {
      rec <- with_quadrature(
        method,
        record_gsDesign_r(do.call(gsSurv, c(followup_args, list(r = 4L))))
      )
      design <- rec$value
      (design$r %==% 4L)
      (design$variable %==% "Follow-up duration")
      # the bracketing calls, the root search, and the final design
      (length(rec$r) > 3)
      (all(rec$r == 4L))
      check_bounds_equal(
        design,
        with_quadrature(method, replay_gsDesign(design, 4L))
      )
    }
  )

  assert(paste("gsSurvCalendar() forwards r to gsDesign():", method), {
    rec <- with_quadrature(method, record_gsDesign_r(gsSurvCalendar(r = 4L)))
    design <- rec$value
    (design$r %==% 4L)
    (length(rec$r) >= 1)
    (all(rec$r == 4L))
    check_bounds_equal(
      design,
      with_quadrature(method, replay_gsDesign(design, 4L))
    )
  })
}

assert("a coarse grid changes multi-look survival bounds", {
  # a grid parameter well below the default is numerically distinguishable
  (!isTRUE(all.equal(
    gsSurv(k = 3, r = 4)$upper$bound,
    gsSurv(k = 3)$upper$bound
  )))
  (!isTRUE(all.equal(
    gsSurvCalendar(r = 4)$upper$bound,
    gsSurvCalendar()$upper$bound
  )))
})

assert("the default r = 18 is unchanged", {
  design <- gsSurv(k = 3)
  (design$r %==% 18L)
  check_bounds_equal(design, gsSurv(k = 3, r = 18))
  (gsSurvCalendar()$r %==% 18L)
  (gsSurv(k = 1)$r %==% 18L)
})

assert("toInteger() retains the r of the input design", {
  x <- gsSurv(k = 3, r = 4L)
  rec <- record_gsDesign_r(toInteger(x))
  (rec$value$r %==% 4L)
  (length(rec$r) >= 1)
  (all(rec$r == 4L))

  y <- gsDesign(k = 3, n.fix = 100, r = 40L)
  rec <- record_gsDesign_r(toInteger(y, ratio = 1))
  (rec$value$r %==% 40L)
  (all(rec$r == 40L))

  (toInteger(gsSurv(k = 1, r = 40L))$r %==% 40L)
})

assert("toBinomialExact() retains the r of the input design when rebuilding", {
  x <- gsSurv(
    k = 3,
    test.type = 1,
    timing = c(0.45, 0.7),
    lambdaC = 0.001,
    hr = 0.3,
    hr0 = 0.7,
    eta = 5e-04,
    gamma = 10,
    R = 16,
    T = 24,
    minfup = 8,
    ratio = 3,
    r = 4L
  )
  rec <- record_gsDesign_r(toBinomialExact(x, alpha = 0.02))
  (inherits(rec$value, "gsBinomialExact"))
  (length(rec$r) >= 1)
  (all(rec$r == 4L))
})

assert("single look gsSurv() validates and retains r", {
  (gsSurv(k = 1, r = 40)$r %==% 40L)
  (has_error(gsSurv(k = 1, r = 0), "interval"))
  (has_error(gsSurv(k = 1, r = 81), "interval"))
  (has_error(gsSurv(k = 1, r = 2.5), "integer"))
})

assert("out-of-range r is rejected by the multi-look survival interfaces", {
  (has_error(gsSurv(k = 3, r = 0), "interval"))
  (has_error(gsSurv(k = 3, r = 81), "interval"))
  (has_error(gsSurv(k = 3, r = 2.5), "integer"))
  (has_error(gsSurvCalendar(r = 81), "interval"))
  (has_error(do.call(gsSurv, c(followup_args, list(r = 81))), "interval"))
})
