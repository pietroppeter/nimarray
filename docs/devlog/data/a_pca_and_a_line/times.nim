## Times the two models of examples/scikit_learn/ on the post's data and on two larger tables of random numbers. Prints a line for each: a model, a
## table, the nanoseconds of the fastest fit. `times.sh` runs it on C and on JavaScript, and `theirs.py --times` does the same with scikit-learn.
import nimarray
import ../../../../examples/scikit_learn/[linear_regression, pca]
import tables
when defined(js):
  proc now(): float {.importjs: "(performance.now() * 1e6)".}
else:
  import std/monotimes
  proc now(): float = float(getMonoTime().ticks)

template fastest(what, name: string; body: untyped) =
  var best = Inf
  var spent = 0.0
  while spent < 5e8:
    let start = now()
    body
    let took = now() - start
    spent += took
    best = min(best, took)
  echo what, " ", name, " ", best

proc both(name: string; X, y: Array) =
  fastest("pca", name): discard pca(nComponents = 2).fit(X)
  fastest("line", name): discard linearRegression().fit(X, y)

const wine = readTable(staticRead("wine.txt"))
const sick = readTable(staticRead("diabetes.txt"))
let w = asarray(wine.numbers).reshape([wine.rows, wine.columns])
both("wine", w[_, 0 .. 12] / std(w[_, 0 .. 12], axis = 0), w[_, 13])
let s = asarray(sick.numbers).reshape([sick.rows, sick.columns])
both("diabetes", s[_, 0 .. 9], s[_, 10])
for (m, n) in [(10000, 20), (300, 200)]:
  let rng = randomState(1)
  let X = randomSample(rng, [m, n])
  both($m & "x" & $n, X, randomSample(rng, [m]))
