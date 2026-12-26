## Times the largest of each row of a table, for rows of every length, and the plain operations on every
## dtype: a line per case, `name|nanoseconds a number`. Built twice by measure.sh, with the library before and after the
## step. `bench check` prints a digest of every answer instead, which must be the same both times.
import timing        # the clock of the post *How array loops get fast*
import narry
import std/[os, math]
include narry/compat/canfail

let checking = paramCount() > 0 and paramStr(1) == "check"
var kept = 0

proc digest(a: Array): string {.canFail.} =
  ## Numbers that change when one item of the answer does.
  let v = values(a)
  var h = 7.0
  for x in v.f: h = floorMod(h * 31.0 + x * 1009.0, 1000003.0)
  for x in v.i: h = floorMod(h * 31.0 + float(x), 1000003.0)
  for x in v.u: h = floorMod(h * 31.0 + float(x), 1000003.0)
  result = $h

template put(name: string; items: int; body: untyped) =
  if checking: echo name, "|", digest(body)
  else:
    let each = nsEach(batchFor(items), (kept += ndim(body)))
    echo name, "|", r3(each / float(items))

proc table(rows, columns: int; d: DType): Array {.canFail.} =
  ## Numbers without a pattern, whole ones when the dtype asks.
  let z = randomState(3).randn([rows, columns])
  result = if d == dtFloat64: z elif d == dtFloat32: astype(z, d) else: astype(z * 20.0 + 60.0, d)

proc main() {.canFail.} =
  for d in [dtFloat64, dtFloat32, dtInt64, dtInt32, dtUint8]:
    for k in [2, 3, 5, 8, 10, 15, 16, 20, 50, 200]:
      let z = table(18000 div k, k, d)
      put "max " & name(d) & " " & $k, size(z), max(z, axis = 1)
    let z = table(1800, 10, d)
    put "min " & name(d) & " 10", size(z), min(z, axis = 1)
    put "argmax " & name(d) & " 10", size(z), argmax(z, axis = 1)
    put "sum " & name(d) & " 10", size(z), sum(z, axis = 1)
    put "max.T " & name(d) & " 10", size(z), max(z.T, axis = 1)
    put "max0 " & name(d) & " 10", size(z), max(z, axis = 0)
  for d in [dtFloat64, dtFloat32, dtInt64, dtInt32, dtInt16, dtInt8, dtUint32, dtUint8]:
    let n = 10000
    let a = reshape(table(100, 100, d), [-1])
    let b = reshape(table(101, 100, d)[1 .. 100], [-1])
    put "a + b " & name(d), n, a + b
    put "a - b " & name(d), n, a - b
    put "a * b " & name(d), n, a * b
    put "a + 2 " & name(d), n, a + 2
    put "maximum " & name(d), n, maximum(a, b)
    put "a * b + a " & name(d), n, a * b + a
    put "sum " & name(d), n, sum(a)
    put "max " & name(d), n, max(a)
    put "sum axis 0 " & name(d), n, sum(reshape(a, [100, 100]), axis = 0)
    put "sum axis 1 " & name(d), n, sum(reshape(a, [100, 100]), axis = 1)
    if d == dtFloat32 or d == dtFloat64:
      put "a / b " & name(d), n, a / b
      put "sqrt " & name(d), n, sqrt(abs(a))
    if d != dtUint32 and d != dtUint8: put "-a " & name(d), n, -a
    let m = table(60, 60, d)
    put "matmul " & name(d), 60 * 60 * 60, m ∙ m

main()
if kept == -1: echo kept
