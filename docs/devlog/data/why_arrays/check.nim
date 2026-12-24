## Checks the toys of the post *Why arrays?* on the three targets:
##   nim r check.nim, nim js -d:nodejs -r check.nim, nimony c -r check.nim
import std/assertions
when defined(nimony): import std/syncio
import tray, memory

let nested: Nested = @[@[3, 1, 4, 1], @[5, 9, 2, 6], @[5, 3, 5, 8]]
let t = tray(3, 4, biscuits)
assert t[1, 2] == nested[1][2]
assert nested.column(2) == @[4, 2, 5]
assert t.sum(t.col(2)) == 11 and t.sum(t.row(1)) == 22 and t.sum == 52
assert (t + t).items == (t * 2).items
assert (nested + nested)[2] == @[10, 6, 10, 16]
assert t.col(2).start == 2 and t.col(2).step == 4 and t.col(2).count == 3

for layout in [loPyList, loSeqSeq, loBlock]:
  let h = build(layout, 3, 4, biscuits)
  assert h.numberCount == 12
  assert h.order.len == h.blocks.len
  assert h.ask(quAll).answer == 52
  assert h.ask(quRow).answer == 22
  assert h.ask(quColumn).answer == 11
  assert h.ask(quItem).answer == 2

let py = build(loPyList, 3, 4, biscuits)
assert py.blocks.len == 16 and py.cellCount == 43
assert py.ask(quAll).hops == 15 and py.ask(quColumn).hops == 6 and py.ask(quItem).hops == 2
let ss = build(loSeqSeq, 3, 4, biscuits)
assert ss.blocks.len == 4 and ss.ask(quAll).hops == 3 and ss.ask(quColumn).blocksVisited == 4
let one = build(loBlock, 3, 4, biscuits)
assert one.cellCount == 14
for q in [quAll, quRow, quColumn, quItem]:
  assert one.ask(q).hops == 1 and one.ask(q).blocksVisited == 2
echo "why arrays: ok"
