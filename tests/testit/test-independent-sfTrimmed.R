#-----------------------------------
### Testing sfTrimmed function
#-----------------------------------

assert("Test: alpha - Checking Variable Type, Out-of-Range", {
  tx <- (0:100) / 100
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)

  (has_error(sfTrimmed(alpha = "abc", t = c(.1, .4), param)))

  (has_error(sfTrimmed(alpha = 0, t = c(.1, .4), param)))

  (has_error(sfTrimmed(alpha = -1, t = c(.1, .4), param)))
})


# t is numeric vector
assert("Test: t - Checking Variable Type, Out-of-Range, Order-of-List", {
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)

  (has_error(sfTrimmed(alpha = .025, t = "a", param)))

  (has_error(sfTrimmed(alpha = .025, t = c("a", "b"), param)))

  (has_error(sfTrimmed(alpha = .025, t = c(-.5, .75), param)))

  (has_error(sfTrimmed(alpha = .025, t = c(.5, -.75), param)))

  (has_error(sfTrimmed(alpha = .025, t = c(1, -5), param)))
  (has_error(sfTrimmed(alpha = .025, t = c(-1, 5), param)))
})


assert("Test: param - Checking Variable Type, Out-of-Range, Order-of-List", {
  # Testing for sfTrimmed.param.trange
  tx <- (0:100) / 100
  param <- list(trange = "a", sf = sfHSD, param = 1)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  param <- list(trange = .3, sf = sfHSD, param = 1)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  param <- list(trange = c("a", "b"), sf = sfHSD, param = 1)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  param <- list(trange = c(0, -8), sf = sfHSD, param = 1)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  param <- list(trange = c(.8, .5), sf = sfHSD, param = 1)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  param <- list(trange = c(.8, .8), sf = sfHSD, param = 1)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  param <- list(trange = c(.0, .0), sf = sfHSD, param = 1)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  ## Testing for sfTrimmed.param.param <TBD>
  param <- list(trange = c(.2, .8), sf = sfHSD, param = "a")
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  param <- list(trange = c(.2, .8), sf = sfHSD, param = c(0, 1))
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  param <- list(trange = c(.2, .8), sf = sfHSD, param = NULL)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))

  (has_error(sfTrimmed(
    alpha = .05,
    t = tx,
    param = param <- list(trange = c(.2, .8), sf = sfHSD1, param = 1)
  )))

  param <- list(trange = c(.2, .8), sf = NULL, param = 1)
  (has_error(sfTrimmed(alpha = .05, t = tx, param)))
})


assert("Test: output validation for sp funtion - sfCauchy, Source: helper.R", {
  alpha <- 0.05
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfCauchy, param = c(1, 2))

  spend <- sfTrimmed(alpha, tx, param)$spend
  expected_spend <- validate_sfTrimmed(alpha, tx, param)
  (all.equal(spend, expected_spend))
})


assert("Test: output validation for sp funtion - sfPower, Source: helper.R", {
  alpha <- 0.05
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfPower, param = 2)

  spend <- sfTrimmed(alpha, tx, param)$spend
  expected_spend <- validate_sfTrimmed(alpha, tx, param)
  (all.equal(spend, expected_spend))
})


assert("Test: output validation sp funtion - sfExtremeValue Source: helper.R", {
  alpha <- 0.05
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfExtremeValue, param = c(0.1, 0.2))

  spend <- sfTrimmed(alpha, tx, param)$spend
  expected_spend <- validate_sfTrimmed(alpha, tx, param)
  (all.equal(spend, expected_spend))
})
