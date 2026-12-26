## Judges a decomposition: whether its parts are right for the table they came from, whatever signs
## and directions they chose (decision 0092; the post *When are two decompositions the same?*).
##
## NumPy's own numbers cannot be asked for: a vector may point either way, equal values leave the choice
## of a whole plane, and the last digits move with the processor. So `judge` asks what a
## decomposition must satisfy: the parts give the table back, the vectors have length one and stand
## at right angles, the values are in order and are NumPy's. Each distance is counted as LAPACK's own
## tests count it, in roundings: divided by the size of the table, the number of its rows or columns
## and the epsilon of its dtype, so one limit, `allowed`, serves every table.
##
## The tables are in reference/decompositions/, written by tools/decompositions.py. Like the referee,
## this compiles on the three targets and knows nothing of nimarray's arrays: a part is a `RefArray` and a name.
##
## `solve`, `inv`, `det` and `slogdet` have one right answer, but a table decides how many of its digits a program
## can get. `judge` puts a solution back, and counts what is left in roundings of the table and the solution; a determinant
## is compared with the exact one, by how far roundings of the table's numbers would move it. So are the eigenvalues of `eig`: put back,
## a wrong one passes when the table has numbers far larger than it.
from std/math import pow, ln, floor
import referee
import ../reference/decompositions/cholesky
import ../reference/decompositions/det
import ../reference/decompositions/eig
import ../reference/decompositions/eigh
import ../reference/decompositions/inv
import ../reference/decompositions/qr
import ../reference/decompositions/slogdet
import ../reference/decompositions/solve
import ../reference/decompositions/svd
import ../reference/decompositions/pinv
import ../reference/decompositions/matrix_rank

type
  Table* = object
    ## One table of a stack: row after row, the imaginary parts beside the real ones (zeros for
    ## real numbers).
    rows*, cols*: int
    re*, im*: seq[float]

  Finding* = object
    ## What `judge` found. The distances are in roundings: `back` is how far the parts are from
    ## giving the table back, `square` how far the vectors are from length one and right angles, `values` how far the
    ## eigenvalues or singular values are from NumPy's (for `eig`, from the exact ones, and their sums from the table's; for a determinant,
    ## from the exact one). `problems` says what is wrong.
    ok*: bool
    back*, square*, values*: float
    problems*: seq[string]

const allowed* = 30.0
  ## How many roundings a part may be away. Right answers stay below 3 on every table of reference/decompositions/.

proc decompositionCases*(): seq[string] =
  ## The text of each file of reference/decompositions/, for `parseReference`.
  @[eighCases, svdCases, qrCases, choleskyCases, eigCases, solveCases, invCases, detCases, slogdetCases]

proc singleAnswerCases*(): seq[string] =
  ## The cases of `pinv` and `matrix_rank`, which have one right answer each, `out`: they are compared with NumPy's.
  @[pinvCases, matrixRankCases]

proc part*(name: string; a: RefArray): RefArg =
  ## One part of an answer, such as `part("eigenvalues", ...)`.
  RefArg(name: name, kind: "array", arr: a, intValue: 0, floatValue: 0.0, imagValue: 0.0, boolValue: false, ints: @[], str: "")

proc refused*(): RefArg =
  ## The answer of a function that failed instead of answering.
  result = part("raises", RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[]))
  result.kind = "str"
  result.str = "ArrayError"

# ---------------------------------------------------------------------------------------------
# a little arithmetic on tables: slow, plain, and sharing nothing with the library it judges

proc newTable(rows, cols: int): Table =
  result = Table(rows: rows, cols: cols, re: @[], im: @[])
  var k = 0
  while k < rows * cols:
    result.re.add 0.0
    result.im.add 0.0
    k = k + 1

proc size(x: float): float = (if x < 0.0: -x else: x)

proc tableAt(a: RefArray; k, rows, cols: int): Table =
  ## The table number `k` of a stack, each `rows` by `cols`.
  result = newTable(rows, cols)
  let wide = isComplexDtype(a.dtype)
  let first = k * rows * cols
  var j = 0
  while j < rows * cols:
    if wide:
      result.re[j] = a.f[2 * (first + j)]
      result.im[j] = a.f[2 * (first + j) + 1]
    else:
      result.re[j] = a.f[first + j]
    j = j + 1

proc product(a, b: Table): Table =
  result = newTable(a.rows, b.cols)
  var i = 0
  while i < a.rows:
    var j = 0
    while j < b.cols:
      var re = 0.0
      var im = 0.0
      var k = 0
      while k < a.cols:
        let p = i * a.cols + k
        let q = k * b.cols + j
        re = re + (a.re[p] * b.re[q] - a.im[p] * b.im[q])
        im = im + (a.re[p] * b.im[q] + a.im[p] * b.re[q])
        k = k + 1
      result.re[i * b.cols + j] = re
      result.im[i * b.cols + j] = im
      j = j + 1
    i = i + 1

proc turnedOver(a: Table): Table =
  ## Rows for columns, and for complex numbers the conjugate.
  result = newTable(a.cols, a.rows)
  var i = 0
  while i < a.rows:
    var j = 0
    while j < a.cols:
      result.re[j * a.rows + i] = a.re[i * a.cols + j]
      result.im[j * a.rows + i] = -a.im[i * a.cols + j]
      j = j + 1
    i = i + 1

proc norm(a: Table): float =
  ## The largest sum of a column: how large a table is, without a square root. A complex number counts as the
  ## sum of its two parts.
  result = 0.0
  var j = 0
  while j < a.cols:
    var total = 0.0
    var i = 0
    while i < a.rows:
      total = total + size(a.re[i * a.cols + j]) + size(a.im[i * a.cols + j])
      i = i + 1
    if total > result or isNaN(total): result = total
    j = j + 1

proc apart(a, b: Table): float =
  ## The norm of the difference.
  var d = a
  var k = 0
  while k < d.re.len:
    d.re[k] = d.re[k] - b.re[k]
    d.im[k] = d.im[k] - b.im[k]
    k = k + 1
  result = norm(d)

proc largest(a, b: Table): float =
  ## The largest difference between two rows of values.
  result = 0.0
  var k = 0
  while k < a.re.len:
    let d = size(a.re[k] - b.re[k]) + size(a.im[k] - b.im[k])
    if d > result or isNaN(d): result = d
    k = k + 1

proc fromOne(v: Table): float =
  ## How far the columns of `v` are from length one and right angles: their products with each other should be ones on
  ## the diagonal and zeros elsewhere.
  var got = product(turnedOver(v), v)
  var k = 0
  while k < got.rows:
    got.re[k * got.cols + k] = got.re[k * got.cols + k] - 1.0
    k = k + 1
  result = norm(got)

proc oneColumn(a: Table; j: int): Table =
  result = newTable(a.rows, 1)
  var i = 0
  while i < a.rows:
    result.re[i] = a.re[i * a.cols + j]
    result.im[i] = a.im[i * a.cols + j]
    i = i + 1

proc columns(a: Table; first: int): Table =
  ## The first columns of a table.
  result = newTable(a.rows, first)
  var i = 0
  while i < a.rows:
    var j = 0
    while j < first:
      result.re[i * first + j] = a.re[i * a.cols + j]
      result.im[i * first + j] = a.im[i * a.cols + j]
      j = j + 1
    i = i + 1

proc rowsOf(a: Table; first: int): Table =
  ## The first rows of a table.
  result = newTable(first, a.cols)
  var k = 0
  while k < first * a.cols:
    result.re[k] = a.re[k]
    result.im[k] = a.im[k]
    k = k + 1

proc times(a, values: Table): Table =
  ## Every column of `a` times its value (`values` is one row).
  result = a
  var i = 0
  while i < a.rows:
    var j = 0
    while j < a.cols:
      let k = i * a.cols + j
      result.re[k] = a.re[k] * values.re[j] - a.im[k] * values.im[j]
      result.im[k] = a.re[k] * values.im[j] + a.im[k] * values.re[j]
      j = j + 1
    i = i + 1

proc scaled(a: Table; k: int): Table =
  ## Times two to the `k`: exact, and it keeps a sum of numbers near 1e300 from becoming infinite.
  result = a
  var j = 0
  while j < a.re.len:
    result.re[j] = scale2(a.re[j], k)
    result.im[j] = scale2(a.im[j], k)
    j = j + 1

proc powerNear(a: Table): int =
  ## The even `k` for which the largest number of `scaled(a, k)` is between 1 and 4; 0 for a table of zeros. Even, so that
  ## a Cholesky factor, as large as the table's square root, can be scaled by its half.
  var top = 0.0
  for x in a.re:
    if size(x) > top: top = size(x)
  for x in a.im:
    if size(x) > top: top = size(x)
  result = 0
  if top == 0.0: return
  while top >= 2.0:
    top = top / 2.0
    result = result - 1
  while top < 1.0:
    top = top * 2.0
    result = result + 1
  if result mod 2 != 0: result = result + 1

proc lowerHalf(a: Table): Table =
  ## The symmetric table that the lower half says: NumPy reads no more than that.
  result = a
  var i = 0
  while i < a.rows:
    result.im[i * a.cols + i] = 0.0
    var j = i + 1
    while j < a.cols:
      result.re[i * a.cols + j] = a.re[j * a.cols + i]
      result.im[i * a.cols + j] = -a.im[j * a.cols + i]
      j = j + 1
    i = i + 1

# ---------------------------------------------------------------------------------------------
# judging

proc allFinite(a: RefArray): bool =
  result = true
  for x in a.f:
    if x - x != 0.0: return false

proc roundings(distance, about: float; n: int; eps: float): float =
  ## A distance counted in roundings of a table of size `about` with `n` rows or columns. Nothing is
  ## a rounding of zero, so there any distance is too far.
  if distance == 0.0: result = 0.0
  elif about == 0.0 or isNaN(distance): result = farUlp
  else: result = distance / (about * float(n) * eps)

proc raise1(a: var float; b: float) =
  if b > a: a = b

proc wrong(f: var Finding; what: string) =
  f.ok = false
  for p in f.problems:
    if p == what: return
  f.problems.add what

proc partOf*(got: seq[RefArg]; name: string): RefArray =
  result = RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[])
  for g in got:
    if g.name == name: result = g.arr

proc inOrder(values: Table; upwards, fromZero: bool): bool =
  result = true
  var k = 0
  while k < values.cols:
    if fromZero and not (values.re[k] >= 0.0): return false
    if k > 0:
      if upwards and not (values.re[k - 1] <= values.re[k]): return false
      if not upwards and not (values.re[k - 1] >= values.re[k]): return false
    k = k + 1

proc isTriangle(a: Table; upper: bool): bool =
  ## Exact zeros on the other side of the diagonal.
  result = true
  var i = 0
  while i < a.rows:
    var j = 0
    while j < a.cols:
      let other = if upper: j < i else: j > i
      if other and (a.re[i * a.cols + j] != 0.0 or a.im[i * a.cols + j] != 0.0): return false
      j = j + 1
    i = i + 1

proc sums(a, values: Table): float =
  ## How far the sum of the values, and of their squares, are from the table's: the traces of `a` and of `a` times `a`.
  ## They find an eigenvalue that was given twice in place of another.
  result = 0.0
  let square = product(a, a)
  var re = 0.0
  var im = 0.0
  var re2 = 0.0
  var im2 = 0.0
  var k = 0
  while k < a.cols:
    let d = k * a.cols + k
    re = re + (values.re[k] - a.re[d])
    im = im + (values.im[k] - a.im[d])
    re2 = re2 + (values.re[k] * values.re[k] - values.im[k] * values.im[k] - square.re[d])
    im2 = im2 + (2.0 * values.re[k] * values.im[k] - square.im[d])
    k = k + 1
  let about = norm(a)
  result = size(re) + size(im)
  if about > 0.0: raise1(result, (size(re2) + size(im2)) / about)

proc fromExact(values, exact: Table; reach: seq[float]; n: int; eps: float): float =
  ## How far eigenvalues are from the exact ones, in roundings of the numbers of the table: `reach` says how far each moves with them. Each exact value, the surest first, takes the nearest
  ## that is left. One without an end to its reach (equal values that share a direction) is not asked for.
  result = 0.0
  var taken: seq[bool] = @[]
  var done: seq[bool] = @[]
  for k in 0 ..< n:
    taken.add false
    done.add false
  for turn in 0 ..< n:
    var sure = -1
    for k in 0 ..< n:
      if not done[k] and (sure < 0 or reach[k] < reach[sure]): sure = k
    done[sure] = true
    if reach[sure] - reach[sure] != 0.0: return
    var best = -1
    var distance = 0.0
    for k in 0 ..< n:
      if not taken[k]:
        let d = size(values.re[k] - exact.re[sure]) + size(values.im[k] - exact.im[sure])
        if best < 0 or d < distance:
          best = k
          distance = d
    taken[best] = true
    raise1(result, roundings(distance, reach[sure], n, eps))

proc inFloats(a: RefArray): RefArray =
  ## A table of whole numbers as floats.
  result = a
  if a.f.len == 0:
    result.dtype = "float64"
    for x in a.i: result.f.add float(x)

proc bound(c: RefCase; k, n: int; eps: float): float =
  ## How far roundings of the numbers of table `k` may move its determinant: beside the determinant, or, when that is
  ## zero, by itself.
  let none = answer(c, "exact_log2").f[k]
  let reach = answer(c, "exact_reach").f[k]
  if none - none != 0.0: result = float(max(n, 1)) * eps * pow(2.0, reach)
  else: result = float(max(n, 1)) * eps * max(reach, 1.0)

proc judgeDeterminant(c: RefCase; got: seq[RefArg]; n: int; eps: float; f: var Finding) =
  let sign = answer(c, "exact_sign")
  let power = answer(c, "exact_log2")
  let wide = isComplexDtype(sign.dtype)
  let first = partOf(got, (if c.function == "det": "out" else: "sign"))
  for k in 0 ..< power.f.len:
    let may = bound(c, k, n, eps)
    let log2 = power.f[k]
    let zero = log2 - log2 != 0.0
    var re = first.f[if wide: 2 * k else: k]
    var im = if wide: first.f[2 * k + 1] else: 0.0
    let sr = sign.f[if wide: 2 * k else: k]
    let si = if wide: sign.f[2 * k + 1] else: 0.0
    if c.function == "det":
      if zero:
        raise1(f.values, (size(re) + size(im)) / may)
      elif log2 > 1100.0:
        if re * sr != Inf: wrong(f, "a determinant too large for a float is infinite")
      elif log2 < -1100.0:
        if re != 0.0 or im != 0.0: wrong(f, "a determinant too small for a float is zero")
      else:
        let whole = floor(log2)
        let rest = pow(2.0, log2 - whole)
        re = scale2(re, -int(whole)) / rest
        im = scale2(im, -int(whole)) / rest
        raise1(f.values, (size(re - sr) + size(im - si)) / may)
    else:
      let log = partOf(got, "logabsdet").f[k]
      if zero:
        # either it was found to be nothing, or what is left is as small as roundings
        if re == 0.0 and im == 0.0:
          if log != -Inf: wrong(f, "the logarithm of nothing is minus infinity")
        else: raise1(f.values, pow(2.718281828459045, log) / may)
      else:
        raise1(f.values, (size(re - sr) + size(im - si)) / may)
        raise1(f.values, size(log - log2 * ln(2.0)) / (may + eps * size(log2)))

proc judgeSystem(c: RefCase; got: seq[RefArg]): Finding =
  ## `solve`, `inv`, `det` and `slogdet`.
  result = Finding(ok: true, back: 0.0, square: 0.0, values: 0.0, problems: @[])
  let solving = c.function == "solve"
  let x = arrayArg(c, (if solving: "x1" else: "x"))
  let failed = got.len == 1 and got[0].kind == "str"
  if not allFinite(x):
    if not failed and allFinite(partOf(got, "out")):
      wrong(result, "finite numbers for a table that holds a NaN or an infinity")
    return
  if answerText(c, "raises") != "":
    # without an inverse, but whether the last number to divide by is zero or a rounding is luck (`luck`): then an answer will
    # do too, if it gives back what was asked
    let lucky = answerText(c, "luck") != ""
    if not failed and not lucky: wrong(result, "NumPy refuses this table")
    if failed or not lucky: return
  if failed:
    wrong(result, "refused, and NumPy has an answer")
    return
  for want in c.answers:
    if want.name == "exact_sign" or want.name == "exact_log2" or want.name == "exact_reach": continue
    let g = partOf(got, want.name)
    if g.dtype != want.arr.dtype or g.shape != want.arr.shape or g.f.len != want.arr.f.len:
      wrong(result, want.name & " has another dtype or shape")
  if not result.ok: return
  let n = x.shape[x.shape.len - 1]
  if not solving and c.function != "inv":
    judgeDeterminant(c, got, n, (if isSingle(x.dtype): scale2(1.0, -23) else: scale2(1.0, -52)), result)
    if not (result.values <= allowed): wrong(result, "the determinant is further away than roundings take it")
    return
  let y = partOf(got, "out")
  if not allFinite(y):
    wrong(result, "out holds a NaN or an infinity")
    return
  if y.f.len == 0: return
  let eps = if isSingle(y.dtype): scale2(1.0, -23) else: scale2(1.0, -52)
  let b = if solving: arrayArg(c, "x2") else: x
  let one = solving and b.shape.len == 1
  let m = if one: 1 else: y.shape[y.shape.len - 1]
  let xw = if isComplexDtype(x.dtype): 2 else: 1
  let yw = if isComplexDtype(y.dtype): 2 else: 1
  let bw = if isComplexDtype(b.dtype): 2 else: 1
  let known = if x.f.len > 0: x.f.len div (n * n * xw) else: x.i.len div (n * n)
  let sides = if b.f.len > 0: b.f.len div (n * m * bw) else: b.i.len div (n * m)
  for k in 0 ..< y.f.len div (n * m * yw):
    var a = tableAt(inFloats(x), k mod known, n, n)
    let shift = powerNear(a)
    a = scaled(a, shift)
    let s = scaled(tableAt(y, k, n, m), -shift)
    let back = product(a, s)
    for j in 0 ..< m:
      var want = newTable(n, 1)
      if solving: want = oneColumn(tableAt(inFloats(b), k mod sides, n, m), j)
      else: want.re[j] = 1.0
      raise1(result.back, roundings(apart(oneColumn(back, j), want), norm(a) * norm(oneColumn(s, j)), n, eps))
  if not (result.back <= allowed): wrong(result, "put back, the answer does not give what was asked")

proc judge*(c: RefCase; got: seq[RefArg]): Finding =
  ## Whether `got`, the parts by their names, is a decomposition of the table of `c`. The names are the standard's:
  ## `eigenvalues` and `eigenvectors`, `U`, `S` and `Vh`, `Q` and `R`; and `L` for `cholesky`, also when the upper one was asked for.
  ## A function that failed answers `@[refused()]`.
  if c.function == "solve" or c.function == "inv" or c.function == "det" or c.function == "slogdet":
    return judgeSystem(c, got)
  result = Finding(ok: true, back: 0.0, square: 0.0, values: 0.0, problems: @[])
  let x = arrayArg(c, "x")
  let failed = got.len == 1 and got[0].kind == "str"
  if not allFinite(x):
    # NumPy fails for `svd` and `eig` and gives NaN for the others: either will do, a plain number will not
    var plain = not failed
    for g in got:
      if g.kind == "array" and not allFinite(g.arr): plain = false
    if plain: wrong(result, "finite numbers for a table that holds a NaN or an infinity")
    return
  if answerText(c, "raises") != "":
    if not failed: wrong(result, "NumPy refuses this table")
    return
  if failed:
    wrong(result, "refused, and NumPy has an answer")
    return
  for want in c.answers:
    if want.name == "exact_eigenvalues" or want.name == "exact_reach": continue
    let g = partOf(got, want.name)
    if g.dtype != want.arr.dtype or g.shape != want.arr.shape or g.f.len != want.arr.f.len:
      wrong(result, want.name & " has another dtype or shape")
    elif not allFinite(g):
      wrong(result, want.name & " holds a NaN or an infinity")
  if not result.ok: return

  let nd = x.shape.len
  let m = x.shape[nd - 2]
  let n = x.shape[nd - 1]
  let small = if m < n: m else: n
  let large = if m < n: n else: m
  let eps = if isSingle(x.dtype): scale2(1.0, -23) else: scale2(1.0, -52)
  var tables = 1
  for k in 0 ..< nd - 2: tables = tables * x.shape[k]
  for k in 0 ..< tables:
    var a = tableAt(x, k, m, n)
    let shift = powerNear(a)                    # everything as large as the table is scaled with it
    a = scaled(a, shift)
    if c.function == "eigh" or c.function == "eig":
      let values = scaled(tableAt(partOf(got, "eigenvalues"), k, 1, n), shift)
      let v = tableAt(partOf(got, "eigenvectors"), k, n, n)
      if c.function == "eigh":
        let numpys = scaled(tableAt(answer(c, "eigenvalues"), k, 1, n), shift)
        a = lowerHalf(a)
        if not inOrder(values, true, false): wrong(result, "the values are not in rising order")
        raise1(result.back, roundings(apart(product(times(v, values), turnedOver(v)), a), norm(a), n, eps))
        raise1(result.square, roundings(fromOne(v), 1.0, n, eps))
        raise1(result.values, roundings(largest(values, numpys), norm(a), n, eps))
      else:
        raise1(result.back, roundings(apart(product(a, v), times(v, values)), norm(a), n, eps))
        for j in 0 ..< n:
          raise1(result.square, roundings(fromOne(oneColumn(v, j)), 1.0, n, eps))
        raise1(result.values, roundings(sums(a, values), norm(a), n, eps))
        if not (result.values <= allowed): wrong(result, "the values do not add up to the table's")
        # the two above count beside the largest number of the table, and an eigenvalue may be far smaller
        var reach: seq[float] = @[]
        for j in 0 ..< n: reach.add scale2(answer(c, "exact_reach").f[k * n + j], shift)
        raise1(result.values, fromExact(values, scaled(tableAt(answer(c, "exact_eigenvalues"), k, 1, n), shift), reach, n, eps))
    elif c.function == "svd":
      let uShape = partOf(got, "U").shape
      let vShape = partOf(got, "Vh").shape
      let u = tableAt(partOf(got, "U"), k, m, uShape[nd - 1])
      let vh = tableAt(partOf(got, "Vh"), k, vShape[nd - 2], n)
      let s = scaled(tableAt(partOf(got, "S"), k, 1, small), shift)
      let numpys = scaled(tableAt(answer(c, "S"), k, 1, small), shift)
      if not inOrder(s, false, true): wrong(result, "the values are not in falling order down to zero")
      raise1(result.back, roundings(apart(product(times(columns(u, small), s), rowsOf(vh, small)), a), norm(a), large, eps))
      raise1(result.square, roundings(fromOne(u), 1.0, m, eps))
      raise1(result.square, roundings(fromOne(turnedOver(vh)), 1.0, n, eps))
      raise1(result.values, roundings(largest(s, numpys), norm(a), large, eps))
    elif c.function == "qr":
      let inner = partOf(got, "Q").shape[nd - 1]
      let q = tableAt(partOf(got, "Q"), k, m, inner)
      let r = scaled(tableAt(partOf(got, "R"), k, inner, n), shift)
      if not isTriangle(r, true): wrong(result, "R is not zero under its diagonal")
      raise1(result.back, roundings(apart(product(q, r), a), norm(a), large, eps))
      raise1(result.square, roundings(fromOne(q), 1.0, m, eps))
    elif c.function == "cholesky":
      let upper = arg(c, "upper").boolValue
      var factor = tableAt(partOf(got, "L"), k, n, n)
      if not isTriangle(factor, upper): wrong(result, "L is not zero on the other side of its diagonal")
      for j in 0 ..< n:
        if not (factor.re[j * n + j] > 0.0) or factor.im[j * n + j] != 0.0:
          wrong(result, "the diagonal of L is not positive")
      if upper: factor = turnedOver(factor)
      factor = scaled(factor, shift div 2)      # the factor is as large as the square root of the table
      a = lowerHalf(a)
      raise1(result.back, roundings(apart(product(factor, turnedOver(factor)), a), norm(a), n, eps))
    else:
      wrong(result, "no way to judge " & c.function)
  if not (result.back <= allowed): wrong(result, "the parts do not give the table back")
  if not (result.square <= allowed):
    wrong(result, if c.function == "eig": "a vector is not of length one" else: "the vectors are not of length one at right angles")
  if not (result.values <= allowed):
    wrong(result, if c.function == "eig": "a value is further away than roundings of the table take it" else: "the values are not NumPy's")
