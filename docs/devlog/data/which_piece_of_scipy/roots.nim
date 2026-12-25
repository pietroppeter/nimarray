## port-part-of: scipy/optimize/_chandrupatla.py (SciPy 1.18.1), with the loop of scipy/_lib/_elementwise_iterative_method.py
##
## First candidate: where does a function cross zero, for a whole array of problems at once?
## SciPy's `scipy.optimize.elementwise.find_root`, Chandrupatla's method. The problems that are
## done are taken out of the arrays with a mask, and the others go on.
import std/math
import nimarray

include nimarray/compat/canfail

type
  Elementwise* = proc (x: Array; args: seq[Array]): Array {.closure, canFail.}
    ## A function applied item by item, with the arrays it needs beside `x`.

  Roots* = object
    ## What `findRoot` answers: an array of each, in the shape of the problems.
    success*, status*, x*, fX*, nfev*, nit*, left*, right*, fLeft*, fRight*: Array

  Work = object
    x1, f1, x2, f2, x3, f3, t, xmin, fmin, dx, tol, status: Array

proc goOn(w: var Work; still: Array) {.canFail.} =
  # only the problems that are still open
  w.x1 = w.x1[still]
  w.f1 = w.f1[still]
  w.x2 = w.x2[still]
  w.f2 = w.f2[still]
  w.x3 = w.x3[still]
  w.f3 = w.f3[still]
  w.t = w.t[still]
  w.xmin = w.xmin[still]
  w.fmin = w.fmin[still]
  w.dx = w.dx[still]
  w.tol = w.tol[still]
  w.status = w.status[still]

proc hasStopped(w: var Work; xatol, xrtol, fatol: float): Array {.canFail.} =
  # which problems are done, and why
  let closer = abs(w.f1) < abs(w.f2)
  w.xmin = where(closer, w.x1, w.x2)
  w.fmin = where(closer, w.f1, w.f2)
  let stop = abs(w.fmin) <= fatol
  w.status[stop] = 0
  let sameSign = sign(w.f1) == sign(w.f2) and not stop
  w.xmin[sameSign] = NaN
  w.fmin[sameSign] = NaN
  w.status[sameSign] = -1
  stop[sameSign] = true
  let lost = (not (isfinite(w.x1) and isfinite(w.x2)) or (isnan(w.f1) and isnan(w.f2))) and not stop
  w.xmin[lost] = NaN
  w.fmin[lost] = NaN
  w.status[lost] = -3
  stop[lost] = true
  w.dx = abs(w.x2 - w.x1)
  w.tol = abs(w.xmin) * xrtol + xatol
  let near = w.dx < w.tol
  w.status[near] = 0
  stop[near] = true
  result = stop

proc nextPlace(w: var Work) {.canFail.} =
  # a parabola through three points where it can be trusted, the middle elsewhere
  let xi1 = (w.x1 - w.x2) / (w.x3 - w.x2)
  let phi1 = (w.f1 - w.f2) / (w.f3 - w.f2)
  let alpha = (w.x3 - w.x1) / (w.x2 - w.x1)
  let j = 1 - sqrt(1 - xi1) < phi1 and phi1 < sqrt(xi1)
  let f1 = w.f1[j]
  let f2 = w.f2[j]
  let f3 = w.f3[j]
  let t = fullLike(alpha, 0.5)
  t[j] = f1 / (f1 - f2) * f3 / (f3 - f2) - alpha[j] * f1 / (f3 - f1) * f2 / (f2 - f3)
  let tl = 0.5 * w.tol / w.dx
  w.t = clip(t, tl, 1 - tl)

proc findRoot*(f: Elementwise; left, right: Array; args: seq[Array]; maxiter: int = 2046): Roots {.canFail.} =
  ## The place between `left` and `right` where `f` is zero, one for each item of the arrays,
  ## which are broadcast together. `f` must have opposite signs at the two ends.
  var given = @[left, right]
  for a in args: given.add a
  let together = broadcastArrays(given)
  let shape = shape(together[0])
  let info = finfo(dtFloat64)
  let xatol = 4 * info.smallestNormal
  let xrtol = 4 * info.eps
  let fatol = info.smallestNormal

  var arguments: seq[Array] = @[]
  for i in 2 ..< together.len: arguments.add reshape(copy(together[i]), @[-1])
  let a = reshape(copy(together[0]), @[-1])
  let b = reshape(copy(together[1]), @[-1])
  let fa = f(a, arguments)
  let fb = f(b, arguments)
  let n = size(a)
  let half = full(@[n], 0.5)
  var w = Work(x1: a, f1: copy(fa), x2: b, f2: copy(fb), x3: b, f3: fb, t: half, xmin: a, fmin: fa,
               dx: a, tol: a, status: full(@[n], 1, dtInt32))

  var r = Roots(success: zeros(n, dtBool), status: full(@[n], 1, dtInt32), x: zeros(n), fX: zeros(n),
                nfev: zeros(n, dtInt32), nit: zeros(n, dtInt32), left: zeros(n), right: zeros(n),
                fLeft: zeros(n), fRight: zeros(n))
  var active = arange(n)
  var nit = 0

  while true:
    let stop = hasStopped(w, xatol, xrtol, fatol)
    let last = nit == maxiter
    if last: w.status[not stop] = -2
    let leave = if last: onesLike(stop) else: stop
    if toBool(any(leave)):
      let at = active[leave]
      r.status[at] = w.status[leave]
      r.success[at] = w.status[leave] == 0
      r.x[at] = w.xmin[leave]
      r.fX[at] = w.fmin[leave]
      r.nit[at] = nit
      r.nfev[at] = nit + 2
      r.left[at] = w.x1[leave]
      r.fLeft[at] = w.f1[leave]
      r.right[at] = w.x2[leave]
      r.fRight[at] = w.f2[leave]
      let still = not leave
      active = active[still]
      goOn(w, still)
      for i in 0 ..< arguments.len: arguments[i] = arguments[i][still]
    if size(active) == 0: break
    if nit > 0: nextPlace(w)

    let x = w.x1 + w.t * (w.x2 - w.x1)
    let fx = f(x, arguments)
    w.x3 = copy(w.x2)
    w.f3 = copy(w.f2)
    let j = sign(fx) == sign(w.f1)
    let nj = not j
    w.x3[j] = w.x1[j]
    w.f3[j] = w.f1[j]
    w.x2[nj] = w.x1[nj]
    w.f2[nj] = w.f1[nj]
    w.x1 = x
    w.f1 = fx
    inc nit

  let i = r.left < r.right
  result = Roots(success: reshape(r.success, shape), status: reshape(r.status, shape), x: reshape(r.x, shape),
                 fX: reshape(r.fX, shape), nfev: reshape(r.nfev, shape), nit: reshape(r.nit, shape),
                 left: reshape(where(i, r.left, r.right), shape), right: reshape(where(i, r.right, r.left), shape),
                 fLeft: reshape(where(i, r.fLeft, r.fRight), shape), fRight: reshape(where(i, r.fRight, r.fLeft), shape))
