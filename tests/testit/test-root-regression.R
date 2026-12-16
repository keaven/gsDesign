# Regression tests for the functions that find a root of a function of one
# variable.
#
# The fixture file pins their results at the values they had with
# stats::uniroot() in gsDesign 4.0.0.9002. R 4.6.2 and R-devel (r91092), in
# which uniroot() no longer evaluates the function at the root, gave the same
# values to the last bit. The limits of ciBinomial() are the exception: they
# are pinned at the values of the search with a tolerance of 1e-12. Together
# the cases reach all 32 calls of the root finder in the package.
#
# A change to the root finder that is meant to preserve behavior must keep
# these tests passing; an intentional change of algorithm or tolerance must
# regenerate the fixtures (see the header of the fixture file) and document
# the differences.

fx <- local({
  source(file.path("fixtures", "root-fixtures.R"), local = TRUE)
  root_fixtures
})

for (case in fx) {
  assert(paste(case$name, "is unchanged"), {
    env <- new.env()
    eval(parse(text = case$code), env)
    (all.equal(unname(env$value), case$value, tolerance = case$tolerance))
  })
}
