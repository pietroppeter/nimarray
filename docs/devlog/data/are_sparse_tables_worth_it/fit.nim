## The regression of regression.nim, taught the real tables that export.py wrote, on three kinds of table: narry's own array, the sparse one, and the one that keeps only
## positions. Run as fit <the folder>. Prints: table, kind, seconds, steps, the sum of the squares of what it learnt, the part of the rows it gets right.
import std/[monotimes, os, strutils, math]
import narry
import table, positions, regression
let folder = paramStr(1)
let only = if paramCount() > 1: paramStr(2) else: ""      # one table or one kind
proc read[T](name: string): seq[T] =
  let s = readFile(folder / name)
  result = newSeq[T](s.len div sizeof(T))
  copyMem(addr result[0], unsafeAddr s[0], s.len)
proc load(name: string): (SparseTable, Array) =
  let size = read[int64](name & ".size")
  (SparseTable(rows: int(size[0]), cols: int(size[1]), starts: read[int32](name & ".starts"), places: read[int32](name & ".places"), numbers: read[float](name & ".numbers")),
   asarray(read[int](name & ".y")))
proc full(s: SparseTable): Array =
  var o = newSeq[float](s.rows * s.cols)
  for i in 0 ..< s.rows:
    for n in s.starts[i] ..< s.starts[i + 1]: o[i * s.cols + int(s.places[n])] = s.numbers[n]
  reshape(asarray(o), [s.rows, s.cols])
proc learn[T](name, kind: string; X: T; y: Array) =
  if only.len > 0 and only notin [name, kind]: return
  var best = Inf
  var m: FittedLogisticRegression
  for round in 1 .. 3:
    let start = getMonoTime().ticks
    m = logisticRegression(alpha = 1.0).fit(X, y)
    best = min(best, float(getMonoTime().ticks - start) / 1e9)
    if best > 5: break
  echo name, " ", kind, " ", formatFloat(best, ffDecimal, 3), " ", m.nIter, " ", formatFloat(toFloat(sum(m.coef * m.coef)), ffDecimal, 6), " ", formatFloat(m.score(X, y), ffDecimal, 4)
block:
  let (s, y) = load("words4000")
  learn("words4000", "sparse", s, y)
  learn("words4000", "full", full(s), y)
block:
  let (s, y) = load("words")
  learn("words", "sparse", s, y)
block:
  let (s, y) = load("stays")
  learn("stays", "sparse", s, y)
  learn("stays", "positions", OneHot(rows: s.rows, cols: s.cols, categories: s.places.len div s.rows, places: s.places), y)
  learn("stays", "full", full(s), y)
