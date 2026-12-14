#-----------------------------------
### Testing sfTruncated function
#-----------------------------------

assert("Test: alpha - Checking Variable Type, Out-of-Range", {
  tx <- (0:100) / 100
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)

  (has_error(sfTruncated(alpha = "abc", t = c(.1, .4), param)))

  (has_error(sfTruncated(alpha = 0, t = c(.1, .4), param)))

  (has_error(sfTruncated(alpha = -1, t = c(.1, .4), param)))
})


assert("Test: t - Checking Variable Type, Out-of-Range, Order-of-List", {
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)

  (has_error(sfTruncated(alpha = .025, t = "a", param)))

  (has_error(sfTruncated(alpha = .025, t = c("a", "b"), param)))

  (has_error(sfTruncated(alpha = .025, t = c(-.5, .75), param)))

  (has_error(sfTruncated(alpha = .025, t = c(.5, -.75), param)))

  (has_error(sfTruncated(alpha = .025, t = c(1, -5), param)))
  (has_error(sfTruncated(alpha = .025, t = c(-1, 5), param)))
})


# param is numeric vector
assert("Test: param - Checking Variable Type, Out-of-Range, Order-of-List", {
  # Testing for sfTruncated.param.trange
  tx <- (0:100) / 100
  param <- list(trange = "a", sf = sfHSD, param = 1)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  param <- list(trange = .3, sf = sfHSD, param = 1)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  param <- list(trange = c("a", "b"), sf = sfHSD, param = 1)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  param <- list(trange = c(0, -8), sf = sfHSD, param = 1)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  param <- list(trange = c(.8, .5), sf = sfHSD, param = 1)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  param <- list(trange = c(.8, .8), sf = sfHSD, param = 1)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  param <- list(trange = c(.0, .0), sf = sfHSD, param = 1)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  ## Testing for sfTruncated.param.param <TBD>
  param <- list(trange = c(.2, .8), sf = sfHSD, param = "a")
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  param <- list(trange = c(.2, .8), sf = sfHSD, param = c(0, 1))
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  param <- list(trange = c(.2, .8), sf = sfHSD, param = NULL)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))

  (has_error(sfTruncated(
    alpha = .05,
    t = tx,
    param = param <- list(trange = c(.2, .8), sf = sfHSD1, param = 1)
  )))

  param <- list(trange = c(.2, .8), sf = NULL, param = 1)
  (has_error(sfTruncated(alpha = .05, t = tx, param)))
})


assert("Test: Output validation for sp funtion - sfLogistic, Source: helper.R)", {
  alpha <- 0.05
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfLogistic, param = c(1, 2))

  spend <- sfTruncated(alpha, tx, param)$spend
  expected_spend <- validate_sfTruncated(alpha, tx, param)
  (all.equal(spend, expected_spend))
})


assert("Test: Output validation sp funtion  - sfHSD, Source: Independent R program)", {
  alpha <- 0.05
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 2)

  spend <- sfTruncated(alpha, tx, param)$spend
  expected_spend <- validate_sfTruncated(alpha, tx, param)
  (all.equal(spend, expected_spend))
})


assert("Test: output validation for sp funtion - sfLDOF, Source: helper.R)", {
  alpha <- 0.05
  tx <- c(0.167, 0.333, 0.5, 0.667, 0.833, 1)
  param <- list(trange = c(.2, .8), sf = sfLDOF, param = 1)

  spend <- sfTruncated(alpha, tx, param)$spend
  expected_spend <- validate_sfTruncated(alpha, tx, param)
  (all.equal(spend, expected_spend))
})
