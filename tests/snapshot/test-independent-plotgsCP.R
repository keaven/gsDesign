assert("plotgsCP() renders conditional power for one- and two-sided designs", {
  for (test.type in 1:2) {
    x <- gsDesign(
      k = 3,
      test.type = test.type,
      alpha = 0.025,
      beta = 0.1,
      delta1 = 0.3,
      sfu = sfLDOF
    )
    (svg_snapshot(paste0("plotgsCP/test-type-", test.type), plotgsCP(x = x)))
  }
})
