## Ways to solve a lower triangle with what a program can call, tried before one was chosen: how far each is from the exact answer on the cases of
## reference/scipy/linalg.nim (in roundings, ours/SciPy's), then microseconds by size and right sides. ways.txt is what it printed.
import std/[times, strutils]
import nimarray except solveTriangular, choSolve
import ../../../../tools/referee
import ../../../../reference/scipy/linalg as theirs
import ../../../../tests/answers

proc rowsDown(l, b: Array): Array =         # a row at a time, in its place
  result = copy(b)
  for r in 0 ..< shape(l)[0]:
    result[r, _] = (result[r, _] - l[r, 0 ..< r] ∙ result[0 ..< r, _]) / l[r, r]

proc halves(l, b: Array; few: int; how: int): Array =
  let n = shape(l)[0]
  if n <= few:
    if how == 0: return b / l[0, 0]
    elif how == 1: return rowsDown(l, b)
    else: return solve(l, b)
  let h = n div 2
  let x = halves(l[0 ..< h, 0 ..< h], b[0 ..< h, _], few, how)
  result = concat([x, halves(l[h .. _, h .. _], b[h .. _, _] - l[h .. _, 0 ..< h] ∙ x, few, how)], axis = 0)

proc wayOf(k: int; l, b: Array): Array =
  case k
  of 0: rowsDown(l, b)
  of 1: halves(l, b, 1, 0)
  of 2: halves(l, b, 16, 1)
  of 3: halves(l, b, 16, 2)
  of 4: halves(l, b, 32, 2)
  else: solve(l, b)

const ways = ["a row at a time, in its place", "halves, down to one row", "halves, 16 rows at a time in their place",
  "halves, solve for 16 rows", "halves, solve for 32 rows", "solve"]

let file = parseReference(linalgCases)
for k in 0 .. 5:
  var line = ""
  for c in file.cases:
    if c.function != "solveTriangular" or answerText(c, "refused") == "yes": continue
    var trans = 0; var lower, ones = false
    for a in c.args:
      if a.name == "trans": trans = a.intValue
      if a.name == "lower": lower = a.boolValue
      if a.name == "unitDiagonal": ones = a.boolValue
    var a = given(c, "a", bkCpu); var b = astype(given(c, "b", bkCpu), dtype(wanted(c, "x", bkCpu)))
    if size(b) == 0 or ones: continue
    a = if lower: tril(a) else: triu(a)
    if trans > 0: (a = a.T; lower = not lower)
    if trans == 2: a = conj(a)
    if ndim(b) == 1: b = expandDims(b, axis = 1)
    if not lower: (a = flip(a); b = flip(b, axis = 0))
    var x = wayOf(k, a, b)
    if not lower: x = flip(x, axis = 0)
    let e = wanted(c, "exact", bkCpu)
    let eps = if dtype(x) == dtFloat32: 1.19e-7 else: 2.22e-16
    let off = toFloat(max(abs(reshape(x, shape(e)) - e) / wanted(c, "reach", bkCpu))) / eps
    let his = toFloat(max(abs(wanted(c, "x", bkCpu) - e) / wanted(c, "reach", bkCpu))) / eps
    line.add c.label[0 ..< min(c.label.len,14)] & " " & formatFloat(off, ffDecimal, 1) & "/" & formatFloat(his, ffDecimal, 1) & "  "
  echo ways[k], ": ", line
for (n, m) in [(5,1),(10, 1), (50, 1), (200, 1), (200, 200), (1000, 1)]:
  let rng = randomState(1)
  let l = tril(randomSample(rng, [n, n])) + float(n) * eye(n)
  let b = randomSample(rng, [n, m])
  var line = $n & " " & $m
  for k in 0 .. 5:
    var best = 1e9
    for rep in 0 ..< (if n > 500: 3 else: 12):
      let t = cpuTime(); let inner = if n <= 50: 50 else: 1
      for i in 0 ..< inner: discard wayOf(k, l, b)
      best = min(best, (cpuTime() - t) / float(inner))
    line.add "  " & formatFloat(best * 1e6, ffDecimal, 1)
  echo line
