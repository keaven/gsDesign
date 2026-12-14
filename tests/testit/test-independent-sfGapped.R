#-----------------------------------
### Testing sfGapped function
#-----------------------------------

assert("Test: alpha - Testing incorrect variable type, out-of-range variable value", {
  tx <- (0:100) / 100
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)

  (has_error(sfGapped(alpha = "abc", t = c(.1, .4), param)))

  (has_error(sfGapped(alpha = 0, t = c(.1, .4), param)))

  (has_error(sfGapped(alpha = -1, t = c(.1, .4), param)))
})


# t is numeric vector
assert("Test: t - Checking Variable Type, Out-of-Range, Order-of-List", {
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)

  (has_error(sfGapped(alpha = .025, t = "a", param)))

  (has_error(sfGapped(alpha = .025, t = c("a", "b"), param)))

  (has_error(sfGapped(alpha = .025, t = c(-.5, .75), param)))

  (has_error(sfGapped(alpha = .025, t = c(.5, -.75), param)))

  (has_error(sfGapped(alpha = .025, t = c(1, -5), param)))
  (has_error(sfGapped(alpha = .025, t = c(-1, 5), param)))
})


#param is numeric vector
assert("Test: param - Checking Variable Type, Out-of-Range, Order-of-List", {
  #Testing for sfGapped.param.trange
  tx <- (0:100) / 100
  param <- list(trange = "a", sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = .3, sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c("a", "b"), sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c(0, 1.1), sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c(0, -8), sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c(-2, 8), sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c(.8, .5), sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c(.8, .8), sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c(.0, .0), sf = sfHSD, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  ##Testing for sfGapped.param.param <TBD>
  param <- list(trange = c(.2, .8), sf = sfHSD, param = "a")
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c(.2, .8), sf = sfHSD, param = c(0, 1))
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  param <- list(trange = c(.2, .8), sf = sfHSD, param = NULL)
  (has_error(sfGapped(alpha = .05, t = tx, param)))

  #Testing for sfGapped.param.sf assigning invalid value
  (has_error(sfGapped(
    alpha = .05,
    t = tx,
    param = param <- list(trange = c(.2, .8), sf = sfHSD1, param = 1)
  )))

  param <- list(trange = c(.2, .8), sf = NULL, param = 1)
  (has_error(sfGapped(alpha = .05, t = tx, param)))
})


assert("Test: sfNormal, Source: helper.R", {
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfNormal, param = c(1, 2))
  alpha <- 0.05

  spend <- sfGapped(alpha, tx, param)$spend
  expected_spend <- validate_sfGapped(alpha, tx, param)
  (all.equal(spend, expected_spend))
})


assert("Test: sfExponential: Output verification, Source: helper.R", {
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfExponential, param = 1.5)
  alpha <- 0.05

  spend <- sfGapped(alpha, tx, param)$spend
  expected_spend <- validate_sfGapped(alpha, tx, param)
  (all.equal(spend, expected_spend))
})


assert("Test:  sfLDPocock: Output verification, Source: helper.R", {
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfLDPocock, param = 1)
  alpha <- 0.05

  spend <- sfGapped(alpha, tx, param)$spend
  expected_spend <- validate_sfGapped(alpha, tx, param)
  (all.equal(spend, expected_spend))
})
