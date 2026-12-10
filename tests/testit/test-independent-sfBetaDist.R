#-----------------------------------
### Testing sfBetaDist function
#-----------------------------------

assert("Test: alpha - Checking Variable Type, Out-of-Range, Order-of-List", {
  (has_error(sfBetaDist(alpha = "abc", t = c(.1, .4), param = c(0.1, 0.2))))

  (has_error(sfBetaDist(alpha = 0, t = c(.1, .4), param = c(0.1, 0.2))))

  (has_error(sfBetaDist(alpha = -1, t = c(.1, .4), param = c(0.1, 0.2))))
})


assert("Test: t - Checking Variable Type, Out-of-Range, Order-of-List", {
  (has_error(sfBetaDist(alpha = .025, t = "a", param = c(0.1, 0.2))))

  (has_error(sfBetaDist(alpha = .025, t = c("a", "b"), param = c(0.1, 0.2))))

  (has_error(sfBetaDist(alpha = .025, t = c(-.5, .75), param = c(0.1, 0.2))))

  (has_error(sfBetaDist(alpha = .025, t = c(.5, -.75), param = c(0.1, 0.2))))

  (has_error(sfBetaDist(alpha = .025, t = c(1, -5), param = c(0.1, 0.2))))

  (has_error(sfBetaDist(alpha = .025, t = c(-1, 5), param = c(0.1, 0.2))))
})


assert("Test: param - Checking Variable Type, Out-of-Range, Order-of-List", {
  (has_error(sfBetaDist(alpha = .025, t = c(.1, .4), param = c("a", "b"))))

  (has_error(sfBetaDist(alpha = .025, t = c(.1, .4), param = "a")))

  (has_error(sfBetaDist(alpha = .025, t = c(.1, .4), param = 4)))

  (has_error(sfBetaDist(alpha = .025, t = c(.1, .4), param = c(.2, .55, .75))))

  (has_error(sfBetaDist(
    alpha = .025,
    t = c(.1, .4),
    param = c(.2, .45, .55, 0.75, 0.85)
  )))

  (has_error(sfBetaDist(alpha = .025, t = c(.1, .4), param = c(1, 0))))

  (has_error(sfBetaDist(alpha = .025, t = c(.1, .4), param = c(1, -5))))

  (has_error(sfBetaDist(alpha = .025, t = c(.1, .4), param = c(-3, -1))))

  (has_error(sfBetaDist(
    alpha = .025,
    t = c(.1, .4),
    param = c(NULL, 0.2, 0.05, .4)
  )))

  (has_error(sfBetaDist(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.2, NULL, 0.05, .4)
  )))

  (has_error(sfBetaDist(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.1, 0.01, 0.1, 0.4)
  )))

  (has_error(sfBetaDist(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.01, 0.1, 0.4, 0.1)
  )))

  (has_error(sfBetaDist(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.01, -0.1, 0.1, 0.4)
  )))

  (has_error(sfBetaDist(
    alpha = .025,
    t = c(.1, .1),
    param = c(0.01, 0.1, 0.1, 0.1)
  )))

  (has_error(sfBetaDist(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.01, 4, 0.1, 0.4)
  )))
})


assert("Test: output validation for param of length 2 : Source: helper.R)", {
  t <- c(.01, .05, .1, .25, .5, 1)
  param <- c(0.25, 0.1)
  alpha <- 0.025

  sp <- sfBetaDist(alpha, t, param)$spend
  expected_sp <- validate_sfBetaDist(alpha, t, param)
  (all.equal(sp, expected_sp))
})


assert("Test: for param of length 2, t of length 5 : Source: helper.R)", {
  t <- c(.01, .05, .1, .25, .5)
  param <- c(0.25, 0.1)
  alpha <- 0.025

  sp <- sfBetaDist(alpha, t, param)$spend
  expected_sp <- validate_sfBetaDist(alpha, t, param)
  (all.equal(sp, expected_sp))
})


assert("Test: for param of length 2, t of length 7 : Source: helper.R)", {
  t <- c(.01, .05, .1, .25, .5, 1, 1.02)
  param <- c(0.25, 0.1)
  alpha <- 0.025

  sp <- sfBetaDist(alpha, t, param)$spend
  expected_sp <- validate_sfBetaDist(alpha, t, param)
  (all.equal(sp, expected_sp))
})
