## port-of: scipy/optimize/_elementwise.py (SciPy 1.18.1), with _chandrupatla.py and _bracket.py, and the loop of scipy/_lib/_elementwise_iterative_method.py
##
## `scipy.optimize.elementwise`, written with nimarray: where a function crosses zero (`findRoot`),
## where it is lowest (`findMinimum`), and the two searches that find where to start (`bracketRoot`,
## `bracketMinimum`). Each takes arrays and solves a problem for every item, all at the same time.
##
## A program, not a part of the library (decision 0067): it uses what a user of nimarray can use. Its
## answers are SciPy's, to the bit (tests/test_scipy_elementwise.nim). The names are SciPy's, in camelCase.
import std/math
import nimarray

const
  converged* = 0          ## done, as the tolerances ask; for a bracket: found
  invalidBracket* = -1    ## `findRoot`, `findMinimum`: the places given are not around an answer
  reachedLimit* = -1      ## `bracketRoot`, `bracketMinimum`: at `xmin` or `xmax`, and nothing found
  tooManySteps* = -2      ## `maxiter` steps were not enough
  notFinite* = -3         ## a NaN or an infinity was met
  stoppedByCaller* = -4   ## `callback` said to stop
  invalidStart* = -5      ## the places given are not in order, or not between `xmin` and `xmax`
  inProgress* = 1         ## still open: only `callback` sees it
  otherSide = 2           # the search on the other side has found a bracket

type
  Elementwise* = proc (x: Array; args: seq[Array]): Array {.closure, raises: ArrayError.}
    ## A function applied item by item, with the arrays it needs beside `x`. It must not write into them.
  Between* = tuple[left, right: Array]
    ## Two places, or the values there: around a root.
  Around* = tuple[left, middle, right: Array]
    ## Three places, or the values there: around a minimum.
  Found*[B] = object
    ## What `findRoot` and `findMinimum` answer: an array of each, in the shape of the problems.
    success*, status*: Array      ## whether it was found, and why the search ended (0, or a code above)
    x*, fX*: Array                ## the place, and the function there
    nfev*, nit*: Array            ## how often the function was asked, and how many steps were taken
    bracket*, fBracket*: B        ## the last places around the answer, and the function there
  Bracket*[B] = object
    ## What `bracketRoot` and `bracketMinimum` answer: places to give to `findRoot` or `findMinimum`.
    success*, status*, nfev*, nit*: Array
    bracket*, fBracket*: B
  Tolerances* = object
    ## When an answer is good enough: how near in `x` and in `f(x)`, as a distance (`atol`) and as a
    ## part of the value (`rtol`). A NaN stands for SciPy's own choice, which depends on the dtype.
    xatol*, xrtol*, fatol*, frtol*: float

proc tolerances*(xatol = NaN, xrtol = NaN, fatol = NaN, frtol = NaN): Tolerances =
  ## The tolerances that are named, and SciPy's own choice for the others.
  Tolerances(xatol: xatol, xrtol: xrtol, fatol: fatol, frtol: frtol)

proc orElse(x, other: float): float = (if x != x: other else: x)

# ---- the loop the four share

type
  Method = concept
    ## One of the four searches: an object whose arrays have an item for each open problem.
    proc status(m: Self): Array
    proc check(m: var Self) {.raises: ArrayError.}                 # writes in `status` which problems are done, and why
    proc nextPlace(m: var Self): Array {.raises: ArrayError.}      # where to ask next
    proc take(m: var Self; x, fx: Array) {.raises: ArrayError.}    # what the function said there

proc settle(status, which: Array; code: int) {.raises: ArrayError.} =
  # the first reason to stop wins
  status[status == inProgress and which] = code

# What happens to every array of a search, whatever their names. Nimony checks a generic before it knows
# the type, and then there are no fields to walk through: `untyped` tells it to wait.
when defined(nimony):
  {.pragma: checkedLater, untyped.}
else:
  {.pragma: checkedLater.}

proc room[M](m: M): M {.raises: ArrayError, checkedLater.} =
  # arrays as long as those of `m`, for the answers
  result = m
  for a in fields(result):
    when a is Array: a = emptyLike(a)

proc keep[M](m: var M; which: Array) {.raises: ArrayError, checkedLater.} =
  # only the problems marked in `which` stay
  for a in fields(m):
    when a is Array: a = a[which]

proc put[M](all: var M; m: M; at, which: Array) {.raises: ArrayError, checkedLater.} =
  # the problems marked in `which` go to their places in the answer
  for whole, a in fields(all, m):
    when a is Array: whole[at] = a[which]

proc search[M: Method](m: var M; f: Elementwise; args: seq[Array]; maxiter: int; watched: bool;
                       watch: proc (m: M; nit: Array): bool {.closure, raises: ArrayError.}): tuple[ended: M, nit: Array] {.raises: ArrayError.} =
  mixin status, check, nextPlace, take
  ## Asks `f` for all the open problems at once, until none is open. A problem that is done leaves
  ## the arrays, so `f` is not asked about it again: its place in the answer is kept in `open`.
  var args = args
  var ended = room(m)
  let n = size(status(m))
  let nits = zeros(n, like = status(m))
  var open = arange(n, backend(status(m)))
  var nit = 0
  var why = tooManySteps
  while true:
    check(m)
    let going = status(m) == inProgress
    if not toBool(all(going)):
      let done = not going
      put(ended, m, open[done], done)
      nits[open[done]] = nit
      open = open[going]
      keep(m, going)
      for a in mitems(args): a = a[going]
    if watched:
      put(ended, m, open, going[going])
      nits[open] = nit
      if watch(ended, nits):
        why = stoppedByCaller
        break
    if size(open) == 0 or nit == maxiter: break
    let x = nextPlace(m)
    take(m, x, astype(f(x, args), dtype(x)))
    inc nit
  let left = status(m) == inProgress         # nobody, or those that ran out of steps
  settle(status(m), left, why)
  put(ended, m, open, left)
  nits[open] = nit
  result = (ended, nits)

proc unwatched[M](m: M; nit: Array): bool {.raises: ArrayError.} = false
proc noWatcher(r: Found[Between]): bool {.raises: ArrayError.} = false
proc noWatchers(r: Found[Around]): bool {.raises: ArrayError.} = false

# ---- where they start

type Start = object
  ## The problems in a row, one item each, whatever the shape of the arrays given.
  shape: seq[int]
  xs, fs, limits, args: seq[Array]

proc start(f: Elementwise; xs, limits, args: seq[Array]): Start {.raises: ArrayError.} =
  # broadcast everything together, take the places as floats, and ask `f` at each of them
  var float = resultType(xs & limits)
  if not isdtype(float, "real floating"): float = dtFloat64
  let all = broadcastArrays(xs & limits & args)
  result = Start(shape: shape(all[0]), xs: @[], fs: @[], limits: @[], args: @[])
  for i in 0 ..< all.len:
    let flat = reshape(all[i], [-1])
    if i < xs.len: result.xs.add astype(flat, float)
    elif i < xs.len + limits.len: result.limits.add astype(flat, float)
    else: result.args.add flat
  for x in result.xs:
    let fx = f(x, result.args)
    if shape(fx) != shape(x): fail("the function must give an array of the shape of x: " & $shape(x) & ", not " & $shape(fx))
    result.fs.add fx
  # the function may answer with more digits than the places have: then the places get them too
  for fx in result.fs: float = resultType(float, dtype(fx))
  if not isdtype(float, "real floating"): fail("the function must give real numbers, not " & $float)
  for a in mitems(result.xs): a = astype(a, float)
  for a in mitems(result.fs): a = astype(a, float)
  for a in mitems(result.limits): a = astype(a, float)

proc allOpen(x: Array): Array {.raises: ArrayError.} = full(shape(x), inProgress, dtInt32, backend(x))

# ---- where is it zero?

type RootSearch = object
  # x1 is the last place asked, and the root is between it and x2; x3 is the place before
  x1, f1, x2, f2, x3, f3, x, fx, dx, tol, frtol, state: Array
  xatol, xrtol, fatol: float

proc status(m: RootSearch): Array = m.state

proc check(m: var RootSearch) {.raises: ArrayError.} =
  let first = abs(m.f1) < abs(m.f2)
  m.x = where(first, m.x1, m.x2)
  m.fx = where(first, m.f1, m.f2)
  settle(m.state, abs(m.fx) <= m.fatol + m.frtol, converged)
  settle(m.state, sign(m.f1) == sign(m.f2), invalidBracket)
  settle(m.state, not (isfinite(m.x1) and isfinite(m.x2)) or (isnan(m.f1) and isnan(m.f2)), notFinite)
  let failed = m.state < 0
  m.x[failed] = NaN
  m.fx[failed] = NaN
  m.dx = abs(m.x2 - m.x1)
  m.tol = abs(m.x) * m.xrtol + m.xatol
  settle(m.state, m.dx < m.tol, converged)

proc nextPlace(m: var RootSearch): Array {.raises: ArrayError.} =
  # a parabola through the three places where it can be trusted, the middle elsewhere
  let xi = (m.x1 - m.x2) / (m.x3 - m.x2)
  let phi = (m.f1 - m.f2) / (m.f3 - m.f2)
  let alpha = (m.x3 - m.x1) / (m.x2 - m.x1)
  let trusted = 1 - sqrt(1 - xi) < phi and phi < sqrt(xi)
  let f1 = m.f1[trusted]
  let f2 = m.f2[trusted]
  let f3 = m.f3[trusted]
  let t = fullLike(alpha, 0.5)
  t[trusted] = f1 / (f1 - f2) * f3 / (f3 - f2) - alpha[trusted] * f1 / (f3 - f1) * f2 / (f2 - f3)
  let margin = 0.5 * m.tol / m.dx
  result = m.x1 + clip(t, margin, 1 - margin) * (m.x2 - m.x1)

proc take(m: var RootSearch; x, fx: Array) {.raises: ArrayError.} =
  let sameSide = sign(fx) == sign(m.f1)
  m.x3 = where(sameSide, m.x1, m.x2)
  m.f3 = where(sameSide, m.f1, m.f2)
  m.x2 = where(sameSide, m.x2, m.x1)
  m.f2 = where(sameSide, m.f2, m.f1)
  m.x1 = x
  m.f1 = fx

proc between(leftFirst, a, b: Array; shape: seq[int]): Between {.raises: ArrayError.} =
  (left: reshape(where(leftFirst, a, b), shape), right: reshape(where(leftFirst, b, a), shape))

proc answer(m: RootSearch; nit: Array; shape: seq[int]): Found[Between] {.raises: ArrayError.} =
  let leftFirst = m.x1 < m.x2
  let state = reshape(m.state, shape)
  Found[Between](success: state == converged, status: state, x: reshape(m.x, shape), fX: reshape(m.fx, shape),
                 nfev: reshape(nit + 2, shape), nit: reshape(nit, shape),
                 bracket: between(leftFirst, m.x1, m.x2, shape), fBracket: between(leftFirst, m.f1, m.f2, shape))

proc rootsOf(f: Elementwise; init: Between; args: seq[Array]; tolerances: Tolerances; maxiter: int; watched: bool;
             callback: proc (r: Found[Between]): bool {.closure, raises: ArrayError.}): Found[Between] {.raises: ArrayError.} =
  let s = start(f, @[init.left, init.right], @[], args)
  let info = finfo(dtype(s.xs[0]))
  let nearer = minimum(abs(s.fs[0]), abs(s.fs[1]))
  # x3 starts as x2: no parabola goes through that, so the first step looks in the middle
  var m = RootSearch(x1: s.xs[0], f1: s.fs[0], x2: s.xs[1], f2: s.fs[1], x3: s.xs[1], f3: s.fs[1],
                     x: s.xs[0], fx: s.fs[0], dx: s.xs[0], tol: s.xs[0], frtol: nearer * orElse(tolerances.frtol, 0.0),
                     state: allOpen(s.xs[0]), xatol: orElse(tolerances.xatol, 4 * info.smallestNormal),
                     xrtol: orElse(tolerances.xrtol, 4 * info.eps), fatol: orElse(tolerances.fatol, info.smallestNormal))
  # as many steps as halving the longest interval of floats can take
  let most = if maxiter >= 0: maxiter elif dtype(m.x1) == dtFloat32: 254 else: 2046
  let shape = s.shape
  proc watch(m: RootSearch; nit: Array): bool {.closure, raises: ArrayError.} = callback(answer(m, nit, shape))
  let (ended, nit) = search(m, f, s.args, most, watched, watch)
  result = answer(ended, nit, shape)

proc findRoot*(f: Elementwise; init: Between; args: seq[Array] = @[]; tolerances = tolerances(); maxiter = -1): Found[Between] {.raises: ArrayError.} =
  ## The place between `init.left` and `init.right` where `f` is zero, for each item of the arrays, which are
  ## broadcast together. `f` must have opposite signs at the two places: `bracketRoot` finds such places.
  ## Chandrupatla's method of 1997.
  rootsOf(f, init, args, tolerances, maxiter, false, noWatcher)

proc findRoot*(f: Elementwise; init: Between; args: seq[Array] = @[]; tolerances = tolerances(); maxiter = -1;
               callback: proc (r: Found[Between]): bool {.closure, raises: ArrayError.}): Found[Between] {.raises: ArrayError.} =
  ## `findRoot` with somebody watching: `callback` is shown the answers so far, before the first step and
  ## after each, and stops the search by answering true.
  rootsOf(f, init, args, tolerances, maxiter, true, callback)

# ---- where is it lowest?

type MinimumSearch = object
  # the minimum is between x1 and x3, x2 is the lowest place so far, and x3 is the farther of the two;
  # q is where the last parabola had its lowest place
  x1, f1, x2, f2, x3, f3, q, near, state: Array
  xatol, xrtol, fatol, frtol: float
  part: float                         # how much of the larger side the golden section takes

proc status(m: MinimumSearch): Array = m.state

proc check(m: var MinimumSearch) {.raises: ArrayError.} =
  settle(m.state, m.f2 > m.f1 or m.f2 > m.f3, invalidBracket)
  settle(m.state, not isfinite(m.x1 + m.x2 + m.x3 + m.f1 + m.f2 + m.f3), notFinite)
  let failed = m.state < 0
  m.x2 = where(failed, NaN, m.x2)
  m.f2 = where(failed, NaN, m.f2)
  # the larger side goes between x2 and x3
  let swap = abs(m.x3 - m.x2) < abs(m.x2 - m.x1)
  (m.x1, m.x3) = (where(swap, m.x3, m.x1), where(swap, m.x1, m.x3))
  (m.f1, m.f3) = (where(swap, m.f3, m.f1), where(swap, m.f1, m.f3))
  m.near = abs(m.x2) * m.xrtol + m.xatol
  let low = abs(m.f2) * m.frtol + m.fatol
  settle(m.state, abs(m.x3 - m.x2) <= 2 * m.near or m.f1 - 2 * m.f2 + m.f3 <= 2 * low, converged)

proc nextPlace(m: var MinimumSearch): Array {.raises: ArrayError.} =
  # the lowest place of the parabola through the three, when it has stopped jumping; elsewhere a
  # golden section of the larger side
  let x21 = m.x2 - m.x1
  let x32 = m.x3 - m.x2
  let a = x21 * (m.f3 - m.f2)
  let b = x32 * (m.f1 - m.f2)
  let c = a / (a + b)
  let q = 0.5 * (c * (m.x1 - m.x3) + m.x2 + m.x3)
  let trusted = abs(q - m.q) < 0.5 * abs(x21)
  let tooNear = abs(q - m.x2) <= m.near
  result = where(trusted, where(tooNear, m.x2 + sign(x32) * m.near, q), m.x2 + m.part * x32)
  m.q = q

proc take(m: var MinimumSearch; x, fx: Array) {.raises: ArrayError.} =
  # the lower of the new place and x2 becomes the middle, and the other one an end
  let beyond = sign(x - m.x2) == sign(m.x3 - m.x2)
  let higher = fx > m.f2
  let left = beyond != higher
  m.x1 = where(left, where(higher, x, m.x2), m.x1)
  m.f1 = where(left, where(higher, fx, m.f2), m.f1)
  m.x3 = where(left, m.x3, where(higher, x, m.x2))
  m.f3 = where(left, m.f3, where(higher, fx, m.f2))
  m.x2 = where(higher, m.x2, x)
  m.f2 = where(higher, m.f2, fx)

proc around(leftFirst, a, middle, b: Array; shape: seq[int]): Around {.raises: ArrayError.} =
  (left: reshape(where(leftFirst, a, b), shape), middle: reshape(middle, shape), right: reshape(where(leftFirst, b, a), shape))

proc answer(m: MinimumSearch; nit: Array; shape: seq[int]): Found[Around] {.raises: ArrayError.} =
  let leftFirst = not (m.x1 >= m.x3)
  let state = reshape(m.state, shape)
  Found[Around](success: state == converged, status: state, x: reshape(m.x2, shape), fX: reshape(m.f2, shape),
                nfev: reshape(nit + 3, shape), nit: reshape(nit, shape),
                bracket: around(leftFirst, m.x1, m.x2, m.x3, shape), fBracket: around(leftFirst, m.f1, m.f2, m.f3, shape))

proc minimaOf(f: Elementwise; init: Around; args: seq[Array]; tolerances: Tolerances; maxiter: int; watched: bool;
              callback: proc (r: Found[Around]): bool {.closure, raises: ArrayError.}): Found[Around] {.raises: ArrayError.} =
  let s = start(f, @[init.left, init.middle, init.right], @[], args)
  let info = finfo(dtype(s.xs[0]))
  # the three places in order, each with what the function said there
  let order = argsort(stack(s.xs), axis = 0)
  let xs = takeAlongAxis(stack(s.xs), order, axis = 0)
  let fs = takeAlongAxis(stack(s.fs), order, axis = 0)
  let golden = asarray(0.5 + 0.5 * sqrt(5.0), like = xs)
  var m = MinimumSearch(x1: xs[0], f1: fs[0], x2: xs[1], f2: fs[1], x3: xs[2], f3: fs[2], q: xs[2], near: xs[2],
                        state: allOpen(xs[0]), xatol: orElse(tolerances.xatol, info.smallestNormal),
                        xrtol: orElse(tolerances.xrtol, sqrt(info.eps)), fatol: orElse(tolerances.fatol, info.smallestNormal),
                        frtol: orElse(tolerances.frtol, info.smallestNormal), part: toFloat(2 - golden))
  let shape = s.shape
  proc watch(m: MinimumSearch; nit: Array): bool {.closure, raises: ArrayError.} = callback(answer(m, nit, shape))
  let (ended, nit) = search(m, f, s.args, maxiter, watched, watch)
  result = answer(ended, nit, shape)

proc findMinimum*(f: Elementwise; init: Around; args: seq[Array] = @[]; tolerances = tolerances(); maxiter = 100): Found[Around] {.raises: ArrayError.} =
  ## The place between `init.left` and `init.right` where `f` is lowest, for each item of the arrays, which are
  ## broadcast together. `f` at `init.middle` must be lower than at the two ends: `bracketMinimum` finds such
  ## places. Chandrupatla's method of 1998.
  minimaOf(f, init, args, tolerances, maxiter, false, noWatchers)

proc findMinimum*(f: Elementwise; init: Around; args: seq[Array] = @[]; tolerances = tolerances(); maxiter = 100;
                  callback: proc (r: Found[Around]): bool {.closure, raises: ArrayError.}): Found[Around] {.raises: ArrayError.} =
  ## `findMinimum` with somebody watching, as in `findRoot`.
  minimaOf(f, init, args, tolerances, maxiter, true, callback)

# ---- where to start

proc notGiven*(): Array {.raises: ArrayError.} =
  ## What stands for an argument that was left out: one NaN, with no axes.
  asarray(NaN)

proc given(x: Array): bool {.raises: ArrayError.} = ndim(x) > 0 or not toBool(isnan(x))

proc orElse(x: Array; other: float; like: Array): Array {.raises: ArrayError.} =
  # in the dtype of `like`, so that a bound nobody asked for does not turn float32 into float64
  if given(x): x
  else: asarray(other, if isdtype(dtype(like), "real floating"): dtype(like) else: dtFloat64, backend(like))

proc floats(arrays: seq[Array]): seq[Array] {.raises: ArrayError.} =
  # broadcast together, and all of one dtype, a float
  var float = resultType(arrays)
  if not isdtype(float, "real floating"): float = dtFloat64
  result = broadcastArrays(arrays)
  for a in mitems(result): a = astype(a, float)

proc growing(factor: Array) {.raises: ArrayError.} =
  if not toBool(all(factor > 1)): fail("every item of factor must be greater than 1")

type RootBracketSearch = object
  # Two searches for each problem, one to the left and one to the right, in the same arrays: the
  # first half goes left. x is the end that moves, xLast where it was, x0 the end that stays.
  x, fx, xLast, fLast, x0, limit, factor, distance, state: Array
  place: Array                        # which search this is, from 0 to 2n - 1
  n: int

proc status(m: RootBracketSearch): Array = m.state

proc check(m: var RootBracketSearch) {.raises: ArrayError.} =
  let now = sign(m.fx)
  let before = sign(m.fLast)
  settle(m.state, before == -now or before == 0 or now == 0, converged)
  # when one side has found a bracket, the search on the other side can stop
  let found = m.place[m.state == converged]
  settle(m.state, isin(m.place, (found + m.n) % (2 * m.n)), otherSide)
  settle(m.state, m.x == m.limit, reachedLimit)
  settle(m.state, not (isfinite(m.x) and isfinite(m.fx)), notFinite)

proc nextPlace(m: var RootBracketSearch): Array {.raises: ArrayError.} =
  # without a limit the distance from the start grows, with one the distance from the limit shrinks
  let free = isinf(m.limit)
  m.distance = where(free, m.distance * m.factor, m.distance / m.factor)
  result = where(free, m.x0 + m.distance, m.limit - m.distance)

proc take(m: var RootBracketSearch; x, fx: Array) {.raises: ArrayError.} =
  m.xLast = m.x
  m.fLast = m.fx
  m.x = x
  m.fx = fx

proc bracketRoot*(f: Elementwise; left: Array; right = notGiven(); xmin = notGiven(); xmax = notGiven(); factor = notGiven();
                  args: seq[Array] = @[]; maxiter = 1000): Bracket[Between] {.raises: ArrayError.} =
  ## Two places where `f` has opposite signs, for each item of the arrays, which are broadcast together. It
  ## starts from `left` and `right` (one more than `left`, unless given) and goes away from them on both
  ## sides, `factor` times farther each time (2 unless given), never outside `xmin` and `xmax`.
  var all0 = @[left, orElse(xmin, -Inf, left), orElse(xmax, Inf, left), orElse(factor, 2.0, left)]
  if given(right): all0.add right
  all0 = floats(all0)
  growing(all0[3])
  let other = if given(right): all0[4] else: all0[0] + minimum((all0[2] - all0[0]) / 8, 1.0)
  let s = start(f, @[all0[0], other], all0[1 .. 3], args)
  let n = size(s.xs[0])
  let (low, high) = (s.limits[0], s.limits[1])
  let valid = low <= s.xs[0] and s.xs[0] < s.xs[1] and s.xs[1] <= high
  let x = concat(s.xs)
  let x0 = concat([s.xs[1], s.xs[0]])
  let limit = concat([low, high])
  var m = RootBracketSearch(x: x, fx: concat(s.fs), xLast: x0, fLast: concat([s.fs[1], s.fs[0]]), x0: x0, limit: limit,
                            factor: concat([s.limits[2], s.limits[2]]), distance: where(isinf(limit), x - x0, limit - x),
                            state: where(concat([valid, valid]), allOpen(x), invalidStart),
                            place: arange(2 * n, backend(x)), n: n)
  var args: seq[Array] = @[]
  for a in s.args: args.add concat([a, a])
  let (ended, nits) = search(m, f, args, maxiter, false, unwatched[RootBracketSearch])

  # the two searches of a problem become one answer: the narrower bracket, when both have one
  let (goneLeft, goneRight) = (0 ..< n, n ..< 2 * n)
  let foundLeft = ended.state[goneLeft] == converged
  let foundRight = ended.state[goneRight] == converged
  let wideLeft = ended.xLast[goneLeft] - ended.x[goneLeft]
  let wideRight = ended.x[goneRight] - ended.xLast[goneRight]
  let useLeft = foundLeft and (wideLeft <= wideRight or not foundRight)
  let useRight = foundRight and (wideRight <= wideLeft or not foundLeft)
  let state = where(foundLeft, converged, ended.state[goneRight])
  let shape = s.shape
  result = Bracket[Between](
    success: reshape(state == converged, shape), status: reshape(state, shape),
    nfev: reshape(nits[goneLeft] + nits[goneRight] + 2, shape), nit: reshape(maximum(nits[goneLeft], nits[goneRight]), shape),
    bracket: (left: reshape(where(useRight, ended.xLast[goneRight], ended.x[goneLeft]), shape),
              right: reshape(where(useLeft, ended.xLast[goneLeft], ended.x[goneRight]), shape)),
    fBracket: (left: reshape(where(useRight, ended.fLast[goneRight], ended.fx[goneLeft]), shape),
               right: reshape(where(useLeft, ended.fLast[goneLeft], ended.fx[goneRight]), shape)))

type MinimumBracketSearch = object
  # downhill is from x1 to x3: each step asks beyond x3, and forgets x1
  x1, f1, x2, f2, x3, f3, from3, step, limit, factor, state: Array

proc status(m: MinimumBracketSearch): Array = m.state

proc check(m: var MinimumBracketSearch) {.raises: ArrayError.} =
  settle(m.state, m.f1 >= m.f2 and m.f3 > m.f2 or m.f1 > m.f2 and m.f3 >= m.f2, converged)
  settle(m.state, m.x3 == m.limit, reachedLimit)
  settle(m.state, not (isfinite(m.x3) and isfinite(m.f3)), notFinite)

proc nextPlace(m: var MinimumBracketSearch): Array {.raises: ArrayError.} =
  let free = isinf(m.limit)
  m.step = m.step * m.factor
  let x = where(free, m.from3 + m.step, m.limit - m.step)
  # so near the limit that the place does not move: go to the limit itself
  result = where(not free and x == m.x3, m.limit, x)

proc take(m: var MinimumBracketSearch; x, fx: Array) {.raises: ArrayError.} =
  (m.x1, m.x2, m.x3) = (m.x2, m.x3, x)
  (m.f1, m.f2, m.f3) = (m.f2, m.f3, fx)

proc bracketMinimum*(f: Elementwise; middle: Array; left = notGiven(); right = notGiven(); xmin = notGiven(); xmax = notGiven();
                     factor = notGiven(); args: seq[Array] = @[]; maxiter = 1000): Bracket[Around] {.raises: ArrayError.} =
  ## Three places such that `f` is lower at the middle one, for each item of the arrays, which are broadcast
  ## together. It starts around `middle` (half a unit on each side, unless `left` and `right` are given) and
  ## goes downhill with steps that grow by `factor` (2 unless given), never outside `xmin` and `xmax`.
  var all0 = @[middle, orElse(xmin, -Inf, middle), orElse(xmax, Inf, middle), orElse(factor, 2.0, middle),
                 orElse(left, 0.0, middle), orElse(right, 0.0, middle)]
  all0 = floats(all0)
  growing(all0[3])
  let first = if given(left): all0[4] else: all0[0] - minimum((all0[0] - all0[1]) / 16, 0.5)
  let last = if given(right): all0[5] else: all0[0] + minimum((all0[2] - all0[0]) / 16, 0.5)
  let s = start(f, @[first, all0[0], last], all0[1 .. 3], args)
  let (x1, x2, x3) = (s.xs[0], s.xs[1], s.xs[2])
  let (low, high) = (s.limits[0], s.limits[1])
  let valid = low <= x1 and x1 < x2 and x2 < x3 and x3 <= high
  let leftwards = s.fs[0] < s.fs[2]
  let limit = where(leftwards, low, high)
  let ahead = where(leftwards, x1, x3)
  var m = MinimumBracketSearch(
    x1: where(leftwards, x3, x1), f1: where(leftwards, s.fs[2], s.fs[0]), x2: x2, f2: s.fs[1], x3: ahead,
    f3: where(leftwards, s.fs[0], s.fs[2]), from3: ahead, step: where(isinf(limit), ahead - x2, limit - ahead), limit: limit,
    factor: where(isinf(limit), s.limits[2], 1 / s.limits[2]), state: where(valid, allOpen(x1), invalidStart))
  let (ended, nit) = search(m, f, s.args, maxiter, false, unwatched[MinimumBracketSearch])
  let state = reshape(ended.state, s.shape)
  let leftFirst = not (ended.x1 > ended.x3)
  result = Bracket[Around](success: state == converged, status: state, nfev: reshape(nit + 3, s.shape), nit: reshape(nit, s.shape),
                           bracket: around(leftFirst, ended.x1, ended.x2, ended.x3, s.shape),
                           fBracket: around(leftFirst, ended.f1, ended.f2, ended.f3, s.shape))
