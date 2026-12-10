assert("test.normalGrid.bounds", {
  (has_error(normalGrid(bounds = "abc")))
  (has_error(normalGrid(bounds = 0)))
  (has_error(normalGrid(bounds = c(2))))
})

assert("test.normalGrid.mu", {
  (has_error(normalGrid(mu = "abc")))
  (has_error(normalGrid(mu = rep(1, 2))))
})

assert("test.normalGrid.r", {
  (has_error(normalGrid(r = "abc")))
  (has_error(normalGrid(r = 0)))
  (has_error(normalGrid(r = 81)))
  (has_error(normalGrid(r = rep(1, 2))))
})

assert("test.normalGrid.sigma", {
  (has_error(normalGrid(sigma = "abc")))
  (has_error(normalGrid(sigma = 0)))
  (has_error(normalGrid(sigma = rep(1, 2))))
})
