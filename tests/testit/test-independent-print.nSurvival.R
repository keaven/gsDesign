# -----------------------------------
# Test print.nSurvival function
#-----------------------------------

assert("Test: checking invalid-object", {
  gs <- gsDesign(k = 5, test.type = 1, n.fix = 1)
  (has_error(print.nSurvival(gs)))
})
