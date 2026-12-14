assert("binomialPowerTable computes analytic power grid", {
  tbl <- binomialPowerTable(
    pC = 0.2,
    delta = 0,
    n = 10,
    alpha = 0.05,
    failureEndpoint = TRUE,
    simulation = FALSE
  )
  (all.equal(nrow(tbl), 1))
  (all.equal(tbl$Power, 0.05))

  tbl <- binomialPowerTable(
    pC = 0.2,
    delta = 0.05,
    n = 12,
    ratio = 2,
    alpha = 0.05,
    failureEndpoint = FALSE,
    simulation = FALSE
  )
  (all(tbl$Power > 0 & tbl$Power < 1))
})

assert("binomialPowerTable simulation branch runs", {
  set.seed(123)
  tbl <- binomialPowerTable(
    pC = c(0.2, 0.3),
    delta = c(-0.02, 0.02),
    n = 12,
    alpha = 0.05,
    simulation = TRUE,
    nsim = 200
  )
  (all(tbl$Power >= 0 & tbl$Power <= 1))
  (all.equal(nrow(tbl), 4))

  set.seed(456)
  tbl <- binomialPowerTable(
    pC = 0.25,
    delta = 0.05,
    n = 12,
    ratio = 2,
    alpha = 0.05,
    failureEndpoint = FALSE,
    simulation = TRUE,
    nsim = 200
  )
  (all(tbl$Power >= 0 & tbl$Power <= 1))
  (all.equal(nrow(tbl), 1))
})
