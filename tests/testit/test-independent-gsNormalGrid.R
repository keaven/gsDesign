# Testing gsNormalGrid() : normalGrid() is intended to be used for computation of
# the expected value of a function of a normal random variable.
# The function produces grid points and weights to be used for numerical integration.

#--------------------------------------------------
# gridpts function is borrowed from gsdmvn package
# install.packages("remotes")
# remotes::install_github("keaven/gsdmvn")
#--------------------------------------------------

#--------------------------------------------------
# checking gsNormalGrid() for gridpoints output.
assert("Test: gridpoints  validation, source: gridpts function is borrowed from gsdmvn package", {
  bounds <- c(-100, 100)
  sigma <- 1
  mu <- 0

  y <- normalGrid(r = 18, mu = 0, bounds = bounds, sigma = sigma)
  x <- gridpts(r = 18, mu = mu, a = bounds[1], b = bounds[2])
  gridpoints <- x$z * sigma
  (all.equal(y$z, gridpoints))
})

## checking gsNormalGrid() for gridpoints error.
assert("Test: gridpts() bounds", {
  bounds <- c(2, 1)
  sigma <- 1
  mu <- 0
  y <- normalGrid(r = 6, mu = 0, bounds = bounds, sigma = sigma)
  (has_error(gridpts(r = 6, mu = mu, a = bounds[1], b = bounds[2])))
})


assert("Test: checking r out of range", {
  bounds <- c(5, 10)
  sigma <- 1
  mu <- 0
  (has_error(normalGrid(r = 0.5, mu = 0, bounds = bounds, sigma = sigma)))
})


assert("Test: checking sigma out of range", {
  bounds <- c(1, 2)
  sigma <- -0.000001
  mu <- 0
  (has_error(normalGrid(r = 10, mu = 0, bounds = bounds, sigma = sigma)))
})

## checking gsNormalGrid() for gridpoints error.
assert("Test: checking gridpts() mu", {
  bounds <- c(0, 0)
  sigma <- 4
  mu <- -1
  y <- normalGrid(r = 80, mu = mu, bounds = bounds, sigma = sigma)
  (has_error(gridpts(r = 80, mu = mu, a = bounds[1], b = bounds[2])))
})


assert("Test: checking bounds length", {
  bounds <- c(1)
  sigma <- 4
  mu <- -1
  (has_error(normalGrid(r = 6, mu = mu, bounds = bounds, sigma = sigma)))
})
