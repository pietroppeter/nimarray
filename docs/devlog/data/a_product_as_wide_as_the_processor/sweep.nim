## Times a product of two tables with the plain loops and at each width of register the processor has, in turn:
## nanoseconds a multiplication, the best of nine rounds.
##   sweep [float32] 12x500x500 400x400x400T ...     T: the left table lies on its side in memory
## prints a line for each: dtype | n | k | m | how the left lies | plain | four | eight
import nimarray, nimarray/backends/cpu/product, std/[times, monotimes, os, strutils]

proc run(n, k, m: int; side: bool; dt: DType) =
  let rng = randomState(7)
  let a = (if side: astype(rng.uniform(0.5, 2.0, [k, n]), dt).T else: astype(rng.uniform(0.5, 2.0, [n, k]), dt))
  let b = astype(rng.uniform(0.5, 2.0, [k, m]), dt)
  var best = [1e30, 1e30, 1e30]
  let reps = max(1, 6_000_000 div (n * k * m))
  for round in 0 ..< 9:
    for w in 0 ..< 3:
      setWideLanes([0, 4, 8][w])
      let t = getMonoTime()
      for r in 0 ..< reps: discard matmul(a, b)
      best[w] = min(best[w], float((getMonoTime() - t).inNanoseconds) / float(reps * n * k * m))
  echo dt, " | ", n, " | ", k, " | ", m, " | ", (if side: "on its side" else: "in rows"), " | ", best[0], " | ", best[1], " | ", best[2]

var dt = dtFloat64
for a in commandLineParams():
  if a == "float32": dt = dtFloat32
  elif a == "float64": dt = dtFloat64
  else:
    let side = a.endsWith("T")
    let p = a.strip(chars = {'T'}).split('x')
    run(parseInt(p[0]), parseInt(p[1]), parseInt(p[2]), side, dt)
