## Times programs on the CPU backend and on the tape. Prints lines `program | items | cpu | tape`, in
## microseconds: the best of a few runs. measure.sh runs it, on C and on JavaScript. With `-d:before` it runs only what the
## tape could do before this step, for the narry of that time.
import std/[strutils, math]
import narry
import ../../../../examples/scipy/optimize
import ../../../../examples/scikit_learn/logistic_regression
when defined(js):
  proc now(): float {.importjs: "(performance.now() / 1000)@".}
else:
  import std/times
  proc now(): float = epochTime()

template best(times: int; body: untyped): float =
  var least = Inf
  for i in 1 .. times:
    let start = now()
    body
    least = min(least, now() - start)
  least * 1e6

proc walk(n, steps: int; backend: Backend): float =
  ## An optimiser that walks down a function of n numbers: it carries its last ten steps along.
  let scale = exp(linspace(0.0, 6.0, n, backend = backend))
  var w = lbfgs(ones([n], backend = backend), gtol = 0.0, ftol = 0.0, maxiter = steps)
  while w.why == walking:
    let z = w.x * scale
    let slopes = tanh(z) + 0.01 * w.x
    w.tell(toFloat(sum(logaddexp(z, -z) / scale + 0.005 * w.x * w.x)), slopes)
  result = float(w.nit)

proc formula(a, b: Array): float = toFloat(sum((a * b + 1.0) * (a - b) / (b * b + 2.0)))

when not defined(before):
  proc descend(x, y: Array; steps: int): float =
    ## A line that learns by plain steps, written with writes in place.
    let w = zeros([shape(x)[1]], like = x)
    for k in 1 .. steps:
      let miss = x ∙ w - y
      w -= x.T ∙ miss * (0.1 / float(shape(x)[0]))
    result = toFloat(sum(w))

  proc life(board: Array; rounds: int): float =
    ## The game of life with writes into parts: a border copied on every round.
    let b = copy(board)
    for k in 1 .. rounds:
      b[0, _] = b[^2, _]
      b[^1, _] = b[1, _]
      b[_, 0] = b[_, ^2]
      b[_, ^1] = b[_, 1]
      let around = b[0 .. ^3, 0 .. ^3] + b[0 .. ^3, 1 .. ^2] + b[0 .. ^3, 2 .. ^1] + b[1 .. ^2, 0 .. ^3] +
                   b[1 .. ^2, 2 .. ^1] + b[2 .. ^1, 0 .. ^3] + b[2 .. ^1, 1 .. ^2] + b[2 .. ^1, 2 .. ^1]
      b[1 .. ^2, 1 .. ^2] = where(around == 3, 1, where(around == 2, b[1 .. ^2, 1 .. ^2], 0))
    result = toFloat(sum(b))

proc show(name: string; n: int; cpu, tape: float) =
  echo name, " | ", n, " | ", formatFloat(cpu, ffDecimal, 1), " | ", formatFloat(tape, ffDecimal, 1)

template both(name: string; n, times: int; per: float; on, body: untyped) =
  var took: array[2, float]
  for i, on in [bkCpu, bkTape]: took[i] = body / per
  show(name, n, took[0], took[1])

var kept = 0.0
let large = not defined(js) and not defined(before)
for n in (if large: @[100, 1_000, 10_000, 100_000, 1_000_000] else: @[100, 1_000, 10_000]):
  let times = max(2, 200_000 div n)
  both("a step of the optimiser", n, min(times, 20), 30.0, on): best(min(times, 20), (kept += walk(n, 30, on)))
  let r = randomState(1)
  let (p, q) = (r.randomSample(size = [n]), r.randomSample(size = [n]))
  both("a formula and its sum", n, times, 1.0, on):
    let (a, b) = (to(p, on), to(q, on))
    best(times, (kept += formula(a, b)))
for n in (if large: @[100, 10_000, 100_000] else: @[100, 10_000]):
  let r = randomState(2)
  let x = r.standardNormal(size = [n, 10])
  let y = x ∙ arange(10.0)
  when not defined(before):
    both("a step down, in place", n, 5, 100.0, on):
      let (a, b) = (to(x, on), to(y, on))
      best(5, (kept += descend(a, b, 100)))
  let classes = astype(y > 0.0, dtInt64)
  both("a logistic regression", n, 3, 1.0, on):
    let (a, b) = (to(x, on), to(classes, on))
    best(3, (kept += toFloat(sum(logisticRegression().fit(a, b).coef))))
when not defined(before):
  for side in (if large: @[32, 256, 1024] else: @[32, 256]):
    let board = astype(randomState(3).randomSample(size = [side + 2, side + 2]) < 0.3, dtInt64)
    both("a round of life", side * side, 3, 50.0, on):
      let b = to(board, on)
      best(3, (kept += life(b, 50)))
  both("a number written, then read", 1000, 3, 500.0, on):
    let a = zeros([1000], backend = on)
    best(3, (for k in 0 ..< 500: (a[k] = 1.0; kept += toFloat(a[k]))))
if isNaN(kept): echo "not a number"
