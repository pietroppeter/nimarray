## `scipy.optimize.elementwise`, written with narry (examples/scipy/elementwise.nim), beside SciPy's
## answers (reference/scipy/elementwise.nim, written by tools/fits.py): every answer of every case is the
## same bits, also why a search ended and how often it asked. Where the function has a `sin` or an `exp`,
## which differ in the last digit from one target to another, the places are as near as the rounding of
## the function lets them be, and how often it asked may differ by a little.
import std/assertions
import narry
import narry/defaults
import ../examples/scipy/elementwise
import ../reference/scipy/elementwise as answers
import ../tools/referee
import ../tools/conformance


when defined(nimony):
  import std/syncio

proc cubic(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = x * x * x - 2 * x - args[0]
proc line(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = x - args[0]
proc bump(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = x * x + args[0]
proc inverse(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = 1 / x - args[0]
proc parabola(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = (x - args[0]) * (x - args[0]) + 2
proc quartic(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = x * x * x * x - args[0] * x * x + x
proc slide(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = x * args[0]
proc kepler(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = x - args[1] * sin(x) - args[0]
proc chain(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = exp(x) - args[0] * x

proc ask(name: string; x: Array; args: seq[Array]): Array {.raises: ArrayError.} =
  case name
  of "cubic": cubic(x, args)
  of "line": line(x, args)
  of "bump": bump(x, args)
  of "inverse": inverse(x, args)
  of "parabola": parabola(x, args)
  of "quartic": quartic(x, args)
  of "slide": slide(x, args)
  of "kepler": kepler(x, args)
  else: chain(x, args)

proc given(c: RefCase; name: string; backend: Backend): Array {.raises: ArrayError.} =
  if not hasArg(c, name): return notGiven()
  var ok = true
  result = asarray(toValues(arrayArg(c, name), ok), backend)
  assert ok

proc toRef(v: Values): RefArray =
  RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

type Tally = object
  answers, items, moved: int   ## how much was compared, and how many items are not SciPy's bits
  asked: int                   ## the largest difference in how often a function was asked
  far: float                   ## the largest distance of a place from SciPy's, in parts of its size

proc says(t: var Tally; c: RefCase; name: string; got: Array) {.raises: ArrayError.} =
  let a = toRef(values(got))
  let b = answer(c, name)
  if a.dtype != b.dtype or a.shape != b.shape:
    echo "ERROR " & c.function & " " & c.label & " " & name & ": " & a.dtype & " " & $a.shape & ", and SciPy " & b.dtype & " " & $b.shape
    assert false
  let f = arg(c, "f").str
  let exact = f != "kepler" and f != "chain"
  var wrong = 0
  t.answers = t.answers + 1
  t.items = t.items + a.f.len + a.i.len
  for k in 0 ..< a.f.len:
    if sameBits(a.f[k], b.f[k]): continue
    t.moved = t.moved + 1
    let far = abs(a.f[k] - b.f[k]) / abs(b.f[k])
    # a search that ends on the answer itself leaves the other end where it was, near or far: for the
    # two that find, only the answer is compared
    let place = if c.function == "findRoot" or c.function == "findMinimum": name == "x" else: name in ["left", "middle", "right"]
    if place and not exact:
      if far > t.far: t.far = far
      # where a function is lowest it is flat: half of the digits are all it can tell
      if far <= (if c.function == "findMinimum": 1e-7 else: 1e-14): continue
    elif not exact: continue    # beside a root the function is nothing but rounding
    wrong = wrong + 1
  for k in 0 ..< a.i.len:
    if a.i[k] == b.i[k]: continue
    t.moved = t.moved + 1
    let apart = abs(int(a.i[k] - b.i[k]))
    if apart > t.asked: t.asked = apart
    if exact or apart > 2 or name == "status" or name == "success": wrong = wrong + 1
  if wrong > 0:
    echo "ERROR " & c.function & " " & c.label & " " & name & ": " & $wrong & " items are not SciPy's"
    assert false

proc saysRest(t: var Tally; c: RefCase; success, status, nfev, nit: Array) {.raises: ArrayError.} =
  says(t, c, "success", success)
  says(t, c, "status", status)
  says(t, c, "nfev", nfev)
  says(t, c, "nit", nit)

proc saysBetween(t: var Tally; c: RefCase; bracket, f: Between) {.raises: ArrayError.} =
  says(t, c, "left", bracket.left)
  says(t, c, "right", bracket.right)
  says(t, c, "fLeft", f.left)
  says(t, c, "fRight", f.right)

proc saysAround(t: var Tally; c: RefCase; bracket, f: Around) {.raises: ArrayError.} =
  says(t, c, "left", bracket.left)
  says(t, c, "middle", bracket.middle)
  says(t, c, "right", bracket.right)
  says(t, c, "fLeft", f.left)
  says(t, c, "fMiddle", f.middle)
  says(t, c, "fRight", f.right)

proc number(c: RefCase; name: string; other: float): float =
  if hasArg(c, name): arg(c, name).floatValue else: other

proc run(t: var Tally; c: RefCase; backend: Backend) {.raises: ArrayError.} =
  let name = arg(c, "f").str
  proc f(x: Array; args: seq[Array]): Array {.closure, raises: ArrayError.} = ask(name, x, args)
  var args: seq[Array] = @[]
  for k in ["arg0", "arg1"]:
    if hasArg(c, k): args.add given(c, k, backend)
  let near = tolerances(number(c, "xatol", NaN), number(c, "xrtol", NaN), number(c, "fatol", NaN), number(c, "frtol", NaN))
  let steps = if hasArg(c, "maxiter"): arg(c, "maxiter").intValue else: -1
  let stopAfter = if hasArg(c, "stopAfter"): arg(c, "stopAfter").intValue else: 0
  var seen = 0
  case c.function
  of "findRoot":
    let init: Between = (left: given(c, "left", backend), right: given(c, "right", backend))
    proc watch(r: Found[Between]): bool {.closure, raises: ArrayError.} =
      seen = seen + 1
      assert shape(r.x) == answer(c, "x").shape
      result = seen == stopAfter
    let r = if stopAfter > 0: findRoot(f, init, args, near, steps, callback = watch) else: findRoot(f, init, args, near, steps)
    says(t, c, "x", r.x)
    says(t, c, "fX", r.fX)
    saysRest(t, c, r.success, r.status, r.nfev, r.nit)
    saysBetween(t, c, r.bracket, r.fBracket)
  of "findMinimum":
    let init: Around = (left: given(c, "left", backend), middle: given(c, "middle", backend), right: given(c, "right", backend))
    let most = if steps < 0: 100 else: steps
    proc watch(r: Found[Around]): bool {.closure, raises: ArrayError.} =
      seen = seen + 1
      result = seen == stopAfter
    let r = if stopAfter > 0: findMinimum(f, init, args, near, most, callback = watch) else: findMinimum(f, init, args, near, most)
    says(t, c, "x", r.x)
    says(t, c, "fX", r.fX)
    saysRest(t, c, r.success, r.status, r.nfev, r.nit)
    saysAround(t, c, r.bracket, r.fBracket)
  of "bracketRoot":
    let r = bracketRoot(f, given(c, "xl0", backend), given(c, "xr0", backend), given(c, "xmin", backend), given(c, "xmax", backend),
                        given(c, "factor", backend), args, if steps < 0: 1000 else: steps)
    saysRest(t, c, r.success, r.status, r.nfev, r.nit)
    saysBetween(t, c, r.bracket, r.fBracket)
  else:
    let r = bracketMinimum(f, given(c, "xm0", backend), given(c, "xl0", backend), given(c, "xr0", backend), given(c, "xmin", backend),
                           given(c, "xmax", backend), given(c, "factor", backend), args, if steps < 0: 1000 else: steps)
    saysRest(t, c, r.success, r.status, r.nfev, r.nit)
    saysAround(t, c, r.bracket, r.fBracket)
  assert seen == stopAfter

proc twoColumns(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = stack([x, x])
proc turning(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = x * (1 + 2'j)

proc main() {.raises: ArrayError.} =
  let file = parseReference(elementwiseCases)
  assert file.problems.len == 0 and file.cases.len == 69 and file.scipy.len > 0
  var every = 0
  for c in file.cases: every = every + c.answers.len
  for backend in Backend:
    if not held(dtFloat64, backend): continue            # tests/test_half_the_digits.nim has the examples in float32
    # a problem that is done leaves the arrays and its answer goes to its place: that is indexing
    if not has(backend, capIndexed): continue
    var t = Tally(answers: 0, items: 0, moved: 0, asked: 0, far: 0.0)
    for c in file.cases: run(t, c, backend)
    assert t.answers == every
    when defined(showUlps): echo t.answers, " answers, ", t.items, " numbers, ", t.moved, " moved, asked ", t.asked, " apart, far ", t.far
  let zero = asarray(0.0)
  assert fails(bracketRoot(line, zero, factor = asarray(1.0), args = @[zero]))
  assert fails(findRoot(twoColumns, (left: zero, right: zero)))
  assert fails(findRoot(turning, (left: zero, right: zero)))

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
