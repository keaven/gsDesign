assert("gsDesign handles spending function inputs and test types", {
  (has_error(
    gsDesign(k = 3, test.type = 1, sfu = "BAD"),
    "Character specification of upper spending"
  ))

  x <- gsDesign(k = 3, test.type = 1, sfu = "OF")
  (inherits(x, "gsDesign"))
  (is.null(x$upper$param))
  (is.null(x$lower))

  x <- gsDesign(k = 3, test.type = 2, sfu = "Pocock")
  (inherits(x, "gsDesign"))
  (x$lower$sf %==% x$upper$sf)

  x <- gsDesign(
    k = 3,
    test.type = 3,
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfHSD,
    sflpar = -2,
    lsTime = c(0.3, 0.6, 1)
  )
  (inherits(x, "gsDesign"))
  (all.equal(length(x$lower$spend), 3))

  x <- gsDesign(
    k = 3,
    test.type = 5,
    astar = 0.975,
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfHSD,
    sflpar = -2
  )
  (inherits(x, "gsDesign"))
  (all.equal(x$astar, 1 - x$alpha))

  x <- gsDesign(
    k = 3,
    test.type = 6,
    sfu = sfHSD,
    sfupar = -4,
    sfl = sfHSD,
    sflpar = -2,
    usTime = c(0.3, 0.7)
  )
  (inherits(x, "gsDesign"))
  (all.equal(x$upper$sTime, c(0.3, 0.7, 1)))
})

assert("gsDesign validates spending times", {
  (has_error(
    gsDesign(k = 3, test.type = 4, usTime = c(0.3, 0.2)),
    "input upper spending time"
  ))
  (has_error(
    gsDesign(k = 3, test.type = 4, lsTime = c(0.3, 0.2)),
    "input lower spending time"
  ))
})
