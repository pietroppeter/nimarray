## Times one function of linear algebra, named on the command line, on square tables of random numbers. A program that runs only that: what a
## JavaScript engine learns from the calls before changes how fast the next ones are, and here that is the subject.
import narry, std/[os, strutils]
when defined(js):
  proc now(): float {.importjs: "performance.now()".}
else:
  import std/monotimes
  proc now(): float = float(getMonoTime().ticks) / 1e6

proc main() =
  let which = paramStr(1)
  let n = parseInt(paramStr(2))
  let rng = randomState(3)
  let a = rng.randn([n, n])
  let h = a + a.T
  let p = matmul(a, a.T) + eye(n)
  let signals = rng.randn([64, 1024])
  var kept = 0
  var best = Inf
  let start = now()
  var rounds = 0
  while rounds < 6 or now() - start < 700.0:
    let t = now()
    case which
    of "qr": kept += ndim(qr(a).R)
    of "eigh": kept += ndim(eigh(h).eigenvectors)
    of "eigvalsh": kept += ndim(eigvalsh(h))
    of "svd": kept += ndim(svd(a).S)
    of "svdvals": kept += ndim(svdvals(a))
    of "eig": kept += ndim(eig(a).eigenvectors)
    of "eigvals": kept += ndim(eigvals(a))
    of "solve": kept += ndim(solve(a, h))
    of "cholesky": kept += ndim(cholesky(p))
    of "rfft": kept += ndim(rfft(signals))
    else: quit("no function " & which)
    best = min(best, now() - t)
    rounds += 1
  if kept > 0: echo which, "|", n, "|", formatFloat(best, ffDecimal, 4)
main()
