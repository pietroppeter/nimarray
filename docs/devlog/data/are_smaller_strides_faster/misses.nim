## One walk, once, for Valgrind's cachegrind to count the lines it fetches (misses.sh):
##   misses none N | rows N | columns N       a square of N x N float64, filled, then walked
##   misses stride S PASSES                   20000 items S apart, read PASSES times
## Prints where the block starts in its cache line, in items, and the sum.
import std/[os, strutils]

proc byRows(b: seq[float]; rows, cols: int): float =
  for r in 0 ..< rows:
    for c in 0 ..< cols: result += b[r * cols + c]

proc byColumns(b: seq[float]; rows, cols: int): float =
  for c in 0 ..< cols:
    for r in 0 ..< rows: result += b[r * cols + c]

proc everyNth(b: seq[float]; count, stride: int; before: float): float =
  ## Starts from the sum of the pass before, so that the compiler cannot run one pass and
  ## reuse its answer.
  result = before
  var at = 0
  for i in 0 ..< count:
    result += b[at]
    at += stride

let mode = paramStr(1)
var total = 0.0
var offset = 0
if mode == "stride":
  let s = parseInt(paramStr(2))
  var b = newSeq[float](20_000 * s)
  for i in 0 ..< b.len: b[i] = float(i mod 10)
  offset = (cast[int](addr b[0]) mod 64) div 8
  for pass in 0 ..< parseInt(paramStr(3)): total = everyNth(b, 20_000, s, total)
else:
  let n = parseInt(paramStr(2))
  var b = newSeq[float](n * n)
  for i in 0 ..< b.len: b[i] = float(i mod 10)
  offset = (cast[int](addr b[0]) mod 64) div 8
  if mode == "rows": total = byRows(b, n, n)
  elif mode == "columns": total = byColumns(b, n, n)
echo offset, " ", total
