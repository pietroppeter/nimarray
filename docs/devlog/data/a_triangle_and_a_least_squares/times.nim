## Times examples/scipy/linalg.nim, and beside it the solver of triangles inside the library, which a program cannot call. Prints a line for each:
## a name, a size, the nanoseconds of the fastest of several rounds. `times.sh` runs it, and `theirs.py` times SciPy on the same shapes.
import nimarray except solveTriangular, choSolve
import ../../../../examples/scipy/linalg
import ../../../../src/nimarray/[systems, factors]
when defined(js):
  proc now(): float {.importjs: "(performance.now() * 1e6)".}
else:
  import std/monotimes
  proc now(): float = float(getMonoTime().ticks)

template fastest(label: string; n: int; body: untyped) =
  var best = Inf
  var many = 1
  var spent = 0.0
  while spent < 4e8:
    let start = now()
    for k in 1 .. many: body
    let took = now() - start
    spent += took
    if took < 5e6: many = many * 2
    else: best = min(best, took / float(many))
  echo label, " ", n, " ", best

for n in [10, 50, 200, 1000]:
  let rng = randomState(1)
  let g = randomSample(rng, [n, n])
  let K = g ∙ g.T / float(n) + eye(n)
  let L = cholesky(K)
  let y = randomSample(rng, [n])
  fastest("solveTriangular", n): discard solveTriangular(L, y, lower = true)
  fastest("choSolve", n): discard choSolve((c: L, lower: true), y)
  fastest("solve", n): discard solve(K, y)
  if n <= 200:
    fastest("cholesky", n): discard cholesky(K)
    let Y = randomSample(rng, [n, n])
    fastest("solveTriangular-table", n): discard solveTriangular(L, Y, lower = true)
  # the library's own two triangles, on the numbers as it keeps them
  var f = triangles(Grid(rows: n, cols: n, w: 1, at: values(K).f))
  let b = Grid(rows: n, cols: 1, w: 1, at: values(y).f)
  fastest("inside", n): discard solved(f, b)
for (m, n) in [(20, 3), (100, 5), (1000, 20), (200, 200)]:
  let rng = randomState(2)
  let X = randomSample(rng, [m, n])
  let y = randomSample(rng, [m])
  fastest("lstsq-" & $n, m): discard lstsq(X, y)
  if m > n: fastest("normal-" & $n, m): discard solve(X.T ∙ X, X.T ∙ y)
# a tall table, all at once and by its small triangle
let tall = randomSample(randomState(2), [1000, 20])
let small = qr(tall).R
fastest("svd", 1000): discard svd(tall, fullMatrices = false)
fastest("qr", 1000): discard qr(tall)
fastest("svd-triangle", 1000): discard svd(small)
