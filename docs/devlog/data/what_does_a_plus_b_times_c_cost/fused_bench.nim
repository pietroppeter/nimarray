## Times the three toys of fused.nim on `a + b * c`, beside the loop by hand of loops.nim.
## Prints one line of JSON, nanoseconds per item. Run by measure.sh on C and in a browser.
import timing, fused

proc filled(n: int; first: float): seq[float] =
  newSeq(result, n)
  for i in 0 ..< n: result[i] = first + float(i mod 7)

proc byHand(e: var openArray[float]; a, b, c: openArray[float]) =
  for i in 0 ..< a.len: e[i] = a[i] + b[i] * c[i]

proc run() =
  var sink = 0.0   # every answer is used, so that none is skipped
  var line = "{\"target\": \"" & targetName() & "\", \"sizes\": ["
  for k, n in sizes:
    let a = filled(n, 1.0)
    let b = filled(n, 2.0)
    let c = filled(n, 3.0)
    let (la, lb, lc) = (lazy(a), lazy(b), lazy(c))
    var want: seq[float]
    newSeq(want, n)
    byHand(want, a, b, c)
    sure runPerItem(la + lb * lc) == want and runInBlocks(la + lb * lc) == want
    sure fused(a + b * c) == want
    if k > 0: line.add ", "
    line.add "{\"n\": " & $n
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r2(nsEach(batchFor(n), body) / float(n))
    put "by_hand", (var e: seq[float]; newSeq(e, n); byHand(e, a, b, c); sink += e[n - 1])
    put "recorded_per_item", (sink += runPerItem(la + lb * lc)[n - 1])
    put "recorded_in_blocks", (sink += runInBlocks(la + lb * lc)[n - 1])
    put "fused_at_compile_time", (sink += fused(a + b * c)[n - 1])
    line.add "}"
  line.add "]}"
  echo line
  sure sink > 0.0

run()
