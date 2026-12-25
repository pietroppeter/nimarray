## Solving a system of equations in plain Nim, on top of our own matrix product: the table is made a triangle 64 columns at a time, and what is
## left of it after each step is a product and a subtraction. For the post *What to borrow for speed*, to see how much of a LAPACK is the product
## under it. A trial, not the library's `solve`: it does not say when a table has no answer. `solve 200 500` prints a line `side width milliseconds`, the fastest run.
import std/[monotimes, strutils, os]
import nimarray/compat/rows
import ../a_product_that_fits_the_cache/product
when defined(amd64): import ../a_product_that_fits_the_cache/lanes

const Panel = 64

proc product(width, n, k, m: int; x, y, z: Row[float]) =
  when defined(amd64):
    if width == 8: blocksOfEight(n, k, m, x, y, z); return
    if width == 4: blocksOfFour(n, k, m, x, y, z); return
  plainBlocks(n, k, m, x, y, z)

{.push checks: off.}
proc solveInBlocks*(n: int; table, given: seq[float]; width: int): seq[float] =
  ## The x for which `table` times x is `given`. `table` is n by n, row after row.
  var a = table
  var b = given
  var left, right, part: seq[float]
  template at(r, c: int): untyped = a[r * n + c]
  var k = 0
  while k < n:
    let stop = min(k + Panel, n)
    for c in k ..< stop:                                    # a panel, a column at a time
      var best = c
      for r in c + 1 ..< n:
        if abs(at(r, c)) > abs(at(best, c)): best = r
      if best != c:                                         # the largest number comes up, with its whole row
        for j in 0 ..< n: swap(at(c, j), at(best, j))
        swap(b[c], b[best])
      for r in c + 1 ..< n:
        let f = at(r, c) / at(c, c)
        at(r, c) = f
        for j in c + 1 ..< stop: at(r, j) = at(r, j) - f * at(c, j)
    for c in k ..< stop:                                    # the rows beside the panel
      for r in c + 1 ..< stop:
        let f = at(r, c)
        for j in stop ..< n: at(r, j) = at(r, j) - f * at(c, j)
    let (steps, wide) = (stop - k, n - stop)
    right.setLen steps * wide
    for r in 0 ..< steps:
      for j in 0 ..< wide: right[r * wide + j] = at(k + r, stop + j)
    var r = stop
    while r < n:                                            # and the rest: a product, 96 rows of it at a time
      let rows = min(96, n - r)
      left.setLen rows * steps
      part.setLen rows * wide
      for i in 0 ..< rows:
        for j in 0 ..< steps: left[i * steps + j] = at(r + i, k + j)
      product(width, rows, steps, wide, rowOf(left), rowOf(right), rowToWrite(part))
      for i in 0 ..< rows:
        for j in 0 ..< wide: at(r + i, stop + j) = at(r + i, stop + j) - part[i * wide + j]
      r = r + rows
    k = stop
  for r in 0 ..< n:                                         # down one triangle and up the other
    for j in 0 ..< r: b[r] = b[r] - at(r, j) * b[j]
  for r in countdown(n - 1, 0):
    for j in r + 1 ..< n: b[r] = b[r] - at(r, j) * b[j]
    b[r] = b[r] / at(r, r)
  b
{.pop.}

when isMainModule:
  for side in commandLineParams():
    let n = parseInt(side)
    var a = newSeq[float](n * n)
    var b = newSeq[float](n)
    var seed = 42
    proc next(): float =
      seed = seed * 16807 mod 2147483647
      float(seed) / 2147483647.0 * 2.0 - 1.0
    for x in a.mitems: x = next()
    for x in b.mitems: x = next()
    for width in [2, 4, 8]:
      when defined(amd64):
        if not runs(if width == 8: hasEight elif width == 4: hasFour else: hasTwo): continue
      var (best, total, count) = (Inf, 0.0, 0)
      var x: seq[float]
      while count < 2 or (total < 200 and count < 1000):
        let start = getMonoTime().ticks
        x = solveInBlocks(n, a, b, width)
        let took = float(getMonoTime().ticks - start) / 1e6
        total += took
        inc count
        best = min(best, took)
      for r in 0 ..< n:                                      # the answer, put back
        var sum = -b[r]
        for c in 0 ..< n: sum += a[r * n + c] * x[c]
        doAssert abs(sum) < 1e-8, "not an answer"
      echo n, " ", width, " ", formatFloat(best, ffDecimal, 5)
