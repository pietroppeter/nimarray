## Times the products of a table with a vector, and a few near them: a line per product, `dtype | rows | columns |
## product | nanoseconds a multiplication`, the best of many rounds on one thread.
## It takes a dtype, the rows and the columns: a program for each table, since in JavaScript one product timed changes the next. `thin_numpy.py` asks NumPy the same,
## and `measure.sh` runs both, on the library as it is and as it was.
import std/[monotimes, cmdline, strutils]
import nimarray
when defined(nimony): import std/syncio
include nimarray/compat/canfail

var kept = 0      ## what uses the answers, so that no compiler leaves the work out

template put(dt: DType; n, k: int; what: string; work: int; body: untyped) =
  let batch = max(1, 200_000 div work)
  var fastest = 1e30
  let begun = getMonoTime()
  var rounds = 0
  while rounds < 12 or (ticks(getMonoTime()) - ticks(begun) < 200_000_000 and rounds < 400):
    let start = getMonoTime()
    for again in 0 ..< batch: kept += ndim(body)
    let each = float(ticks(getMonoTime()) - ticks(start)) / float(batch * work)
    if each < fastest: fastest = each
    rounds += 1
  echo name(dt), " | ", n, " | ", k, " | ", what, " | ", fastest

proc one(dt: DType; n, k: int) {.canFail.} =
  let rng = randomState(1)
  let X = astype(rng.uniform(0.0, 100.0, @[n, k]), dt)      # row after row in memory
  let F = copy(X.T).T                                       # the same table, column after column
  let w = astype(rng.uniform(0.0, 100.0, @[k]), dt)
  let g = astype(rng.uniform(0.0, 100.0, @[n]), dt)
  let W = astype(rng.uniform(0.0, 100.0, @[k, 3]), dt)
  put(dt, n, k, "X @ w", n * k): X ∙ w
  put(dt, n, k, "X.T @ g", n * k): X.T ∙ g
  put(dt, n, k, "F @ w", n * k): F ∙ w
  put(dt, n, k, "F.T @ g", n * k): F.T ∙ g
  put(dt, n, k, "g @ X", n * k): g ∙ X
  put(dt, n, k, "X @ W, three columns", 3 * n * k): X ∙ W
  let G = astype(rng.uniform(0.0, 100.0, @[n, 3]), dt)
  put(dt, n, k, "X.T @ G, three columns", 3 * n * k): X.T ∙ G

proc main() {.canFail.} =
  let dt = (case paramStr(1)
    of "float64": dtFloat64
    of "float32": dtFloat32
    of "int8": dtInt8
    of "int32": dtInt32
    else: dtInt64)
  one(dt, parseInt(paramStr(2)), parseInt(paramStr(3)))
  if kept == 0: echo "nothing"

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: echo e.msg
else: main()
