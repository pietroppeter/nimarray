## One operation, `a + b`, written five ways, for the post *How array loops get fast*: what
## keeps a compiler from doing several items at a time, and what lets it. Prints one line of
## JSON, nanoseconds an item, the answer written where an answer already is (no new memory).
## measure.sh builds it with several options, for C (Nim 2 and Nimony), Node and a browser.
import std/monotimes
import timing

type
  Adds = concept
    proc `+`(a, b: Self): Self

  Row[T] = ref object
    ## As the buffer of the CPU backend: the numbers are a seq behind a reference.
    items: seq[T]

proc walked[T: Adds](z, x, y: Row[T]; i0, j0, n, si, sj: int) {.noinline.} =
  ## The loop of the CPU backend today: it reads through the references at each item, and
  ## steps by strides that are only known when it runs.
  var i = i0
  var j = j0
  var k = 0
  var left = n
  while left > 0:
    z.items[k] = x.items[i] + y.items[j]
    i = i + si
    j = j + sj
    k = k + 1
    left = left - 1

proc strided[T: Adds](z: var openArray[T]; x, y: openArray[T]; i0, j0, n, si, sj: int) {.noinline.} =
  ## The rows taken out of their references once, before the loop. Still any stride.
  var i = i0
  var j = j0
  for k in 0 ..< n:
    z[k] = x[i] + y[j]
    i = i + si
    j = j + sj

proc straight[T: Adds](z: var openArray[T]; x, y: openArray[T]; i0, j0, n: int) {.noinline.} =
  ## Both strides are one, and the compiler can see it.
  for k in 0 ..< n: z[k] = x[i0 + k] + y[j0 + k]

when not defined(js) and not defined(nimony):
  {.push checks: off.}
  proc unchecked[T: Adds](z: var openArray[T]; x, y: openArray[T]; i0, j0, n, si, sj: int) {.noinline.} =
    ## `strided` with no check inside, whatever the program is built with: its caller has to
    ## check the two ends of each row, once.
    var i = i0
    var j = j0
    for k in 0 ..< n:
      z[k] = x[i] + y[j]
      i = i + si
      j = j + sj
  proc cloned[T: Adds](z: var openArray[T]; x, y: openArray[T]; i0, j0, n: int) {.
      codegenDecl: "__attribute__((target_clones(\"arch=x86-64-v4\",\"arch=x86-64-v3\",\"default\"))) $# $# $#", noinline.} =
    ## `straight`, compiled three times by gcc, which adds the choice for the processor the
    ## program finds itself on.
    for k in 0 ..< n: z[k] = x[i0 + k] + y[j0 + k]
  {.pop.}

proc widened(z: var openArray[uint8]; x, y: openArray[uint8]; i0, j0, n: int) {.noinline.} =
  ## Bytes added as the kernels of the CPU backend do: through 64 bits, and cut on the way out.
  for k in 0 ..< n: z[k] = uint8((uint64(x[i0 + k]) + uint64(y[j0 + k])) and 255'u64)

proc floats(n: int; first: float): Row[float] =
  var items: seq[float]
  newSeq(items, n)
  for i in 0 ..< n: items[i] = first + float(i mod 7)
  Row[float](items: items)

proc bytes(n: int; first: uint8): Row[uint8] =
  var items: seq[uint8]
  newSeq(items, n)
  for i in 0 ..< n: items[i] = first + uint8(i mod 7)
  Row[uint8](items: items)

proc run() =
  var strides: seq[int] = @[]
  while strides.len < 10:
    if getMonoTime().ticks != 0: strides.add 1   # nobody can tell before it runs
  var line = "{\"sizes\": ["
  var k = 0
  for n in [1000, 100_000, 1_000_000]:
    if k > 0: line.add ", "
    inc k
    line.add "{\"n\": " & $n
    let a = floats(n, 1.5)
    let b = floats(n, 2.25)
    let c = floats(n, 0.0)
    let p = bytes(n, 1'u8)
    let q = bytes(n, 2'u8)
    let r = bytes(n, 0'u8)
    # a stride the compiler cannot know: with a constant it would write the straight loop
    let one = strides[k mod strides.len]
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r3(nsEach(batchFor(n), body) / float(n))
    put "walked", walked(c, a, b, 0, 0, n, one, one)
    sure c.items[n - 1] == a.items[n - 1] + b.items[n - 1]
    put "strided", strided(c.items, a.items, b.items, 0, 0, n, one, one)
    put "straight", straight(c.items, a.items, b.items, 0, 0, n)
    when not defined(js) and not defined(nimony):
      put "unchecked", unchecked(c.items, a.items, b.items, 0, 0, n, one, one)
      put "cloned", cloned(c.items, a.items, b.items, 0, 0, n)
    sure c.items[n - 1] == a.items[n - 1] + b.items[n - 1]
    put "bytes_walked", walked(r, p, q, 0, 0, n, one, one)
    put "bytes_widened", widened(r.items, p.items, q.items, 0, 0, n)
    put "bytes_strided", strided(r.items, p.items, q.items, 0, 0, n, one, one)
    put "bytes_straight", straight(r.items, p.items, q.items, 0, 0, n)
    when not defined(js) and not defined(nimony):
      put "bytes_unchecked", unchecked(r.items, p.items, q.items, 0, 0, n, one, one)
      put "bytes_cloned", cloned(r.items, p.items, q.items, 0, 0, n)
    sure r.items[n - 1] == p.items[n - 1] + q.items[n - 1]
    line.add "}"
  line.add "]}"
  echo line

run()
