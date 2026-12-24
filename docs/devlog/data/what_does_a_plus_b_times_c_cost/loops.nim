## Times `a + b * c` on a million floats and on ten, written by hand on plain `seq[float]`:
## as the one loop a programmer would write, and as an array library does it, one operation
## and one whole new array at a time. The ways in between show where the difference goes:
## asking for memory, or going over the numbers twice. Prints one line of JSON, nanoseconds
## per item. Run by measure.sh on C (compiled by Nim 2 and by
## Nimony), on Node and in a browser.
##
## Each loop is a procedure over `openArray`, and a new seq is made with `newSeq(result, n)`
## just before it, so that both targets run the loop one expects: with `result = newSeq[float](n)`
## Nim 2.4 on JavaScript copies the seq it has just made (`fresh_seq_copied` times that), and
## a loop that writes straight into `result` reads the seq's address again at every item on C.
import timing

proc filled(n: int; first: float): seq[float] =
  newSeq(result, n)
  for i in 0 ..< n: result[i] = first + float(i mod 7)

proc freshDirect(n: int): seq[float] =
  newSeq(result, n)

proc freshCopied(n: int): seq[float] =
  result = newSeq[float](n)

# The loops.

proc plusTimes(e: var openArray[float]; a, b, c: openArray[float]) =
  for i in 0 ..< a.len: e[i] = a[i] + b[i] * c[i]

proc times(e: var openArray[float]; b, c: openArray[float]) =
  for i in 0 ..< b.len: e[i] = b[i] * c[i]

proc plus(e: var openArray[float]; a, b: openArray[float]) =
  for i in 0 ..< a.len: e[i] = a[i] + b[i]

proc plusInPlace(e: var openArray[float]; a: openArray[float]) =
  for i in 0 ..< a.len: e[i] = e[i] + a[i]

# The ways to compute a + b * c with them.

proc oneLoop(a, b, c: seq[float]): seq[float] =
  ## The loop a programmer writes: every item is read once and the answer written once.
  newSeq(result, a.len)
  plusTimes(result, a, b, c)

proc oneLoopInto(e: var seq[float]; a, b, c: seq[float]) =
  ## The same loop, writing where an answer already is: no memory is asked for.
  plusTimes(e, a, b, c)

proc twoLoops(a, b, c: seq[float]): seq[float] =
  ## What an array library does: `b * c` is a whole new array, then `a +` it is another.
  var t: seq[float]
  newSeq(t, a.len)
  times(t, b, c)
  newSeq(result, a.len)
  plus(result, a, t)

proc twoLoopsInPlace(a, b, c: seq[float]): seq[float] =
  ## One new array: the product, and `a` added over it. What `t = b * c; t += a` asks for.
  newSeq(result, a.len)
  times(result, b, c)
  plusInPlace(result, a)

proc twoLoopsInto(e, t: var seq[float]; a, b, c: seq[float]) =
  ## Two loops and no new memory: the temporary and the answer are already there.
  times(t, b, c)
  plus(e, a, t)

const blockItems = 1024

proc blockOf(e, t: var openArray[float]; a, b, c: openArray[float]; start, n: int) =
  ## `n` items from `start`: the product into the small array `t`, then the sum.
  for i in 0 ..< n: t[i] = b[start + i] * c[start + i]
  for i in 0 ..< n: e[start + i] = a[start + i] + t[i]

proc inBlocks(a, b, c: seq[float]): seq[float] =
  ## Two operations, 1024 items at a time: the temporary is one small array, always the
  ## same, that stays in the nearest cache. How numexpr runs an expression.
  newSeq(result, a.len)
  var t: seq[float]
  newSeq(t, min(blockItems, a.len))
  var start = 0
  while start < a.len:
    blockOf(result, t, a, b, c, start, min(blockItems, a.len - start))
    start += blockItems

proc run() =
  var sink = 0.0   # every answer is used, so that none is skipped
  var line = "{\"target\": \"" & targetName() & "\", \"sizes\": ["
  for k, n in sizes:
    let a = filled(n, 1.0)
    let b = filled(n, 2.0)
    let c = filled(n, 3.0)
    var e = newSeq[float](n)
    var t = newSeq[float](n)
    let want = oneLoop(a, b, c)
    sure twoLoops(a, b, c) == want and twoLoopsInPlace(a, b, c) == want and inBlocks(a, b, c) == want
    twoLoopsInto(e, t, a, b, c)
    sure e == want
    oneLoopInto(e, a, b, c)
    sure e == want
    if k > 0: line.add ", "
    line.add "{\"n\": " & $n
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r2(nsEach(batchFor(n), body) / float(n))
    put "fresh_seq", (sink += freshDirect(n)[n - 1] + 1.0)
    put "fresh_seq_copied", (sink += freshCopied(n)[n - 1] + 1.0)
    put "one_loop", (sink += oneLoop(a, b, c)[n - 1])
    put "one_loop_into", (oneLoopInto(e, a, b, c); sink += e[n - 1])
    put "two_loops", (sink += twoLoops(a, b, c)[n - 1])
    put "two_loops_in_place", (sink += twoLoopsInPlace(a, b, c)[n - 1])
    put "two_loops_into", (twoLoopsInto(e, t, a, b, c); sink += e[n - 1])
    put "in_blocks", (sink += inBlocks(a, b, c)[n - 1])
    line.add "}"
  line.add "]}"
  echo line
  sure sink > 0.0

run()
