## Times the rungs of `ladder.nim`, then nimarray itself, for the post *The price of a small
## array*. Prints one line of JSON: nanoseconds for one whole operation (not for an item). Run
## by measure.py on C and in a browser, with `--path:` to src/. The clock is the one of the
## post *What does `a + b * c` cost?*. With `-d:pieces` it counts pieces of memory instead of
## timing (`-d:nimAllocStats`, C only).
import ../what_does_a_plus_b_times_c_cost/timing
import nimarray
import ladder

const
  small = [1, 2, 3, 4, 10, 30, 100, 300, 1000, 3000]
  ten = 10

proc ramp(n: int; first: float): seq[float] =
  newSeq(result, n)
  for i in 0 ..< n: result[i] = first + float(i mod 7)

var
  sink = 0.0            # every answer is used, so that no compiler can skip the work
  line = ""

proc batch(n: int): int = max(1, 20_000 div (n + 20))

when defined(pieces):
  import std/strutils
  proc count(): int =
    ## The pieces of memory asked for so far: Nim keeps the count, and only prints it.
    parseInt(($getAllocStats()).split("allocCount: ")[1].split(',')[0])
  template put(name: string; n: int; body: untyped) =
    block: body
    let before = count()
    for again in 0 ..< 100:
      block: body
    if line.len > 0: line.add ", "
    line.add "\"" & name & "\": " & $((count() - before) div 100)
else:
  template put(name: string; n: int; body: untyped) =
    if line.len > 0: line.add ", "
    line.add "\"" & name & "\": " & r2(nsEach(batch(n), body))

proc rungs() =
  let x = ramp(ten, 1.0)
  let y = ramp(ten, 2.0)
  var z = newSeq[float](ten)
  let (bx, by) = (toBuffer(x), toBuffer(y))
  let (ix, iy) = (toInner(x), toInner(y))
  let (ox, oy) = (toOuter(x), toOuter(y))
  let (nx, ny) = (toInline(x), toInline(y))
  let (fx, fy) = (toFlat(x), toFlat(y))
  let (a, b) = (asarray(x), asarray(y))
  let right = newNumbers(x, y)
  loopInto(z, x, y)
  sure z == right
  sure withDtype(bx, by).b == right
  sure withShape(ix, iy).buf.b == right
  sure withBackend(ox, oy).cpu.buf.b == right
  sure withCopies(ox, oy).cpu.buf.b == right
  sure withWalk(ox, oy).cpu.buf.b == right
  sure shapeInside(nx, ny).cpu.buf.b == right
  sure oneObject(fx, fy).buf.b == right
  sure toFloats(a + b) == right
  put "loop", ten: (loopInto(z, x, y); sink += z[ten - 1])
  put "numbers", ten: (let c = newNumbers(x, y); sink += c[ten - 1])
  put "dtype", ten: (let c = withDtype(bx, by); sink += c.b[ten - 1])
  put "shape", ten: (let c = withShape(ix, iy); sink += c.buf.b[ten - 1])
  put "backend", ten: (let c = withBackend(ox, oy); sink += c.cpu.buf.b[ten - 1])
  put "copies", ten: (let c = withCopies(ox, oy); sink += c.cpu.buf.b[ten - 1])
  put "walk", ten: (let c = withWalk(ox, oy); sink += c.cpu.buf.b[ten - 1])
  put "library", ten: (let c = a + b; sink += float(ord(c.isNil)))
  put "shape_inside", ten: (let c = shapeInside(nx, ny); sink += c.cpu.buf.b[ten - 1])
  put "one_object", ten: (let c = oneObject(fx, fy); sink += c.buf.b[ten - 1])

proc operations() =
  ## Other things a program does with an array of ten items.
  let x = ramp(ten, 1.0)
  let a = asarray(x)
  let b = asarray(ramp(ten, 2.0))
  let i = asarray(@[1, 2, 3, 4, 5, 6, 7, 8, 9, 10], dtInt32)
  let one = asarray(@[1.0])
  let t = asarray(ramp(ten, 3.0))
  template use(c: Array) = sink += float(ord(c.isNil))
  put "a + b", ten: (let c = a + b; use c)
  put "a + 1.0", ten: (let c = a + 1.0; use c)
  put "-a", ten: (let c = -a; use c)
  put "a < b", ten: (let c = a < b; use c)
  put "a + one", ten: (let c = a + one; use c)
  put "a + i", ten: (let c = a + i; use c)
  put "t += a", ten: (t += a; use t)
  put "sum(a)", ten: (let c = sum(a); use c)
  put "a[2 .. 5]", ten: (let c = a[2 .. 5]; use c)
  put "a[3]", ten: (let c = a[3]; use c)
  put "item(a, [3])", ten: (sink += toFloat(item(a, [3])))
  put "reshape(a, [2, 5])", ten: (let c = reshape(a, @[2, 5]); use c)
  put "asarray(x)", ten: (let c = asarray(x); use c)

when defined(pieces):
  proc bytes() =
    ## The memory one array takes, from what Nim's allocator says of a thousand of them.
    for n in [0, ten]:
      let x = ramp(n, 1.0)
      var kept: seq[Array]
      newSeq(kept, 1000)
      for k in 0 ..< 1000: kept[k] = asarray(x)   # so that every size has its pages already
      for k in 0 ..< 1000: kept[k] = nil
      let before = getOccupiedMem()
      for k in 0 ..< 1000: kept[k] = asarray(x)
      if line.len > 0: line.add ", "
      line.add "\"" & $n & "\": " & $((getOccupiedMem() - before) div 1000)

proc sizes() =
  for n in small:
    let x = ramp(n, 1.0)
    let y = ramp(n, 2.0)
    let (a, b) = (asarray(x), asarray(y))
    put "hand " & $n, n: (let c = newNumbers(x, y); sink += c[n - 1])
    put "nimarray " & $n, n: (let c = a + b; sink += float(ord(c.isNil)))

proc section(name: string; run: proc ()): string =
  line = ""
  run()
  "\"" & name & "\": {" & line & "}"

proc main() =
  var all = "{\"target\": \"" & targetName() & "\""
  all.add ", " & section("rungs", rungs)
  all.add ", " & section("operations", operations)
  when defined(pieces): all.add ", " & section("bytes", bytes)
  else: all.add ", " & section("sizes", sizes)
  echo all & "}"
  sure sink > 0.0

main()
