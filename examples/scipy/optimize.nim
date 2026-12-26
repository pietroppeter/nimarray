## The lowest point of a function, as `scipy.optimize.minimize(method="L-BFGS-B")` finds it, written
## with narry (decisions 0067 and 0069). It takes SciPy's steps: the same first step, the same search along a
## direction, the same memory and the same rules to stop. It has no bounds, so the direction comes from the
## textbook's two loops, and there is no matrix. Options and results have SciPy's names.
##
## It never calls the function. It says where to look (`x`) and is told what is there:
##
## ```nim
## var fit = lbfgs(zeros([4]))
## while fit.why == walking:
##   let (value, slopes) = lossAndSlope(fit.x)
##   fit.tell(value, slopes)
## echo fit.x, " after ", fit.nit, " steps: ", fit.why
## ```
import narry
import ../floats
import search

type
  Why* = enum
    ## Why a descent is over, or `walking` while it is not. The first two are a success.
    walking = "walking"
    slope = "the slope is small"
    loss = "the function stands still"
    steps = "out of steps"
    looks = "out of looks"
    stuck = "no way down"
    lost = "no number to start from"

  Pair = object
    ## A step that is remembered, and what it did to the gradient.
    s, y: Array
    sy, yy: float             ## the products s ∙ y and y ∙ y

  Descent* = object
    ## A walk down a function. Made by `lbfgs`, moved by `tell`.
    x*: Array                 ## where to look next; the answer, when it is over
    fun*: float               ## the function there
    jac*: Array               ## its gradient there
    nit*, nfev*: int          ## the steps taken, and how often it looked
    why*: Why
    gtol, ftol: float
    maxiter, maxcor, maxls, maxfun: int
    x0, jac0, d: Array        ## where this step started, the gradient there, and the direction
    fun0, slope0: float
    memory: seq[Pair]         ## the oldest first
    search: Search
    tries: int                ## the looks of this search

const eps = 2.220446049250313e-16

proc dot(a, b: Array): float {.raises: ArrayError.} = toFloat(a ∙ b)

proc largest(g: Array): float {.raises: ArrayError.} = toFloat(max(abs(g)))

proc lbfgs*(x0: Array; gtol = 1e-5; ftol = 1e7 * eps; maxiter = 15000; maxcor = 10; maxls = 20;
            maxfun = 15000): Descent {.raises: ArrayError.} =
  ## A descent that starts at `x0`, an array with one axis. The options and their defaults are SciPy's: it stops when no slope is
  ## over `gtol`, when a step lowers the function by less than `ftol` of it, after `maxiter` steps or
  ## `maxfun` looks. It remembers `maxcor` steps, and looks `maxls` times along a direction before it gives it up.
  ## It walks in the dtype of `x0`: `float32` stays so, where SciPy would turn it into `float64`.
  if ndim(x0) != 1: fail("lbfgs: x0 has " & $ndim(x0) & " axes, and must have one")
  let x = astype(x0, floatOf(x0))
  result = Descent(x: x, fun: 0.0, jac: x, nit: 0, nfev: 0, why: walking, gtol: gtol, ftol: ftol, maxiter: maxiter,
                   maxcor: maxcor, maxls: maxls, maxfun: maxfun, x0: x, jac0: x, d: x, fun0: 0.0, slope0: 0.0,
                   memory: @[], search: startSearch(0.0, -1.0, 1.0), tries: 0)

proc downhill(w: Descent): Array {.raises: ArrayError.} =
  ## Minus the gradient, corrected by what each remembered step says of how the ground curves.
  var q = w.jac
  var a = newSeq[float](w.memory.len)
  for i in countdown(w.memory.len - 1, 0):
    a[i] = dot(w.memory[i].s, q) / w.memory[i].sy
    q = q - a[i] * w.memory[i].y
  if w.memory.len > 0:
    let newest = w.memory.len - 1
    q = q * (w.memory[newest].sy / w.memory[newest].yy)
  for i in 0 ..< w.memory.len:
    let b = dot(w.memory[i].y, q) / w.memory[i].sy
    q = q + (a[i] - b) * w.memory[i].s
  result = -q

proc setOut(w: var Descent) {.raises: ArrayError.} =
  ## Chooses a direction, and asks for the first look along it.
  w.d = downhill(w)
  w.slope0 = dot(w.jac, w.d)
  if w.slope0 >= 0.0 and w.memory.len > 0:             # what it remembers points uphill: forget it
    w.memory = @[]
    w.d = -w.jac
    w.slope0 = dot(w.jac, w.d)
  if w.slope0 >= 0.0:
    w.why = stuck
    return
  w.x0 = w.x
  w.jac0 = w.jac
  w.fun0 = w.fun
  let t = if w.nit == 0: 1.0 / toFloat(sqrt(w.d ∙ w.d)) else: 1.0
  w.search = startSearch(w.fun, w.slope0, t)
  w.tries = 0
  w.x = w.x0 + t * w.d

proc giveUp(w: var Descent) {.raises: ArrayError.} =
  ## Too many looks along this direction: back to where it started, to try straight down.
  w.x = w.x0
  w.fun = w.fun0
  w.jac = w.jac0
  if w.memory.len == 0: w.why = stuck
  else:
    w.memory = @[]
    setOut(w)

proc remember(w: var Descent; t, bend: float) {.raises: ArrayError.} =
  ## Keeps the step just taken, of length `t`, when the ground curved upwards along it.
  if bend <= eps * -w.slope0 * t: return
  let y = w.jac - w.jac0
  w.memory.add Pair(s: t * w.d, y: y, sy: bend, yy: dot(y, y))
  if w.memory.len > w.maxcor: w.memory.delete(0)

proc seen(w: Descent; fun, t, slopeHere: float): float {.raises: ArrayError.} =
  ## The function at the end of a step of length `t`. With `float32` numbers a step near the bottom changes the function by less than its
  ## last digits can say, and the search would believe that the ground is flat. The slopes at both ends still know
  ## how far down it went: the mean of the two, times the length. With `float64` it is what it was told, as in SciPy.
  result = fun
  let digits = finfo(dtype(w.x)).eps
  if digits > 1e-10 and abs(fun - w.fun0) <= 16.0 * digits * max(abs(fun), abs(w.fun0)):
    result = w.fun0 + t * (w.slope0 + slopeHere) / 2.0

proc tell*(w: var Descent; fun: float; jac: Array) {.raises: ArrayError.} =
  ## At `w.x` the function is `fun` and its gradient `jac`. Either the descent is over (`w.why`), or `w.x` is the
  ## next place to look. `jac` is copied, so the function may write its next gradient over it.
  if w.why != walking: fail("tell: the descent is over, " & $w.why)
  if shape(jac) != shape(w.x):
    fail("tell: the gradient has shape " & $shape(jac) & ", and x has " & $shape(w.x))
  w.fun = fun
  w.jac = astype(jac, dtype(w.x))
  inc w.nfev
  if w.nfev == 1:
    let steepest = largest(w.jac)
    if not isNumber(fun) or not isNumber(steepest): w.why = lost
    elif steepest <= w.gtol: w.why = slope
    else: setOut(w)
    return
  let t = w.search.t
  let slopeHere = dot(w.jac, w.d)
  w.fun = seen(w, fun, t, slopeHere)
  w.search.tell(w.fun, slopeHere)
  inc w.tries
  if not w.search.done:
    if w.tries >= w.maxls: giveUp(w)
    else: w.x = w.x0 + w.search.t * w.d
    return
  inc w.nit
  if w.nit >= w.maxiter: w.why = steps
  elif w.nfev > w.maxfun: w.why = looks
  elif largest(w.jac) <= w.gtol: w.why = slope
  elif w.fun0 - w.fun <= w.ftol * max(max(abs(w.fun0), abs(w.fun)), 1.0): w.why = loss
  else:
    remember(w, t, (slopeHere - w.slope0) * t)
    setOut(w)

proc success*(w: Descent): bool = w.why == slope or w.why == loss
  ## Whether it stopped because it arrived.
