## Checks learn.nim: its points are NumPy's, its gradient is the slope of its loss, its steps are
## those of the loops in plain.nim, on both backends, and the line it comes to rest at is the one
## scikit-learn finds. Prints one line. targets.sh runs it on Nim, on JavaScript and on
## Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import nimarray
import learn, points, plain, expected

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc apart(a, b: seq[float]): float {.raises: ArrayError.} =
  ## The largest distance between two numbers in the same place.
  result = toFloat(max(abs(asarray(a) - asarray(b))))

proc rest*(X, y: Array; rate, still: float): Array {.raises: ArrayError.} =
  ## Learns from zero until the steepest slope is under `still`.
  result = zeros(X.shape[1])
  while learn(X, y, result, rate) >= still: discard

proc checkLearn*(): string {.raises: ArrayError.} =
  let p = mixed()
  sure apart(toFloats(p.xy), mixedPoints) < 1e-15, "the points"
  for shape in [straight, curved]:
    let X = columns(p.xy, shape)
    let k = X.shape[1]
    # the gradient is the slope of the loss, along each weight
    let w = 0.3 * arange(k)
    let g = gradient(X, p.kind, w)
    for j in 0 ..< k:
      let nudge = 1e-5 * asarray(arange(k) == j, dtFloat64)
      let slope = (loss(X, p.kind, w + nudge) - loss(X, p.kind, w - nudge)) / 2e-5
      sure abs(slope - toFloat(g[j])) < 1e-9, "the slope"
    sure abs(loss(X, p.kind, w) - textbookLoss(X, p.kind, w)) < 1e-14, "the two losses"
    # the loops, and the backend that records
    var v = zeros(k)
    var plainV = newSeq[float](k)
    let rows = toFloats(X)
    let answers = toFloats(p.kind)
    let taped = asarray(values(X), bkTape)
    let tapedY = asarray(values(p.kind), bkTape)
    var t = zeros(k, backend = bkTape)
    for step in 1 .. 100:
      discard learn(X, p.kind, v, 1.0)
      discard plainLearn(rows, answers, plainV)
      t = asarray(values(learned(taped, tapedY, t, 1.0)), bkTape)     # read after every step
    sure apart(toFloats(v), plainV) < 1e-13, "the loops"
    sure toFloats(t) == toFloats(v), "the tape"
  sure apart(toFloats(rest(columns(p.xy, straight), p.kind, 10.0, 1e-9)), mixedStraight) < 1e-6, "scikit-learn, straight"
  sure apart(toFloats(rest(columns(p.xy, curved), p.kind, 10.0, 1e-9)), mixedCurved) < 1e-5, "scikit-learn, curved"
  result = "learn: ok (NumPy's points; the slope; 100 steps against the loops and on the tape; scikit-learn's two lines)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkLearn()
  try: main()
  except ArrayError as e: echo e.msg
