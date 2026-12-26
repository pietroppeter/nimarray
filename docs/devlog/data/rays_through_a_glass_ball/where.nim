## Counts what one picture of the post *Rays through a glass ball* asks of its backend, and what each kind of request takes, with
## the stopwatch of the post *Where a fit spends its time*:
##   nim r -d:danger --path:src --path:docs/devlog/data/where_a_fit_spends_its_time -d:narryBackends=watch where.nim > where.txt
import std/[algorithm, strutils]
import narry
import tracer
import watch

let like = zeros([1], dtFloat32, bkWatch)
discard toFloats(picture(camera(), scene(), 240, 320, like))
spent.setLen(0)
const times = 5
for k in 1 .. times: discard toFloats(picture(camera(), scene(), 240, 320, like))
var calls = 0
var ns, items = 0.0
spent.sort(proc (a, b: Spent): int = cmp(b.ns, a.ns))
for s in spent:
  calls += s.calls
  ns += s.ns
  items += s.items
echo "all | ", calls div times, " | ", formatFloat(ns / 1e6 / times, ffDecimal, 2), " | ", int(items / times)
for s in spent:
  echo s.what, " | ", s.calls div times, " | ", formatFloat(s.ns / 1e6 / times, ffDecimal, 2), " | ", int(s.items / times)
