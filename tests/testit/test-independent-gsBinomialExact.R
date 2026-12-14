# --------------------------------------------
# ###Test  gsBinomialExact function
# For comparing floating-point numbers, an exact match cannot be expected.
# For such test cases, the tolerance is set to 1e-6 (= 0.000001),
# a sufficiently low value
#----------------------------------------------

### Test gsBinomialExact.k - Checking Variable Type, Out-of-Range, Order-of-List
assert("Test gsBinomialExact.k - Checking Variable Type, Out-of-Range, Order-of-List", {
  (has_error(gsBinomialExact(
    k = "a",
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2.5,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = c(1, 2),
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 1,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(20, 30)
  )))
})

### Test gsBinomialExact.theta - Checking Variable Type, Out-of-Range, Order-of-List
assert("Test gsBinomialExact.theta - Checking Variable Type, Out-of-Range, Order-of-List", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = "a",
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c("a", "b"),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(5, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(20, 30)
  )))
})

### Test gsBinomialExact.n.I - Checking Variable Type, Out-of-Range, Order-of-List
assert("Test gsBinomialExact.n.I - Checking Variable Type, Out-of-Range, Order-of-List", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = "a",
    a = c(3, 7),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(-5, 100),
    a = c(3, 7),
    b = c(20, 30)
  )))
})


### Test gsBinomialExact.a - Checking Variable Type, Out-of-Range, Order-of-List
assert("Test gsBinomialExact.a - Checking Variable Type, Out-of-Range, Order-of-List", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = "a",
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = .5,
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(.3, 7),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c("a", "b"),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, -7),
    b = c(20, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100, 75),
    a = c(3, -7),
    b = c(20, 30)
  )))
})

### Test gsBinomialExact.b - Checking Variable Type, Out-of-Range, Order-of-List
assert("Test gsBinomialExact.b - Checking Variable Type, Out-of-Range, Order-of-List", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = "a"
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = .5
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c("a", "b")
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(0, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(-5, 30)
  )))

  (has_error(gsBinomialExact(
    k = 2,
    theta = c(0.1, 0.2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(35, 30)
  )))
})


### Test gsBinomialExact for lengths of n.I, a, and b  equal k on input
assert("Test gsBinomialExact for lengths of n.I, a, and b  equal k on input", {
  (has_error(gsBinomialExact(
    k = 3,
    theta = c(.1, .2),
    n.I = c(50, 100),
    a = c(13, 15, 18),
    b = c(2, 9, 17)
  )))
})


### Test gsBinomialExact for a-vector less than n.I
assert("Test gsBinomialExact for a-vector less than n.I", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(.1, .2),
    n.I = c(50, 100),
    a = c(55, 100),
    b = c(2, 17)
  )))
})


### Test gsBinomialExact for n.I and vector-b for increasing order
assert("Test gsBinomialExact for n.I and vector-b for increasing order", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(.1, .2),
    n.I = c(50, 100),
    a = c(25, 100),
    b = c(45, 105)
  )))
})


### Test gsBinomialExact for properly increasing n.I
assert("Test gsBinomialExact for properly increasing n.I", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(.1, .2),
    n.I = c(50, 50),
    a = c(3, 7),
    b = c(20, 30)
  )))
})

### Test gsBinomialExact for b greater than a
assert("Test gsBinomialExact for b greater than a", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(.1, .2),
    n.I = c(50, 100),
    a = c(25, 50),
    b = c(15, 40)
  )))
})

### Test gsBinomialExact for a being a non-decreasing sequence of non-negative integers
assert("Test gsBinomialExact for a being a non-decreasing sequence of non-negative integers", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(.1, .2),
    n.I = c(50, 100),
    a = c(25, 20),
    b = c(30, 40)
  )))
})

### Test gsBinomialExact for n.I - b being a non-decreasing sequence
assert("Test gsBinomialExact for n.I - b being a non-decreasing sequence", {
  (has_error(gsBinomialExact(
    k = 2,
    theta = c(.1, .2),
    n.I = c(50, 100),
    a = c(3, 7),
    b = c(25, 100)
  )))
})


# Test gsBinomial Exact for upper efficacy boundary crossing probabilities: Benchmark values have been obtained from East 6.5
assert("Test gsBinomial Exact for  upper efficacy boundary  crossing probabilities : Benchmark values have been obtained from East 6.5 : BinomialExact-01.html", {
  x <- gsBinomialExact(
    k = 2,
    theta = c(.1, .2),
    n.I = c(50, 100),
    a = c(-1, -1),
    b = c(13, 17)
  )
  (abs(x$upper$prob["Analysis  1", "0.1"] - 0.00100462) <= 1e-6)

  (abs(x$upper$prob["Analysis  1", "0.2"] - 0.1860570) <= 1e-6)

  (abs(x$upper$prob["Analysis  2", "0.1"] - 0.01979986) <= 1e-6)

  (abs(x$upper$prob["Analysis  2", "0.2"] - 0.6221024) <= 1e-6)

  (abs(x$en[1] - 99.94977) <= 1e-6)

  (abs(x$en[2] - 90.69715) <= 1e-6)
})


# Test gsBinomial Exact for lower futility boundary crossing probabilities : Benchmark values have been obtained from East 6.5
assert("Test gsBinomial Exact for lower futility boundary crossing probabilities : Benchmark values have been obtained from East 6.5 : BinomialExact-02.html", {
  x <- gsBinomialExact(
    k = 2,
    theta = c(.1, .2),
    n.I = c(50, 100),
    a = c(2, 11),
    b = c(45, 95)
  )
  (abs(x$lower$prob["Analysis  1", "0.1"] - 0.1117288) <= 1e-6)

  (abs(x$lower$prob["Analysis  1", "0.2"] - 0.001285415) <= 1e-6)

  (abs(x$lower$prob["Analysis  2", "0.1"] - 0.5935013) <= 1e-6)

  (abs(x$lower$prob["Analysis  2", "0.2"] - 0.011975732) <= 1e-6)

  (abs(x$en[1] - 94.41356218) <= 1e-6)

  (abs(x$en[2] - 99.93572925) <= 1e-6)
})


# Test gsBinomial Exact for lower futility & upper efficacy boundary crossing
# probabilities : Benchmark values have been obtained from East 6.5
assert("Test gsBinomial Exact for lower futility & upper efficacy boundary crossing probabilities : Benchmark values have been obtained from East 6.5 :BinomialExact-03.html", {
  x <- gsBinomialExact(
    k = 3,
    theta = c(.1, .2),
    n.I = c(36, 71, 107),
    a = c(2, 9, 17),
    b = c(13, 15, 18)
  )

  ((abs(x$lower$prob["Analysis  1", "0.1"] - 0.28786288)) <= 1e-6)

  ((abs(x$lower$prob["Analysis  1", "0.2"] - 0.0160231)) <= 1e-6)

  ((abs(x$lower$prob["Analysis  2", "0.1"] - 0.54717197)) <= 1e-6)

  ((abs(x$lower$prob["Analysis  2", "0.2"] - 0.06625957)) <= 1e-6)

  ((abs(x$lower$prob["Analysis  3", "0.1"] - 0.14615089)) <= 1e-6)

  ((abs(x$lower$prob["Analysis  3", "0.2"] - 0.10815084)) <= 1e-6)

  ((abs(x$upper$prob["Analysis  1", "0.1"] - 0.00002493)) <= 1e-6)

  ((abs(x$upper$prob["Analysis  1", "0.2"] - 0.01821676)) <= 1e-6)

  ((abs(x$upper$prob["Analysis  2", "0.1"] - 0.00397141)) <= 1e-6)

  ((abs(x$upper$prob["Analysis  2", "0.2"] - 0.43444804)) <= 1e-6)

  ((abs(x$upper$prob["Analysis  3", "0.1"] - 0.01481792)) <= 1e-6)

  ((abs(x$upper$prob["Analysis  3", "0.2"] - 0.35690169)) <= 1e-6)

  ((abs(x$en[1] - 66.71880358)) <= 1e-6)

  ((abs(x$en[2] - 86.54349597)) <= 1e-6)
})

### Test binomialPP by comparing with gsBinomialExact
assert("Testing binomialPP by comparing with gsBinomialExact", {
  a <- 0.2
  b <- 0.8
  theta <- c(0.2, 0.4)
  p1 <- 0.4
  PP <- c(0.025, 0.95)
  nIA <- c(50, 100)
  upper <- nIA + 1
  lower <- rep(-1, length(nIA))
  j <- 1
  for (i in nIA) {
    q <- 0:i
    post <- stats::pbeta(p1, a + q, b + i - q, lower.tail = F)
    upper[j] <- sum(post < PP[2])
    lower[j] <- sum(post <= PP[1])
    j <- j + 1
  }

  ns <- binomialPP(a = a, b = b, theta = theta, p1 = p1, PP = PP, nIA = nIA)

  nz <- gsBinomialExact(k = 2, theta = theta, a = lower, b = upper, n.I = nIA)

  (all.equal(ns$lower$bound, nz$lower$bound))
  (all.equal(ns$lower$prob, nz$lower$prob))
  (all.equal(ns$upper$bound, nz$upper$bound))
  (all.equal(ns$upper$prob, nz$upper$prob))
})
