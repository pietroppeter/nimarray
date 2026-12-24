## Times a sum that has to skip one number in ten, and an addition, for each way of saying that
## a number is missing: plain loops first, then nimarray. Prints one line of JSON, nanoseconds
## an item. Every answer is checked before it is timed. Run by measure.sh, on C.
import std/[monotimes, times, strutils, random, math]
import nimarray
import masked

const sizes = [10, 1000, 100_000, 1_000_000]

template nsEach(n: int; body: untyped): string =
  ## Nanoseconds an item: the fastest of seven rounds of at least 20 ms. The clock is read
  ## once in ten thousand items.
  let batch = max(1, 10_000 div n)
  var fastest = 1e30
  for round in 1 .. 7:
    var reps = 0
    var elapsed = 0'i64
    let start = getMonoTime()
    while elapsed < 20_000_000:
      for again in 1 .. batch: body
      reps += batch
      elapsed = (getMonoTime() - start).inNanoseconds
    fastest = min(fastest, float(elapsed) / float(reps))
  formatFloat(fastest / float(n), ffDecimal, 3)

# the loops: one walk each, with nothing prepared before it
proc sumAll(x: openArray[float]): float =
  for v in x: result += v
proc sumSentinel(x: openArray[float]): float =
  for v in x: result += (if v != -9999.0: v else: 0.0)
proc sumNan(x: openArray[float]): float =
  for v in x: result += (if v == v: v else: 0.0)         # a NaN is not equal to itself
proc sumMask(x: openArray[float]; gone: openArray[bool]): float =
  for i in 0 ..< x.len: result += (if gone[i]: 0.0 else: x[i])
proc sumBits(x: openArray[float]; valid: openArray[uint8]): float =
  ## A bit for each number, as Arrow and Polars store it: 1 where there is one.
  for i in 0 ..< x.len: result += (if (valid[i shr 3] shr (i and 7) and 1) == 1: x[i] else: 0.0)

proc run() =
  var rng = initRand(7)
  var sink = 0.0
  var parts: seq[string]
  for n in sizes:
    var x, flagged, holed = newSeq[float](n)
    var gone = newSeq[bool](n)
    var valid = newSeq[uint8](n div 8 + 1)
    for i in 0 ..< n:
      x[i] = float(rng.rand(40))
      gone[i] = rng.rand(9) == 0
      flagged[i] = if gone[i]: -9999.0 else: x[i]
      holed[i] = if gone[i]: NaN else: x[i]
      if not gone[i]: valid[i shr 3] = valid[i shr 3] or (1'u8 shl (i and 7))
    let (a, f, h, g) = (asarray(x), asarray(flagged), asarray(holed), asarray(gone))
    let m = masked(a, g)
    let right = sumMask(x, gone)
    doAssert sumSentinel(flagged) == right and sumNan(holed) == right and sumBits(x, valid) == right
    doAssert toFloat(sum(where(f == -9999, 0, f))) == right and toFloat(sum(where(isnan(h), 0, h))) == right
    doAssert toFloat(sum(h[not isnan(h)])) == right and toFloat(sum(m, @[0]).data) == right
    parts.add "{\"n\": " & $n &
      ", \"loop\": {\"all\": " & nsEach(n, sink += sumAll(x)) &
      ", \"sentinel\": " & nsEach(n, sink += sumSentinel(flagged)) &
      ", \"nan\": " & nsEach(n, sink += sumNan(holed)) &
      ", \"mask\": " & nsEach(n, sink += sumMask(x, gone)) &
      ", \"bits\": " & nsEach(n, sink += sumBits(x, valid)) &
      "}, \"nimarray\": {\"all\": " & nsEach(n, sink += toFloat(sum(a))) &
      ", \"sentinel\": " & nsEach(n, sink += toFloat(sum(where(f == -9999, 0, f)))) &
      ", \"nan\": " & nsEach(n, sink += toFloat(sum(where(isnan(h), 0, h)))) &
      ", \"nan_brackets\": " & nsEach(n, sink += toFloat(sum(h[not isnan(h)]))) &
      ", \"mask\": " & nsEach(n, sink += toFloat(sum(m, @[0]).data)) &
      ", \"add\": " & nsEach(n, sink += float(size(a + a))) &
      ", \"add_nan\": " & nsEach(n, sink += float(size(h + h))) &
      ", \"add_mask\": " & nsEach(n, sink += float(size((m + m).data))) & "}}"
  doAssert sink == sink
  echo "[" & parts.join(", ") & "]"

run()
