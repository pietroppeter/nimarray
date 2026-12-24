## Checks the toys of the post *Why arrays?* on the three targets:
##   nim r check.nim, nim js -d:nodejs -r check.nim, nimony c -r check.nim
import std/assertions
when defined(nimony): import std/syncio
import grid, memory

let nested: Nested = @[@[4, 9, 7, 2], @[6, 12, 10, 5], @[3, 8, 11, 1]]
let t = grid(3, 4, readings)
assert t[1, 2] == nested[1][2] and t[1, 2] == 10
assert nested.column(2) == @[7, 10, 11]
assert t.max(t.col(2)) == 11 and t.max(t.row(1)) == 12 and t.sum == 78
assert (t - t).sum == 0 and (t + t).sum == 156
assert (nested - nested)[2] == @[0, 0, 0, 0]
assert t.col(2).start == 2 and t.col(2).step == 4 and t.col(2).count == 3

for layout in [loPyList, loSeqSeq, loBlock]:
  let h = build(layout, 3, 4, readings)
  assert h.numberCount == 12
  assert h.order.len == h.blocks.len
  assert h.ask(quAll).values == readings
  assert h.ask(quRow).values == @[6, 12, 10, 5]
  assert h.ask(quColumn).values == @[7, 10, 11]
  assert h.ask(quItem).values == @[10]

let py = build(loPyList, 3, 4, readings)
assert py.blocks.len == 16 and py.cellCount == 43
assert py.ask(quAll).hops == 15 and py.ask(quColumn).hops == 6 and py.ask(quItem).hops == 2
let ss = build(loSeqSeq, 3, 4, readings)
assert ss.blocks.len == 4 and ss.ask(quAll).hops == 3 and ss.ask(quColumn).blocksVisited == 4
let one = build(loBlock, 3, 4, readings)
assert one.cellCount == 14
for q in [quAll, quRow, quColumn, quItem]:
  assert one.ask(q).hops == 1 and one.ask(q).blocksVisited == 2
echo "why arrays: ok"
