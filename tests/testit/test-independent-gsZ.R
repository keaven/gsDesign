#---------------
### Testing gsZ:
#---------------

assert("test: checking output validation density = 0, source independent R Program helper.R", {
  x <- gsDesign(k = 3, test.type = 1, n.fix = 800)
  theta <- c(0, 0.5)
  i <- 2
  zi <- Inf

  z <- gsZ(x, theta, i, zi)
  expected_gsz <- validate_gsZ(x, theta, i, zi)
  (all.equal(z$density[1], expected_gsz[1]))
  (all.equal(z$density[2], expected_gsz[2]))
})


assert("test: checking error x$n.I", {
  x <- seq(0, 2, 0.5)
  (has_error(gsZ(x, theta = c(0, 0.5), i = 2, zi = 1.6)))
})


assert("test : checking output validation, source : independent R Program helper.R", {
  x <- gsDesign(k = 3, test.type = 1, n.fix = 800)
  theta <- c(0, 2, 0.5)
  i <- 1
  zi <- 0.5
  z <- gsZ(x, theta = c(0, 2, 0.5), i = 1, zi = 0.5)
  expected_z <- validate_gsZ(x, theta, i, zi)

  (all.equal(z$density[1], expected_z[1]))
  (all.equal(z$density[2], expected_z[2]))
  (all.equal(z$density[3], expected_z[3]))
})


assert("test : checking output validation, source : independent R Program helper.R", {
  x <- gsDesign(k = 4, test.type = 2, n.fix = 800)
  theta <- c(0, 0.1, 0.05)
  i <- 2
  zi <- c(0.1, 0.175, 0.22)

  z <- gsZ(x, theta = c(0, 0.1, 0.05), i = 2, zi = c(0.1, 0.175, 0.22))
  expected_res <- validate_gsZ(x, theta, i, zi)
  (all.equal(z$density[1], expected_res[1]))
})


assert("test : checking output validation : expected output is NA ", {
  x <- gsDesign(k = 4, test.type = 2, n.fix = 800)
  z <- gsZ(x, theta = c(0, 0.1, 0.05), i = 5, zi = c(0.1, 0.175, 0.22))

  fze <- matrix(rep(NA, 9), nrow = 3, ncol = 3)
  (setequal(z$density, fze))
})
