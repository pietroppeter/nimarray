## Times the library itself: `a + b * c`, `a += b`, twelve operations in a chain, and what is
## around them, before and after the step. Prints one line of JSON, nanoseconds an item.
import timing        # the clock of the post *How array loops get fast*
import nimarray
when defined(nimony): import std/syncio
include nimarray/compat/canfail

proc numbers(n: int; first: float; d: DType): Array {.canFail.} =
  var v: seq[float] = @[]
  for i in 0 ..< n: v.add first + float(i mod 7) * 2.0
  result = astype(asarray(v), d)

proc adding(x, y: Array): Array {.canFail.} =
  x += y
  result = x
proc timesOne(x: Array): Array {.canFail.} =
  x *= 1.0
  result = x

proc run() {.canFail.} =
  var sink = 0
  var total = 0.0
  let noAxis: seq[int] = @[]
  var line = "{\"sizes\": ["
  var turn = 0
  for n in [10, 1000, 100_000, 1_000_000]:
    let a = numbers(n, 1.0, dtFloat64)
    let b = numbers(n, 0.5, dtFloat64)
    let c = numbers(n, 0.25, dtFloat64)
    let x = numbers(n, 0.0, dtFloat64)
    let small = numbers(n, 0.0, dtFloat64)
    let p = numbers(n, 1.0, dtUint8)
    let q = numbers(n, 2.0, dtUint8)
    let i = numbers(n, 1.0, dtInt32)
    let threes = reshape(numbers(n div 5 * 5, 1.0, dtFloat64), @[-1, 5])
    let column = threes[_, 1 .. 1]
    if turn > 0: line.add ", "
    turn = turn + 1
    line.add "{\"n\": " & $n
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r3(nsEach(batchFor(n), (sink += ndim(body))) / float(n))
    sure toBool(all(a + b * c == add(a, multiply(b, c))))
    put "add", a + b
    put "add_function", add(a, b)
    put "expression", a + b * c
    put "numbers", 2.0 * a + 1.0
    put "chain", (((((a * b + a) * b + a) * b + a) * b + a) * b + a) * b + a
    put "in_place", adding(x, small)
    put "in_place_number", timesOne(x)
    put "bytes", p + q
    put "bytes_expression", p + q * p
    put "int32", i + i
    put "rows_of_5", threes - column
    # the recording backend computes when a number is read: a sum here, on both
    let ta = to(a, bkTape)
    let tb = to(b, bkTape)
    template putSum(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r3(nsEach(batchFor(n), (total += toFloat(item(to(sum(body), bkCpu), noAxis)))) / float(n))
    putSum "sum_of_chain", (((((a * b + a) * b + a) * b + a) * b + a) * b + a) * b + a
    putSum "tape_sum_of_chain", (((((ta * tb + ta) * tb + ta) * tb + ta) * tb + ta) * tb + ta) * tb + ta
    line.add "}"
  line.add "]}"
  echo line
  sure sink > 0 and total != 0.0

when failuresCanBeCaught:
  try: run()
  except ArrayError as e: echo e.msg
else: run()
