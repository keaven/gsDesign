assert("test.Deming.gsProb", {
  w <- sum(
    gsProbability(
      k = 2,
      theta = 0,
      n.I = 1:2,
      a = stats::qnorm(0.025) *
        c(1, 1),
      b = stats::qnorm(0.975) * c(1, 1)
    )$upper$prob
  )
  x <- sum(
    gsProbability(
      k = 4,
      theta = 0,
      n.I = 1:4,
      a = stats::qnorm(0.025) *
        c(1, 1, 1, 1),
      b = stats::qnorm(0.975) * c(1, 1, 1, 1)
    )$upper$prob
  )
  y <- sum(
    gsProbability(
      k = 10,
      theta = 0,
      n.I = 1:10,
      a = stats::qnorm(0.025) *
        array(1, 10),
      b = stats::qnorm(0.975) * array(1, 10)
    )$upper$prob
  )
  z <- sum(
    gsProbability(
      k = 20,
      theta = 0,
      n.I = 1:20,
      a = stats::qnorm(0.025) *
        array(1, 20),
      b = stats::qnorm(0.975) * array(1, 20)
    )$upper$prob
  )
  (all.equal(0.042, round(w, 3)))
  (all.equal(0.063, round(x, 3)))
  (all.equal(0.097, round(y, 3)))
  (all.equal(0.124, round(z, 3)))
})

assert("test.Deming.OFbound", {
  x <- gsDesign(
    k = 4,
    test.type = 2,
    sfu = "OF",
    n.fix = 1372,
    beta = 0.2
  )
  (all.equal(
    c(4.05, 2.86, 2.34, 2.02),
    round(
      x$upper$bound,
      2
    )
  ))
})

assert("test.JT.OFss", {
  x <- gsDesign(k = 5, test.type = 2, sfu = "OF", beta = 0.2)
  (all.equal(102.8, round(x$n.I[5] * 100, 1)))
  (all.equal(102.1, round(x$en[1] * 100, 1)))
  x <- gsDesign(k = 20, test.type = 2, sfu = "OF", beta = 0.1)
  (all.equal(104.5, round(x$n.I[20] * 100, 1)))
  (all.equal(103.4, round(x$en[1] * 100, 1)))
})

assert("test.JT.Pocock", {
  x <- gsDesign(k = 4, test.type = 2, sfu = "Pocock", beta = 0.2)
  (all.equal(120.2, round(x$n.I[4] * 100, 1)))
  (all.equal(117.5, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1, 1.5), d = x)
  (all.equal(
    c(117.5, 108.8, 80.5, 52.2),
    round(
      y$en * 100,
      1
    )
  ))
  x <- gsDesign(k = 15, test.type = 2, sfu = "Pocock", beta = 0.1)
  (all.equal(130.5, round(x$n.I[15] * 100, 1)))
  (all.equal(126.4, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1, 1.5), d = x)
  (all.equal(
    c(126.4, 111.2, 66.4, 35.4),
    round(
      y$en * 100,
      1
    )
  ))
})

assert("test.JT.Power.symm", {
  x <- gsDesign(
    k = 3,
    test.type = 2,
    sfu = sfPower,
    sfupar = 1,
    beta = 0.2
  )
  (all.equal(111.7, round(x$n.I[3] * 100, 1)))
  (all.equal(109.9, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1, 1.5), d = x)
  (all.equal(
    c(109.9, 103.4, 81.2, 56.5),
    round(
      y$en * 100,
      1
    )
  ))
  x <- gsDesign(
    k = 10,
    test.type = 2,
    sfu = sfPower,
    sfupar = 2,
    beta = 0.2
  )
  (all.equal(108.1, round(x$n.I[10] * 100, 1)))
  (all.equal(106.6, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1, 1.5), d = x)
  (all.equal(
    c(106.6, 99.7, 76.2, 51),
    round(
      y$en * 100,
      1
    )
  ))
  x <- gsDesign(
    k = 2,
    test.type = 2,
    sfu = sfPower,
    sfupar = 3,
    beta = 0.2
  )
  (all.equal(101, round(x$n.I[2] * 100, 1)))
  (all.equal(100.7, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1, 1.5), d = x)
  (all.equal(
    c(100.7, 98.9, 89.5, 70.7),
    round(
      y$en * 100,
      1
    )
  ))
})

assert("test.JT.Power.type3", {
  x <- gsDesign(
    k = 5,
    test.type = 3,
    alpha = 0.05,
    beta = 0.05,
    sfu = sfPower,
    sfupar = 2,
    sfl = sfPower,
    sflpar = 2
  )
  (all.equal(110.1, round(x$n.I[5] * 100, 1)))
  (all.equal(63.4, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1), d = x)
  (all.equal(c(63.4, 80.3, 63.4), round(y$en * 100, 1)))
  x <- gsDesign(
    k = 10,
    test.type = 3,
    alpha = 0.05,
    beta = 0.05,
    sfu = sfPower,
    sfupar = 3,
    sfl = sfPower,
    sflpar = 3
  )
  (all.equal(106.9, round(x$n.I[10] * 100, 1)))
  (all.equal(63.1, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1), d = x)
  (all.equal(c(63.1, 79.5, 63.1), round(y$en * 100, 1)))
  x <- gsDesign(
    test.type = 3,
    alpha = 0.05,
    sfu = sfPower,
    sfupar = 2,
    sfl = sfPower,
    sflpar = 2
  )
  (all.equal(107.2, round(x$n.I[3] * 100, 1)))
  (all.equal(68.1, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1), d = x)
  (all.equal(c(68.1, 83.9, 73.8), round(y$en * 100, 1)))
  x <- gsDesign(
    k = 4,
    test.type = 3,
    alpha = 0.05,
    sfu = sfPower,
    sfupar = 3,
    sfl = sfPower,
    sflpar = 3
  )
  (all.equal(104, round(x$n.I[4] * 100, 1)))
  (all.equal(69.2, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1), d = x)
  (all.equal(c(69.2, 84.2, 74.2), round(y$en * 100, 1)))
  x <- gsDesign(
    k = 2,
    test.type = 3,
    alpha = 0.05,
    beta = 0.2,
    sfu = sfPower,
    sfupar = 2,
    sfl = sfPower,
    sflpar = 2
  )
  (all.equal(104.3, round(x$n.I[2] * 100, 1)))
  (all.equal(74.5, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1), d = x)
  (all.equal(c(74.5, 87.8, 84.6), round(y$en * 100, 1)))
  x <- gsDesign(
    k = 15,
    test.type = 3,
    alpha = 0.05,
    beta = 0.2,
    sfu = sfPower,
    sfupar = 3,
    sfl = sfPower,
    sflpar = 3
  )
  (all.equal(106.9, round(x$n.I[15] * 100, 1)))
  (all.equal(62.2, round(x$en[1] * 100, 1)))
  y <- gsProbability(theta = x$delta * c(0, 0.5, 1), d = x)
  (all.equal(c(62.2, 77.3, 73), round(y$en * 100, 1)))
})

assert("test.JT.WT", {
  x <- gsDesign(
    k = 9,
    test.type = 2,
    sfu = "WT",
    sfupar = 0.1,
    beta = 0.1
  )
  (all.equal(1.048, round(x$n.I[9], 3)))
  (all.equal(2.113, round(x$upper$bound[9], 3)))
  x <- gsDesign(
    k = 6,
    test.type = 2,
    sfu = "WT",
    sfupar = 0.25,
    beta = 0.2
  )
  (all.equal(1.077, round(x$n.I[6], 3)))
  (all.equal(2.154, round(x$upper$bound[6], 3)))
  x <- gsDesign(
    k = 7,
    test.type = 2,
    sfu = "WT",
    sfupar = 0.4,
    beta = 0.2
  )
  (all.equal(1.159, round(x$n.I[7], 3)))
  (all.equal(2.313, round(x$upper$bound[7], 3)))
})
