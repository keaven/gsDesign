# gsUniroot() follows uniroot() in src/library/stats/R/nlm.R of R,
# Copyright (C) 1995-2023 The R Core Team, distributed under the GNU General
# Public License version 2 or later: the arguments, the checks of the end
# points and the messages are kept, so that it can replace uniroot() call by
# call.

# gsUniroot roxy [sinew] ----
#' Root of a function of one variable
#'
#' Finds a root of \code{f} in an interval at whose end points \code{f} has
#' opposite signs. This is the root finder used throughout the package. It
#' takes the arguments of \code{\link[stats]{uniroot}} that the package uses.
#' Its search is the one of \code{uniroot()} through R 4.6 and visits the
#' same points, but it is compiled with the package, so that the roots do not
#' depend on the version of R.
#'
#' It differs from \code{uniroot()} as follows.
#' \itemize{
#'   \item \code{f} is not evaluated again at the root: \code{f.root} is the
#'     value from the search. \code{uniroot()} evaluates \code{f} once more
#'     through R 4.6. The last point at which \code{f} is evaluated is thus
#'     not always the root.
#'   \item The final bracket is returned, so that a caller can take the end
#'     at which \code{f} has a given sign.
#'   \item \code{tol} must be a single positive finite number. Depending on
#'     the version of R, \code{uniroot()} accepts a tolerance that is zero,
#'     negative, or longer than one.
#'   \item The end points and the values of \code{f} there must be single
#'     numbers.
#'   \item The interval is not extended, and progress is not traced.
#' }
#'
#' @param f Function whose first argument is the variable. It must return a
#'   single number.
#' @param interval Numeric vector with the end points of the interval.
#' @param ... Further arguments passed to \code{f}.
#' @param lower,upper End points of the interval, finite.
#' @param f.lower,f.upper Values of \code{f} at the end points. Supply them
#'   if they are already known, to save two evaluations.
#' @param check.conv If \code{TRUE}, a search that does not converge in
#'   \code{maxiter} iterations, or any warning during the search, is an
#'   error.
#' @param tol Absolute tolerance for the root. \code{f} changes sign within
#'   \code{4 * .Machine$double.eps * abs(root) + tol} of the value returned.
#' @param maxiter Maximum number of iterations.
#'
#' @return A list with components
#' \describe{
#'   \item{root}{The root.}
#'   \item{f.root}{The value of \code{f} at the root.}
#'   \item{iter}{The number of iterations, which is the number of evaluations
#'     of \code{f} after the end points.}
#'   \item{estim.prec}{The width of the final bracket.}
#'   \item{lower,upper}{The end points of the final bracket, one of which is
#'     the root.}
#'   \item{f.lower,f.upper}{The values of \code{f} at these end points.}
#' }
#'
#' @noRd
#' @useDynLib gsDesign gsuniroot
# gsUniroot function [sinew] ----
gsUniroot <- function(f, interval, ...,
                      lower = min(interval), upper = max(interval),
                      f.lower = f(lower, ...), f.upper = f(upper, ...),
                      check.conv = FALSE,
                      tol = .Machine$double.eps^0.25, maxiter = 1000) {
  if (!missing(interval) && length(interval) != 2L) {
    stop("'interval' must be a vector of length 2")
  }
  if (
    !is.numeric(lower) || !is.numeric(upper) ||
      length(lower) != 1L || length(upper) != 1L ||
      !is.finite(lower) || !is.finite(upper)
  ) {
    stop("the end points of the interval must be single finite numbers")
  }
  if (lower >= upper) stop("lower < upper  is not fulfilled")
  if (!is.numeric(tol) || length(tol) != 1L || !is.finite(tol) || tol <= 0) {
    stop("'tol' must be a single positive finite number")
  }
  # The end points are evaluated here, lower first, unless values were given
  if (!is.numeric(f.lower) || length(f.lower) != 1L) {
    stop("f.lower = f(lower) must be a single number")
  }
  if (!is.numeric(f.upper) || length(f.upper) != 1L) {
    stop("f.upper = f(upper) must be a single number")
  }
  if (is.na(f.lower)) stop("f.lower = f(lower) is NA")
  if (is.na(f.upper)) stop("f.upper = f(upper) is NA")
  if (!isTRUE(sign(f.lower) * sign(f.upper) <= 0)) {
    stop("f() values at end points not of opposite sign")
  }
  # An infinite value at an end point keeps its sign
  largest <- .Machine$double.xmax
  f.low <- max(min(f.lower, largest), -largest)
  f.upp <- max(min(f.upper, largest), -largest)
  fn <- function(arg) f(arg, ...)
  env <- environment()
  maxit <- as.integer(maxiter)
  if (check.conv) {
    val <- tryCatch(
      .Call("gsuniroot", fn, env, lower, upper, f.low, f.upp, tol, maxit),
      warning = function(w) w
    )
    if (inherits(val, "warning")) {
      stop("convergence problem in zero finding: ", conditionMessage(val))
    }
  } else {
    val <- .Call("gsuniroot", fn, env, lower, upper, f.low, f.upp, tol, maxit)
  }
  iter <- as.integer(val[3L])
  if (iter < 0L) {
    (if (check.conv) stop else warning)(
      sprintf(
        ngettext(
          maxiter,
          "_NOT_ converged in %d iteration",
          "_NOT_ converged in %d iterations"
        ),
        maxiter
      ),
      domain = NA
    )
    iter <- maxit
  }
  root_is_lower <- val[1L] <= val[4L]
  list(
    root = val[1L], f.root = val[2L],
    iter = iter, estim.prec = abs(val[4L] - val[1L]),
    lower = if (root_is_lower) val[1L] else val[4L],
    upper = if (root_is_lower) val[4L] else val[1L],
    f.lower = if (root_is_lower) val[2L] else val[5L],
    f.upper = if (root_is_lower) val[5L] else val[2L]
  )
}
