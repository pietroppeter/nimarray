## Where the time of `eigh` and `svd` goes, on a square table of random numbers: the mirrors that make the table simple, the same mirrors
## used on the vectors, and the turns. It wants a clock in src/narry/factors.nim (`spent`), which was put there by hand for this post.
import narry, narry/factors, std/strutils
proc main() =
  let rng = randomState(5)
  var keep = 0
  for n in [200]:
    when defined(js):
      if n == 400: continue
    let s = rng.randn([n, n])
    let h = s + s.T
    for which in ["eigh", "svd"]:
      var best = [Inf, Inf, Inf]
      for r in 0 ..< (if n == 50: 200 else: 12):
        for k in 0 .. 3: spent[k] = 0.0
        if which == "eigh": keep += ndim(eigh(h).eigenvectors) else: keep += ndim(svd(s).U)
        for k in 0 .. 2: best[k] = min(best[k], spent[k])
      echo which, "|", n, "|", formatFloat(best[0], ffDecimal, 3), "|", formatFloat(best[1], ffDecimal, 3), "|", formatFloat(best[2], ffDecimal, 3)
  if keep == 0: echo keep
main()
