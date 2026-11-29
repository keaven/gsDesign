# gsQuadratureMethod: integer code of the quadrature scheme selected by the
# option "gsDesign.quadrature" ("jt", the default, or "gl") or, when the
# option is unset, the environment variable GSDESIGN_QUADRATURE; passed to the
# C entry points. See ?gsDesign, section "Numerical integration".
gsQuadratureMethod <- function() {
  method <- getOption("gsDesign.quadrature")
  source <- "option gsDesign.quadrature"
  if (is.null(method)) {
    method <- tolower(trimws(Sys.getenv("GSDESIGN_QUADRATURE")))
    if (!nzchar(method)) method <- "jt"
    source <- "environment variable GSDESIGN_QUADRATURE"
  }
  if (!is.character(method) || length(method) != 1 || !(method %in% c("jt", "gl"))) {
    stop(source, " must be \"jt\" (Jennison and Turnbull grid) or \"gl\" (Gauss-Legendre)")
  }
  if (method == "gl") 1L else 0L
}

# gsBound roxy [sinew] ----
#' @title Boundary derivation - low level
#' @description  \code{gsBound()} and \code{gsBound1()} are lower-level functions used to
#' find boundaries for a group sequential design. They are not recommended
#' (especially \code{gsBound1()}) for casual users. These functions do not
#' adjust sample size as \code{gsDesign()} does to ensure appropriate power for
#' a design.
#'
#' \code{gsBound()} computes upper and lower bounds given boundary crossing
#' probabilities assuming a mean of 0, the usual null hypothesis.
#' \code{gsBound1()} computes the upper bound given a lower boundary, upper
#' boundary crossing probabilities and an arbitrary mean (\code{theta}).
#'
#' The function \code{gsBound1()} requires special attention to detail and
#' knowledge of behavior when a design corresponding to the input parameters
#' does not exist.
#'
#' @param theta Scalar containing mean (drift) per unit of statistical
#' information.
#' @param I Vector containing statistical information planned at each analysis.
#' @param a Vector containing lower bound that is fixed for use in
#' \code{gsBound1}.
#' @param trueneg Vector of desired probabilities for crossing upper bound
#' assuming mean of 0.
#' @param falsepos Vector of desired probabilities for crossing lower bound
#' assuming mean of 0.
#' @param probhi Vector of desired probabilities for crossing upper bound
#' assuming mean of theta.
#' @param tol Tolerance for error (scalar; default is 0.000001). Normally this
#' will not be changed by the user.  This does not translate directly to number
#' of digits of accuracy, so use extra decimal places.
#' @param r Integer value (>= 1 and <= 80) controlling the number of numerical
#' integration grid points. Default is 18, as recommended by Jennison and
#' Turnbull (2000). Grid points are spread out in the tails for accurate
#' probability calculations. Larger values provide more grid points and greater
#' accuracy but slow down computation. Jennison and Turnbull (p. 350) note an
#' accuracy of \eqn{10^{-6}} with \code{r = 16}. This parameter is normally
#' not changed by users.
#' @param printerr If this scalar argument set to 1, this will print messages
#' from underlying C program.  Mainly intended to notify user when an output
#' solution does not match input specifications.  This is not intended to stop
#' execution as this often occurs when deriving a design in \code{gsDesign}
#' that uses beta-spending.
#' @return Both routines return a list. Common items returned by the two
#' routines are: \item{k}{The length of vectors input; a scalar.}
#' \item{theta}{As input in \code{gsBound1()}; 0 for \code{gsBound()}.}
#' \item{I}{As input.} \item{a}{For \code{gsbound1}, this is as input. For
#' \code{gsbound} this is the derived lower boundary required to yield the
#' input boundary crossing probabilities under the null hypothesis.}
#' \item{b}{The derived upper boundary required to yield the input boundary
#' crossing probabilities under the null hypothesis.} \item{tol}{As input.}
#' \item{r}{As input.} \item{error}{Error code. 0 if no error; greater than 0
#' otherwise.}
#'
#' \code{gsBound()} also returns the following items: \item{rates}{a list
#' containing two items:} \item{falsepos}{vector of upper boundary crossing
#' probabilities as input.} \item{trueneg}{vector of lower boundary crossing
#' probabilities as input.}
#'
#' \code{gsBound1()} also returns the following items: \item{problo}{vector of
#' lower boundary crossing probabilities; computed using input lower bound and
#' derived upper bound.} \item{probhi}{vector of upper boundary crossing
#' probabilities as input.}
#' @note The gsDesign technical manual is available at
#'   \url{https://keaven.github.io/gsd-tech-manual/}.
#' @author Keaven Anderson \email{keaven_anderson@@merck.com}
#' @seealso \code{vignette("gsDesignPackageOverview")}, \code{\link{gsDesign}},
#' \code{\link{gsProbability}}
#' @references Jennison C and Turnbull BW (2000), \emph{Group Sequential
#' Methods with Applications to Clinical Trials}. Boca Raton: Chapman and Hall.
#' @keywords design
#' @examples
#' 
#' # set boundaries so that probability is .01 of first crossing
#' # each upper boundary and .02 of crossing each lower boundary
#' # under the null hypothesis
#' x <- gsBound(
#'   I = c(1, 2, 3) / 3, trueneg = rep(.02, 3),
#'   falsepos = rep(.01, 3)
#' )
#' x
#' 
#' #  use gsBound1 to set up boundary for a 1-sided test
#' x <- gsBound1(
#'   theta = 0, I = c(1, 2, 3) / 3, a = rep(-Inf, 3),
#'   probhi = c(.001, .009, .015)
#' )
#' x$b
#' 
#' # check boundary crossing probabilities with gsProbability
#' y <- gsProbability(k = 3, theta = 0, n.I = x$I, a = x$a, b = x$b)$upper$prob
#' 
#' #  Note that gsBound1 only computes upper bound
#' #  To get a lower bound under a parameter value theta:
#' #      use minus the upper bound as a lower bound
#' #      replace theta with -theta
#' #      set probhi as desired lower boundary crossing probabilities
#' #  Here we let set lower boundary crossing at 0.05 at each analysis
#' #  assuming theta=2.2
#' y <- gsBound1(
#'   theta = -2.2, I = c(1, 2, 3) / 3, a = -x$b,
#'   probhi = rep(.05, 3)
#' )
#' y$b
#' 
#' #  Now use gsProbability to look at design
#' #  Note that lower boundary crossing probabilities are as
#' #  specified for theta=2.2, but for theta=0 the upper boundary
#' #  crossing probabilities are smaller than originally specified
#' #  above after first interim analysis
#' gsProbability(k = length(x$b), theta = c(0, 2.2), n.I = x$I, b = x$b, a = -y$b)
#' @export
#' @useDynLib gsDesign gsbound
#' @useDynLib gsDesign gsbound1
#' @rdname gsBound
# gsBound function [sinew] ----
gsBound <- function(I, trueneg, falsepos, tol = 0.000001, r = 18, printerr = 0) {
  # gsBound: assuming theta=0, derive lower and upper crossing boundaries given
  #          timing of interims, false positive rates and true negative rates

  # check input arguments
  checkVector(I, "numeric", c(0, Inf), c(FALSE, TRUE))
  checkVector(trueneg, "numeric", c(0, 1), c(TRUE, FALSE))
  checkVector(falsepos, "numeric", c(0, 1), c(TRUE, FALSE))
  checkScalar(tol, "numeric", c(0, Inf), c(FALSE, TRUE))
  checkScalar(r, "integer", c(1, 80))
  checkScalar(printerr, "integer")
  checkLengths(trueneg, falsepos, I)
  if (anyNA(I) || anyNA(trueneg) || anyNA(falsepos)) stop("I, trueneg and falsepos must not contain missing values")

  k <- as.integer(length(I))
  # Note: 0 spending at an analysis is allowed; C code returns a -Inf/+Inf bound
  r <- as.integer(r)
  printerr <- as.integer(printerr)
  storage.mode(I) <- "double"
  storage.mode(trueneg) <- "double"
  storage.mode(falsepos) <- "double"
  storage.mode(tol) <- "double"
  a <- falsepos
  b <- falsepos
  retval <- as.integer(0)
  xx <- .C("gsbound", k, I, a, b, trueneg, falsepos, tol, r, retval, printerr, gsQuadratureMethod(), NAOK = TRUE)
  rates <- list(falsepos = xx[[6]], trueneg = xx[[5]])

  ## DSB question: do we need to do something here in case of an error? (similarly as in gsBound1)
  
  list(
    k = xx[[1]], theta = 0., I = xx[[2]], a = xx[[3]], b = xx[[4]], rates = rates, tol = xx[[7]],
    r = xx[[8]], error = xx[[9]]
  )
}

# gsBound1 roxy [sinew] ----
#' @export
#' @rdname gsBound
# gsBound1 function [sinew] ----
gsBound1 <- function(theta, I, a, probhi, tol = 0.000001, r = 18, printerr = 0) {
  # gsBound1: derive upper bound to match specified upper bound crossing probability given
  #           a value of theta, a fixed lower bound and information at each analysis

  # check input arguments
  checkScalar(theta, "numeric")
  checkVector(I, "numeric", c(0, Inf), c(FALSE, TRUE))
  checkVector(a, "numeric")
  checkVector(probhi, "numeric", c(0, 1), c(TRUE, FALSE))
  checkScalar(tol, "numeric", c(0, Inf), c(FALSE, TRUE))
  checkScalar(r, "integer", c(1, 80))
  checkScalar(printerr, "integer")
  checkLengths(a, probhi, I)
  if (anyNA(theta) || anyNA(I) || anyNA(a) || anyNA(probhi)) stop("theta, I, a and probhi must not contain missing values")

  # coerce type
  k <- as.integer(length(I))
  # Note: probhi[k] <= 0 is allowed; C code returns an Inf bound
  r <- as.integer(r)
  printerr <- as.integer(printerr)

  storage.mode(theta) <- "double"
  storage.mode(I) <- "double"
  storage.mode(a) <- "double"
  storage.mode(probhi) <- "double"
  storage.mode(tol) <- "double"
  problo <- a
  b <- a
  retval <- as.integer(0)

  xx <- .C("gsbound1", k, theta, I, a, b, problo, probhi, tol, r, retval, printerr, gsQuadratureMethod(), NAOK = TRUE)

  y <- list(
    k = xx[[1]], theta = xx[[2]], I = xx[[3]], a = xx[[4]], b = xx[[5]],
    problo = xx[[6]], probhi = xx[[7]], tol = xx[[8]], r = xx[[9]], error = xx[[10]]
  )

  if (y$error == 0 && min(y$b - y$a) < 0) {
    indx <- (y$b - y$a < 0)
    y$b[indx] <- y$a[indx]
    z <- gsprob(theta = theta, I = I, a = a, b = y$b, r = r)
    y$probhi <- z$probhi
    y$problo <- z$problo
  }

  y
}

# gsDesign roxy [sinew] ----
#' @title Design Derivation
#' @description  \code{gsDesign()} is used to find boundaries and trial size required for a
#' group sequential design.
#'
#' Many parameters normally take on default values and thus do not require
#' explicit specification. One- and two-sided designs are supported. Two-sided
#' designs may be symmetric or asymmetric. Wang-Tsiatis designs, including
#' O'Brien-Fleming and Pocock designs can be generated. Designs with common
#' spending functions as well as other built-in and user-specified functions
#' for Type I error and futility are supported. Type I error computations for
#' asymmetric designs may assume binding or non-binding lower bounds. The print
#' function has been extended using \code{\link{print.gsDesign}()} to print
#' \code{gsDesign} objects; see examples.
#'
#' The user may ignore the structure of the value returned by \code{gsDesign()}
#' if the standard printing and plotting suffice; see examples.
#'
#' \code{delta} and \code{n.fix} are used together to determine what sample
#' size output options the user seeks. The default, \code{delta=0} and
#' \code{n.fix=1}, results in a \sQuote{generic} design that may be used with
#' any sampling situation. Sample size ratios are provided and the user
#' multiplies these times the sample size for a fixed design to obtain the
#' corresponding group sequential analysis times. If \code{delta>0},
#' \code{n.fix} is ignored, and \code{delta} is taken as the standardized
#' effect size - the signal to noise ratio for a single observation; for
#' example, the mean divided by the standard deviation for a one-sample normal
#' problem.  In this case, the sample size at each analysis is computed.  When
#' \code{delta=0} and \code{n.fix>1}, \code{n.fix} is assumed to be the sample
#' size for a fixed design with no interim analyses. See examples below.
#'
#' Following are further comments on the input argument \code{test.type} which
#' is used to control what type of error measurements are used in trial design.
#' The manual may also be worth some review in order to see actual formulas for
#' boundary crossing probabilities for the various options.  Options 3 and 5
#' assume the trial stops if the lower bound is crossed for Type I and Type II
#' error computation (binding lower bound).  For the purpose of computing Type
#' I error, options 4 and 6 assume the trial continues if the lower bound is
#' crossed (non-binding lower bound); that is a Type I error can be made by
#' crossing an upper bound after crossing a previous lower bound.
#' Beta-spending refers to error spending for the lower bound crossing
#' probabilities under the alternative hypothesis (options 3 and 4). In this
#' case, the final analysis lower and upper boundaries are assumed to be the
#' same. The appropriate total beta spending (power) is determined by adjusting
#' the maximum sample size through an iterative process for all options. Since
#' options 3 and 4 must compute boundary crossing probabilities under both the
#' null and alternative hypotheses, deriving these designs can take longer than
#' other options. Options 5 and 6 compute lower bound spending under the null
#' hypothesis. Options 7 and 8 add a harm bound to beta spending futility:
#' option 7 treats both futility and harm bounds as binding for Type I error,
#' while option 8 treats both as non-binding. Futility and harm are mutually
#' exclusive lower tail stopping outcomes with separately specified spending
#' functions.
#'
#' @param k Number of analyses planned, including interim and final.
#' @param test.type \code{1=}one-sided \cr \code{2=}two-sided symmetric \cr
#' \code{3=}two-sided, asymmetric, beta-spending with binding lower bound \cr
#' \code{4=}two-sided, asymmetric, beta-spending with non-binding lower bound
#' \cr \code{5=}two-sided, asymmetric, lower bound spending under the null
#' hypothesis with binding lower bound \cr \code{6=}two-sided, asymmetric,
#' lower bound spending under the null hypothesis with non-binding lower bound
#' \cr \code{7=}two-sided, asymmetric, with binding futility and binding harm bounds
#' \cr \code{8=}two-sided, asymmetric, with non-binding futility and non-binding harm bounds.
#' \cr See details, examples and manual.
#' @param alpha Type I error, always one-sided. Default value is 0.025.
#' @param beta Type II error, default value is 0.1 (90\% power).
#' @param astar Total spending for the lower (test.type 5 or 6) or harm
#' (test.type 7 or 8) bound under the null hypothesis. Default is 0.1.
#' For \code{test.type} 5 or 6, \code{astar} specifies the total probability
#' of crossing a lower bound at all analyses combined. Specify
#' \eqn{1 - }\code{alpha} for the earlier default, under which the lower and
#' upper bounds meet at the final analysis.
#' For \code{test.type} 7 or 8, \code{astar} specifies total harm spending
#' under the null, calibrated ignoring futility stopping but retaining efficacy
#' stopping. The input \code{astar = 0} is deprecated: for types 5 to 8 it
#' still selects \eqn{1 - }\code{alpha} for types 5 and 6 and \code{0.1} for
#' types 7 and 8, with a warning, and is planned to become an error in a future
#' release. It is ignored without a warning for types 1 to 4.
#' Actual harm stopping probabilities account for futility and can be smaller
#' than the spending targets. Capping harm at an active futility bound can also
#' reduce attained spending. See the harm monitoring section in
#' \code{\link{gsDesign}}.
#' @param delta Effect size for theta under alternative hypothesis. This can be
#' set to the standardized effect size to generate a sample size if
#' \code{n.fix=NULL}. See details and examples.
#' @param n.fix Sample size for fixed design with no interim; used to find
#' maximum group sequential sample size. For a time-to-event outcome, input
#' number of events required for a fixed design rather than sample size and
#' enter fixed design sample size (optional) in \code{nFixSurv}.  See details
#' and examples.
#' @param timing Sets relative timing of interim analyses. Default of 1
#' produces equally spaced analyses.  Otherwise, this is a vector of length
#' \code{k} or \code{k-1}.  The values should satisfy \code{0 < timing[1] <
#' timing[2] < ... < timing[k-1] < timing[k]=1}.
#' @param sfu A spending function or a character string indicating a boundary
#' type (that is, \dQuote{WT} for Wang-Tsiatis bounds, \dQuote{OF} for
#' O'Brien-Fleming bounds and \dQuote{Pocock} for Pocock bounds).  For
#' one-sided and symmetric two-sided testing is used to completely specify
#' spending (\code{test.type=1, 2}), \code{sfu}.  The default value is
#' \code{sfHSD} which is a Hwang-Shih-DeCani spending function.  See details,
#' \code{vignette("SpendingFunctionOverview")}, manual and examples.
#' @param sfupar Real value, default is \eqn{-4} which is an
#' O'Brien-Fleming-like conservative bound when used with the default
#' Hwang-Shih-DeCani spending function. This is a real-vector for many spending
#' functions.  The parameter \code{sfupar} specifies any parameters needed for
#' the spending function specified by \code{sfu}; this is not needed for
#' spending functions (\code{sfLDOF}, \code{sfLDPocock}) or bound types
#' (\dQuote{OF}, \dQuote{Pocock}) that do not require parameters.
#' Note that \code{sfupar} can be specified as a positive scalar for
#' \code{sfLDOF} for a generalized O'Brien-Fleming spending function.
#' @param sfl Specifies the spending function for lower boundary crossing
#' probabilities when asymmetric, two-sided testing is performed
#' (\code{test.type = 3}, \code{4}, \code{5}, or \code{6}).  Unlike the upper
#' bound, only spending functions are used to specify the lower bound.  The
#' default value is \code{sfHSD} which is a Hwang-Shih-DeCani spending
#' function.  The parameter \code{sfl} is ignored for one-sided testing
#' (\code{test.type=1}) or symmetric 2-sided testing (\code{test.type=2}).  See
#' details, spending functions, manual and examples.
#' @param sflpar Real value, default is \eqn{-2}, which, with the default
#' Hwang-Shih-DeCani spending function, specifies a less conservative spending
#' rate than the default for the upper bound.
#' @param sfharm A spending function for the harm bound, used with
#' \code{test.type = 7} or \code{test.type = 8}.
#' Default is \code{sfLDPocock}. See \code{\link{spendingFunction}} for details.
#' @param sfharmparam Real value, default is \eqn{-2}. Parameter for the harm
#' bound spending function \code{sfharm}; ignored by \code{sfLDPocock}.
#' @param tol Tolerance for error (default is 0.000001). Normally this will not
#' be changed by the user.  This does not translate directly to number of
#' digits of accuracy, so use extra decimal places.
#' @param r Integer value (>= 1 and <= 80) controlling the number of numerical
#' integration grid points. Default is 18, as recommended by Jennison and
#' Turnbull (2000). Grid points are spread out in the tails for accurate
#' probability calculations. Larger values provide more grid points and greater
#' accuracy but slow down computation. Jennison and Turnbull (p. 350) note an
#' accuracy of \eqn{10^{-6}} with \code{r = 16}. This parameter is normally
#' not changed by users. With \code{options(gsDesign.quadrature = "gl")}
#' (see the section on numerical integration below) \code{r} scales the
#' number of Gauss-Legendre nodes relative to its default.
#' @param n.I Used for re-setting bounds when timing of analyses changes from
#' initial design; see examples.
#' @param maxn.IPlan Used for re-setting bounds when timing of analyses changes
#' from initial design; see examples.
#' @param nFixSurv If a time-to-event variable is used, \code{nFixSurv}
#' computed as the sample size from \code{nSurvival} may be entered to have
#' \code{gsDesign} compute the total sample size required as well as the number
#' of events at each analysis that will be returned in \code{n.fix}; this is
#' rounded up to an even number.
#' @param endpoint An optional character string that should represent the type
#' of endpoint used for the study. This may be used by output functions. Types
#' most likely to be recognized initially are "TTE" for time-to-event outcomes
#' with fixed design sample size generated by \code{nSurvival()} and "Binomial"
#' for 2-sample binomial outcomes with fixed design sample size generated by
#' \code{nBinomial()}.
#' @param delta1 \code{delta1} and \code{delta0} may be used to store
#' information about the natural parameter scale compared to \code{delta} that
#' is a standardized effect size. \code{delta1} is the alternative hypothesis
#' parameter value on the natural parameter scale (e.g., the difference in two
#' binomial rates).
#' @param delta0 \code{delta0} is the null hypothesis parameter value on the
#' natural parameter scale.
#' @param overrun Scalar or vector of length \code{k-1} with patients enrolled
#' that are not included in each interim analysis.
#' @param usTime Default is NULL in which case upper bound spending time is 
#' determined by \code{timing}. Otherwise, this should be a vector of length 
#' \code{k} with the spending time at each analysis
#' (see Details section of \code{\link{gsDesign}}).
#' @param lsTime Default is NULL in which case lower bound spending time is 
#' determined by \code{timing}. Otherwise, this should be a vector of length 
#' \code{k} with the spending time at each analysis
#' (see Details section of \code{\link{gsDesign}}).
#' @param testUpper Indicator of which analyses should include an upper
#' (efficacy) bound.
#' A single value of \code{TRUE} (default) indicates all analyses have an
#' efficacy bound.
#' Otherwise, a logical vector of length \code{k} indicating which analyses
#' will have an efficacy bound.
#' Overridden to all \code{TRUE} for \code{test.type} 1 and 2.
#' Must be \code{TRUE} at the final analysis to achieve targeted power.
#' At each analysis, at least one of \code{testUpper}, \code{testLower}, or
#' \code{testHarm} must be \code{TRUE}.
#' Where \code{testUpper} is \code{FALSE}, the upper bound is set to
#' \code{+Inf} and displayed as \code{NA} in output.
#' @param testLower Indicator of which analyses should include a lower
#' (futility) bound.
#' A single value of \code{TRUE} (default) indicates all analyses have a
#' lower bound; \code{FALSE} indicates none.
#' Otherwise, a logical vector of length \code{k}.
#' Ignored for \code{test.type} 1 (one-sided, no lower bound).
#' Overridden to all \code{TRUE} for \code{test.type} 2 (symmetric).
#' For \code{test.type} 3--8, at least one analysis must be \code{TRUE}.
#' Where \code{testLower} is \code{FALSE}, the lower bound is set to
#' \code{-Inf} and displayed as \code{NA} in output.
#' @param testHarm Indicator of which analyses should include a harm bound.
#' A single value of \code{TRUE} (default) indicates all analyses have a
#' harm bound; \code{FALSE} indicates none.
#' Otherwise, a logical vector of length \code{k}.
#' Only used for \code{test.type} 7 or 8; at least one analysis must be
#' \code{TRUE} for those types.
#' Where \code{testHarm} is \code{FALSE}, the harm bound is set to
#' \code{-Inf} and the bound is displayed as
#' \code{NA} in output, including cumulative crossing probabilities at that
#' inactive look. Earlier crossings remain in the design probability arrays.
#' @section Numerical integration:
#' Boundary crossing probabilities are computed by the recursive numerical
#' integration of Jennison and Turnbull (2000, Chapter 19). By default the
#' integration grid of that chapter is used (Simpson's rule on \code{12 r - 3}
#' points concentrated around the mean of the test statistic), which gives
#' probabilities accurate to about \eqn{10^{-7}} with the default
#' \code{r = 18}. Setting \code{options(gsDesign.quadrature = "gl")} switches
#' all computations (\code{gsDesign()}, \code{gsProbability()},
#' \code{gsBound()}, \code{gsBound1()}, \code{gsDensity()} and everything
#' built on them) to Gauss-Legendre quadrature on the continuation region of
#' each analysis, with a number of nodes that adapts to the width of the
#' region relative to the neighboring information increments. In benchmarked
#' designs this is several times faster and accurate to about \eqn{10^{-12}},
#' with differences from the default grid within the accuracy of that grid.
#' The rule uses at most 992 nodes, so extremely small information increments
#' can reduce accuracy. \code{normalGrid()} always returns the Jennison and
#' Turnbull grid.
#'
#' When the option is unset, the environment variable
#' \code{GSDESIGN_QUADRATURE} (\code{"jt"} or \code{"gl"}) selects the method,
#' for example for a whole test or reverse dependency check run. The option
#' takes precedence. Gauss-Legendre quadrature is planned to become the
#' default in a future release; set \code{options(gsDesign.quadrature = "jt")}
#' to keep the current grid and reproduce current results.
#'
#' @section Harm monitoring:
#' For types 7 and 8, harm spending is calibrated under the null as if futility
#' stopping were ignored. Earlier harm and efficacy stops are retained.
#' This convention is separate from binding versus non-binding efficacy
#' calibration: type 7 protects alpha assuming both lower stopping rules are
#' followed, whereas type 8 protects alpha even if they are ignored.
#' Reported \code{harm$prob}, power, expected information, and ordinary
#' \code{gsBoundSummary()} crossing probabilities assume all active stopping
#' rules are followed. Thus actual harm probabilities may be smaller than
#' \code{cumsum(harm$spend)}. Where both lower bounds are active, harm is capped
#' at futility to retain their ordering. All type 7 and 8 designs use the
#' joint cumulative-spending calibration: a shortfall caused by capping is
#' carried forward to later active harm analyses. Capping may still prevent
#' full spending if the remaining active analyses cannot attain the target.
#' Optional \code{P(Cross, no futility)} rows in \code{gsBoundSummary()}
#' describe the calibration procedure separately; see that function for
#' their interpretation and how to request them.
#'
#' Types 5 and 7 use the same null-spending construction for the lower and
#' harm bounds, respectively; the corresponding non-binding pair is 6 and 8.
#' Match \code{astar}, \code{sfl}/\code{sflpar} to
#' \code{sfharm}/\code{sfharmparam}, spending times, active lower/harm looks,
#' and information fractions. The bounds agree when efficacy bounds also
#' match and harm is not capped at futility. Additional binding futility in
#' type 7 can change the efficacy bounds. All four types default to
#' \code{astar = 0.1}.
#'
#' The defaults \code{astar = 0.1} and
#' \code{sfharm = sfLDPocock} provide relatively early spending and aim to flag
#' moderately small one-sided p-values favoring harm. At harm boundary \eqn{h},
#' that nominal p-value is \eqn{\Phi(h)}, not the cumulative spending and not
#' the efficacy direction p-value displayed by \code{gsBoundSummary()}.
#' There is no fixed nominal p-value cutoff guaranteed at every analysis.
#' With more analyses, a larger total harm spending \code{astar} may be desired
#' to retain similarly permissive nominal harm thresholds, at the cost of more
#' false harm signals under the null. This changes harm spending, not futility
#' beta spending. Inspect the resulting nominal thresholds for the actual
#' analysis schedule. See \code{vignette("HarmBound")} for examples.
#'
#' A central 80\% repeated confidence interval uses 0.10 in each tail. A harm
#' total \code{astar = 0.1} matches that budget only nominally; it is not
#' equality of numerical cutoffs, because stopping conventions differ, and the
#' 0.025 efficacy and 0.10 harm allocations of a design do not form a central
#' 80\% interval. For exact binomial repeated intervals with Pocock spending
#' at 0.10 per tail, event- or calendar-based spending clocks, and a scheduled
#' final review, see \code{\link{repeatedCIBinomialExact}}.
#'
#' @return An object of the class \code{gsDesign}. This class has the following
#' elements and upon return from \code{gsDesign()} contains: \item{k}{As
#' input.} \item{test.type}{As input.} \item{alpha}{As input.} \item{beta}{As
#' input.} \item{astar}{As input, except when \code{test.type=5} or \code{6}
#' and \code{astar} is input as the deprecated value 0; in this case
#' \code{astar} is changed to \code{1-alpha}; for types 7 and 8, input 0 is
#' changed to \code{0.1}.}
#' \item{delta}{The standardized effect size for which the
#' design is powered. Will be as input to \code{gsDesign()} unless it was input
#' as 0; in that case, value will be computed to give desired power for fixed
#' design with input sample size \code{n.fix}.} \item{n.fix}{Sample size
#' required to obtain desired power when effect size is \code{delta}.}
#' \item{timing}{A vector of length \code{k} containing the portion of the
#' total planned information or sample size at each analysis.} \item{tol}{As
#' input.} \item{r}{As input.} \item{n.I}{Vector of length \code{k}. If values
#' are input, same values are output. Otherwise, \code{n.I} will contain the
#' sample size required at each analysis to achieve desired \code{timing} and
#' \code{beta} for the output value of \code{delta}.  If \code{delta=0} was
#' input, then this is the sample size required for the specified group
#' sequential design when a fixed design requires a sample size of
#' \code{n.fix}. If \code{delta=0} and \code{n.fix=1} then this is the relative
#' sample size compared to a fixed design; see details and examples.}
#' \item{maxn.IPlan}{As input.} \item{nFixSurv}{As input.} \item{nSurv}{Sample
#' size for Lachin and Foulkes method when \code{nSurvival} is used for fixed
#' design input. If \code{nSurvival} is used to compute \code{n.fix}, then
#' \code{nFixSurv} is inflated by the same amount as \code{n.fix} and stored in
#' \code{nSurv}. Note that if you use \code{gsSurv} for time-to-event sample
#' size, this is not needed and a more complete output summary is given.}
#' \item{endpoint}{As input.} \item{delta1}{As input.} \item{delta0}{As input.}
#' \item{overrun}{As input.} \item{usTime}{As input.} \item{lsTime}{As input.}
#' \item{testUpper}{Logical vector of length \code{k} indicating which
#' analyses have an efficacy (upper) bound.}
#' \item{testLower}{Logical vector of length \code{k} indicating which
#' analyses have a futility (lower) bound.}
#' \item{testHarm}{Logical vector of length \code{k} indicating which
#' analyses have a harm bound (only for \code{test.type} 7 or 8).}
#' \item{upper}{Upper bound spending function,
#' boundary and boundary crossing probabilities under the NULL and alternate
#' hypotheses. See \code{vignette("SpendingFunctionOverview")} and manual for further
#' details.} \item{lower}{Lower bound spending function, boundary and boundary
#' crossing probabilities at each analysis. Lower spending is under alternative
#' hypothesis (beta spending) for \code{test.type=3} or \code{4}.  For
#' \code{test.type=2}, \code{5} or \code{6}, lower spending is under the null
#' hypothesis. For \code{test.type=1}, output value is \code{NULL}. See
#' \code{vignette("SpendingFunctionOverview")} and manual. For
#' \code{test.type=7} or \code{8}, crossing probabilities exclude harm
#' crossings.} \item{harm}{Harm bound spending function, boundary, and crossing
#' probabilities at each analysis for \code{test.type=7} or \code{8}. Harm,
#' lower, and upper crossing probabilities are mutually exclusive and include
#' futility stopping, unlike the harm spending calibration.}
#' \item{theta}{Standarized
#' effect size under null (0) and alternate hypothesis. If \code{delta} is
#' input, \code{theta[1]=delta}. If \code{n.fix} is input, \code{theta[1]} is
#' computed using a standard sample size formula (pseudocode):
#' \code{((Zalpha+Zbeta)/theta[1])^2=n.fix}.} \item{falseprobnb}{For
#' \code{test.type=4} or \code{6}, this contains false positive probabilities
#' under the null hypothesis assuming that crossing a futility bound does not
#' stop the trial.} \item{en}{Expected sample size accounting for early
#' stopping. For time-to-event outcomes, this would be the expected number of
#' events (although \code{gsSurv} will give expected sample size). For
#' information-based-design, this would give the expected information when the
#' trial stops. If \code{overrun} is specified, the expected sample size
#' includes the overrun at each interim.}
#' @examples
#' library(ggplot2)
#' #  symmetric, 2-sided design with O'Brien-Fleming-like boundaries
#' #  lower bound is non-binding (ignored in Type I error computation)
#' #  sample size is computed based on a fixed design requiring n=800
#' x <- gsDesign(k = 5, test.type = 2, n.fix = 800)
#' 
#' # note that "x" below is equivalent to print(x) and print.gsDesign(x)
#' x
#' plot(x)
#' plot(x, plottype = 2)
#' 
#' # Assuming after trial was designed actual analyses occurred after
#' # 300, 600, and 860 patients, reset bounds
#' y <- gsDesign(
#'   k = 3, test.type = 2, n.fix = 800, n.I = c(300, 600, 860),
#'   maxn.IPlan = x$n.I[x$k]
#' )
#' y
#' 
#' #  asymmetric design with user-specified spending that is non-binding
#' #  sample size is computed relative to a fixed design with n=1000
#' sfup <- c(.033333, .063367, .1)
#' sflp <- c(.25, .5, .75)
#' timing <- c(.1, .4, .7)
#' x <- gsDesign(
#'   k = 4, timing = timing, sfu = sfPoints, sfupar = sfup, sfl = sfPoints,
#'   sflpar = sflp, n.fix = 1000
#' )
#' x
#' plot(x)
#' plot(x, plottype = 2)
#' 
#' # same design, but with relative sample sizes
#' gsDesign(
#'   k = 4, timing = timing, sfu = sfPoints, sfupar = sfup, sfl = sfPoints,
#'   sflpar = sflp
#' )
#' @note The gsDesign technical manual is available at
#'   \url{https://keaven.github.io/gsd-tech-manual/}.
#' @author Keaven Anderson \email{keaven_anderson@@merck.com}
#' @seealso \code{vignette("gsDesignPackageOverview")}, \link{gsBoundSummary},
#' \link{plot.gsDesign},
#' \code{\link{gsProbability}}, \code{vignette("SpendingFunctionOverview")},
#' @references Jennison C and Turnbull BW (2000), \emph{Group Sequential
#' Methods with Applications to Clinical Trials}. Boca Raton: Chapman and Hall.
#' Lan KK, DeMets DL (1989). Group sequential procedures: calendar versus information 
#' time. \emph{Statistics in medicine} 8(10):1191-8.
#' Liu, Q, Lim, P, Nuamah, I, and Li, Y (2012), On adaptive error spending approach for 
#' group sequential trials with random information levels. \emph{Journal of biopharmaceutical statistics}; 22(4), 687-699.
#' @keywords design
#' @export
#' @name gsDesign
# gsDesign function [sinew] ----
gsDesign <- function(k = 3, test.type = 4, alpha = 0.025, beta = 0.1, astar = 0.1,
                     delta = 0, n.fix = 1, timing = 1, sfu = sfHSD, sfupar = -4,
                     sfl = sfHSD, sflpar = -2, sfharm = sfLDPocock, sfharmparam = -2,
                     tol = 0.000001, r = 18, n.I = 0, maxn.IPlan = 0,
                     nFixSurv = 0, endpoint = NULL, delta1 = 1, delta0 = 0, overrun = 0,
                     usTime = NULL, lsTime = NULL,
                     testUpper = TRUE, testLower = TRUE, testHarm = TRUE) {
  # Derive a group sequential design and return in a gsDesign structure
  # set up class variable x for gsDesign being requested
  x <- list(
    k = k, test.type = test.type, alpha = alpha, beta = beta, astar = astar,
    delta = delta, n.fix = n.fix, timing = timing, tol = tol, r = r, n.I = n.I, maxn.IPlan = maxn.IPlan,
    nFixSurv = nFixSurv, nSurv = 0, endpoint = endpoint, delta1 = delta1, delta0 = delta0, overrun = overrun, usTime = usTime, lsTime = lsTime
  )

  class(x) <- "gsDesign"

  # check parameters other than spending functions
  x <- gsDErrorCheck(x)
  size_design <- max(x$n.I) == 0

  # --- Validate and expand testUpper, testLower, testHarm ---
  testBounds <- gsTestBoundsCheck(x$k, x$test.type, testUpper, testLower, testHarm)
  x$testUpper <- testBounds$testUpper
  x$testLower <- testBounds$testLower
  x$testHarm <- testBounds$testHarm
  # if usTime (upper spending time) is specified, check it
  if (!is.null(usTime)){
    checkVector(usTime[1:(x$k-1)],"numeric",c(0,1),c(FALSE,FALSE)) # interim fractions in (0,1)
    if (length(usTime) < x$k - 1 || length(usTime)>x$k) stop("usTime, if specified, must have length k or k-1")
    if (length(usTime)<x$k) usTime <- c(usTime,1)
    if (min(usTime - c(0,usTime[1:(x$k-1)])) <= 0)
    {
      stop("input upper spending time at analyses must be increasing >0 and, at any interim <1)")
    }
  }
  # get upper spending time (usually will be x$timing)
  if (is.null(usTime)){
    usTime <- x$timing
  }

  # set up spending for upper bound
  if (is.character(sfu)) {
    upper <- list(sf = sfu, name = sfu, parname = "Delta", param = sfupar, sTime = usTime)

    class(upper) <- "spendfn"

    if (!is.element(upper$name, c("OF", "Pocock", "WT"))) {
      stop("Character specification of upper spending may only be WT, OF or Pocock")
    }

    if (is.element(upper$name, c("OF", "Pocock"))) {
      upper$param <- NULL
    }
  }
  else if (!is.function(sfu)) {
    stop("Upper spending function mis-specified")
  }
  else {
    upper <- sfu(x$alpha, usTime, sfupar)
    upper$sTime <- usTime
  }

  x$upper <- upper

  # set up spending for lower bound
  if (x$test.type == 1) {
    x$lower <- NULL
  }
  else if (x$test.type == 2) x$lower <- x$upper
  else {
    # if lsTime (lower spending time) is specified, check it; if not, set it to timing
    if (!is.null(lsTime)){
      checkVector(lsTime[1:(x$k-1)],"numeric",c(0,1),c(FALSE,FALSE))
      if (length(lsTime) < x$k - 1 || length(lsTime)>x$k) stop("lsTime, if specified, must have length k or k-1")
      if (length(lsTime)<x$k) lsTime <- c(lsTime,1)
      if (min(lsTime - c(0,lsTime[1:(x$k-1)])) <= 0)
      {
        stop("input lower spending time at analyses must be increasing >0 and, at any interim, <1)")
      }
    }
    # get lower spending time (usually will be x$timing)
    if (is.null(lsTime)) lsTime <- x$timing
    if (!is.function(sfl)) {
      stop("Lower spending function must return object with class spendfn")
    }
    else if (is.element(test.type, c(3, 4, 7, 8))) {
      x$lower <- sfl(x$beta, lsTime, sflpar)
      x$lower$sTime <- lsTime
    }
    else if (is.element(test.type, 5:6)) {
      x$lower <- sfl(x$astar, lsTime, sflpar)
      x$lower$sTime <- lsTime
    }
    # set up harm spending for test.type 7/8
    if (is.element(test.type, 7:8)) {
      if (!is.function(sfharm)) {
        stop("Harm spending function must return object with class spendfn")
      }
      x$harm <- sfharm(x$astar, lsTime, sfharmparam)
      x$harm$sTime <- lsTime
    }
  }

  # call appropriate calculation routine according to test.type
  x <- switch(x$test.type,
    gsDType1(x),
    gsDType2and5(x),
    gsDType3(x),
    gsDType4(x),
    gsDType2and5(x),
    gsDType6(x),
    gsDType7(x),
    gsDType8(x)
  )
  # --- Apply testUpper/testLower/testHarm: recompute bounds at active analyses ---
  x_all_bounds <- x
  x <- gsApplyTestBounds(x_all_bounds, testBounds)

  # When analyses are skipped, solve information using the bounds that will
  # actually be tested. Applying selective efficacy or lower bounds only after
  # the usual sizing calculation can leave power above its requested target.
  selective_upper <- !all(testBounds$testUpper)
  selective_lower <- x$test.type %in% c(3, 4, 7, 8) &&
    !all(testBounds$testLower)
  selective <- selective_upper || selective_lower
  if (size_design && selective) {
    target_power <- 1 - x$beta
    power_diff <- function(scale, return_design = FALSE) {
      candidate <- x_all_bounds
      candidate$n.I <- x_all_bounds$n.I * scale
      candidate$preserve.k <- TRUE
      if (candidate$maxn.IPlan > 0) {
        candidate$maxn.IPlan <- candidate$n.I[candidate$k]
      }
      candidate <- gsApplyTestBounds(candidate, testBounds)
      if (return_design) return(candidate)
      sum(candidate$upper$prob[, 2]) - target_power
    }
    upper_scale <- 1.05
    upper_diff <- power_diff(upper_scale)
    while (upper_diff < 0 && upper_scale < 10) {
      upper_scale <- min(1.25 * upper_scale, 10)
      upper_diff <- power_diff(upper_scale)
    }
    if (upper_diff < 0) {
      stop("Unable to derive sample size with selective bounds")
    }
    scale <- stats::uniroot(power_diff, interval = c(0.2, upper_scale), tol = x$tol)$root
    x <- power_diff(scale, return_design = TRUE)
    x$preserve.k <- NULL
  }

  if (x$nFixSurv > 0) x$nSurv <- ceiling(x$nFixSurv * x$n.I[x$k] / n.fix / 2) * 2

  x
}



# gsProbability roxy [sinew] ----
#' @title Boundary Crossing Probabilities
#' @description  Computes power/Type I error and expected sample size for a group sequential
#' design across a selected set of parameter values for a given set of analyses
#' and boundaries. The print function has been extended using
#' \code{print.gsProbability} to print \code{gsProbability} objects; see
#' examples.
#'
#' Depending on the calling sequence, an object of class \code{gsProbability}
#' or class \code{gsDesign} is returned. If it is of class \code{gsDesign} then
#' the members of the object will be the same as described in
#' \code{\link{gsDesign}}. If \code{d} is input as \code{NULL} (the default),
#' all other arguments (other than \code{r}) must be specified and an object of
#' class \code{gsProbability} is returned. If \code{d} is passed as an object
#' of class \code{gsProbability} or \code{gsDesign} the only other argument
#' required is \code{theta}; the object returned has the same class as the
#' input \code{d}. On output, the values of \code{theta} input to
#' \code{gsProbability} will be the parameter values for which the design is
#' characterized.
#'
#' @param k Number of analyses planned, including interim and final.
#' @param theta Vector of standardized effect sizes for which boundary crossing
#' probabilities are to be computed.
#' @param n.I Sample size or relative sample size at analyses; vector of length
#' k. See \code{\link{gsDesign}} and manual.
#' @param a Lower bound cutoffs (z-values) for futility or harm at each
#' analysis, vector of length k.
#' @param b Upper bound cutoffs (z-values) for futility at each analysis;
#' vector of length k.
#' @param r Integer value (>= 1 and <= 80) controlling the number of numerical
#' integration grid points. Default is 18, as recommended by Jennison and
#' Turnbull (2000). Grid points are spread out in the tails for accurate
#' probability calculations. Larger values provide more grid points and greater
#' accuracy but slow down computation. Jennison and Turnbull (p. 350) note an
#' accuracy of \eqn{10^{-6}} with \code{r = 16}. This parameter is normally
#' not changed by users.
#' @param d If not \code{NULL}, this should be an object of type
#' \code{gsDesign} returned by a call to \code{gsDesign()}.  When this is
#' specified, the values of \code{k}, \code{n.I}, \code{a}, \code{b}, and
#' \code{r} will be obtained from \code{d} and only \code{theta} needs to be
#' specified by the user.
#' @param x An item of class \code{gsProbability}.
#' @param overrun Scalar or vector of length \code{k-1} with patients enrolled
#' that are not included in each interim analysis.
#' @param \dots Not implemented (here for compatibility with generic print
#' input).
#' @return \item{k}{As input.} \item{theta}{As input.} \item{n.I}{As input.}
#' \item{lower}{A list containing two elements: \code{bound} is as input in
#' \code{a} and \code{prob} is a matrix of boundary crossing probabilities.
#' Element \code{i,j} contains the boundary crossing probability at analysis
#' \code{i} for the \code{j}-th element of \code{theta} input. All boundary
#' crossing is assumed to be binding for this computation; that is, the trial
#' must stop if a boundary is crossed.} \item{upper}{A list of the same form as
#' \code{lower} containing the upper bound and upper boundary crossing
#' probabilities.} \item{en}{A vector of the same length as \code{theta}
#' containing expected sample sizes for the trial design corresponding to each
#' value in the vector \code{theta}.} \item{r}{As input.} Note:
#' \code{print.gsProbability()} returns the input \code{x}.
#' @examples
#' library(ggplot2)
#' # making a gsDesign object first may be easiest...
#' x <- gsDesign()
#' 
#' # take a look at it
#' x
#' 
#' # default plot for gsDesign object shows boundaries
#' plot(x)
#' 
#' # \code{plottype=2} shows boundary crossing probabilities
#' plot(x, plottype = 2)
#' 
#' # now add boundary crossing probabilities and
#' # expected sample size for more theta values
#' y <- gsProbability(d = x, theta = x$delta * seq(0, 2, .25))
#' class(y)
#' 
#' # note that "y" below is equivalent to \code{print(y)} and
#' # \code{print.gsProbability(y)}
#' y
#' 
#' # the plot does not change from before since this is a
#' # gsDesign object; note that theta/delta is on x axis
#' plot(y, plottype = 2)
#' 
#' # now let's see what happens with a gsProbability object
#' z <- gsProbability(
#'   k = 3, a = x$lower$bound, b = x$upper$bound,
#'   n.I = x$n.I, theta = x$delta * seq(0, 2, .25)
#' )
#' 
#' # with the above form,  the results is a gsProbability object
#' class(z)
#' z
#' 
#' # default plottype is now 2
#' # this is the same range for theta, but plot now has theta on x axis
#' plot(z)
#' @note The gsDesign technical manual is available at
#'   \url{https://keaven.github.io/gsd-tech-manual/}.
#' @author Keaven Anderson \email{keaven_anderson@@merck.com}
#' @seealso \link{plot.gsDesign}, \code{\link{gsDesign}},
#' \code{vignette("gsDesignPackageOverview")}
#' @references Jennison C and Turnbull BW (2000), \emph{Group Sequential
#' Methods with Applications to Clinical Trials}. Boca Raton: Chapman and Hall.
#' @keywords design
#' @export
#' @aliases print.gsProbability
#' @rdname gsProbability
#' @useDynLib gsDesign probrej
# gsProbability function [sinew] ----
gsProbability <- function(k = 0, theta, n.I, a, b, r = 18, d = NULL, overrun = 0) {
  # compute boundary crossing probabilities and return in a gsProbability structure

  # check input arguments
  checkScalar(k, "integer", c(0, 30))
  checkVector(theta, "numeric")

  if (k == 0) {
    if (!inherits(d, "gsDesign")) {
      stop("d should be an object of class gsDesign")
    }
    return(gsDProb(theta = theta, d = d))
  }

  # check remaining input arguments
  checkVector(x = overrun, isType = "numeric", interval = c(0, Inf), inclusion = c(TRUE, FALSE))
  if (length(overrun) != 1 && length(overrun) != k - 1) stop(paste("overrun length should be 1 or ", as.character(k - 1)))
  checkScalar(r, "integer", c(1, 80))
  checkLengths(n.I, a, b)
  if (k != length(a)) {
    stop("Lengths of n.I, a, and b must all equal k")
  }
  if (anyNA(theta) || anyNA(n.I) || anyNA(a) || anyNA(b)) stop("theta, n.I, a and b must not contain missing values")

  # cast integer scalars
  ntheta <- as.integer(length(theta))
  k <- as.integer(k)
  r <- as.integer(r)

  phi <- as.double(c(1:(k * ntheta)))
  plo <- as.double(c(1:(k * ntheta)))
  xx <- .C(
    "probrej", k, ntheta, as.double(theta), as.double(n.I),
    as.double(a), as.double(b), plo, phi, r, gsQuadratureMethod(), NAOK = TRUE
  )
  plo <- matrix(xx[[7]], k, ntheta)
  phi <- matrix(xx[[8]], k, ntheta)
  powr <- as.vector(rep(1, k) %*% phi)
  futile <- rep(1, k) %*% plo
  if (k == 1) {
    nOver <- n.I[k]
  } else {
    nOver <- c(n.I[1:(k - 1)] + overrun, n.I[k])
  }
  nOver[nOver > n.I[k]] <- n.I[k]
  en <- as.vector(nOver %*% (plo + phi) + n.I[k] * (t(rep(1, ntheta)) - powr - futile))
  x <- list(
    k = xx[[1]], theta = xx[[3]], n.I = xx[[4]], lower = list(bound = xx[[5]], prob = plo),
    upper = list(bound = xx[[6]], prob = phi), en = en, r = r, overrun = overrun
  )

  class(x) <- "gsProbability"

  x
}

# gsDensity roxy [sinew] ----
#' @title Group sequential design interim density function
#' @description  Given an interim analysis \code{i} of a group sequential design and a vector
#' of real values \code{zi}, \code{gsDensity()} computes an interim density
#' function at analysis \code{i} at the values in \code{zi}.  For each value in
#' \code{zi}, this interim density is the derivative of the probability that
#' the group sequential trial does not cross a boundary prior to the
#' \code{i}-th analysis and at the \code{i}-th analysis the interim Z-statistic
#' is less than that value. When integrated over the real line, this density
#' computes the probability of not crossing a bound at a previous analysis. It
#' corresponds to the subdistribution function at analysis \code{i} that
#' excludes the probability of crossing a bound at an earlier analysis.
#'
#' The initial purpose of this routine was as a component needed to compute the
#' predictive power for a trial given an interim result; see
#' \code{\link{gsPP}}.
#'
#' See Jennison and Turnbull (2000) for details on how these computations are
#' performed.
#'
#' @param x An object of type \code{gsDesign} or \code{gsProbability}
#' @param theta a vector with \eqn{\theta}{theta} value(s) at which the interim
#' density function is to be computed.
#' @param i analysis at which interim z-values are given; must be from 1 to
#' \code{x$k}
#' @param zi interim z-value at analysis \code{i} (scalar)
#' @param r Integer value (>= 1 and <= 80) controlling the number of numerical
#' integration grid points. Default is 18, as recommended by Jennison and
#' Turnbull (2000). Grid points are spread out in the tails for accurate
#' probability calculations. Larger values provide more grid points and greater
#' accuracy but slow down computation. Jennison and Turnbull (p. 350) note an
#' accuracy of \eqn{10^{-6}} with \code{r = 16}. This parameter is normally
#' not changed by users.
#' @return \item{zi}{The input vector \code{zi}.} \item{theta}{The input vector
#' \code{theta}.} \item{density}{A matrix with \code{length(zi)} rows and
#' \code{length(theta)} columns.  The subdensity function for \code{z[j]},
#' \code{theta[m]} at analysis \code{i} is returned in \code{density[j,m]}. }
#' @examples
#' library(ggplot2)
#' # set up a group sequential design
#' x <- gsDesign()
#' 
#' # set theta values where density is to be evaluated
#' theta <- x$theta[2] * c(0, .5, 1, 1.5)
#' 
#' # set zi values from -1 to 7 where density is to be evaluated
#' zi <- seq(-3, 7, .05)
#' 
#' # compute subdensity values at analysis 2
#' y <- gsDensity(x, theta = theta, i = 2, zi = zi)
#' 
#' # plot sub-density function for each theta value
#' plot(y$zi, y$density[, 3],
#'   type = "l", xlab = "Z",
#'   ylab = "Interim 2 density", lty = 3, lwd = 2
#' )
#' lines(y$zi, y$density[, 2], lty = 2, lwd = 2)
#' lines(y$zi, y$density[, 1], lwd = 2)
#' lines(y$zi, y$density[, 4], lty = 4, lwd = 2)
#' title("Sub-density functions at interim analysis 2")
#' legend(
#'   x = c(3.85, 7.2), y = c(.27, .385), lty = 1:5, lwd = 2, cex = 1.5,
#'   legend = c(
#'     expression(paste(theta, "=0.0")),
#'     expression(paste(theta, "=0.5", delta)),
#'     expression(paste(theta, "=1.0", delta)),
#'     expression(paste(theta, "=1.5", delta))
#'   )
#' )
#' 
#' # add vertical lines with lower and upper bounds at analysis 2
#' # to demonstrate how likely it is to continue, stop for futility
#' # or stop for efficacy at analysis 2 by treatment effect
#' lines(rep(x$upper$bound[2], 2), c(0, .4), col = 2)
#' lines(rep(x$lower$bound[2], 2), c(0, .4), lty = 2, col = 2)
#' 
#' # Replicate part of figures 8.1 and 8.2 of Jennison and Turnbull text book
#' # O'Brien-Fleming design with four analyses
#' 
#' x <- gsDesign(k = 4, test.type = 2, sfu = "OF", alpha = .1, beta = .2)
#' 
#' z <- seq(-4.2, 4.2, .05)
#' d <- gsDensity(x = x, theta = x$theta, i = 4, zi = z)
#' 
#' plot(z, d$density[, 1], type = "l", lwd = 2, ylab = expression(paste(p[4], "(z,", theta, ")")))
#' lines(z, d$density[, 2], lty = 2, lwd = 2)
#' u <- x$upper$bound[4]
#' text(expression(paste(theta, "=", delta)), x = 2.2, y = .2, cex = 1.5)
#' text(expression(paste(theta, "=0")), x = .55, y = .4, cex = 1.5)
#' @note The gsDesign technical manual is available at
#'   \url{https://keaven.github.io/gsd-tech-manual/}.
#' @author Keaven Anderson \email{keaven_anderson@@merck.com}
#' @seealso \code{\link{gsDesign}}, \code{\link{gsProbability}},
#' \code{\link{gsBoundCP}}
#' @references Jennison C and Turnbull BW (2000), \emph{Group Sequential
#' Methods with Applications to Clinical Trials}. Boca Raton: Chapman and Hall.
#' @keywords design
#' @export
#' @rdname gsDensity
#' @useDynLib gsDesign gsdensity
# gsDensity function [sinew] ----
gsDensity <- function(x, theta = 0, i = 1, zi = 0, r = 18) {
  if (!inherits(x, "gsDesign") && !inherits(x, "gsProbability")) {
    stop("x must have class gsDesign or gsProbability.")
  }
  checkVector(theta, "numeric")
  checkScalar(i, "integer", c(0, x$k), c(FALSE, TRUE))
  checkVector(zi, "numeric")
  checkScalar(r, "integer", c(1, 80))
  if (anyNA(theta) || anyNA(zi)) stop("theta and zi must not contain missing values")
  den <- rep(0, length(theta) * length(zi))
  xx <- .C(
    "gsdensity", den, as.integer(i), length(theta),
    as.double(theta), as.double(x$n.I),
    as.double(if (is.null(x$lower)) rep(-Inf, x$k) else x$lower$bound), as.double(x$upper$bound),
    as.double(zi), length(zi), as.integer(r), gsQuadratureMethod(), NAOK = TRUE
  )
  list(zi = zi, theta = theta, density = matrix(xx[[1]], nrow = length(zi), ncol = length(theta)))
}


###
# Hidden Functions
###

# gsDType1 roxy [sinew] ----
#' @importFrom stats uniroot
# gsDType1 function [sinew] ----
gsDType1 <- function(x, ss = 1) {
  # gsDType1: calculate bound assuming one-sided rule (only upper bound)

  # set lower bound: none for a one-sided design
  a <- rep(-Inf, x$k)

  # get Wang-Tsiatis bound, if desired
  if (is.element(x$upper$name, c("WT", "Pocock", "OF"))) {
    Delta <- switch(x$upper$name, WT = x$upper$param, Pocock = 0.5, 0)

    cparam <- WT(Delta, x$alpha, a, x$timing, x$tol, x$r)
    x$upper$bound <- cparam * x$timing^(Delta - 0.5)

    x$upper$spend <- as.vector(gsprob(0., x$timing, a, x$upper$bound, x$r)$probhi)
    falsepos <- x$upper$spend
  }

  # otherwise, get bound using specified spending
  else {
    # set false positive rates
    falsepos <- x$upper$spend
    falsepos <- falsepos - c(0, falsepos[1:x$k - 1])
    x$upper$spend <- falsepos

    # compute upper bound and store in x
    x$upper$bound <- gsBound1(0, x$timing, a, falsepos, x$tol, x$r)$b
  }

  # set information to get desired power (only if sample size is being computed)
  if (max(x$n.I) == 0) {
    x$n.I <- stats::uniroot(gsbetadiff,
      lower = x$n.fix, upper = 10 * x$n.fix, theta = x$delta, beta = x$beta,
      time = x$timing, a = a, b = x$upper$bound, tol = x$tol, r = x$r
    )$root * x$timing
  }

  # add boundary crossing probabilities for theta to x
  x$theta <- c(0, x$delta)
  y <- gsprob(x$theta, x$n.I, a, x$upper$bound, r = x$r, overrun = x$overrun)
  x$upper$prob <- y$probhi
  x$en <- as.vector(y$en)

  # return error if boundary crossing probabilities do not meet desired tolerance
  if (max(abs(falsepos - y$probhi[, 1])) > x$tol) {
    stop("False positive rates not achieved")
  }

  x
}

# gsDType2and5 roxy [sinew] ----
#' @importFrom stats uniroot
# gsDType2and5 function [sinew] ----
gsDType2and5 <- function(x) {
  # gsDType2and5: calculate bound assuming two-sided rule, binding, all alpha spending

  if (is.element(x$upper$name, c("WT", "Pocock", "OF"))) {
    if (x$test.type == 5) {
      stop("Wang-Tsiatis, Pocock and O'Brien-Fleming bounds not available for asymmetric testing")
    }

    Delta <- switch(x$upper$name, WT = x$upper$param, Pocock = 0.5, 0)

    cparam <- WT(Delta, x$alpha, 1, x$timing, x$tol, x$r)
    x$upper$bound <- cparam * x$timing^(Delta - 0.5)

    x$upper$spend <- as.vector(gsprob(0., x$timing, -x$upper$bound, x$upper$bound, x$r)$probhi)
    x$lower <- x$upper
    x$lower$bound <- -x$lower$bound

    # set information to get desired power
    if (max(x$n.I) == 0) {
      x$n.I <- stats::uniroot(gsbetadiff,
        lower = x$n.fix, upper = 10 * x$n.fix, theta = x$delta, beta = x$beta,
        time = x$timing, a = x$lower$bound, b = x$upper$bound, tol = x$tol, r = x$r
      )$root * x$timing
    }

    falsepos <- x$upper$spend
    trueneg <- x$lower$spend
  }
  else {
    falsepos <- x$upper$spend
    falsepos <- falsepos - c(0, falsepos[1:x$k - 1])
    x$upper$spend <- falsepos
    if (x$test.type == 5) {
      trueneg <- x$lower$spend
      trueneg <- trueneg - c(0, trueneg[1:x$k - 1])
      errno <- 0
    }
    else {
      trueneg <- falsepos
      errno <- 0
    }

    x$lower$spend <- trueneg

    # argument for "symmetric" to gsI should be 1 unless test.type==5 and astar=1-alpha
    sym <- ifelse(x$test.type == 2 || x$astar < 1 - x$alpha, 1, 0)

    # set information to get desired power (only if sample size is being computed)
    if (max(x$n.I) == 0) {
      x2 <- gsI(
        I = x$timing, theta = x$delta, beta = x$beta, trueneg = trueneg,
        falsepos = falsepos, symmetric = sym
      )

      x$n.I <- x2$I
    }
    else {
      x2 <- gsBound(I = x$n.I, trueneg = trueneg, falsepos = falsepos, tol = x$tol, r = x$r)
    }

    x$upper$bound <- x2$b
    x$lower$bound <- x2$a
  }

  x$theta <- c(0, x$delta)
  y <- gsprob(x$theta, x$n.I, x$lower$bound, x$upper$bound, r = x$r, overrun = x$overrun)
  x$upper$prob <- y$probhi
  x$lower$prob <- y$problo
  x$en <- as.vector(y$en)

  # return error if boundary crossing probabilities to not meet desired tolerance
  if (max(abs(falsepos - x$upper$prob[, 1])) > x$tol) {
    stop("False positive rates not achieved")
  }

  if (max(abs(trueneg - x$lower$prob[, 1])) > x$tol) {
    stop("False negative rates not achieved")
  }

  x
}

# gsDType3 function [sinew] ----
gsDType3 <- function(x) {
  # Check added by K. Wills 12/4/2008
  if (is.element(x$upper$name, c("WT", "Pocock", "OF"))) {
    stop("Wang-Tsiatis, Pocock and O'Brien-Fleming bounds not available for asymmetric testing")
  }

  # gsDType3: calculate bound assuming binding stopping rule and beta spending
  # this routine should get a thorough check for error handling!!!
  if (max(x$n.I) == 0) gsDType3ss(x) else gsDType3a(x)
}

# gsDType3ss function [sinew] ----
gsDType3ss <- function(x) {
  # compute starting bounds under H0
  k <- x$k
  falsepos <- x$upper$spend
  falsepos <- falsepos - c(0, falsepos[1:x$k - 1])
  x$upper$spend <- falsepos
  trueneg <- rep((1 - x$alpha) / x$k, x$k)
  x1 <- gsBound(x$timing, trueneg, falsepos, x$tol, x$r)

  # get I(max) and lower bound
  I0 <- x$n.fix
  falseneg <- x$lower$spend
  falseneg <- falseneg - c(0, falseneg[1:x$k - 1])
  x$lower$spend <- falseneg
  Ilow <- x$n.fix / 3
  Ihigh <- 1.2 * x$n.fix
  while (0 > gsbetadiff1(
    Imax = Ihigh, theta = x$delta, tx = x$timing,
    problo = falseneg, b = x1$b, tol = x$tol, r = x$r
  )) {
    if (Ihigh > 5 * x$n.fix) {
      stop("Unable to derive sample size")
    }
    Ilow <- Ihigh
    Ihigh <- Ihigh * 1.2
  }
  x2 <- gsI1(
    theta = x$delta, I = x$timing, beta = falseneg, b = x1$b, Ilow = Ilow,
    Ihigh = Ihigh, x$tol, x$r
  )

  # check alpha
  x3 <- gsprob(0, x2$I, x2$a, x2$b)
  gspowr <- x3$powr
  I <- x2$I
  flag <- abs(gspowr - x$alpha)

  # iterate until Type I error is correct
  jj <- 0
  while (flag > x$tol && jj < 100) {
    # if alpha <> power, go back to set upper bound, lower bound and I(max)
    x4 <- gsBound1(0, I, c(x2$a[1:k - 1], -Inf), falsepos)
    Ilow <- x$n.fix / 3
    Ihigh <- 1.2 * x$n.fix
    while (0 > gsbetadiff1(
      Imax = Ihigh, theta = x$delta, tx = x$timing,
      problo = falseneg, b = x4$b, tol = x$tol, r = x$r
    )) {
      if (Ihigh > 5 * x$n.fix) {
        stop("Unable to derive sample size")
      }
      Ilow <- Ihigh
      Ihigh <- Ihigh * 1.2
    }
    x2 <- gsI1(
      theta = x$delta, I = x$timing, beta = falseneg, b = x4$b,
      Ilow = Ilow, Ihigh = Ihigh, x$tol, x$r
    )
    x3 <- gsprob(0, x2$I, x2$a, x2$b)
    gspowr <- x3$powr
    I <- x2$I
    flag <- max(abs(c(gspowr - x$alpha, falsepos - x3$probhi))) # bug fix here, 20140221, KA
    jj <- jj + 1
  }

  # add bounds and information to x
  x$upper$bound <- x2$b
  x$lower$bound <- x2$a
  x$n.I <- x2$I

  # add boundary crossing probabilities for theta to x
  x$theta <- c(0, x$delta)
  x4 <- gsprob(x$theta, x2$I, x2$a, x2$b, overrun = x$overrun)
  x$upper$prob <- x4$probhi
  x$lower$prob <- x4$problo
  x$en <- as.vector(x4$en)

  # return error if boundary crossing probabilities
  # do not meet desired tolerance
  if (max(abs(falsepos - x3$probhi)) > x$tol) {
    stop("False positive rates not achieved")
  }

  if (max(abs(falseneg - x2$problo)) > x$tol) {
    stop("False negative rates not achieved")
  }

  x
}

# gsDType3a function [sinew] ----
gsDType3a <- function(x) {
  aspend <- x$upper$spend
  bspend <- x$lower$spend

  # try to match spending
  x <- gsDType3b(x)
  if (isTRUE(x$preserve.k)) {
    return(x)
  }
  if (x$test.type == 4) {
    return(x)
  }

  # if alpha spent, finish
  if (sum(x$upper$prob[, 1]) > x$alpha - x$tol) {
    return(x)
  }

  # if beta spent prior to final analysis, reduce x$k
  pwr <- 1 - x$beta
  pwrtot <- 0
  for (i in 1:x$k)
  {
    pwrtot <- pwrtot + x$upper$prob[i, 2]
    if (pwrtot > pwr - x$tol) {
      break
    }
  }
  x$k <- i
  x$n.I <- x$n.I[1:i]
  x$timing <- x$timing[1:i]
  x$upper$spend <- c(aspend[1:i - 1], x$alpha)
  x$lower$spend <- c(bspend[1:i - 1], x$beta)

  gsDType3b(x)
}

# gsDType3b function [sinew] ----
gsDType3b <- function(x) {
  # set I0, desired false positive and false negative rates
  I0 <- x$n.fix
  falseneg <- x$lower$spend
  falseneg <- falseneg - c(0, falseneg[1:x$k - 1])
  x$lower$spend <- falseneg
  falsepos <- x$upper$spend
  falsepos <- falsepos - c(0, falsepos[1:x$k - 1])
  x$upper$spend <- falsepos

  # compute initial upper bound under H0
  trueneg <- rep((1 - x$alpha) / x$k, x$k)
  x1 <- gsBound(x$timing, trueneg, falsepos, x$tol, x$r)

  # x$k==1 is a special case
  if (x$k == 1) {
    x$upper$bound <- x1$b
    x$lower$bound <- x1$b
  }
  else {
    # get initial lower bound
    x2 <- gsBound1(theta = -x$delta, I = x$n.I, a = -x1$b, probhi = falseneg, tol = x$tol, r = x$r)
    x2$b[x2$k] <- -x1$b[x1$k]
    x2 <- gsprob(x$delta, x$n.I, -x2$b, x1$b, r = x$r)

    # set up x3 for loop and set flag so loop runs 1st time
    x3 <- gsprob(0, x2$I, x2$a, x2$b, r = x$r)
    flag <- x$tol + 1

    # iterate until convergence
    while (flag > x$tol) {
      aold <- x2$a
      bold <- x2$b
      alphaold <- x3$powr
      a <- c(x2$a[1:(x2$k - 1)], -Inf)
      x4 <- gsBound1(0, x$n.I, a, falsepos)
      x2 <- gsBound1(theta = -x$delta, I = x$n.I, a = -x4$b, probhi = falseneg, tol = x$tol, r = x$r)
      x2$a[x2$k] <- x2$b[x2$k]
      x2 <- gsprob(x$delta, x$n.I, -x2$b, x4$b, r = x$r)
      x3 <- gsprob(0, x2$I, x2$a, x2$b)
      flag <- max(c(gsBoundChange(x2$a, aold), gsBoundChange(x2$b, bold), abs(alphaold - x3$powr)))
    }

    # add bounds and information to x
    x$upper$bound <- x2$b
    x$lower$bound <- x2$a
  }

  # add boundary crossing probabilities for theta to x
  x$theta <- c(0, x$delta)
  x4 <- gsprob(x$theta, x$n.I, x$lower$bound, x$upper$bound, overrun = x$overrun)
  x$upper$prob <- x4$probhi
  x$lower$prob <- x4$problo
  x$en <- as.vector(x4$en)

  x
}

# gsDType4 function [sinew] ----
gsDType4 <- function(x) {
  # Check added by K. Wills 12/4/2008
  if (is.element(x$upper$name, c("WT", "Pocock", "OF"))) {
    stop("Wang-Tsiatis, Pocock and O'Brien-Fleming bounds not available for asymmetric testing")
  }

  if (length(x$n.I) < x$k) {
    gsDType4ss(x)
  } else {
    gsDType4a(x)
  }
}

# gsDType4a function [sinew] ----
gsDType4a <- function(x) {
  # set I0, desired false positive and false negative rates
  I0 <- x$n.fix
  falseneg <- x$lower$spend
  falseneg <- falseneg - c(0, falseneg[1:x$k - 1])
  x$lower$spend <- falseneg
  falsepos <- x$upper$spend
  falsepos <- falsepos - c(0, falsepos[1:x$k - 1])
  x$upper$spend <- falsepos

  # compute upper bound under H0
  x1 <- gsBound1(theta = 0, I = x$n.I, a = rep(-Inf, x$k), probhi = falsepos, tol = x$tol, r = x$r)

  # get lower bound
  x2 <- gsBound1(theta = -x$delta, I = x$n.I, a = -x1$b, probhi = falseneg, tol = x$tol, r = x$r)
  if (-x2$b[x2$k] > x1$b[x1$k] - x$tol) {
    x2$b[x2$k] <- -x1$b[x1$k]
  }

  # add bounds and information to x
  x$upper$bound <- x1$b
  x$lower$bound <- -x2$b

  # add boundary crossing probabilities for theta to x
  x$theta <- c(0, x$delta)
  x4 <- gsprob(x$theta, x$n.I, -x2$b, x1$b, overrun = x$overrun)
  x$upper$prob <- x4$probhi
  x$lower$prob <- x4$problo
  x$en <- as.vector(x4$en)

  x
}

# gsDType4ss function [sinew] ----
gsDType4ss <- function(x) {
  # compute starting bounds under H0
  falsepos <- x$upper$spend
  falsepos <- falsepos - c(0, falsepos[1:x$k - 1])
  x$upper$spend <- falsepos
  x0 <- gsBound1(0., x$timing, rep(-Inf, x$k), falsepos, x$tol, x$r)

  # get beta spending (falseneg)
  falseneg <- x$lower$spend
  falseneg <- falseneg - c(0, falseneg[1:x$k - 1])
  x$lower$spend <- falseneg

  # find information and boundaries needed
  I0 <- x$n.fix
  Ilow <- .98 * I0
  Ihigh <- 1.2 * I0
  while (0 > gsbetadiff1(
    Imax = Ihigh, theta = x$delta, tx = x$timing,
    problo = falseneg, b = x0$b, tol = x$tol, r = x$r
  )) {
    if (Ihigh > 5 * I0) {
      stop("Unable to derive sample size")
    }
    Ilow <- Ihigh
    Ihigh <- Ihigh * 1.2
  }
  xx <- gsI1(theta = x$delta, I = x$timing, beta = falseneg, b = x0$b, Ilow = Ilow, Ihigh = Ihigh, x$tol, x$r)
  x$lower$bound <- xx$a
  x$upper$bound <- xx$b
  x$n.I <- xx$I

  # compute additional error rates needed and add to x
  x$theta <- c(0, x$delta)
  x$falseposnb <- as.vector(gsprob(0, xx$I, rep(-Inf, x$k), x0$b, r = x$r)$probhi)
  x3 <- gsprob(x$theta, xx$I, xx$a, x0$b, r = x$r, overrun = x$overrun)
  x$upper$prob <- x3$probhi
  x$lower$prob <- x3$problo
  x$en <- as.vector(x3$en)

  # return error if boundary crossing probabilities do not meet desired tolerance
  if (max(abs(falsepos - x$falseposnb)) > x$tol) {
    stop("False positive rates not achieved")
  }

  if (max(abs(falseneg - x$lower$prob[, 2])) > x$tol) {
    stop("False negative rates not achieved")
  }

  x
}

# gsDType6 roxy [sinew] ----
#' @importFrom stats uniroot
# gsDType6 function [sinew] ----
gsDType6 <- function(x) {
  # Check added by K. Wills 12/4/2008
  if (is.element(x$upper$name, c("WT", "Pocock", "OF"))) {
    stop("Wang-Tsiatis, Pocock and O'Brien-Fleming bounds not available for asymmetric testing")
  }

  if (length(x$n.I) == x$k) x$timing <- x$n.I / x$maxn.IPlan

  # compute upper bounds with non-binding assumption
  falsepos <- x$upper$spend
  falsepos <- falsepos - c(0, falsepos[1:x$k - 1])
  x$upper$spend <- falsepos
  x0 <- gsBound1(0., x$timing, rep(-Inf, x$k), falsepos, x$tol, x$r)
  x$upper$bound <- x0$b

  if (x$astar == 1 - x$alpha) {
    # get lower spending (trueneg) and lower bounds using binding
    flag <- 1
    tn <- x$lower$spend
    tn <- tn - c(0, tn[1:x$k - 1])
    trueneg <- tn

    i <- 0

    while (flag > x$tol && i < 10) {
      xx <- gsBound1(0, x$timing, -x$upper$bound, trueneg, x$tol, x$r)
      alpha <- sum(xx$problo)
      trueneg <- (1 - alpha) * tn / x$astar
      xx2 <- gsprob(0, x$timing, c(-xx$b[1:x$k - 1], x$upper$bound[x$k]), x$upper$bound, r = x$r)
      flag <- max(abs(as.vector(xx2$problo) - trueneg))
      i <- i + 1
    }

    x$lower$spend <- trueneg
    x$lower$bound <- xx2$a
  }
  else {
    trueneg <- x$lower$spend
    trueneg <- trueneg - c(0, trueneg[1:x$k - 1])
    x$lower$spend <- trueneg
    xx <- gsBound1(0, x$timing, -x$upper$bound, x$lower$spend, x$tol, x$r)
    x$lower$bound <- -xx$b
  }
  # find information needed
  if (max(x$n.I) == 0) {
    x$n.I <- stats::uniroot(gsbetadiff,
      lower = x$n.fix, upper = 10 * x$n.fix, theta = x$delta, beta = x$beta, time = x$timing,
      a = x$lower$bound, b = x$upper$bound, tol = x$tol, r = x$r
    )$root * x$timing
  }

  # compute error rates needed and add to x
  x$theta <- c(0, x$delta)
  x$falseposnb <- as.vector(gsprob(0, x$n.I, rep(-Inf, x$k), x$upper$bound, r = x$r)$probhi)
  x3 <- gsprob(x$theta, x$n.I, x$lower$bound, x$upper$bound, r = x$r, overrun = x$overrun)
  x$upper$prob <- x3$probhi
  x$lower$prob <- x3$problo
  x$en <- as.vector(x3$en)

  # return error if boundary crossing probabilities do not meet desired tolerance
  if (max(abs(falsepos - x$falseposnb)) > x$tol) {
    stop("False positive rates not achieved")
  }

  if (max(abs(trueneg[1:x$k - 1] - x$lower$prob[1:x$k - 1, 1])) > x$tol) {
    stop("True negative rates not achieved")
  }

  x
}

# gsDType7 function [sinew] ----
gsDType7 <- function(x) {
  # test.type 7: binding futility (test.type 3) + binding harm bound (test.type 5)
  # Step 1: Compute design as test.type 3 (binding beta spending futility bound)
  saved_test_type <- x$test.type
  saved_harm <- x$harm
  saved_preserve_k <- x$preserve.k
  if (length(x$n.I) == x$k) {
    x$preserve.k <- TRUE
  }
  x$test.type <- 3L
  x <- gsDType3(x)
  x$test.type <- saved_test_type
  x$harm <- saved_harm
  x$preserve.k <- saved_preserve_k

  # Step 2: Compute harm bound under H0
  harm_spend <- x$harm$spend
  harm_spend <- harm_spend - c(0, harm_spend[1:x$k - 1])
  x$harm$spend <- harm_spend

  # Find harm bound under H0 given upper bound (binding)
  xx <- gsBound1(theta = 0, I = x$n.I, a = -x$upper$bound, probhi = harm_spend, tol = x$tol, r = x$r)
  x$harm$bound <- -xx$b

  # Cap harm bound only where both lower bounds are active
  cap_idx <- x$harm$bound > x$lower$bound
  if (!is.null(x$testLower) && !is.null(x$testHarm)) {
    cap_idx <- cap_idx & x$testLower & x$testHarm
  }
  if (any(cap_idx)) {
    x$harm$bound[cap_idx] <- x$lower$bound[cap_idx]
  }

  # Compute harm crossing probabilities
  y <- gsprob(x$theta, x$n.I, x$harm$bound, x$upper$bound, r = x$r)
  x$harm$prob <- y$problo

  x
}

# gsDType8 function [sinew] ----
gsDType8 <- function(x) {
  # test.type 8: non-binding futility (test.type 4) + non-binding harm bound (test.type 6)
  # Step 1: Compute design as test.type 4 (non-binding beta spending futility bound)
  saved_test_type <- x$test.type
  saved_harm <- x$harm
  x$test.type <- 4L
  x <- gsDType4(x)
  x$test.type <- saved_test_type
  x$harm <- saved_harm

  # Step 2: Compute harm bound under H0 (non-binding)
  harm_spend <- x$harm$spend
  harm_spend <- harm_spend - c(0, harm_spend[1:x$k - 1])
  x$harm$spend <- harm_spend

  # For non-binding, upper bound was already computed ignoring lower bound
  xx <- gsBound1(theta = 0, I = x$n.I, a = -x$upper$bound, probhi = harm_spend, tol = x$tol, r = x$r)
  x$harm$bound <- -xx$b

  # Cap harm bound only where both lower bounds are active
  cap_idx <- x$harm$bound > x$lower$bound
  if (!is.null(x$testLower) && !is.null(x$testHarm)) {
    cap_idx <- cap_idx & x$testLower & x$testHarm
  }
  if (any(cap_idx)) {
    x$harm$bound[cap_idx] <- x$lower$bound[cap_idx]
  }

  # Compute harm crossing probabilities (non-binding: ignore lower bound in computation)
  y <- gsprob(x$theta, x$n.I, x$harm$bound, x$upper$bound, r = x$r)
  x$harm$prob <- y$problo

  x
}

# gsBoundChange: absolute change between successive bound vectors ----
# An analysis without a bound is represented by -Inf or Inf; an infinite bound
# that stays infinite is no change (Inf - Inf is NaN in floating point).
gsBoundChange <- function(new, old) {
  d <- abs(new - old)
  d[is.nan(d)] <- 0
  d
}

# gsbetadiff function [sinew] ----
gsbetadiff <- function(Imax, theta, beta, time, a, b, tol = 0.000001, r = 18) {
  # compute difference between actual and desired Type II error
  I <- time * Imax
  x <- gsprob(theta, I, a, b, r)

  beta - 1 + sum(x$probhi)
}

# gsI roxy [sinew] ----
#' @importFrom stats qnorm uniroot
# gsI function [sinew] ----
gsI <- function(I, theta, beta, trueneg, falsepos, symmetric, tol = 0.000001, r = 18) {
  # gsI: find gs design with falsepos and trueneg

  k <- length(I)
  tx <- I / I[k]
  x <- gsBound(I, trueneg, falsepos, tol, r)
  alpha <- sum(falsepos)
  I0 <- ((stats::qnorm(alpha) + stats::qnorm(beta)) / theta)^2
  x$I <- stats::uniroot(gsbetadiff,
    lower = I0, upper = 10 * I0, theta = theta, beta = beta, time = tx,
    a = x$a, b = x$b, tol = tol, r = r
  )$root * tx

  if (symmetric == 0) {
    x$a[x$k] <- x$b[x$k]
  }

  y <- gsprob(theta, x$I, x$a, x$b, r = r)
  rates <- list(
    falsepos = x$rates$falsepos, trueneg = x$rates$trueneg,
    falseneg = as.vector(y$problo), truepos = as.vector(y$probhi)
  )

  list(
    k = x$k, theta0 = 0, theta1 = theta, I = x$I, a = x$a, b = x$b, alpha = alpha, beta = beta,
    rates = rates, futilitybnd = "Binding", tol = x$tol, r = x$r, error = x$error
  )
}

# gsbetadiff1 function [sinew] ----
gsbetadiff1 <- function(Imax, theta, tx, problo, b, tol = 0.000001, r = 18) {
  # gsbetadiff1: compute difference between desired and actual upper boundary
  #              crossing probability
  I <- tx * Imax
  x <- gsBound1(theta = -theta, I = I, a = -b, probhi = problo, tol = tol, r = r)
  x <- gsprob(theta, I, -x$b, b, r = r)

  sum(problo) - 1 + x$powr
}

# gsI1 roxy [sinew] ----
#' @importFrom stats uniroot
# gsI1 function [sinew] ----
gsI1 <- function(theta, I, beta, b, Ilow, Ihigh, tol = 0.000001, r = 18) {
  # gsI1: get lower bound and maximum information (Imax)
  k <- length(I)
  tx <- I / I[k]
  xr <- stats::uniroot(gsbetadiff1,
    lower = Ilow, upper = Ihigh, theta = theta, tx = tx,
    problo = beta, b = b, tol = tol, r = r
  )
  x <- gsBound1(-theta, xr$root * tx, -b, probhi = beta, tol = tol, r = r)
  error <- x$error
  x$b[k] <- -b[k]
  x <- gsprob(theta, xr$root * tx, -x$b, b, r = r)
  x$error <- error

  x
}

# gsprob function [sinew] ----
gsprob <- function(theta, I, a, b, r = 18, overrun = 0) {
  # gsprob: use call to C routine to compute upper and lower boundary crossing probabilities
  # given theta,  interim sample sizes (information: I),  lower bound (a) and upper bound (b)
  nanal <- as.integer(length(I))
  ntheta <- as.integer(length(theta))
  phi <- as.double(c(1:(nanal * ntheta)))
  plo <- as.double(c(1:(nanal * ntheta)))
  xx <- .C(
    "probrej", nanal, ntheta, as.double(theta), as.double(I),
    as.double(a), as.double(b), plo, phi, as.integer(r), gsQuadratureMethod(), NAOK = TRUE
  )

  plo <- matrix(xx[[7]], nanal, ntheta)
  phi <- matrix(xx[[8]], nanal, ntheta)
  powr <- rep(1, nanal) %*% phi
  futile <- rep(1, nanal) %*% plo
  if (nanal == 1) {
    IOver <- I
  } else {
    IOver <- c(I[1:(nanal - 1)] + overrun, I[nanal])
  }
  IOver[IOver > I[nanal]] <- I[nanal]
  en <- as.vector(IOver %*% (plo + phi) + I[nanal] * (t(rep(1, ntheta)) - powr - futile))
  list(
    k = xx[[1]], theta = xx[[3]], I = xx[[4]], a = xx[[5]], b = xx[[6]], problo = plo,
    probhi = phi, powr = powr, en = en, r = r
  )
}

# gsHarmProbability: mutually exclusive efficacy, futility, and harm probabilities ----
gsHarmProbability <- function(theta, d) {
  k <- d$k
  test_lower <- if (is.null(d$testLower)) rep(TRUE, k) else d$testLower
  test_harm <- if (is.null(d$testHarm)) rep(TRUE, k) else d$testHarm

  # A trial stops at the less extreme active lower boundary. When both lower
  # boundaries are active, harm is the subset at or below the harm boundary.
  stop_bound <- rep(-Inf, k)
  stop_bound[test_harm] <- d$harm$bound[test_harm]
  stop_bound[test_lower] <- pmax(
    stop_bound[test_lower],
    d$lower$bound[test_lower]
  )

  total <- gsprob(
    theta = theta, I = d$n.I, a = stop_bound, b = d$upper$bound,
    r = d$r, overrun = d$overrun
  )
  harm_prob <- matrix(0, nrow = k, ncol = length(theta))
  for (j in which(test_harm)) {
    harm_bound <- if (j == 1) {
      d$harm$bound[j]
    } else {
      c(stop_bound[seq_len(j - 1)], d$harm$bound[j])
    }
    harm_at_j <- gsprob(
      theta = theta, I = d$n.I[seq_len(j)], a = harm_bound,
      b = d$upper$bound[seq_len(j)], r = d$r
    )
    harm_prob[j, ] <- harm_at_j$problo[j, ]
  }

  futility_prob <- total$problo - harm_prob
  futility_prob[abs(futility_prob) < d$tol] <- 0

  list(
    upper = total$probhi,
    lower = futility_prob,
    harm = harm_prob,
    en = total$en,
    stop_bound = stop_bound
  )
}

# gsHarmBoundUpdate: derive harm spending under H0 ignoring futility stops ----
gsHarmBoundUpdate <- function(x) {
  target <- cumsum(x$harm$spend)
  previous_stop <- numeric(0)
  cumulative_harm <- 0

  for (j in seq_len(x$k)) {
    if (x$testHarm[j]) {
      desired <- max(target[j] - cumulative_harm, 0)
      upper_limit <- x$upper$bound[j]
      if (x$testLower[j]) {
        upper_limit <- min(upper_limit, x$lower$bound[j])
      }
      crossing <- function(bound) {
        lower <- c(previous_stop, bound)
        probability <- gsprob(
          theta = 0, I = x$n.I[seq_len(j)], a = lower,
          b = x$upper$bound[seq_len(j)], r = x$r
        )
        probability$problo[j, 1]
      }
      low_probability <- crossing(-Inf)
      high_probability <- crossing(upper_limit)
      if (desired <= low_probability + x$tol) {
        bound <- -Inf
      } else if (desired >= high_probability - x$tol) {
        bound <- upper_limit
      } else {
        bound <- stats::uniroot(
          function(z) crossing(z) - desired,
          interval = c(-20, min(upper_limit, 20)), tol = x$tol
        )$root
      }
      x$harm$bound[j] <- bound
      cumulative_harm <- cumulative_harm + crossing(bound)
    } else {
      x$harm$bound[j] <- -Inf
    }

    stop_at_j <- -Inf
    if (x$testHarm[j]) stop_at_j <- x$harm$bound[j]
    # Harm spending describes monitoring without futility stopping. Keep only
    # prior harm stops here; gsHarmProbability separately reports actual stops.
    previous_stop <- c(previous_stop, stop_at_j)
  }

  x
}

# gsFutilityBoundUpdate: include prior harm stopping in beta spending ----
gsFutilityBoundUpdate <- function(x) {
  target <- cumsum(x$lower$spend)
  previous_stop <- numeric(0)
  cumulative_lower <- 0

  for (j in seq_len(x$k)) {
    lower_limit <- if (x$testHarm[j]) x$harm$bound[j] else -Inf
    crossing <- function(bound) {
      lower <- c(previous_stop, bound)
      probability <- gsprob(
        theta = x$delta, I = x$n.I[seq_len(j)], a = lower,
        b = x$upper$bound[seq_len(j)], r = x$r
      )
      probability$problo[j, 1]
    }

    if (x$testLower[j] && j == x$k) {
      bound <- x$upper$bound[j]
      x$lower$bound[j] <- bound
    } else if (x$testLower[j]) {
      desired <- max(target[j] - cumulative_lower, 0)
      upper_limit <- x$upper$bound[j]
      low_probability <- crossing(lower_limit)
      high_probability <- crossing(upper_limit)
      if (desired <= low_probability + x$tol) {
        bound <- lower_limit
      } else if (desired >= high_probability - x$tol) {
        bound <- upper_limit
      } else {
        bound <- stats::uniroot(
          function(z) crossing(z) - desired,
          interval = c(max(lower_limit, -20), min(upper_limit, 20)), tol = x$tol
        )$root
      }
      x$lower$bound[j] <- bound
    } else {
      x$lower$bound[j] <- -Inf
      bound <- lower_limit
    }

    current_probability <- crossing(bound)
    cumulative_lower <- cumulative_lower + current_probability
    previous_stop <- c(previous_stop, bound)
  }

  x
}

# gsJointHarmBounds: jointly derive selective futility, harm, and efficacy bounds ----
gsJointHarmBounds <- function(x) {
  if (!(x$test.type %in% c(7, 8))) return(x)

  x$lower$bound <- pmin(x$lower$bound, x$upper$bound)
  for (iteration in seq_len(100)) {
    old_bound <- c(x$upper$bound, x$lower$bound, x$harm$bound)
    x <- gsHarmBoundUpdate(x)
    x <- gsFutilityBoundUpdate(x)

    if (x$test.type == 7) {
      probability <- gsHarmProbability(theta = x$theta, d = x)
      upper <- gsBound1(
        theta = 0, I = x$n.I, a = probability$stop_bound,
        probhi = x$upper$spend, tol = x$tol, r = x$r
      )
      x$upper$bound <- upper$b
      x$upper$bound[!x$testUpper] <- Inf
    }

    change <- max(gsBoundChange(c(x$upper$bound, x$lower$bound, x$harm$bound), old_bound))
    if (change <= x$tol) break
  }

  x
}

# gsDProb function [sinew] ----
gsDProb <- function(theta, d) {
  if (d$test.type %in% c(7, 8)) {
    probability <- gsHarmProbability(theta = theta, d = d)
    d$en <- probability$en
    d$theta <- theta
    d$upper$prob <- probability$upper
    d$lower$prob <- probability$lower
    d$harm$prob <- probability$harm
    return(d)
  }

  k <- d$k
  n.I <- d$n.I

  a <- if (d$test.type != 1) d$lower$bound else rep(-Inf, k)
  b <- d$upper$bound
  r <- d$r
  ntheta <- as.integer(length(theta))
  theta <- as.double(theta)

  phi <- as.double(c(1:(k * ntheta)))
  plo <- as.double(c(1:(k * ntheta)))
  xx <- .C(
    "probrej", k, ntheta, as.double(theta), as.double(n.I),
    as.double(a), as.double(b), plo, phi, r, gsQuadratureMethod(), NAOK = TRUE
  )
  plo <- matrix(xx[[7]], k, ntheta)
  phi <- matrix(xx[[8]], k, ntheta)
  powr <- as.vector(rep(1, k) %*% phi)
  futile <- rep(1, k) %*% plo
  if (k == 1) {
    IOver <- n.I
  } else {
    IOver <- c(n.I[1:(k - 1)] + d$overrun, n.I[k])
  }
  IOver[IOver > n.I[k]] <- n.I[k]
  en <- as.vector(IOver %*% (plo + phi) + n.I[k] * (t(rep(1, ntheta)) - powr - futile))

  d$en <- en
  d$theta <- theta
  d$upper$prob <- phi

  if (d$test.type != 1) {
    d$lower$prob <- plo
  }

  # Compute harm crossing probabilities for test.type 7/8
  if (d$test.type %in% c(7, 8)) {
    harm_plo <- as.double(c(1:(k * ntheta)))
    harm_phi <- as.double(c(1:(k * ntheta)))
    xx2 <- .C(
      "probrej", k, ntheta, as.double(theta), as.double(n.I),
      as.double(d$harm$bound), as.double(b), harm_plo, harm_phi, r, gsQuadratureMethod(), NAOK = TRUE
    )
    d$harm$prob <- matrix(xx2[[7]], k, ntheta)
  }

  d
}

# gsTestBoundsCheck: validate and expand testUpper/testLower/testHarm ----
gsTestBoundsCheck <- function(k, test.type, testUpper, testLower, testHarm) {
  # --- testUpper ---
  # test.type 1 and 2: override to all TRUE
  if (test.type %in% 1:2) {
    testUpper <- rep(TRUE, k)
  } else {
    if (length(testUpper) == 1) testUpper <- rep(testUpper, k)
    if (!is.logical(testUpper) || length(testUpper) != k) {
      stop("testUpper must be a logical scalar or vector of length k")
    }
    if (!testUpper[k]) stop("testUpper must be TRUE at the final analysis")
  }


  # --- testLower ---
  # test.type 1: no lower bound, ignore
  if (test.type == 1) {
    testLower <- rep(FALSE, k)
  } else if (test.type == 2) {
    # test.type 2: override to all TRUE (symmetric)
    testLower <- rep(TRUE, k)
  } else {
    if (length(testLower) == 1) testLower <- rep(testLower, k)
    if (!is.logical(testLower) || length(testLower) != k) {
      stop("testLower must be a logical scalar or vector of length k")
    }
    if (test.type %in% 3:8 && !any(testLower)) {
      stop("For test.type > 2, testLower must be TRUE for at least one analysis")
    }
  }

  # --- testHarm ---
  if (test.type %in% 7:8) {
    if (length(testHarm) == 1) testHarm <- rep(testHarm, k)
    if (!is.logical(testHarm) || length(testHarm) != k) {
      stop("testHarm must be a logical scalar or vector of length k")
    }
    if (!any(testHarm)) {
      stop("For test.type 7 or 8, testHarm must be TRUE for at least one analysis")
    }
  } else {
    testHarm <- rep(FALSE, k)
  }

  # At each analysis, at least one bound must be active
  for (i in seq_len(k)) {
    if (!testUpper[i] && !testLower[i] && !testHarm[i]) {
      stop(paste("At analysis", i, "at least one of testUpper, testLower, or testHarm must be TRUE"))
    }
  }

  list(testUpper = testUpper, testLower = testLower, testHarm = testHarm)
}

# gsModifySpend: flatten cumulative spending at inactive analyses ----
# At skipped analyses, cumulative spend stays at the previous value (0 incremental).
# At active analyses, cumulative spend remains at the spending function target.
# This ensures the C code produces -Inf/+Inf bounds at inactive analyses and
# the correct bounds at active analyses, preserving cumulative alpha/beta.
gsModifySpend <- function(cumspend, active) {
  for (i in seq_along(cumspend)) {
    if (!active[i]) {
      cumspend[i] <- if (i == 1) 0 else cumspend[i - 1]
    }
  }
  cumspend
}

# gsApplyTestBounds: recompute bounds with modified spending at inactive analyses ----
# Strategy: after the initial design computation (which determines sample size),
# reconstruct modified cumulative spending (flattened at inactive analyses) and
# re-call the gsDType bound computation with fixed n.I.
# At skipped analyses, incremental spend = 0 → C code returns infinite bounds.
# At active analyses, the incremental spend absorbs the skipped budget, so
# bounds adjust and cumulative alpha/beta at performed analyses is preserved.
gsApplyTestBounds <- function(x, testBounds) {
  x$testUpper <- testBounds$testUpper
  x$testLower <- testBounds$testLower
  x$testHarm  <- testBounds$testHarm

  # Check if any bounds are inactive
  all_active <- all(testBounds$testUpper) &&
    (x$test.type <= 2 || all(testBounds$testLower)) &&
    (!(x$test.type %in% c(7, 8)) || all(testBounds$testHarm))

  if (!all_active) {
    k <- x$k

    # Reconstruct modified cumulative spending from incremental
    # (gsDType stores INCREMENTAL in x$upper$spend / x$lower$spend)
    orig_cum_upper <- cumsum(x$upper$spend)
    mod_cum_upper <- gsModifySpend(orig_cum_upper, testBounds$testUpper)
    x$upper$spend <- mod_cum_upper  # gsDType expects cumulative on input

    if (x$test.type > 2) {
      orig_cum_lower <- cumsum(x$lower$spend)
      mod_cum_lower <- gsModifySpend(orig_cum_lower, testBounds$testLower)
      x$lower$spend <- mod_cum_lower
    }

    if (x$test.type %in% c(7, 8)) {
      orig_cum_harm <- cumsum(x$harm$spend)
      mod_cum_harm <- gsModifySpend(orig_cum_harm, testBounds$testHarm)
      x$harm$spend <- mod_cum_harm
    }

    # For test.type 6, ensure maxn.IPlan is set for the fixed-n.I code path
    if (x$test.type == 6 && x$maxn.IPlan == 0) {
      x$maxn.IPlan <- x$n.I[k]
    }

    # Re-call gsDType with fixed n.I (length(x$n.I) == k triggers the
    # bound recomputation path in each gsDType variant)
    x <- switch(x$test.type,
      gsDType1(x),
      gsDType2and5(x),
      gsDType3(x),
      gsDType4(x),
      gsDType2and5(x),
      gsDType6(x),
      gsDType7(x),
      gsDType8(x)
    )

    # Re-store test bounds flags (gsDType doesn't know about them)
    x$testUpper <- testBounds$testUpper
    x$testLower <- testBounds$testLower
    x$testHarm  <- testBounds$testHarm

    # Safety net: ensure inactive bounds are infinite.
    # Most gsDType functions already produce this via 0 incremental spend,
    # but some (e.g. gsDType6) hardcode the final lower = upper.
    for (i in seq_len(k)) {
      if (!testBounds$testUpper[i]) x$upper$bound[i] <- Inf
      if (x$test.type > 2 && !testBounds$testLower[i]) x$lower$bound[i] <- -Inf
      if (x$test.type %in% c(7, 8) && !testBounds$testHarm[i]) x$harm$bound[i] <- -Inf
    }
  }

  x <- gsJointHarmBounds(x)

  # Recompute crossing probabilities with the final bounds
  if (x$test.type %in% c(7, 8)) {
    probability <- gsHarmProbability(theta = x$theta, d = x)
    x$upper$prob <- probability$upper
    x$lower$prob <- probability$lower
    x$harm$prob <- probability$harm
    x$en <- probability$en
  } else if (x$test.type == 1) {
    a <- rep(-Inf, x$k)
    y <- gsprob(x$theta, x$n.I, a, x$upper$bound, r = x$r, overrun = x$overrun)
    x$upper$prob <- y$probhi
    x$en <- as.vector(y$en)
  } else {
    y <- gsprob(x$theta, x$n.I, x$lower$bound, x$upper$bound, r = x$r, overrun = x$overrun)
    x$upper$prob <- y$probhi
    x$lower$prob <- y$problo
    x$en <- as.vector(y$en)
  }

  x
}

# The input astar = 0 selects the pre-4.0.0 default for test types 5 to 8.
# It is deprecated with a warning and is planned to become an error.
resolveAstarZero <- function(astar, test.type, alpha) {
  if (!is.numeric(astar) || length(astar) != 1 || is.na(astar) ||
      astar != 0 || !(test.type %in% 5:8)) {
    return(astar)
  }
  value <- if (test.type %in% 7:8) 0.1 else 1 - alpha
  warning(warningCondition(
    paste0(
      "`astar = 0` is deprecated and will be an error in a future release; ",
      "using astar = ", format(value), ". Specify astar explicitly ",
      "(astar = 1 - alpha gives the earlier test.type 5/6 default)."
    ),
    class = "gsDesign_astar_zero_deprecated"
  ))
  value
}

# gsDErrorCheck roxy [sinew] ----
#' @importFrom stats qnorm
# gsDErrorCheck function [sinew] ----
gsDErrorCheck <- function(x) {
  # check input arguments for type, range, and length

  # check input value of k, test.type, alpha, beta, astar
  checkScalar(x$k, "integer", c(1, Inf))
  checkScalar(x$test.type, "integer", c(1, 8))
  checkScalar(x$alpha, "numeric", 0:1, c(FALSE, FALSE))
  if (x$test.type == 2 && x$alpha > 0.5) {
    checkScalar(x$alpha, "numeric", c(0, 0.5), c(FALSE, TRUE))
  }
  checkScalar(x$beta, "numeric", c(0, 1 - x$alpha), c(FALSE, FALSE))
  if (x$test.type > 4) {
    checkScalar(x$astar, "numeric", c(0, 1 - x$alpha))
    x$astar <- resolveAstarZero(x$astar, x$test.type, x$alpha)
    checkScalar(x$astar, "numeric", c(0, 1 - x$alpha))
  }

  # check delta, n.fix
  checkScalar(x$delta, "numeric", c(0, Inf))
  if (x$delta == 0) {
    checkScalar(x$n.fix, "numeric", c(0, Inf), c(FALSE, TRUE))
    x$delta <- abs(stats::qnorm(x$alpha) + stats::qnorm(x$beta)) / sqrt(x$n.fix)
  }
  else {
    x$n.fix <- ((stats::qnorm(x$alpha) + stats::qnorm(x$beta)) / x$delta)^2
  }

  # check n.I, maxn.IPlan
  checkVector(x$n.I, "numeric")
  checkScalar(x$maxn.IPlan, "numeric", c(0, Inf))
  if (max(abs(x$n.I)) > 0) {
    checkRange(length(x$n.I), c(2, Inf))
    if (!(all(sort(x$n.I) == x$n.I) && all(x$n.I > 0))) {
      stop("n.I must be an increasing, positive sequence")
    }

    if (x$maxn.IPlan <= 0) {
      x$maxn.IPlan <- max(x$n.I)
    }
    else if (x$test.type < 3 && is.character(x$sfu)) {
      stop("maxn.IPlan can only be > 0 if spending functions are used for boundaries")
    }

    x$timing <- x$n.I / x$maxn.IPlan

    # Following check removed when spending time added (lsTime, usTime); KA 9/30/17
    # Appropriate checking is done in gsDesign after return from this function
    #if (x$n.I[x$k-1] >= x$maxn.IPlan)
    #{
    #    stop("Only 1 n >= Planned Final n")        
    #}
  }
  else if (x$maxn.IPlan > 0) {
    if (length(x$n.I) == 1) {
      stop("If maxn.IPlan is specified, n.I must be specified")
    }
  }

  # check input for timing of interim analyses
  # if timing not specified, make it equal spacing
  # this only needs to be done if x$n.I==0; KA added 2013/11/02
  if (max(x$n.I) == 0) {
    if (length(x$timing) < 1 || (length(x$timing) == 1 && (x$k > 2 || (x$k == 2 && (x$timing[1] <= 0 || x$timing[1] >= 1))))) {
      x$timing <- seq(x$k) / x$k
    }
    # if timing specified, make sure it is done correctly
    else if (length(x$timing) == x$k - 1 || length(x$timing) == x$k) {
      # put back requirement that final analysis timing must be 1, if specified; KA 2013/11/02
      if (length(x$timing) == x$k - 1) {
        x$timing <- c(x$timing, 1)
      }
      else if (x$timing[x$k] != 1) {
        stop("if analysis timing for final analysis is input, it must be 1")
      }

      if (min(x$timing - c(0, x$timing[1:(x$k - 1)])) <= 0) {
        stop("input timing of interim analyses must be increasing strictly between 0 and 1")
      }
    }
    else {
      stop("value input for timing must be length 1, k-1 or k")
    }
  }
  # check input values for tol, r
  checkScalar(x$tol, "numeric", c(0, 0.1), c(FALSE, TRUE))
  checkScalar(x$r, "integer", c(1, 80))

  # now that the checks have completed, coerce integer types
  # this is necessary because certain plot types will NOT work
  # otherwise.
  x$k <- as.integer(x$k)
  x$test.type <- as.integer(x$test.type)
  x$r <- as.integer(x$r)

  # check overrun vector
  checkVector(x$overrun, interval = c(0, Inf), inclusion = c(TRUE, FALSE))
  if (length(x$overrun) != 1 && length(x$overrun) != x$k - 1) stop(paste("overrun length should be 1 or ", as.character(x$k - 1)))

  x
}
