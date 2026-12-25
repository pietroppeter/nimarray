## Two plain ways to the eigenvalues and eigenvectors of a symmetric matrix, timed, for the plan of
## linear algebra: Jacobi's turns, and Householder's reduction followed by QL. A toy for the plan, not
## the library's `eigh`. Run by eigen.py, which asks NumPy the same.
import std/[math, monotimes, times, json, algorithm, sequtils]

type Square* = object          ## a square table, row after row
  n*: int
  at*: seq[float]

template `[]`(m: Square; i, j: int): float = m.at[i * m.n + j]
template `[]=`(m: var Square; i, j: int; x: float) = m.at[i * m.n + j] = x

proc sample*(n: int): Square =
  ## A symmetric table of numbers between -1 and 1, the same in eigen.py.
  result = Square(n: n, at: newSeq[float](n * n))
  var seed = 42'i64
  for i in 0 ..< n:
    for j in 0 .. i:
      seed = (seed * 16807) mod 2147483647
      let x = float(seed) / 2147483647.0 * 2.0 - 1.0
      result[i, j] = x
      result[j, i] = x

proc jacobi*(a: Square): (seq[float], Square) =
  ## Turns two axes at a time until nothing is left off the diagonal. Row k of the second answer is
  ## the vector of value k.
  var a = a
  let n = a.n
  var v = Square(n: n, at: newSeq[float](n * n))
  for i in 0 ..< n: v[i, i] = 1.0
  var all = 0.0
  for x in a.at: all += x * x
  for sweep in 1 .. 30:
    var off = 0.0
    for i in 0 ..< n:
      for j in 0 ..< i: off += a[i, j] * a[i, j]
    if off <= 1e-32 * all: break
    for p in 0 ..< n - 1:
      for q in p + 1 ..< n:
        if a[p, q] == 0.0: continue
        let theta = (a[q, q] - a[p, p]) / (2.0 * a[p, q])
        let t = (if theta < 0.0: -1.0 else: 1.0) / (abs(theta) + sqrt(theta * theta + 1.0))
        let c = 1.0 / sqrt(t * t + 1.0)
        let s = t * c
        for k in 0 ..< n:
          let (x, y) = (a[p, k], a[q, k])
          a[p, k] = c * x - s * y
          a[q, k] = s * x + c * y
        for k in 0 ..< n:
          let (x, y) = (a[k, p], a[k, q])
          a[k, p] = c * x - s * y
          a[k, q] = s * x + c * y
        for k in 0 ..< n:
          let (x, y) = (v[p, k], v[q, k])
          v[p, k] = c * x - s * y
          v[q, k] = s * x + c * y
        a[p, q] = 0.0                       # what the turn was for, without its rounding
        a[q, p] = 0.0
  (toSeq(0 ..< n).mapIt(a[it, it]), v)

proc householder*(a: Square): (seq[float], Square) =
  ## Mirrors make the table three diagonals wide, then QL with shifts removes the outer two.
  var a = a
  let n = a.n
  var d = newSeq[float](n)
  var e = newSeq[float](n)
  var q = Square(n: n, at: newSeq[float](n * n))      # row k is the image of axis k
  for i in 0 ..< n: q[i, i] = 1.0
  var u = newSeq[float](n)
  var p = newSeq[float](n)
  for k in 0 ..< n - 2:
    var norm = 0.0
    for i in k + 1 ..< n: norm += a[k, i] * a[k, i]
    norm = sqrt(norm)
    if norm == 0.0: continue
    let alpha = if a[k, k + 1] > 0.0: -norm else: norm
    for i in 0 .. k: u[i] = 0.0
    for i in k + 1 ..< n: u[i] = a[k, i]
    u[k + 1] -= alpha
    var size = 0.0
    for i in k + 1 ..< n: size += u[i] * u[i]
    if size == 0.0: continue
    # a = h a h with h = 1 - 2 u u' / size
    for i in 0 ..< n: p[i] = 0.0
    for i in k ..< n:
      var total = 0.0
      for j in k + 1 ..< n: total += a[i, j] * u[j]
      p[i] = 2.0 * total / size
    var both = 0.0
    for i in k + 1 ..< n: both += u[i] * p[i]
    both /= size
    for i in k ..< n: p[i] -= both * u[i]
    for i in k ..< n:
      let (x, y) = (u[i], p[i])
      for j in k ..< n: a[i, j] = a[i, j] - (x * p[j] + y * u[j])
    # the same mirror on the vectors
    for i in 0 ..< n: p[i] = 0.0
    for i in k + 1 ..< n:
      let x = u[i]
      for j in 0 ..< n: p[j] += x * q[i, j]
    for i in k + 1 ..< n:
      let x = 2.0 * u[i] / size
      for j in 0 ..< n: q[i, j] = q[i, j] - x * p[j]
  for i in 0 ..< n:
    d[i] = a[i, i]
    if i + 1 < n: e[i] = a[i, i + 1]
  for l in 0 ..< n:
    var turns = 0
    while true:
      var m = l
      while m < n - 1:
        let around = abs(d[m]) + abs(d[m + 1])
        if abs(e[m]) <= 2.3e-16 * around: break
        inc m
      if m == l: break
      inc turns
      doAssert turns < 60
      var g = (d[l + 1] - d[l]) / (2.0 * e[l])
      var r = hypot(g, 1.0)
      g = d[m] - d[l] + e[l] / (g + (if g < 0.0: -r else: r))
      var (s, c, shift) = (1.0, 1.0, 0.0)
      var stopped = false
      for i in countdown(m - 1, l):
        let f = s * e[i]
        let b = c * e[i]
        r = hypot(f, g)
        e[i + 1] = r
        if r == 0.0:
          d[i + 1] -= shift
          e[m] = 0.0
          stopped = true
          break
        s = f / r
        c = g / r
        g = d[i + 1] - shift
        r = (d[i] - g) * s + 2.0 * c * b
        shift = s * r
        d[i + 1] = g + shift
        g = c * r - b
        for k in 0 ..< n:
          let (x, y) = (q[i, k], q[i + 1, k])
          q[i, k] = c * x - s * y
          q[i + 1, k] = s * x + c * y
      if stopped: continue
      d[l] -= shift
      e[l] = g
      e[m] = 0.0
  (d, q)

proc inOrder(answer: (seq[float], Square)): (seq[float], Square) =
  let (d, v) = answer
  let order = toSeq(0 ..< d.len).sorted(proc (i, j: int): int = cmp(d[i], d[j]))
  result = (order.mapIt(d[it]), v)
  for k, i in order:
    for j in 0 ..< v.n: result[1][k, j] = v[i, j]

when isMainModule:
  var rows = newJArray()
  for n in [10, 50, 200, 500]:
    let a = sample(n)
    for (name, turns) in {"jacobi": 0, "householder": 1}:
      if name == "jacobi" and n > 200: continue
      var best = Inf
      var answer: (seq[float], Square)
      for time in 1 .. (if n < 200: 50 else: 3):
        let start = getMonoTime()
        answer = if turns == 0: jacobi(a) else: householder(a)
        best = min(best, float((getMonoTime() - start).inNanoseconds) / 1e6)
      let (values, vectors) = inOrder(answer)
      rows.add %*{"n": n, "way": name, "ms": best, "values": values,
                  "vectors": (if n <= 50: vectors.at else: newSeq[float]())}
  echo rows
