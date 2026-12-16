/**
 * @file
 * @brief Root of a continuous function of one variable in a bracketing
 *   interval.
 *
 * gs_zeroin() is the ZEROIN procedure of Forsythe, Malcolm and Moler (1977),
 * a version of the Dekker-Brent algorithm (Brent, 1973), in the form used by
 * `stats::uniroot()` through R 4.6. It combines bisection with linear and
 * inverse quadratic interpolation.
 *
 * The arithmetic of the iteration is kept as in R on purpose, so that both
 * visit the same points. What differs is what is returned: the function
 * value at the root, so that callers need not evaluate it again, and the
 * other end of the final bracket.
 *
 * This file is derived from R (https://www.R-project.org): the iteration
 * from src/library/stats/src/zeroin.c, and the evaluation of an R function
 * from fcn2() and zeroin2() in src/library/stats/src/optimize.c. zeroin.c is
 * the C translation by Oleg Kiselyov in netlib c/brent.shar, with the
 * iteration limit, additional output and convergence details added by Peter
 * Dalgaard. The notices of these files are:
 *
 *   Copyright (C) 1999-2016  The R Core Team (zeroin.c)
 *   Copyright (C) 1998--2025  The R Core Team (optimize.c)
 *   Copyright (C) 1995, 1996  Robert Gentleman and Ross Ihaka (optimize.c)
 *   Copyright (C) 2003-2004  The R Foundation (optimize.c)
 *
 *   This program is free software; you can redistribute it and/or modify
 *   it under the terms of the GNU General Public License as published by
 *   the Free Software Foundation; either version 2 of the License, or
 *   (at your option) any later version.
 *
 *   This program is distributed in the hope that it will be useful,
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *   GNU General Public License for more details.
 *
 *   You should have received a copy of the GNU General Public License
 *   along with this program; if not, a copy is available at
 *   https://www.R-project.org/Licenses/
 *
 * References:
 * Brent RP (1973). Algorithms for Minimization Without Derivatives.
 *   Prentice-Hall.
 * Forsythe GE, Malcolm MA, Moler CB (1977). Computer Methods for
 *   Mathematical Computations. Prentice-Hall.
 */

#include <float.h>
#include <math.h>

#include "R.h"
#include "Rinternals.h"
#include "gsDesign.h"

/**
 * @brief Find a root of `f` between `a` and `b`.
 *
 * `f(a)` and `f(b)` must have opposite signs or be zero; this is not checked
 * here. At each step, `b` is the best approximation, `a` the previous one,
 * and `c` a point where `f` has the sign opposite to `f(b)`, so that `b` and
 * `c` bracket a root.
 *
 * The search stops when `f(b)` is zero or when half the width of the bracket
 * is at most `2 * DBL_EPSILON * fabs(b) + tol / 2`. The root then lies
 * within `4 * DBL_EPSILON * fabs(b) + tol` of the value returned.
 *
 * @param[in] a,b End points of the interval.
 * @param[in] fa,fb Values of `f` at `a` and `b`.
 * @param[in] f Function whose root is sought.
 * @param[in] info Passed on to `f`.
 * @param[in] tol Absolute tolerance for the root, positive.
 * @param[in] maxit Maximum number of iterations, positive.
 * @param[out] res Root, the other end of the final bracket, values of `f`
 *   at both, and the number of iterations: the number of calls of `f`, or -1
 *   if there was no convergence in `maxit` iterations.
 */
void gs_zeroin(double a, double b, double fa, double fb, gs_root_fn f,
               void *info, double tol, int maxit, gs_root *res) {
  double c = a, fc = fa;
  int left = maxit + 1;

  /* A root at an end point */
  if (fa == 0.0 || fb == 0.0) {
    res->root = (fa == 0.0) ? a : b;
    res->f_root = (fa == 0.0) ? fa : fb;
    res->other = res->root;
    res->f_other = res->f_root;
    res->iter = 0;
    return;
  }

  while (left--) {
    /* Distance from the last but one to the last approximation */
    double prev_step = b - a;
    double tol_act; /* Actual tolerance */
    double p, q;    /* Interpolation step, as p / q */
    double new_step;

    if (fabs(fc) < fabs(fb)) {
      /* Swap for b to be the best approximation */
      a = b;
      b = c;
      c = a;
      fa = fb;
      fb = fc;
      fc = fa;
    }
    tol_act = 2 * DBL_EPSILON * fabs(b) + tol / 2;
    new_step = (c - b) / 2;

    if (fabs(new_step) <= tol_act || fb == 0.0) {
      res->root = b;
      res->f_root = fb;
      res->other = c;
      res->f_other = fc;
      res->iter = maxit - left;
      return;
    }

    /* Try interpolation if the previous step was large enough and in the
       right direction */
    if (fabs(prev_step) >= tol_act && fabs(fa) > fabs(fb)) {
      double t1, cb, t2;
      cb = c - b;
      if (a == c) {
        /* Only two distinct points: linear interpolation */
        t1 = fb / fa;
        p = cb * t1;
        q = 1.0 - t1;
      } else {
        /* Inverse quadratic interpolation */
        q = fa / fc;
        t1 = fb / fc;
        t2 = fb / fa;
        p = t2 * (cb * q * (q - t1) - (b - a) * (t1 - 1.0));
        q = (q - 1.0) * (t1 - 1.0) * (t2 - 1.0);
      }
      /* p was computed with the opposite sign: make p positive and move
         the sign to q */
      if (p > 0.0) {
        q = -q;
      } else {
        p = -p;
      }

      /* Accept b + p / q if it falls within the bracket, not too close to
         c, and the step is less than half the previous one. Otherwise
         bisection reduces the bracket more. The previous step is never
         longer than the bracket, so for a step towards c the second
         condition implies the first, which thus only decides the direction
         of the step. */
      if (p < (0.75 * cb * q - fabs(tol_act * q) / 2) &&
          p < fabs(prev_step * q / 2)) {
        new_step = p / q;
      }
    }

    /* A step is never smaller than the tolerance */
    if (fabs(new_step) < tol_act) {
      if (new_step > 0.0) {
        new_step = tol_act;
      } else {
        new_step = -tol_act;
      }
    }
    a = b;
    fa = fb;
    b += new_step;
    fb = (*f)(b, info);
    if ((fb > 0 && fc > 0) || (fb < 0 && fc < 0)) {
      /* Keep the sign of f(c) opposite to that of f(b) */
      c = a;
      fc = fa;
    }
  }

  /* No convergence */
  res->root = b;
  res->f_root = fb;
  res->other = c;
  res->f_other = fc;
  res->iter = -1;
}

/* An R function and the call used to evaluate it */
typedef struct {
  SEXP call;
  SEXP env;
} gs_r_fn;

/**
 * @brief Evaluate an R function at `x`.
 *
 * As in `stats::uniroot()`, the function must return a single double or
 * integer. Values that are not finite are replaced with a warning: `-Inf`
 * by the most negative number, and `Inf` or a missing value by the largest
 * number, so that an infinite value keeps its sign.
 */
static double gs_r_fn_eval(double x, void *info) {
  gs_r_fn *fn = (gs_r_fn *)info;
  SEXP sx, s;

  PROTECT(sx = ScalarReal(x));
  SETCADR(fn->call, sx);
  s = eval(fn->call, fn->env);
  UNPROTECT(1);

  switch (TYPEOF(s)) {
  case INTSXP:
    if (XLENGTH(s) != 1) {
      break;
    }
    if (INTEGER(s)[0] == NA_INTEGER) {
      warning("NA replaced by maximum positive value");
      return DBL_MAX;
    }
    return (double)INTEGER(s)[0];
  case REALSXP:
    if (XLENGTH(s) != 1) {
      break;
    }
    if (!R_FINITE(REAL(s)[0])) {
      if (REAL(s)[0] == R_NegInf) {
        warning("-Inf replaced by maximally negative value");
        return -DBL_MAX;
      }
      warning("%s replaced by maximum positive value",
              ISNAN(REAL(s)[0]) ? "NA/NaN" : "Inf");
      return DBL_MAX;
    }
    return REAL(s)[0];
  default:
    break;
  }
  error("invalid function value in 'zeroin'");
  return 0.0; /* not reached */
}

/**
 * @brief Entry point for `.Call("gsuniroot")`.
 *
 * @param[in] f R function of one argument.
 * @param[in] env Environment in which the call of `f` is evaluated.
 * @param[in] lower,upper End points of the interval.
 * @param[in] f_lower,f_upper Finite values of `f` at the end points.
 * @param[in] tol Absolute tolerance for the root.
 * @param[in] maxiter Maximum number of iterations.
 * @return Numeric vector: root, value of `f` at the root, number of
 *   iterations (-1 if there was no convergence), other end of the final
 *   bracket, and value of `f` there.
 */
SEXP gsuniroot(SEXP f, SEXP env, SEXP lower, SEXP upper, SEXP f_lower,
               SEXP f_upper, SEXP tol, SEXP maxiter) {
  gs_r_fn fn;
  gs_root res;
  SEXP out;
  double a = asReal(lower), b = asReal(upper);
  double fa = asReal(f_lower), fb = asReal(f_upper);
  double xtol = asReal(tol);
  int maxit = asInteger(maxiter);

  if (!isFunction(f)) {
    error("attempt to find a root of a non-function");
  }
  if (!isEnvironment(env)) {
    error("'env' must be an environment");
  }
  if (!R_FINITE(a) || !R_FINITE(b) || a >= b) {
    error("the end points must be finite, with lower < upper");
  }
  if (ISNAN(fa) || ISNAN(fb)) {
    error("the function values at the end points must not be missing");
  }
  if (!R_FINITE(xtol) || xtol <= 0.0) {
    error("invalid 'tol' value");
  }
  if (maxit == NA_INTEGER || maxit <= 0) {
    error("'maxiter' must be positive");
  }

  fn.env = env;
  PROTECT(fn.call = lang2(f, R_NilValue));
  gs_zeroin(a, b, fa, fb, gs_r_fn_eval, &fn, xtol, maxit, &res);

  PROTECT(out = allocVector(REALSXP, 5));
  REAL(out)[0] = res.root;
  REAL(out)[1] = res.f_root;
  REAL(out)[2] = (double)res.iter;
  REAL(out)[3] = res.other;
  REAL(out)[4] = res.f_other;
  UNPROTECT(2);
  return out;
}
