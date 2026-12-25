## Times six expressions on nimarray's own `Array`, for the post *A plugin that knows arrays*. Built
## by Nimony on the copy of the library with the plugin, those that fit run as one loop. Prints one line of JSON, nanoseconds an item.
import timing        # the clock of the post *How array loops get fast*
import nimarray
when defined(nimony): import std/syncio
include nimarray/compat/canfail

proc numbers(n: int; first: float): Array {.canFail.} =
  var v: seq[float] = @[]
  for i in 0 ..< n: v.add first + float(i mod 7) * 0.25
  result = asarray(v)

proc two(a, b, c: Array): Array {.canFail.} = a + b * c
proc twelve(a, b: Array): Array {.canFail.} =
  (((((a * b + a) * b + a) * b + a) * b + a) * b + a) * b + a
proc sigmoid(z: Array): Array {.canFail.} = 1 / (1 + exp(-z))
proc centred(x, m, s: Array): Array {.canFail.} = (x - m) / s
proc step(w, rate, g: Array): Array {.canFail.} = w - rate * g
proc one(a, b: Array): Array {.canFail.} = a + b

proc byHand(a, b, c: seq[float]; z: var seq[float]) =
  ## The loop a programmer would write for `a + b * c`, into a new seq.
  z = newSeq[float](a.len)
  for i in 0 ..< a.len: z[i] = a[i] + b[i] * c[i]

proc run() {.canFail.} =
  var sink = 0
  var line = "{\"sizes\": ["
  var turn = 0
  for n in [10, 1000, 100_000, 1_000_000]:
    let a = numbers(n, 1.0)
    let b = numbers(n, 0.5)
    let c = numbers(n, 0.25)
    let rate = mean(c)
    let table = reshape(numbers(n, 1.0), @[-1, 10])
    let means = mean(table, axis = 0)
    let spread = std(table, axis = 0) + 1.0
    if turn > 0: line.add ", "
    turn = turn + 1
    line.add "{\"n\": " & $n
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r3(nsEach(batchFor(n), (sink += ndim(body))) / float(n))
    put "one", one(a, b)
    put "two", two(a, b, c)
    put "twelve", twelve(a, b)
    put "sigmoid", sigmoid(a)
    put "step", step(a, rate, b)
    put "centred", centred(table, means, spread)
    var x, y, w, z: seq[float]
    x = values(a).f
    y = values(b).f
    w = values(c).f
    z = @[]
    line.add ", \"by_hand\": " & r3(nsEach(batchFor(n), (byHand(x, y, w, z); sink += z.len)) / float(n))
    line.add "}"
  line.add "]}"
  echo line
  sure sink > 0

when failuresCanBeCaught:
  try: run()
  except ArrayError as e: echo e.msg
else: run()
