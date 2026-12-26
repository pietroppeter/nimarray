## Times the decompositions on tables of many shapes: run with src/ as it is, and with mirrors_in_blocks.patch applied. Microseconds a call, on C.
import narry, std/[strutils, monotimes, os]
proc now(): float = float(getMonoTime().ticks)
template time(name: string; body: untyped) =
  block:
    var best = Inf
    var spent = 0.0
    while spent < 1.5e8:
      let s = now()
      body
      let t = now() - s
      spent += t
      best = min(best, t)
    echo name, "|", formatFloat(best / 1e3, ffDecimal, 1)
var keep = 0
proc main() =
  let rng = randomState(5)
  for (m, n) in [(64, 64), (100, 100), (128, 128), (160, 160), (200, 200), (400, 400), (800, 800), (1000, 20), (2000, 100), (100, 1000)]:
    let s = rng.randn([m, n])
    let at = $m & "x" & $n
    time("qr " & at): keep += ndim(qr(s).Q)
    if m == n:
      let h = s + s.T
      time("eigvalsh " & at): keep += ndim(eigvalsh(h))
      time("eigh " & at): keep += ndim(eigh(h).eigenvectors)
    time("svd " & at): keep += ndim(svd(s, fullMatrices = false).U)
  if keep == 0: echo keep
main()
