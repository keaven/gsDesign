sim_binomial_nsim <- if (run_full_stress_tests) 1e5 else 2000L
sim_binomial_tolerance <- if (run_full_stress_tests) 0.01 else 0.06

assert("test.simBinomial.misc", {
  set.seed(123)
  (all.equal(
    sum(
      -stats::qnorm(0.05) <
        simBinomial(
          p1 = 0.4,
          p2 = 0.05,
          delta0 = 0.2,
          n1 = 80,
          n2 = 80,
          nsim = sim_binomial_nsim
        )
    ) /
      sim_binomial_nsim,
    0.813,
    tolerance = sim_binomial_tolerance
  ))
  (all.equal(
    sum(
      -stats::qnorm(0.05) <
        simBinomial(
          p1 = 0.1,
          p2 = 0.1,
          delta0 = -0.2,
          n1 = 63,
          n2 = 42,
          nsim = sim_binomial_nsim
        )
    ) /
      sim_binomial_nsim,
    0.916,
    tolerance = sim_binomial_tolerance
  ))
  (all.equal(
    sum(
      -stats::qnorm(0.05) <
        simBinomial(
          p1 = 0.25,
          p2 = 0.05,
          delta0 = 0.1,
          n1 = 173,
          n2 = 260,
          nsim = sim_binomial_nsim
        )
    ) /
      sim_binomial_nsim,
    0.906,
    tolerance = sim_binomial_tolerance
  ))
  (all.equal(
    sum(
      -stats::qnorm(0.025) <
        simBinomial(
          p1 = 0.15,
          p2 = 0.1,
          delta0 = log(1.1),
          n1 = 901,
          n2 = 1351,
          scale = "lnor",
          nsim = sim_binomial_nsim
        )
    ) /
      sim_binomial_nsim,
    0.79875,
    tolerance = sim_binomial_tolerance
  ))
  (all.equal(
    sum(
      -stats::qnorm(0.025) <
        simBinomial(
          p1 = 0.15,
          p2 = 0.1,
          delta0 = log(1.1),
          n1 = 901,
          n2 = 1351,
          scale = "or",
          nsim = sim_binomial_nsim
        )
    ) /
      sim_binomial_nsim,
    0.8056,
    tolerance = sim_binomial_tolerance
  ))
  (all.equal(
    sum(
      -stats::qnorm(0.05) <
        simBinomial(
          p1 = 0.25,
          p2 = 0.05,
          delta0 = log(2),
          n1 = 134,
          n2 = 201,
          scale = "rr",
          nsim = sim_binomial_nsim
        )
    ) /
      sim_binomial_nsim,
    0.9078,
    tolerance = sim_binomial_tolerance
  ))
})

assert("test.testBinomial.numerics", {
  (all.equal(
    testBinomial(
      x1 = 0,
      x2 = 0,
      n1 = 10,
      n2 = 20,
      adj = 1,
      scale = "difference",
      delta = c(-0.1658, 0.2843608)
    ),
    c(1.959962, -1.959865),
    tolerance = 0.0001
  ))
  (all.equal(
    testBinomial(
      x1 = 10,
      x2 = 20,
      n1 = 10,
      n2 = 20,
      adj = 1,
      scale = "rr",
      delta = log(c(0.715615, 1.198703))
    ),
    c(1.96, -1.96),
    tolerance = 0.0001
  ))
  (all.equal(
    testBinomial(
      x1 = 53,
      x2 = 40,
      n1 = 100,
      n2 = 100,
      scale = "LNOR",
      delta = c(-0.03152, 1.104)
    ),
    c(
      1.964856,
      -1.963414
    ),
    tolerance = 0.0001
  ))
  (all.equal(
    testBinomial(
      x1 = 53,
      x2 = 40,
      n1 = 100,
      n2 = 100,
      scale = "OR",
      delta = c(-0.03463, 1.085673)
    ),
    c(
      1.965205,
      -1.96461
    ),
    tolerance = 0.0001
  ))
})

assert("test.nBinomial.misc", {
  (all.equal(
    nBinomial(
      p1 = 0.4,
      p2 = 0.05,
      alpha = 0.05,
      beta = 0.2,
      delta0 = 0.2,
      scale = "difference"
    ),
    159.6876,
    tolerance = 0.0001
  ))
  (all.equal(
    as.numeric(nBinomial(
      p1 = 0.1,
      p2 = 0.1,
      alpha = 0.05,
      delta0 = -0.2,
      ratio = 2 / 3,
      scale = "difference",
      outtype = 2
    )),
    c(62.88, 41.92),
    tolerance = 0.0001
  ))
  (all.equal(
    as.numeric(nBinomial(
      p1 = 0.25,
      p2 = 0.05,
      delta0 = 0.1,
      alpha = 0.05,
      ratio = 3 / 2,
      scale = "difference",
      outtype = 2
    )),
    c(173.2214, 259.8322),
    tolerance = 0.0001
  ))
  (all.equal(
    as.numeric(nBinomial(
      p1 = 0.25,
      p2 = 0.05,
      delta0 = log(2),
      alpha = 0.05,
      ratio = 3 / 2,
      scale = "rr",
      outtype = 2
    )),
    c(133.9289, 200.8933),
    tolerance = 0.0001
  ))
  (all.equal(
    nBinomial(p1 = 0.15, p2 = 0.1, beta = 0.2, scale = "or"),
    1355.84,
    tolerance = 0.0001
  ))
  (all.equal(
    as.numeric(nBinomial(
      p1 = 0.15,
      p2 = 0.1,
      beta = 0.2,
      delta0 = log(1.1),
      ratio = 3 / 2,
      scale = "or",
      outtype = 2
    )),
    c(900.57, 1350.85),
    tolerance = 0.0001
  ))
})

assert("test.ciBinomial.RRscale.Infinity", {
  (all.equal(
    ciBinomial(
      scale = "RR",
      x1 = 4,
      x2 = 0,
      n1 = 100,
      n2 = 100
    )$upper,
    Inf,
    tolerance = 0.0001
  ))
  (all.equal(
    ciBinomial(
      scale = "RR",
      x1 = 0,
      x2 = 0,
      n1 = 100,
      n2 = 100
    )$upper,
    Inf,
    tolerance = 0.0001
  ))
})

assert("test.ciBinomial.ORscale.Infinity", {
  (all.equal(
    ciBinomial(
      scale = "OR",
      x1 = 0,
      x2 = 4,
      n1 = 100,
      n2 = 100
    )$lower,
    -Inf
  ))
  (all.equal(
    ciBinomial(
      scale = "OR",
      x1 = 4,
      x2 = 0,
      n1 = 100,
      n2 = 100
    )$upper,
    Inf,
    tolerance = 0.0001
  ))
  (all.equal(
    ciBinomial(
      scale = "OR",
      x1 = 100,
      x2 = 96,
      n1 = 100,
      n2 = 100
    )$upper,
    Inf,
    tolerance = 0.0001
  ))
  (all.equal(
    ciBinomial(
      scale = "OR",
      x1 = 96,
      x2 = 100,
      n1 = 100,
      n2 = 100
    )$lower,
    -Inf,
    tolerance = 0.0001
  ))
  (all.equal(
    ciBinomial(
      scale = "OR",
      x1 = 0,
      x2 = 0,
      n1 = 100,
      n2 = 100
    ),
    data.frame(lower = -Inf, upper = Inf),
    tolerance = 0.0001
  ))
  (all.equal(
    ciBinomial(
      scale = "OR",
      x1 = 100,
      x2 = 100,
      n1 = 100,
      n2 = 100
    ),
    data.frame(lower = -Inf, upper = Inf),
    tolerance = 0.0001
  ))
})

assert("test.ciBinomial.misc", {
  (all.equal(
    as.numeric(ciBinomial(
      x1 = 0,
      x2 = 0,
      n1 = 10,
      n2 = 20,
      adj = 1,
      scale = "difference"
    )),
    c(
      -0.1658,
      0.2843608
    ),
    tolerance = 0.0001
  ))
  (all.equal(
    as.numeric(ciBinomial(
      x1 = 72,
      x2 = 20,
      n1 = 756,
      n2 = 573,
      adj = 1,
      scale = "difference"
    )),
    c(
      0.0344,
      0.0868
    ),
    tolerance = 0.001
  ))
  (all.equal(
    as.numeric(ciBinomial(
      x1 = 10,
      x2 = 20,
      n1 = 10,
      n2 = 20,
      adj = 1,
      scale = "rr"
    )),
    c(0.7156205, 1.198696),
    tolerance = 0.0001
  ))
})
