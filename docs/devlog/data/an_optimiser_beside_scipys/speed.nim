## What a step of the optimiser costs, without the function it walks down, and the same walk on the backend that
## records. Prints lines `name | number | microseconds a step`; measure.sh runs it on C and on JavaScript.
import std/strutils
import nimarray
import ../../../../examples/scipy/optimize
when defined(js):
  proc now(): float {.importjs: "(performance.now() / 1000)@".}
else:
  import std/times
  proc now(): float = epochTime()

proc perStep(n, steps, times: int; backend = bkCpu; readAll = false; whole = false): float =
  ## The best of some walks. `whole` counts the function too: on a backend that records, nothing says which is which.
  result = Inf
  let scale = exp(linspace(0.0, 6.0, n, backend = backend))
  for i in 1 .. times:
    var spent = 0.0
    var w = lbfgs(ones(@[n], backend = backend), gtol = 0.0, ftol = 0.0, maxiter = steps)
    let start = now()
    while w.why == walking:
      let z = w.x * scale
      let slopes = tanh(z) + 0.01 * w.x
      let value = toFloat(sum(logaddexp(z, -z) / scale + 0.005 * w.x * w.x))
      if readAll:
        discard values(slopes)
        discard values(w.x)
      let before = now()
      w.tell(value, slopes)
      spent += now() - before
    if whole: spent = now() - start
    result = min(result, spent / float(w.nit) * 1e6)

proc show(name: string; n: int; micro: float) = echo name, " | ", n, " | ", formatFloat(micro, ffDecimal, 1)

discard perStep(100, 40, 20)
show("coefficients", 4, perStep(4, 40, 200))
show("coefficients", 650, perStep(650, 40, 100))
show("coefficients", 100_000, perStep(100_000, 40, 2))
when not defined(js):
  for steps in [10, 20, 40]:
    show("cpu", steps, perStep(650, steps, 5, whole = true))
    show("records", steps, perStep(650, steps, 2, bkTape, whole = true))
    show("records, read", steps, perStep(650, steps, 2, bkTape, readAll = true, whole = true))
