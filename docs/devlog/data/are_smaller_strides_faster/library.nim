## Times nimarray itself on the walks of the post *Are smaller strides faster?*: the sum of a
## square array and of its transpose, the sum along each axis, `a + a`, `aT + aT` and
## `a + aT`, and Pauli Virtanen's two arrays of 20000 items. The transpose is a view: the
## same block, read with the strides swapped. Prints one line of JSON, nanoseconds per item.
## Run by measure.sh on C and in a browser, with `--path:` to src/.
import std/[monotimes, times]
import nimarray

const
  sides = [1000, 1024, 4000]
  rounds = 11
  roundNs = 20_000_000

var sink = 0.0

template nsEach(body: untyped): float =
  ## As in walks.nim: the fastest of `rounds` rounds of at least `roundNs`.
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
  let cents = int(x * 100 + 0.5)
  result = $(cents div 100) & "."
  if cents mod 100 < 10: result.add "0"
  result.add $(cents mod 100)

proc last(x: Array): float =
  ## One number of the answer, so that the answer is used.
  let all = toFloats(x)
  all[all.len - 1]

proc run() =
  let target = when defined(js): (when defined(nodejs): "JavaScript, Node" else: "JavaScript, browser") else: "C"
  var line = "{\"target\": \"" & target & "\", \"square\": ["
  for k, n in sides:
    let items = float(n * n)
    let a = reshape(arange(0.0, items), @[n, n])
    let aT = matrixTranspose(a)        # a view: nothing is copied
    doAssert last(sum(a)) == last(sum(aT))
    if k > 0: line.add ", "
    line.add "{\"n\": " & $n
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r2(nsEach(body) / items)
    put "sum", (sink += last(sum(a)))
    put "sum_transposed", (sink += last(sum(aT)))
    put "sum_axis0", (sink += last(sum(a, 0)))
    put "sum_axis1", (sink += last(sum(a, 1)))
    put "add", (sink += float(size(a + a)))
    put "add_transposed", (sink += float(size(aT + aT)))
    put "add_mixed", (sink += float(size(a + aT)))
    line.add "}"
  let x = zeros(20_000)
  let y = slice(zeros(20_000 * 67), 0, step = 67)
  doAssert size(y) == 20_000
  line.add "], \"virtanen\": {\"count\": 20000, \"stride1_ns\": " & r2(nsEach(sink += last(sum(x))) / 20_000.0) &
    ", \"stride67_ns\": " & r2(nsEach(sink += last(sum(y))) / 20_000.0) & "}}"
  echo line

run()
