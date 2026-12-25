## Runs the three candidates on SciPy's questions and compares: the same bits, or how far.
import std/[assertions, math]
import nimarray
import roots, orbits, gamma, questions, expected
import ../../../../tools/referee

include nimarray/compat/canfail

when defined(nimony):
  import std/syncio

proc toArray(a: RefArray): Array {.canFail.} =
  var ok = true
  var v = emptyValues(dtypeNamed(a.dtype, ok), a.shape)
  v.f = a.f
  v.i = a.i
  v.u = a.u
  result = asarray(v)

type Book = object
  cases: seq[RefCase]

proc answer(book: Book; name: string): Array {.canFail.} =
  result = asarray(0.0)
  for c in book.cases:
    if c.label == name: return toArray(c.expected)
  assert false

proc given(book: Book; name, argument: string): Array {.canFail.} =
  result = asarray(0.0)
  for c in book.cases:
    if c.label == name:
      for a in c.args:
        if a.name == argument: return toArray(a.arr)
  assert false

proc apart*(got, wanted: Array): tuple[same, all: int; most: float] {.canFail.} =
  ## How many items are the same (a NaN is the same as a NaN), and the largest relative distance of the others.
  assert shape(got) == shape(wanted)
  let same = got == wanted or (got != got and wanted != wanted)
  let off = where(same, asarray(0.0), abs(astype(got, dtFloat64) - astype(wanted, dtFloat64)) / abs(astype(wanted, dtFloat64)))
  result = (toInt(countNonzero(same)), size(got), toFloat(max(off)))

proc figures(x: float): string =
  # one digit and a power of ten: the same text on the three targets
  if x == 0: return "0"
  if x != x: return "nan"
  var e = 0
  var y = x
  while y < 1:
    y = y * 10
    e = e - 1
  while y >= 10:
    y = y / 10
    e = e + 1
  result = $int(y + 0.5) & "e" & $e

proc line(name: string; got, wanted: Array) {.canFail.} =
  if shape(got) != shape(wanted):
    echo name & " | shapes differ: " & $shape(got) & " and SciPy " & $shape(wanted)
    return
  let r = apart(got, wanted)
  echo name & " | " & $r.same & " of " & $r.all & " the same bits | " & figures(r.most)

proc checkRoots(book: Book; name: string; r: Roots) {.canFail.} =
  line name & " success", r.success, answer(book, name & "/success")
  line name & " status", r.status, answer(book, name & "/status")
  line name & " x", r.x, answer(book, name & "/x")
  line name & " f_x", r.fX, answer(book, name & "/f_x")
  line name & " nfev", r.nfev, answer(book, name & "/nfev")
  line name & " nit", r.nit, answer(book, name & "/nit")
  line name & " left", r.left, answer(book, name & "/left")
  line name & " right", r.right, answer(book, name & "/right")
  line name & " f_left", r.fLeft, answer(book, name & "/f_left")
  line name & " f_right", r.fRight, answer(book, name & "/f_right")

proc checkWalk(book: Book; name: string; w: Walk) {.canFail.} =
  line name & " nfev", asarray(w.nfev), answer(book, name & "/nfev")
  line name & " t", w.t, answer(book, name & "/t")
  let want = answer(book, name & "/y")
  if shape(w.y) == shape(want): echo name & " y | farthest from SciPy's | " & figures(toFloat(max(abs(w.y - want))))

proc main() {.canFail.} =
  let book = Book(cases: parseReference(expectedCases).cases)
  assert book.cases.len > 0
  let c = asarray(@[@[3.0, 4.0, 5.0], @[-0.5, 100.0, NaN]])
  checkRoots book, "cubic", findRoot(cubic, asarray(0.0), asarray(@[@[3.0], @[4.0]]), @[c])
  let e = asarray(@[0.0167, 0.2056, 0.5, 0.9, 0.967])
  let M = linspace(0.05, 3.1, 40)[_, newaxis]
  checkRoots book, "kepler", findRoot(kepler, asarray(0.0), asarray(PI), @[M, e])

  checkWalk book, "eight", solveIvp(threeBodies, 0.0, 6.32591398, eight())
  checkWalk book, "eight-close", solveIvp(threeBodies, 0.0, 6.32591398, eight(), rtol = 1e-9, atol = 1e-12)
  let start = asarray(@[10.0, 5.0])
  checkWalk book, "foxes", solveIvp(foxes, 0.0, 15.0, start, rtol = 1e-6, atol = 1e-9)
  let at = given(book, "foxes-at/y", "at")
  let w = solveIvp(foxes, 0.0, 15.0, start, rtol = 1e-6, atol = 1e-9, at = toFloats(at))
  line "foxes-at y", w.y, answer(book, "foxes-at/y")

  line "gammaln", gammaln(given(book, "gammaln", "x")), answer(book, "gammaln")
  let x = given(book, "cdf", "x")
  let a = given(book, "cdf", "a")
  line "pdf", gammaPdf(x, a), answer(book, "pdf")
  line "cdf", gammainc(a, x), answer(book, "cdf")
  line "cdf in a loop", gammaincLoop(a, x), answer(book, "cdf")
  line "ppf", gammaPpf(given(book, "ppf", "q"), a), answer(book, "ppf")

try: main()
except ArrayError as e: echo "ERROR " & e.msg
