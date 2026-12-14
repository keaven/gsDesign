# From the repository root, run Rscript tests/benchmarks/ciBinomialExact.R
# with BlakerCI and rbscCI installed. This directory is
# excluded from the package build. Compare untransformed limits for every
# count, including both extremes, at each event total and confidence level.
# The rbscCI API recomputes the family for each count. Its elapsed time
# below is for this full validation sweep, not a single interval.
pkgload::load_all(".", quiet = TRUE)
for (package in c("BlakerCI", "rbscCI")) {
  message(package, " ", utils::packageVersion(package))
}

compare_limits <- function(n, alpha, method) {
  if (method == "blaker") {
    local_limits <- function() {
      lower <- vapply(
        0:n,
        gsDesign:::blakerLowerLimit,
        numeric(1),
        n = n,
        alpha = alpha
      )
      cbind(lower, 1 - rev(lower))
    }
    reference_limits <- function() {
      t(vapply(
        0:n,
        BlakerCI::binom.blaker.limits,
        numeric(2),
        n = n,
        level = 1 - alpha,
        tol = 1e-12
      ))
    }
  } else {
    local_limits <- function() gsDesign:::bscBinomialLimits(n, alpha)
    reference_limits <- function() {
      t(vapply(
        0:n,
        function(x) rbscCI::bscCI(n, x, 1 - alpha, digits = 12),
        numeric(2)
      ))
    }
  }
  local_time <- system.time(local <- local_limits())
  reference_time <- system.time(reference <- reference_limits())
  data.frame(
    method,
    n,
    alpha,
    max_abs_error = max(abs(local - reference)),
    local_seconds = local_time[["elapsed"]],
    reference_seconds = reference_time[["elapsed"]]
  )
}

cases <- expand.grid(
  n = c(21, 78, 200, 500, 1000),
  alpha = c(.05, .001),
  method = c("blaker", "bsc"),
  stringsAsFactors = FALSE
)
results <- do.call(
  rbind,
  Map(compare_limits, cases$n, cases$alpha, cases$method)
)
print(results, row.names = FALSE)
stopifnot(all(results$max_abs_error < 1e-9))
