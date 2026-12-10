#-----------------------------------
# Test sfNormal function
#-----------------------------------

assert("Test: alpha - Checking Variable Type, Out-of-Range,  Order-of-List", {
  (has_error(sfNormal(alpha = "abc", t = c(.1, .4), param = c(0.1, 0.2))))

  (has_error(sfNormal(alpha = -1, t = c(.1, .4), param = c(0.1, 0.2))))
})


assert("Test: t - Checking Variable Type, Out-of-Range,  Order-of-List", {
  (has_error(sfNormal(alpha = .025, t = c("a", "b"), param = c(0.1, 0.2))))

  (has_error(sfNormal(alpha = .025, t = c(-.5, .75), param = c(0.1, 0.2))))

  (has_error(sfNormal(alpha = .025, t = c(-1, -6), param = c(0.1, 0.2))))
})


assert("Test: param:  - Checking Variable Type, Out-of-Range,  Order-of-List", {
  (has_error(sfNormal(alpha = .025, t = c(.1, .4), param = c("a", "b"))))

  (has_error(sfNormal(alpha = .025, t = c(.1, .4), param = .4)))

  (has_error(sfNormal(alpha = .025, t = c(.1, .4), param = c(.4))))

  (has_error(sfNormal(alpha = .025, t = c(.1, .4), param = c(.2, .55, .75))))

  (has_error(sfNormal(
    alpha = .025,
    t = c(.1, .4),
    param = c(.2, .45, .55, 0.75, 0.85)
  )))

  (has_error(sfNormal(
    alpha = .025,
    t = c(.1, .4),
    param = c(.2, .45, .55, 0.75, 0.85)
  )))

  (has_error(sfNormal(alpha = .025, t = c(.1, .4), param = c(0, 0))))

  (has_error(sfNormal(alpha = .025, t = c(.1, .4), param = c(.1, -5))))

  (has_error(sfNormal(alpha = .025, t = c(.1, .4), param = c(.1, 0))))

  (has_error(sfNormal(
    alpha = .025,
    t = c(.1, .4),
    param = c(NULL, 0.2, 0.05, .4)
  )))

  (has_error(sfNormal(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.1, 0.01, 0.1, 0.4)
  )))

  (has_error(sfNormal(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.01, 0.1, 0.4, 0.1)
  )))

  (has_error(sfNormal(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.01, -0.1, 0.1, 0.4)
  )))

  (has_error(sfNormal(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.4, 0.1, 0.1, 0.4)
  )))
})


assert("Test: output validation param of length 2, Source: helper.R", {
  t <- c(0.2, 0.5, .7, 1)
  param <- c(0, 1)
  alpha <- 0.025

  sp <- sfNormal(alpha, t, param)$spend
  expected_sp <- validate_sfNormal(alpha, t, param)
  (all.equal(sp, expected_sp))
})

assert("Test: output validation with param of length 4, Source: helper.R", {
  t <- c(0.2, 0.5, 0.7, 1)
  param <- c(0.01, 0.1, 0.1, 0.4)
  alpha <- 0.025

  sp <- sfNormal(alpha, t, param)$spend
  expected_sp <- validate_sfNormal(alpha, t, param)
  (all.equal(sp, expected_sp))
})
