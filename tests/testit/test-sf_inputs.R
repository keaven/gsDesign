assert("test.sfTDist.param", {
  (has_error(sfTDist(param = rep(1, 4))))
  (has_error(sfTDist(param = c(1, 0, 1))))
  (has_error(sfTDist(param = c(1, 1, 0.5))))
  (has_error(sfTDist(param = 1, 1:3 / 4, c(0.25, 0.5, 0.75, 0.1, 0.2, 0.3))))
})

assert("test.sfTDist.param ", {
  (has_error(sfTDist(param = "abc")))
})

assert("test.sfpower.param", {
  (has_error(sfpower(param = "abc")))
  (has_error(sfpower(param = rep(1, 2))))
  (has_error(sfpower(param = -1)))
})

assert("test.sfnorm.param", {
  (has_error(sfnorm(param = rep(1, 3))))
  (has_error(sfnorm(
    param = c(0.1, 0.6, 0.2, 0.05),
    k = 5,
    timing = c(0.1, 0.25, 0.4, 0.6)
  )))
})

assert("test.sfnorm.param ", {
  (has_error(sfnorm(param = "abc")))
  (has_error(sfnorm(param = c(1, 0))))
})

assert("test.sflogistic.param", {
  (has_error(sflogistic(param = rep(1, 3))))
  (has_error(sflogistic(
    param = c(0.1, 0.6, 0.2, 0.05),
    k = 5,
    timing = c(0.1, 0.25, 0.4, 0.6)
  )))
})

assert("test.sflogistic.param ", {
  (has_error(sflogistic(param = "abc")))
  (has_error(sflogistic(param = c(1, 0))))
})

assert("test.sfHSD.param", {
  (has_error(sfHSD(param = "abc")))
  (has_error(sfHSD(param = rep(1, 2))))
  (has_error(sfHSD(param = -41)))
  (has_error(sfHSD(param = 41)))
})

assert("test.sfexp.param", {
  (has_error(sfexp(param = "abc")))
  (has_error(sfexp(param = rep(1, 2))))
  (has_error(sfexp(param = 0)))
  (has_error(sfexp(param = 11)))
})

assert("test.sfcauchy.param", {
  (has_error(sfcauchy(param = rep(1, 3))))
  (has_error(sfcauchy(
    param = c(0.1, 0.6, 0.2, 0.05),
    k = 5,
    timing = c(0.1, 0.25, 0.4, 0.6)
  )))
})

assert("test.sfcauchy.param ", {
  (has_error(sfcauchy(param = "abc")))
  (has_error(sfcauchy(param = c(1, 0))))
})
