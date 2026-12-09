assert("test.gsDesign.alpha", {
  (has_error(gsDesign(alpha = "abc", test.type = 1)))
  (has_error(gsDesign(alpha = 0, test.type = 1)))
  (has_error(gsDesign(alpha = 1, test.type = 1)))
  (has_error(gsDesign(alpha = 0.51, test.type = 2)))
  (has_error(gsDesign(alpha = rep(0.5, 2), test.type = 1)))
})

assert("test.gsDesign.astar", {
  (has_error(gsDesign(astar = "abc", test.type = 5)))
  (has_error(gsDesign(astar = 0.51, alpha = 0.5, test.type = 5)))
  (has_error(gsDesign(astar = 1, alpha = 0, test.type = 5)))
  (has_error(gsDesign(astar = -1, test.type = 6)))
  (has_error(gsDesign(astar = rep(0.1, 2), alpha = 0.5, test.type = 5)))
})

assert("test.gsDesign.beta", {
  (has_error(gsDesign(beta = "abc", test.type = 3)))
  (has_error(gsDesign(beta = 0.5, alpha = 0.5, test.type = 3)))
  (has_error(gsDesign(beta = 1, alpha = 0, test.type = 3)))
  (has_error(gsDesign(beta = 0, test.type = 3)))
  (has_error(gsDesign(beta = rep(0.1, 2), alpha = 0.5, test.type = 3)))
})

assert("test.gsDesign.delta", {
  (has_error(gsDesign(delta = "abc")))
  (has_error(gsDesign(delta = -1)))
  (has_error(gsDesign(delta = rep(0.1, 2))))
})

assert("test.gsDesign.k", {
  (has_error(gsDesign(k = "abc")))
  (has_error(gsDesign(k = 1.2)))
  (has_error(gsDesign(k = 0)))
  (has_error(gsDesign(k = 24, test.type = 4)))
  (has_error(gsDesign(k = seq(2))))
  (has_error(gsDesign(
    k = 3,
    sfu = sfpoints,
    sfupar = c(
      0.05,
      0.1,
      0.15,
      0.2,
      1
    )
  )))
})

assert("test.gsDesign.maxn.I", {
  (has_error(gsDesign(maxn.I = "abc")))
})

assert("test.gsDesign.n.fix", {
  (has_error(gsDesign(n.fix = "abc", delta = 0)))
  (has_error(gsDesign(n.fix = -1, delta = 0)))
  (has_error(gsDesign(n.fix = rep(2, 2), delta = 0)))
})

assert("test.gsDesign.n.I", {
  (has_error(gsDesign(n.I = "abc")))
})

assert("test.gsDesign.r", {
  (has_error(gsDesign(r = "abc")))
  (has_error(gsDesign(r = 0)))
  (has_error(gsDesign(r = 81)))
  (has_error(gsDesign(r = rep(1, 2))))
})

assert("test.gsDesign.sfl", {
  (has_error(gsDesign(sfl = "abc")))
  (has_error(gsDesign(sfl = rep(sfHSD, 2))))
})

assert("test.gsDesign.sflpar", {
  (has_error(gsDesign(sflpar = "abc")))
  (has_error(gsDesign(sflpar = rep(-2, 2))))
})

assert("test.gsDesign.sfu", {
  (has_error(gsDesign(sfu = "abc")))
  (has_error(gsDesign(sfu = rep(sfHSD, 2))))
})

assert("test.gsDesign.sfupar", {
  (has_error(gsDesign(sfupar = "abc")))
  (has_error(gsDesign(sfupar = rep(-4, 2))))
})

assert("test.gsDesign.test.type", {
  (has_error(gsDesign(test.type = "abc")))
  (has_error(gsDesign(test.type = 1.2)))
  (has_error(gsDesign(test.type = 0)))
  (has_error(gsDesign(test.type = 9)))
  (has_error(gsDesign(test.type = seq(2))))
  (has_error(gsDesign(test.type = 3, sfu = "WT")))
  (has_error(gsDesign(test.type = 4, sfu = "WT")))
  (has_error(gsDesign(test.type = 5, sfu = "WT")))
  (has_error(gsDesign(test.type = 6, sfu = "WT")))
})

assert("test.gsDesign.timing", {
  (has_error(gsDesign(timing = "abc", k = 1)))
  (has_error(gsDesign(timing = -1, k = 1)))
  (has_error(gsDesign(timing = 2, k = 1)))
  (has_error(gsDesign(timing = c(0.1, 1.1), k = 2)))
  (has_error(gsDesign(timing = c(0.5, 0.1), k = 2)))
  (has_error(gsDesign(timing = c(0.1, 0.5, 1), k = 2)))
})

assert("test.gsDesign.tol", {
  (has_error(gsDesign(tol = "abc")))
  (has_error(gsDesign(tol = 0)))
  (has_error(gsDesign(tol = 0.10000001)))
  (has_error(gsDesign(tol = rep(0.1, 2))))
})

assert("test.gsBoundCP.r", {
  (has_error(gsBoundCP(r = "abc")))
  (has_error(gsBoundCP(r = 0)))
  (has_error(gsBoundCP(r = 81)))
  (has_error(gsBoundCP(r = rep(1, 2))))
})

assert("test.gsBoundCP.theta", {
  (has_error(gsBoundCP(theta = "abc")))
  (has_error(gsBoundCP(theta = rep(1, 2))))
})

assert("test.gsBoundCP.x", {
  (has_error(gsBoundCP(x = "abc")))
})

assert("test.gsCP.r", {
  (has_error(gsCP(r = "abc")))
  (has_error(gsCP(r = 0)))
  (has_error(gsCP(r = 81)))
  (has_error(gsCP(r = rep(1, 2))))
})

assert("test.gsCP.x", {
  (has_error(gsCP(x = "abc")))
})

assert("test.gsbound1.a", {
  (has_error(gsbound1(a = "abc", theta = 1, I = 1, probhi = 0.5)))
  (has_error(gsbound1(
    a = rep(0.5, 2),
    theta = 1,
    I = 1,
    probhi = 0.5
  )))
})

assert("test.gsbound1.I", {
  (has_error(gsbound1(I = "abc", theta = 1, a = 0, probhi = 0.5)))
  (has_error(gsbound1(I = 0, theta = 1, a = 0, probhi = 0.5)))
  (has_error(gsbound1(I = rep(1, 2), theta = 1, a = 0, probhi = 0.5)))
})

assert("test.gsbound1.probhi", {
  (has_error(gsbound1(probhi = "abc", I = 1, a = 0, theta = 1)))
  (has_error(gsbound1(probhi = 0, I = 1, a = 0, theta = 1)))
  (has_error(gsbound1(probhi = 1, I = 1, a = 0, theta = 1)))
  (has_error(gsbound1(
    probhi = rep(0.5, 2),
    I = 1,
    a = 0,
    theta = 1
  )))
})

assert("test.gsbound1.r", {
  (has_error(gsbound1(
    r = "abc",
    I = 1,
    a = 0,
    probhi = 0.5,
    theta = 1
  )))
  (has_error(gsbound1(
    r = 0,
    I = 1,
    a = 0,
    probhi = 0.5,
    theta = 1
  )))
  (has_error(gsbound1(
    r = 81,
    I = 1,
    a = 0,
    probhi = 0.5,
    theta = 1
  )))
  (has_error(gsbound1(
    r = rep(1, 2),
    I = 1,
    a = 0,
    probhi = 0.5,
    theta = 1
  )))
})

assert("test.gsbound1.theta", {
  (has_error(gsbound1(theta = "abc", I = 1, a = 0, probhi = 0.5)))
  (has_error(gsbound1(theta = rep(1, 2), I = 1, a = 0, probhi = 0.5)))
})

assert("test.gsbound1.tol", {
  (has_error(gsbound1(
    tol = "abc",
    I = 1,
    a = 0,
    probhi = 0.5,
    theta = 1
  )))
  (has_error(gsbound1(
    tol = 0,
    I = 1,
    a = 0,
    probhi = 0.5,
    theta = 1
  )))
})

assert("test.gsbound.falsepos", {
  (has_error(gsbound(falsepos = "abc", I = 1, trueneg = 0.5)))
  (has_error(gsbound(falsepos = 0, I = 1, trueneg = 0.5)))
  (has_error(gsbound(falsepos = 1, I = 1, trueneg = 0.5)))
  (has_error(gsbound(falsepos = rep(0.5, 2), I = 1, trueneg = 0.5)))
})

assert("test.gsbound.I", {
  (has_error(gsbound(I = "abc", trueneg = 0.5, falsepos = 0.5)))
  (has_error(gsbound(I = 0, trueneg = 0.5, falsepos = 0.5)))
  (has_error(gsbound(I = rep(1, 2), trueneg = 0.5, falsepos = 0.5)))
})

assert("test.gsbound.r", {
  (has_error(gsbound(r = "abc", I = 1, trueneg = 0.5, falsepos = 0.5)))
  (has_error(gsbound(r = 0, I = 1, trueneg = 0.5, falsepos = 0.5)))
  (has_error(gsbound(r = 81, I = 1, trueneg = 0.5, falsepos = 0.5)))
  (has_error(gsbound(
    r = rep(1, 2),
    I = 1,
    trueneg = 0.5,
    falsepos = 0.5
  )))
})

assert("test.gsbound.tol", {
  (has_error(gsbound(tol = "abc", I = 1, trueneg = 0.5, falsepos = 0.5)))
  (has_error(gsbound(tol = 0, I = 1, trueneg = 0.5, falsepos = 0.5)))
})

assert("test.gsbound.trueneg", {
  (has_error(gsbound(trueneg = "abc", I = 1, falsepos = 0.5)))
  (has_error(gsbound(trueneg = 0, I = 1, falsepos = 0.5)))
  (has_error(gsbound(trueneg = 1, I = 1, falsepos = 0.5)))
  (has_error(gsbound(trueneg = rep(0.5, 2), I = 1, falsepos = 0.5)))
})
