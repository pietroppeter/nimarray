## One NaN among numbers, in every place where a loop could lose it: the first, the last, both sides of the end of a block.
## A largest, a sum and a product hand it on, a sort puts it last, `argmax` finds where it is, and a product of tables
## carries it to the right row even when it is multiplied by zero, which a shortcut would skip. On every backend. The post
## *Not a number, a biography* says why each is what it is.
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc count(a: Array): int {.canFail.} = toInt(sum(isnan(a)))

proc checkRow(n, place: int; dtype: DType; backend: Backend) {.canFail.} =
  ## A row of n numbers with a NaN in one place.
  let v = copy(astype(arange(n, backend = backend) % 7 - 3, dtype))
  v[place] = NaN
  let nothing = zeros(@[n], dtype, backend)
  assert count(v) == 1 and toInt(sum(v == v)) == n - 1
  assert count(max(v)) == 1 and count(min(v)) == 1 and count(sum(v)) == 1 and count(mean(v)) == 1
  assert toInt(argmax(v)) == place and toInt(argmin(v)) == place
  assert toInt(argsort(v)[n - 1]) == place
  let ordered = sort(v)
  assert count(ordered) == 1 and count(ordered[n - 1]) == 1
  assert toBool(all(ordered[0 ..< max(n - 2, 0)] <= ordered[1 ..< max(n - 1, 1)]))
  assert count(maximum(v, nothing)) == 1 and count(minimum(nothing, v)) == 1 and count(clip(v, -1.0, 1.0)) == 1
  assert count(v * 0.0) == 1 and count(v - v) == 1 and count(sign(v)) == 1
  assert count(cumulativeSum(v)) == n - place
  assert count(v ∙ nothing) == 1                      # 0 times NaN is NaN
  # from a set, every NaN comes back; the numbers come once
  assert count(uniqueValues(concat([v, v]))) == 2

proc checkTable(rows, steps, columns: int; dtype: DType; backend: Backend) {.canFail.} =
  ## A NaN, and an infinity, in a corner and in the middle of a table that is multiplied by zeros.
  for (i, j) in [(0, 0), (rows - 1, steps - 1), (rows div 2, steps div 2)]:
    let x = zeros(@[rows, steps], dtype, backend)
    x[i, j] = NaN
    let across = x ∙ zeros(@[steps, columns], dtype, backend)
    assert count(across) == columns and count(across[i]) == columns
    let y = zeros(@[steps, columns], dtype, backend)
    y[j, columns - 1] = inf
    let down = zeros(@[rows, steps], dtype, backend) ∙ y
    assert count(down) == rows and count(down[_, columns - 1]) == rows

proc main() {.canFail.} =
  for backend in Backend:
    for dtype in [dtFloat64, dtFloat32]:
      if not held(dtype, backend): continue
      for n in [1, 2, 3, 8, 9, 17]:
        for place in 0 ..< n: checkRow(n, place, dtype, backend)
      for n in [127, 128, 129, 257, 8193]:
        for place in [0, 1, 63, 126, n - 2, n - 1]: checkRow(n, place, dtype, backend)
      checkTable(6, 8, 8, dtype, backend)
      checkTable(13, 257, 17, dtype, backend)

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: assert false, e.msg
else: main()
