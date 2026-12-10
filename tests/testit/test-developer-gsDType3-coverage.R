assert("gsDType3a and gsDType3b execute for test.type = 3", {
  x <- gsDesign(
    k = 3,
    test.type = 3,
    alpha = 0.025,
    beta = 0.1,
    n.I = c(100, 200, 300),
    n.fix = 300,
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfHSD,
    sflpar = -2
  )

  x3b <- gsDType3b(x)
  (all(c("upper", "lower") %in% names(x3b)))
  (all.equal(length(x3b$upper$bound), x3b$k))
  (all.equal(dim(x3b$upper$prob), c(x3b$k, length(x3b$theta))))

  x3a <- gsDType3a(x)
  (all(c("upper", "lower", "n.I") %in% names(x3a)))
  (all.equal(length(x3a$upper$bound), x3a$k))
})

assert("gsDType3a returns immediately for test.type = 4", {
  x <- gsDesign(
    k = 3,
    test.type = 3,
    alpha = 0.025,
    beta = 0.1,
    n.I = c(100, 200, 300),
    n.fix = 300,
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfHSD,
    sflpar = -2
  )
  x$test.type <- 4
  out <- gsDType3a(x)
  (inherits(out, "gsDesign"))
  (all.equal(out$test.type, 4))
})
