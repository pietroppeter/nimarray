## A chain of 2, 4 and 12 operations on rows of floats (`x = x * b`, then `x = x + a`, and so
## on), run in the ways the libraries of the post *How array loops get fast* run it: a new
## array for each operation, each answer written over the one before, a block of the rows at a
## time (six sizes of block), and one loop written for the chain. Prints one line of JSON,
## nanoseconds an item for the whole chain. measure.sh runs it on C and in a browser.
import timing

proc times(z: var openArray[float]; x, y: openArray[float]; xs, ys, n: int) =
  for k in 0 ..< n: z[k] = x[xs + k] * y[ys + k]
proc plus(z: var openArray[float]; x, y: openArray[float]; xs, ys, n: int) =
  for k in 0 ..< n: z[k] = x[xs + k] + y[ys + k]
proc timesOver(z: var openArray[float]; y: openArray[float]; ys, n: int) =
  for k in 0 ..< n: z[k] = z[k] * y[ys + k]
proc plusOver(z: var openArray[float]; y: openArray[float]; ys, n: int) =
  for k in 0 ..< n: z[k] = z[k] + y[ys + k]
proc store(z: var openArray[float]; x: openArray[float]; zs, n: int) =
  for k in 0 ..< n: z[zs + k] = x[k]

type Held = ref object
  ## Rows behind a reference, as in an array library: handing one on copies nothing. (On
  ## JavaScript `move` and `swap` of two seqs copy every number.)
  items: seq[float]

proc held(n: int): Held =
  result = Held(items: @[])
  newSeq(result.items, n)

proc newEachTime(a, b: seq[float]; ops: int): Held =
  ## An array library without any of this: `ops` new arrays.
  result = held(a.len)
  times(result.items, a, b, 0, 0, a.len)
  for op in 1 ..< ops:
    let next = held(a.len)
    if op mod 2 == 1: plus(next.items, result.items, a, 0, 0, a.len)
    else: times(next.items, result.items, b, 0, 0, a.len)
    result = next

proc overTheLast(a, b: seq[float]; ops: int): seq[float] =
  ## One new array: every operation after the first writes over it.
  newSeq(result, a.len)
  times(result, a, b, 0, 0, a.len)
  for op in 1 ..< ops:
    if op mod 2 == 1: plusOver(result, a, 0, a.len)
    else: timesOver(result, b, 0, a.len)

proc inBlocks(a, b: seq[float]; ops, blockItems: int): seq[float] =
  ## The whole chain on one block, in a small row that is always the same, then the next.
  newSeq(result, a.len)
  var part: seq[float]
  newSeq(part, min(blockItems, a.len))
  var start = 0
  while start < a.len:
    let n = min(blockItems, a.len - start)
    times(part, a, b, start, start, n)
    for op in 1 ..< ops:
      if op mod 2 == 1: plusOver(part, a, start, n)
      else: timesOver(part, b, start, n)
    store(result, part, start, n)
    start += n

# One loop for the chain, as a macro or a compiler would write it.
proc joined2(z: var openArray[float]; a, b: openArray[float]) =
  for k in 0 ..< z.len: z[k] = a[k] * b[k] + a[k]
proc joined4(z: var openArray[float]; a, b: openArray[float]) =
  for k in 0 ..< z.len: z[k] = (a[k] * b[k] + a[k]) * b[k] + a[k]
proc joined12(z: var openArray[float]; a, b: openArray[float]) =
  for k in 0 ..< z.len:
    z[k] = (((((a[k] * b[k] + a[k]) * b[k] + a[k]) * b[k] + a[k]) * b[k] + a[k]) * b[k] + a[k]) * b[k] + a[k]

proc joined(a, b: seq[float]; ops: int): seq[float] =
  newSeq(result, a.len)
  case ops
  of 2: joined2(result, a, b)
  of 4: joined4(result, a, b)
  else: joined12(result, a, b)

proc run() =
  var sink = 0.0
  var line = "{\"rows\": ["
  var first = true
  for n in [10, 1000, 100_000, 1_000_000]:
    var a, b: seq[float]
    newSeq(a, n)
    newSeq(b, n)
    for i in 0 ..< n:
      a[i] = 1.25 + float(i mod 7)
      b[i] = 0.5 + float(i mod 3) / 8.0
    for ops in [2, 4, 12]:
      if not first: line.add ", "
      first = false
      line.add "{\"n\": " & $n & ", \"ops\": " & $ops
      let want = joined(a, b, ops)
      sure newEachTime(a, b, ops).items == want and overTheLast(a, b, ops) == want and inBlocks(a, b, ops, 1024) == want
      template put(name: string; body: untyped) =
        line.add ", \"" & name & "\": " & r3(nsEach(batchFor(n), (sink += body[n - 1])) / float(n))
      put "new", newEachTime(a, b, ops).items
      put "over", overTheLast(a, b, ops)
      put "joined", joined(a, b, ops)
      if n <= 1000: put "blocks_1024", inBlocks(a, b, ops, 1024)
      else:
        for size in [64, 256, 1024, 4096, 16384, 65536]:
          put "blocks_" & $size, inBlocks(a, b, ops, size)
      line.add "}"
  line.add "]}"
  echo line
  sure sink != 0.0

run()
