## Prints every bit of many thin products of floats that are not whole numbers, as sums of their bit patterns: built with
## the library before and after the step, the two outputs must be the same text (`measure.sh` compares them).
import nimarray
when defined(nimony): import std/syncio
include nimarray/compat/canfail

proc bits(a: Array): string {.canFail.} =
  ## The numbers of a float64 array, exactly: each as the sixteen hexadecimal digits of its bits would be long, so
  ## they are added up as whole numbers of 64 bits, each times its place.
  let whole = astype(a, dtFloat64)
  let flat = reshape(whole, @[size(whole)])
  var total = 0'u64
  for i in 0 ..< size(whole):
    total = total * 1099511628211'u64 + cast[uint64](toFloat(flat[i]))
  result = $total

proc main() {.canFail.} =
  let rng = randomState(7)
  for dt in [dtFloat64, dtFloat32]:
    for shape in [[1, 1], [2, 7], [3, 100], [4, 5], [5, 33], [7, 2], [8, 8], [9, 1], [13, 300], [100, 17], [1030, 6], [2100, 3], [50, 1500]]:
      let n = shape[0]
      let k = shape[1]
      let X = astype(rng.uniform(-1.0, 1.0, @[n, k]), dt)
      let F = copy(X.T).T
      let w = astype(rng.uniform(-1.0, 1.0, @[k]), dt)
      let g = astype(rng.uniform(-1.0, 1.0, @[n]), dt)
      var line = name(dt) & " " & $n & " " & $k
      for table in [X, F, X[_ | 2, _], flip(F, 1)]:
        line.add " " & bits(table ∙ w) & " " & bits(table.T ∙ g[0 ..< table.shape[0]]) & " " & bits(g[0 ..< table.shape[0]] ∙ table)
        for m in [2, 3, 6, 7]:
          line.add " " & bits(table ∙ astype(rng.uniform(-1.0, 1.0, @[k, m]), dt))
          line.add " " & bits(table.T ∙ astype(rng.uniform(-1.0, 1.0, @[table.shape[0], m]), dt))
      echo line

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: echo e.msg
else: main()
