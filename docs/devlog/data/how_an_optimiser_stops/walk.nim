## L-BFGS on nimarray, in the textbook's form: two loops over what it remembers, and only products of
## vectors. It takes the steps of SciPy's L-BFGS-B, whose choices it copies (the first step, the
## search along a direction, what is remembered, when to stop). It never calls the function: whoever
## owns the function asks where to look (`w.x`) and tells what is there, as SciPy's own C code does.
## The code of the post *How an optimiser stops*, on Nim, on JavaScript and on Nimony.
import nimarray
import search

type
  Why* = enum
    walking = "walking"
    slope = "the slope is small"
    loss = "the loss stands still"
    steps = "too many steps"
    stuck = "no way down"

  Walk* = object
    x*: Array                 ## where to look next, or the answer
    v*: float                 ## the function there
    g*: Array                 ## its gradient there
    steps*, calls*: int
    why*: Why                 ## why it stopped
    tol*, still*: float       ## the two rules: the largest slope, the smallest fall
    memory*, most*: int
    x0, g0, d: Array          ## where this step started, its gradient and its direction
    v0, slope0: float
    s, y: seq[Array]          ## the last steps, and what each did to the gradient
    search: Search
    started: bool

const eps = 2.220446049250313e-16

proc dot(a, b: Array): float {.raises: ArrayError.} = toFloat(a ∙ b)
proc largest*(g: Array): float {.raises: ArrayError.} = toFloat(max(abs(g)))

proc direction*(g: Array; s, y: seq[Array]): Array {.raises: ArrayError.} =
  ## Downhill, as far as the last steps tell: minus the gradient, corrected by each of them.
  var q = copy(g)
  var a = newSeq[float](s.len)
  for i in countdown(s.len - 1, 0):
    a[i] = dot(s[i], q) / dot(s[i], y[i])
    q -= a[i] * y[i]
  if s.len > 0:
    let i = s.len - 1
    q *= dot(s[i], y[i]) / dot(y[i], y[i])
  for i in 0 ..< s.len:
    let b = dot(y[i], q) / dot(s[i], y[i])
    q += (a[i] - b) * s[i]
  result = -q

proc walkFrom*(x: Array; tol = 1e-4; still = 64.0 * eps; memory = 10; most = 100): Walk {.raises: ArrayError.} =
  ## A walk that starts at `x`. The defaults are scikit-learn's.
  Walk(x: x, v: 0.0, g: x, steps: 0, calls: 0, why: walking, tol: tol, still: still, memory: memory, most: most,
       x0: x, g0: x, d: x, v0: 0.0, slope0: 0.0, s: @[], y: @[], search: startSearch(0.0, -1.0, 1.0), started: false)

proc setOut(w: var Walk) {.raises: ArrayError.} =
  ## Chooses a direction, and the first length to try along it.
  w.d = direction(w.g, w.s, w.y)
  w.slope0 = dot(w.g, w.d)
  if w.slope0 >= 0.0:                       # what is remembered is wrong: forget it
    if w.s.len == 0:
      w.why = stuck
      return
    w.s = @[]
    w.y = @[]
    w.d = -w.g
    w.slope0 = dot(w.g, w.d)
  w.x0 = w.x
  w.g0 = w.g
  w.v0 = w.v
  let t = if w.steps == 0: 1.0 / toFloat(sqrt(w.d ∙ w.d)) else: 1.0
  w.search = startSearch(w.v, w.slope0, t)
  w.x = w.x0 + t * w.d

proc tell*(w: var Walk; v: float; g: Array) {.raises: ArrayError.} =
  ## The function is `v` at `w.x`, and its gradient `g`. Either the walk is over, or `w.x` is the
  ## next place to look.
  w.v = v
  w.g = g
  inc w.calls
  if not w.started:
    w.started = true
    if largest(g) <= w.tol: w.why = slope
    else: setOut(w)
    return
  let slopeHere = dot(g, w.d)
  let t = w.search.t
  tell(w.search, v, slopeHere)
  if not w.search.done:
    w.x = w.x0 + w.search.t * w.d
    return
  inc w.steps
  if largest(g) <= w.tol: w.why = slope
  elif w.v0 - v <= w.still * max(max(abs(w.v0), abs(v)), 1.0): w.why = loss
  elif w.steps >= w.most: w.why = steps
  if w.why != walking: return
  if (slopeHere - w.slope0) * t > eps * -w.slope0 * t:      # the ground curves upwards: worth remembering
    w.s.add t * w.d
    w.y.add g - w.g0
    if w.s.len > w.memory:
      w.s.delete(0)
      w.y.delete(0)
  setOut(w)
