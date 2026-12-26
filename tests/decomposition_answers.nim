## Answers to the tables of reference/decompositions/ that must pass and answers that must not, made from
## NumPy's own by hand. tests/test_decompositions.nim asks the judge about them on the three targets, and the
## post *When are two decompositions the same?* asks the checks of other projects.
import ../tools/[referee, decompositions]
when defined(nimony):
  import std/syncio

type
  Trial* = object
    ## An answer to one case: what was done to NumPy's, and what the judge must complain of (nothing when the
    ## answer is right).
    what*: string
    c*: RefCase
    got*: seq[RefArg]
    complaint*: string

proc caseOf*(function, label: string): RefCase =
  ## The case with this label; a program that asks for one that is not there stops.
  result = RefCase(function: "", label: "", tol: 0, whole: 0, args: @[],
                   expected: RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[]), answers: @[])
  for text in decompositionCases():
    let file = parseReference(text)
    if file.function == function:
      for c in file.cases:
        if c.label == label: result = c
  if result.function == "":
    echo "ERROR no case " & function & " " & label
    quit(1)

# the parts are read and written by row and column; `w` is how many floats a number takes
proc place(a: RefArray; i, j: int): int =
  let w = if isComplexDtype(a.dtype): 2 else: 1
  w * (i * a.shape[a.shape.len - 1] + j)

proc timesColumn(a: var RefArray; j: int; by: float) =
  let wide = isComplexDtype(a.dtype)
  for i in 0 ..< a.shape[0]:
    let p = place(a, i, j)
    a.f[p] = a.f[p] * by
    if wide: a.f[p + 1] = a.f[p + 1] * by

proc timesRow(a: var RefArray; i: int; by: float) =
  for j in 0 ..< a.shape[1]:
    let p = place(a, i, j)
    a.f[p] = a.f[p] * by

proc turnColumns(a: var RefArray; j, k: int; c, s: float) =
  ## Turns two columns towards each other: cosine `c`, sine `s`.
  for i in 0 ..< a.shape[0]:
    let x = a.f[place(a, i, j)]
    let y = a.f[place(a, i, k)]
    a.f[place(a, i, j)] = c * x - s * y
    a.f[place(a, i, k)] = s * x + c * y

proc transposed(a: RefArray): RefArray =
  result = a
  for i in 0 ..< a.shape[0]:
    for j in 0 ..< a.shape[1]: result.f[place(a, i, j)] = a.f[place(a, j, i)]

proc swapColumns(a: var RefArray; j, k: int) =
  for i in 0 ..< a.shape[0]:
    let x = a.f[place(a, i, j)]
    a.f[place(a, i, j)] = a.f[place(a, i, k)]
    a.f[place(a, i, k)] = x

proc gramSchmidt(a: RefArray): seq[RefArg] =
  ## The schoolbook way to a QR, one column after the other. It loses the right angles, not the product.
  ## The lengths are square roots, taken with Newton's steps: this file uses only arithmetic.
  let m = a.shape[0]
  let n = a.shape[1]
  var q = a
  var r = floatArray(a.dtype, @[n, n], @[])
  for k in 0 ..< n * n: r.f.add 0.0
  for j in 0 ..< n:
    for k in 0 ..< j:
      var along = 0.0
      for i in 0 ..< m: along = along + q.f[place(q, i, k)] * a.f[place(a, i, j)]
      r.f[place(r, k, j)] = along
    for k in 0 ..< j:
      for i in 0 ..< m:
        q.f[place(q, i, j)] = q.f[place(q, i, j)] - r.f[place(r, k, j)] * q.f[place(q, i, k)]
    var square = 0.0
    for i in 0 ..< m: square = square + q.f[place(q, i, j)] * q.f[place(q, i, j)]
    var length = if square > 1.0: square else: 1.0
    for step in 0 ..< 80: length = 0.5 * (length + square / length)
    r.f[place(r, j, j)] = length
    timesColumn(q, j, 1.0 / length)
  @[part("Q", q), part("R", r)]

proc rightAnswers*(): seq[Trial] =
  ## Other decompositions of the same tables, as right as NumPy's.
  result = @[]
  var c = caseOf("eigh", "random")
  var v = answer(c, "eigenvectors")
  for j in 0 ..< 10: timesColumn(v, 2 * j, -1.0)
  result.add Trial(what: "half of the vectors point the other way", c: c,
                   got: @[part("eigenvalues", answer(c, "eigenvalues")), part("eigenvectors", v)], complaint: "")
  c = caseOf("eigh", "ring-pairs")
  v = answer(c, "eigenvectors")
  turnColumns(v, 1, 2, 0.6, 0.8)
  result.add Trial(what: "two vectors with equal values, turned in their plane", c: c,
                   got: @[part("eigenvalues", answer(c, "eigenvalues")), part("eigenvectors", v)], complaint: "")
  c = caseOf("eigh", "identity")
  v = answer(c, "eigenvectors")
  turnColumns(v, 0, 1, 0.6, 0.8)
  turnColumns(v, 1, 2, 0.28, 0.96)
  turnColumns(v, 2, 3, 0.8, 0.6)
  result.add Trial(what: "other axes for the identity", c: c,
                   got: @[part("eigenvalues", answer(c, "eigenvalues")), part("eigenvectors", v)], complaint: "")
  c = caseOf("svd", "square")
  var u = answer(c, "U")
  var vh = answer(c, "Vh")
  timesColumn(u, 3, -1.0)
  timesRow(vh, 3, -1.0)
  result.add Trial(what: "a pair of vectors points the other way", c: c,
                   got: @[part("U", u), part("S", answer(c, "S")), part("Vh", vh)], complaint: "")
  c = caseOf("svd", "tall-full")
  u = answer(c, "U")
  turnColumns(u, 10, 20, 0.6, 0.8)
  result.add Trial(what: "the vectors beyond the last value, turned", c: c,
                   got: @[part("U", u), part("S", answer(c, "S")), part("Vh", answer(c, "Vh"))], complaint: "")
  c = caseOf("qr", "square-reduced")
  var q = answer(c, "Q")
  var r = answer(c, "R")
  timesColumn(q, 4, -1.0)
  timesRow(r, 4, -1.0)
  result.add Trial(what: "a column of Q and its row of R change sign", c: c, got: @[part("Q", q), part("R", r)], complaint: "")
  c = caseOf("eig", "random")
  v = answer(c, "eigenvectors")
  var values = answer(c, "eigenvalues")
  for i in 0 ..< v.shape[0]:            # a vector times i
    let p = place(v, i, 2)
    let x = v.f[p]
    v.f[p] = -v.f[p + 1]
    v.f[p + 1] = x
  result.add Trial(what: "a complex vector turned by a quarter", c: c,
                   got: @[part("eigenvalues", values), part("eigenvectors", v)], complaint: "")
  for k in 0 .. 1:
    let x = values.f[2 + k]
    values.f[2 + k] = values.f[8 + k]
    values.f[8 + k] = x
    for i in 0 ..< v.shape[0]:
      let y = v.f[place(v, i, 1) + k]
      v.f[place(v, i, 1) + k] = v.f[place(v, i, 4) + k]
      v.f[place(v, i, 4) + k] = y
  result.add Trial(what: "the pairs of a table that is not symmetric in another order", c: c,
                   got: @[part("eigenvalues", values), part("eigenvectors", v)], complaint: "")

proc wrongAnswers*(): seq[Trial] =
  ## Answers with one mistake each, all of them mistakes that a solver makes.
  const back = "the parts do not give the table back"
  const square = "the vectors are not of length one at right angles"
  result = @[]
  var c = caseOf("eigh", "random")
  let values = answer(c, "eigenvalues")
  let vectors = answer(c, "eigenvectors")
  let n = values.f.len
  result.add Trial(what: "the vectors in the rows, not in the columns", c: c,
                   got: @[part("eigenvalues", values), part("eigenvectors", transposed(vectors))], complaint: back)
  var w = values
  var v = vectors
  for k in 0 ..< n: w.f[k] = w.f[k] * 1.00000001
  result.add Trial(what: "values right to eight digits", c: c,
                   got: @[part("eigenvalues", w), part("eigenvectors", vectors)], complaint: "the values are not NumPy's")
  for k in 0 ..< v.f.len: v.f[k] = (v.f[k] + 134217728.0) - 134217728.0      # what is below 2^-26 is lost
  result.add Trial(what: "vectors computed with half the digits", c: c,
                   got: @[part("eigenvalues", values), part("eigenvectors", v)], complaint: square)
  w = values
  v = vectors
  w.f[0] = values.f[1]
  w.f[1] = values.f[0]
  swapColumns(v, 0, 1)
  result.add Trial(what: "two pairs in the wrong order", c: c,
                   got: @[part("eigenvalues", w), part("eigenvectors", v)], complaint: "the values are not in rising order")
  c = caseOf("eigh", "ring-pairs")
  v = answer(c, "eigenvectors")
  for i in 0 ..< v.shape[0]: v.f[place(v, i, 2)] = v.f[place(v, i, 1)]
  result.add Trial(what: "the same vector twice, for two equal values", c: c,
                   got: @[part("eigenvalues", answer(c, "eigenvalues")), part("eigenvectors", v)], complaint: square)
  c = caseOf("eigh", "tiny")
  v = answer(c, "eigenvectors")
  for i in 0 ..< v.shape[0]:
    for j in 0 ..< v.shape[1]: v.f[place(v, i, j)] = (if i == j: 1.0 else: 0.0)
  result.add Trial(what: "a tiny table taken for zeros: its axes as vectors", c: c,
                   got: @[part("eigenvalues", answer(c, "eigenvalues")), part("eigenvectors", v)], complaint: back)
  c = caseOf("eigh", "holds-nan")
  w = floatArray("float64", @[3], @[1.0, 1.0, 1.0])
  v = floatArray("float64", @[3, 3], @[1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0])
  result.add Trial(what: "plain numbers for a table that holds a NaN", c: c, got: @[part("eigenvalues", w), part("eigenvectors", v)],
                   complaint: "finite numbers for a table that holds a NaN or an infinity")

  c = caseOf("svd", "square")
  var u = answer(c, "U")
  var s = answer(c, "S")
  var vh = answer(c, "Vh")
  result.add Trial(what: "V where Vh should be", c: c,
                   got: @[part("U", u), part("S", s), part("Vh", transposed(vh))], complaint: back)
  timesColumn(u, 3, -1.0)
  result.add Trial(what: "one vector of a pair points the other way", c: c,
                   got: @[part("U", u), part("S", s), part("Vh", vh)], complaint: back)
  let last = s.f.len - 1
  u = answer(c, "U")
  timesColumn(u, last, -1.0)
  s.f[last] = -s.f[last]
  result.add Trial(what: "a singular value below zero", c: c,
                   got: @[part("U", u), part("S", s), part("Vh", vh)], complaint: "the values are not in falling order down to zero")
  # a table times its transpose has the squares of the values, and 1e-16 is lost beside 4
  c = caseOf("svd", "lauchli")
  s = answer(c, "S")
  for k in 1 ..< s.f.len: s.f[k] = 0.0
  result.add Trial(what: "singular values from the table times itself", c: c,
                   got: @[part("U", answer(c, "U")), part("S", s), part("Vh", answer(c, "Vh"))], complaint: back)

  c = caseOf("qr", "lauchli-reduced")
  result.add Trial(what: "a schoolbook Gram-Schmidt", c: c, got: gramSchmidt(arrayArg(c, "x")), complaint: square)
  c = caseOf("qr", "square-reduced")
  var r = answer(c, "R")
  r.f[place(r, 3, 1)] = 1.0e-17
  result.add Trial(what: "dust left under the diagonal of R", c: c,
                   got: @[part("Q", answer(c, "Q")), part("R", r)], complaint: "R is not zero under its diagonal")
  c = caseOf("cholesky", "random")
  var lower = answer(c, "L")
  timesColumn(lower, 2, -1.0)
  result.add Trial(what: "a column of L with the other sign", c: c, got: @[part("L", lower)],
                   complaint: "the diagonal of L is not positive")
  c = caseOf("cholesky", "a-negative-value")
  lower = floatArray("float64", @[2, 2], @[1.0, 0.0, 2.0, 0.0])
  result.add Trial(what: "an answer for a table that has none", c: c, got: @[part("L", lower)], complaint: "NumPy refuses this table")
  c = caseOf("cholesky", "hilbert")
  result.add Trial(what: "a refusal of a table that has an answer", c: c, got: @[refused()], complaint: "refused, and NumPy has an answer")

  const putBack = "put back, the answer does not give what was asked"
  const away = "the determinant is further away than roundings take it"
  c = caseOf("solve", "a-tiny-first-number")
  var x = answer(c, "out")
  x.f[0] = 0.0
  result.add Trial(what: "elimination that divides by a tiny first number", c: c, got: @[part("out", x)], complaint: putBack)
  c = caseOf("solve", "random")
  x = answer(c, "out")
  for k in 0 ..< x.f.len: x.f[k] = (x.f[k] + 134217728.0) - 134217728.0
  result.add Trial(what: "a solution with half the digits", c: c, got: @[part("out", x)], complaint: putBack)
  c = caseOf("inv", "random")
  result.add Trial(what: "an inverse on its side", c: c, got: @[part("out", transposed(answer(c, "out")))], complaint: putBack)
  c = caseOf("solve", "two-equal-rows")
  result.add Trial(what: "a solution where there is none", c: c, got: @[part("out", floatArray("float64", @[3], @[1.0, 1.0, 1.0]))],
                   complaint: "NumPy refuses this table")
  c = caseOf("det", "swap")
  result.add Trial(what: "a swap of rows that was not counted", c: c, got: @[part("out", floatArray("float64", @[], @[1.0]))], complaint: away)
  c = caseOf("det", "whole-numbers-no-inverse")
  result.add Trial(what: "a determinant that should be nothing", c: c, got: @[part("out", floatArray("float64", @[], @[1.0e-9]))], complaint: away)
  c = caseOf("slogdet", "random")
  x = answer(c, "logabsdet")
  x.f[0] = x.f[0] * 1.4426950408889634
  result.add Trial(what: "a logarithm in base two", c: c, got: @[part("sign", answer(c, "sign")), part("logabsdet", x)], complaint: away)

  c = caseOf("eig", "random")
  w = answer(c, "eigenvalues")
  v = answer(c, "eigenvectors")
  for k in 0 .. 1:
    w.f[2 + k] = w.f[k]
    for i in 0 ..< v.shape[0]: v.f[place(v, i, 1) + k] = v.f[place(v, i, 0) + k]
  result.add Trial(what: "a value and its vector given twice, another left out", c: c,
                   got: @[part("eigenvalues", w), part("eigenvectors", v)], complaint: "the values do not add up to the table's")
  v = answer(c, "eigenvectors")
  timesColumn(v, 5, 2.0)
  result.add Trial(what: "a vector of length two", c: c,
                   got: @[part("eigenvalues", answer(c, "eigenvalues")), part("eigenvectors", v)], complaint: "a vector is not of length one")
  # the same mistake in small: put back it is less than a rounding, because the table has numbers a billion billion times larger
  c = caseOf("eig", "roots-one-to-twenty")
  w = answer(c, "eigenvalues")
  var smallest = 0
  for k in 0 ..< w.shape[0]:
    if abs(w.f[2 * k]) < abs(w.f[2 * smallest]): smallest = k
  w.f[2 * smallest] = 0.0
  result.add Trial(what: "a small value taken for nothing beside large numbers", c: c,
                   got: @[part("eigenvalues", w), part("eigenvectors", answer(c, "eigenvectors"))],
                   complaint: "a value is further away than roundings of the table take it")
