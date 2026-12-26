## The cases of bench.mjs written with nimarray, on the same numbers: `bench_nimarray CASE SIZE [ROUNDS]`.
## Compiled with `nim js -d:nodejs -d:release` it is the line `nimarray`, with `nim c -d:release` the
## line `nimarray (C)`. It prints what bench.mjs prints.
import std/[monotimes, cmdline, strutils, math]
import nimarray

const name = when defined(js): "nimarray" else: "nimarray (C)"

proc numbers(n, seed: int): seq[float] =
  ## 0.5 to 2, the same on every target: the fraction of a multiple of the golden ratio.
  result = newSeq[float](n)
  for i in 0 ..< n:
    let x = float(i + 1) * 0.6180339887498949 + float(seed) * 0.31
    result[i] = 0.5 + 1.5 * (x - floor(x))

var kept: int

template clock(items: int; rounds: int; body: untyped): float =
  ## The fastest round, in nanoseconds an item; a round repeats the work for at least 10 ms.
  let batch = if items >= 10_000: 1 else: 10_000 div items
  var fastest = 1e30
  for round in 0 ..< rounds:
    var runs = 0
    var elapsed = 0'i64
    let start = getMonoTime()
    while elapsed < 10_000_000:
      for again in 0 ..< batch: body
      runs += batch
      elapsed = ticks(getMonoTime()) - ticks(start)
    let each = float(elapsed) / float(runs)
    if each < fastest: fastest = each
  fastest / float(items)

proc main() {.raises: [ArrayError, ValueError].} =
  let which = paramStr(1)
  let size = parseInt(paramStr(2))
  let rounds = if paramCount() >= 3: parseInt(paramStr(3)) else: 5
  let product = which == "matmul"
  let items = if product: size * size else: size
  let shape = if product: @[size, size] else: @[size]
  let a = reshape(asarray(numbers(items, 1)), shape)
  let b = reshape(asarray(numbers(items, 2)), shape)
  let c = reshape(asarray(numbers(items, 3)), shape)
  var each, answer: float
  case which
  of "add":
    each = clock(items, rounds, (kept += ndim(a + b)))
    answer = toFloat(sum(a + b))
  of "formula":
    each = clock(items, rounds, (kept += ndim(a * b + c)))
    answer = toFloat(sum(a * b + c))
  of "exp":
    each = clock(items, rounds, (kept += ndim(exp(a))))
    answer = toFloat(sum(exp(a)))
  of "sum":
    each = clock(items, rounds, (kept += ndim(sum(a))))
    answer = toFloat(sum(a))
  of "matmul":
    each = clock(size * size * size, rounds, (kept += ndim(a ∙ b)))
    answer = toFloat(sum(a ∙ b))
  else:
    raise newException(ValueError, "no such case: " & which)
  echo name, " | ", which, " | ", size, " | ", formatFloat(each, ffDecimal, 3), " | ", answer

try:
  main()
except CatchableError as e:
  echo "ERROR ", e.msg
