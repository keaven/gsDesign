assert("plotASN() renders gsDesign and gsSurv designs", {
  x <- gsDesign(
    k = 2,
    test.type = 1,
    alpha = 0.025,
    beta = 0.1,
    delta1 = 0.3,
    sfu = sfLDOF,
    n.fix = 466.9965809
  )
  (svg_snapshot("plotASN/gsdesign", plotASN(x)))
  x <- gsSurv(
    k = 4,
    sfl = sfPower,
    sflpar = .5,
    lambdaC = log(2) / 6,
    hr = .5,
    eta = log(2) / 40,
    gamma = 1,
    T = 36,
    minfup = 12
  )
  (svg_snapshot("plotASN/gssurv", plotASN(x)))
})
