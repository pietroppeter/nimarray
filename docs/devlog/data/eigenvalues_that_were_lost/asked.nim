## Three tables whose eigenvalues are known, for the post *Eigenvalues that were lost*, and what `eigvals` answers. Run by the page with the library as it is;
## `before.txt` is what it printed with the library before the step (`git worktree add /tmp/before dfa0e36`, then `nim r --path:/tmp/before/src asked.nim`).
import std/[strutils, math]
import nimarray

proc fromRoots*(roots: seq[float]): Array {.raises: ArrayError.} =
  ## The table whose eigenvalues are the roots of a polynomial: minus its coefficients in the first row, ones under the diagonal.
  var c = @[1.0]
  for r in roots:
    c.add 0.0
    for k in countdown(c.len - 1, 1): c[k] -= r * c[k - 1]
  let n = roots.len
  result = eye(n, k = -1)
  for k in 0 ..< n: result[0, k] = -c[k + 1]

proc twoTurns*(): Array {.raises: ArrayError.} =
  ## A turn that stretches ten billion times, and beside it one that shrinks as much.
  result = zeros([4, 4])
  result[0, 1] = -1e10
  result[1, 0] = 1e10
  result[2, 3] = -1e-10
  result[3, 2] = 1e-10

proc steepTriangle*(): Array {.raises: ArrayError.} =
  ## The eigenvalues of a triangle are the numbers on its diagonal: 1, 2 and 3.
  asarray([[1.0, 0.0, 0.0], [1e20, 2.0, 0.0], [1e30, 1e25, 3.0]])

proc shortly(x: float): string =
  if x == 0.0: "0"
  elif abs(x) >= 0.01 and abs(x) < 1000.0: formatFloat(x, ffDecimal, 2)
  else: formatFloat(x, ffScientific, 1)

proc answerOf*(a: Array): string {.raises: ArrayError.} =
  ## The eigenvalues in one line, the smallest real part first.
  let w = eigvals(a)
  let order = values(argsort(real(w) + 1e-3 * imag(w))).i
  let v = values(w).f
  var parts: seq[string] = @[]
  for k in order:
    var one = shortly(v[2 * k])
    if v[2 * k + 1] != 0.0: one = (if v[2 * k] == 0.0: "" else: one & (if v[2 * k + 1] < 0.0: " - " else: " + ")) &
        shortly(if v[2 * k] == 0.0: v[2 * k + 1] else: abs(v[2 * k + 1])) & "i"
    parts.add one
  parts.join(", ")

proc askAll*(): seq[string] {.raises: ArrayError.} =
  var twenty: seq[float] = @[]
  for k in 1 .. 20: twenty.add float(k)
  @[answerOf(fromRoots(twenty)), answerOf(steepTriangle()), answerOf(twoTurns())]

when isMainModule:
  for line in askAll(): echo line
