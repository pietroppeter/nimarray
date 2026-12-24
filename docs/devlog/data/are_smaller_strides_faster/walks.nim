## Times three walks over one block of float64, for the post *Are smaller strides faster?*:
## a square array summed by rows and by columns, a fixed number of items read with a growing
## stride (Pauli Virtanen's example), and a fixed block read with a growing stride. Plain
## loops, no library: what is timed is the reading. Prints one line of JSON. Run by
## measure.sh on C, on Node and in a browser; the page reads measured.json and times nothing.
import std/[monotimes, times]

const
  sides = [32, 64, 125, 128, 250, 256, 500, 512, 1000, 1024, 2000, 2048, 4000, 4096]
  strides = [1, 2, 3, 4, 5, 8, 9, 16, 17, 32, 33, 64, 65, 67, 128, 129, 256, 257, 512, 513, 1024, 1025]
  fixedCount = 20_000        ## Virtanen's: 20000 items, whatever the stride
  fixedBlock = 1 shl 24      ## 16 777 216 items, 128 MB, whatever the stride
  rounds = 11
  roundNs = 20_000_000       ## a round repeats the walk for at least 20 ms

when defined(js):
  # A JavaScript typed array: one block of 8-byte floats, as a seq[float] is on C. A
  # seq[float] compiled by `nim js` is an ordinary JavaScript Array instead.
  type Typed {.importjs: "Float64Array".} = ref object
  proc newTyped(n: int): Typed {.importjs: "new Float64Array(#)".}
  proc `[]`(b: Typed; i: int): float {.importjs: "#[#]".}
  proc `[]=`(b: Typed; i: int; v: float) {.importjs: "#[#] = #".}

proc byRows[B](b: B; rows, cols: int): float =
  ## Row after row: each step moves one item on, the smallest stride there is.
  for r in 0 ..< rows:
    for c in 0 ..< cols: result += b[r * cols + c]

proc byColumns[B](b: B; rows, cols: int): float =
  ## Column after column: each step jumps a whole row, `cols` items.
  for c in 0 ..< cols:
    for r in 0 ..< rows: result += b[r * cols + c]

proc everyNth[B](b: B; count, stride: int): float =
  ## `count` items, `stride` items apart.
  var at = 0
  for i in 0 ..< count:
    result += b[at]
    at += stride

proc fill[B](b: var B; n: int) =
  for i in 0 ..< n: b[i] = float((i * 31) mod 10)

var sink = 0.0

template nsEach(body: untyped): float =
  ## How long one run of `body` takes, in nanoseconds: the fastest of `rounds` rounds, where
  ## a round repeats `body` until `roundNs` have passed and divides.
  var fastest = 1e30
  for round in 0 ..< rounds:
    var reps = 0
    var elapsed = 0'i64
    let start = getMonoTime()
    while elapsed < roundNs:
      body
      inc reps
      elapsed = (getMonoTime() - start).inNanoseconds
    let each = float(elapsed) / float(reps)
    if each < fastest: fastest = each
  fastest

func r2(x: float): string =
  ## Two decimals, enough for nanoseconds per item.
  let cents = int(x * 100 + 0.5)
  result = $(cents div 100) & "."
  if cents mod 100 < 10: result.add "0"
  result.add $(cents mod 100)

template measure(target: string; newBlock: untyped) =
  ## The three experiments on one kind of block; `newBlock(n)` makes a block of n items.
  block:
    var line = "{\"target\": \"" & target & "\", \"square\": ["
    for k, n in sides:
      var b = newBlock(n * n)
      fill(b, n * n)
      doAssert byRows(b, n, n) == byColumns(b, n, n)
      let rows = nsEach(sink += byRows(b, n, n)) / float(n * n)
      let cols = nsEach(sink += byColumns(b, n, n)) / float(n * n)
      if k > 0: line.add ", "
      line.add "{\"n\": " & $n & ", \"rows_ns\": " & r2(rows) & ", \"columns_ns\": " & r2(cols) & "}"
    line.add "], \"same_count\": ["
    for k, s in strides:
      var b = newBlock(fixedCount * s)
      fill(b, fixedCount * s)
      let each = nsEach(sink += everyNth(b, fixedCount, s)) / float(fixedCount)
      if k > 0: line.add ", "
      line.add "{\"stride\": " & $s & ", \"count\": " & $fixedCount & ", \"ns\": " & r2(each) & "}"
    line.add "], \"same_block\": ["
    var whole = newBlock(fixedBlock)
    fill(whole, fixedBlock)
    for k, s in strides:
      if (s and (s - 1)) != 0: continue      # the powers of two only
      let count = fixedBlock div s
      let total = nsEach(sink += everyNth(whole, count, s))
      if s > 1: line.add ", "
      line.add "{\"stride\": " & $s & ", \"count\": " & $count & ", \"ns\": " & r2(total / float(count)) &
        ", \"ms\": " & r2(total / 1e6) & "}"
    line.add "]}"
    echo line

when defined(js):
  const where = when defined(nodejs): "Node" else: "browser"
  measure("JavaScript, " & where & ", Float64Array", newTyped)
  measure("JavaScript, " & where & ", Array", newSeq[float])
else:
  measure("C", newSeq[float])
if sink == 0.0: echo "nothing was read"
