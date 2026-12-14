#-----------------------------------
### Testing sfPoints function
#-----------------------------------

assert("Test: alpha - - Variable Type,  Out-of-range", {
  (has_error(sfPoints(alpha = "abc", t = c(.1, .4), param = c(0.1, 0.2))))

  (has_error(sfPoints(alpha = 0, t = c(.1, .4), param = c(0.1, 0.2))))

  (has_error(sfPoints(alpha = -1, t = c(.1, .4), param = c(0.1, 0.2))))
})


assert("Test: t - Checking Variable Type, Out-of-Range,  Order-of-List", {
  (has_error(sfPoints(alpha = .025, t = "a", param = c(0.1, 0.2))))

  (has_error(sfPoints(alpha = .025, t = c("a", "b"), param = c(0.1, 0.2))))

  (has_error(sfPoints(alpha = .025, t = c(-.5, .75), param = c(0.1, 0.2))))

  (has_error(sfPoints(alpha = .025, t = c(.5, -.75), param = c(0.1, 0.2))))

  (has_error(sfPoints(alpha = .025, t = c(1, -5), param = c(0.1, 0.2))))

  (has_error(sfPoints(alpha = .025, t = c(-1, 5), param = c(0.1, 0.2))))

  (has_error(sfPoints(
    alpha = .025,
    t = c(.2, .0, .4),
    param = c(.1, .4, .5, .3)
  )))
})


assert("Test: param - Checking Variable Type, Out-of-Range,  Order-of-List", {
  (has_error(sfPoints(alpha = .025, t = c(.1, .4), param = c("a", "b"))))

  (has_error(sfPoints(alpha = .025, t = c(.1, .4), param = "a")))

  (has_error(sfPoints(alpha = .025, t = c(.1, .4), param = 4)))

  (has_error(sfPoints(
    alpha = .025,
    t = c(.01, .05, .1, .25, .5),
    param = c(.01, .05, .1, .25, .5, 1)
  )))

  (has_error(sfPoints(
    alpha = .025,
    t = c(.01, .05, .1, .25, .5, 1),
    param = c(-.01, .05, .1, .5, .75)
  )))

  (has_error(sfPoints(
    alpha = .025,
    t = c(.01, .05, .1, .25, .5, 1),
    param = c(.01, .05, .1, .5, 7)
  )))

  (has_error(sfPoints(
    alpha = .025,
    t = c(.01, .05, .1, .25, .5, 1),
    param = c(.01, .05, 1, .25, .5)
  )))
})


assert("Test: output validation for equal length t and param source : helper.R)", {
  t <- c(.01, .05, .1, .25, .5, 1)
  param <- c(.01, .05, .1, .25, .5, 1)
  alpha <- 0.025

  spend <- sfPoints(alpha, t, param)$spend
  expected_spend <- validate_sfPoints(alpha, t, param)
  (all.equal(spend, expected_spend))
})
