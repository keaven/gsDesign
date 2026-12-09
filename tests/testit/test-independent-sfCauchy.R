#----------------------------------
### Testing sfCauchy function
#----------------------------------

assert("Test: alpha - Testing incorrect variable type, out-of-range variable value", {
  (has_error(sfCauchy(alpha = "abc", t = c(.1, .4), param = c(0.1, 0.2))))

  (has_error(sfCauchy(alpha = 0, t = c(.1, .4), param = c(0.1, 0.2))))

  (has_error(sfCauchy(alpha = -1, t = c(.1, .4), param = c(0.1, 0.2))))
})


assert("Test: t - Testing incorrect variable type, out-of-range variable value", {
  (has_error(sfCauchy(alpha = .025, t = c("a", "b"), param = c(0.1, 0.2))))

  (has_error(sfCauchy(alpha = .025, t = c(-.5, .75), param = c(0.1, 0.2))))

  (has_error(sfCauchy(alpha = .025, t = c(-.75, 1), param = c(0.1, 0.2))))

  (has_error(sfCauchy(alpha = .025, t = c(-1, -6), param = c(0.1, 0.2))))

  (has_error(sfCauchy(
    alpha = .025,
    t = c(0.2, 0.5, , 0.7, 1),
    param = c(0.1, 0.2)
  )))
})


assert("Test: param - Testing incorrect variable type, out-of-range variable value", {
  (has_error(sfCauchy(alpha = .025, t = c(.1, .4), param = c("a", "b"))))

  (has_error(sfCauchy(alpha = .025, t = c(.1, .4), param = 4)))

  (has_error(sfCauchy(alpha = .025, t = c(.1, .4), param = .4)))

  (has_error(sfCauchy(alpha = .025, t = c(.1, .4), param = c(.4))))

  (has_error(sfCauchy(alpha = .025, t = c(.1, .4), param = c(.2, .55, .75))))

  (has_error(sfCauchy(
    alpha = .025,
    t = c(.1, .4),
    param = c(.2, .45, .55, 0.75, 0.85)
  )))

  (has_error(sfCauchy(alpha = .025, t = c(.1, .4), param = c(0, 0))))

  (has_error(sfCauchy(alpha = .025, t = c(.1, .4), param = c(.1, -5))))

  (has_error(sfCauchy(alpha = .025, t = c(.1, .4), param = c(.1, 0))))

  (has_error(sfCauchy(
    alpha = .025,
    t = c(.1, .4),
    param = c(NULL, 0.2, 0.05, .4)
  )))

  (has_error(sfCauchy(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.1, 0.01, 0.1, 0.4)
  )))

  (has_error(sfCauchy(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.01, 0.1, 0.4, 0.1)
  )))

  (has_error(sfCauchy(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.01, -0.1, 0.1, 0.4)
  )))

  (has_error(sfCauchy(
    alpha = .025,
    t = c(.1, .4),
    param = c(0.4, 0.1, 0.1, 0.4)
  )))
})


assert("Test: output validation param length as 2, Source: helper.R", {
  t <- c(0.25, 0.5, 0.75, 1)
  param <- c(1, 2)
  alpha <- 0.05

  sp <- sfCauchy(alpha, t, param)$spend
  expect_sp <- validate_sfCauchy(alpha, t, param)
  (all.equal(sp, expect_sp))
})


assert("Test: output validation param length as 4, Source: helper.R", {
  t <- c(0.25, 0.5, .75, 1)
  param <- c(0.2, 0.4, 0.1, 0.3)
  alpha <- 0.05

  sp <- sfCauchy(alpha, t, param)$spend
  expect_sp <- validate_sfCauchy(alpha, t, param)
  (all.equal(sp, expect_sp))
})
