## Checks the toy on the three targets:
##   nim r toy_check.nim, nim js -d:nodejs -r toy_check.nim, nimony c -r toy_check.nim
import std/assertions
when defined(nimony): import std/syncio
import toy

let a = arange(12)
let m = a.reshape(@[3, 4])
assert m.sharesMemory(a) and m.strides == @[4, 1]
assert m.position(@[2, 1]) == 9
let t = m.transpose
assert t.shape == @[4, 3] and t.strides == @[1, 4] and t.sharesMemory(a)
assert t.values == @[0, 4, 8, 1, 5, 9, 2, 6, 10, 3, 7, 11]
assert not t.isContiguous
let flat = t.reshape(@[12])
assert not flat.sharesMemory(a) and flat.values == t.values
let odd = m.slice(1, 1, none, 2)
assert odd.shape == @[3, 2] and odd.strides == @[4, 2] and odd.offset == 1
assert odd.values == @[1, 3, 5, 7, 9, 11]
let back = a.slice(0, none, none, -1)
assert back.offset == 11 and back.strides == @[-1] and back.values[0] == 11
let row = arange(3).broadcastTo(@[4, 3])
assert row.strides == @[0, 1] and row.values == @[0, 1, 2, 0, 1, 2, 0, 1, 2, 0, 1, 2]
let w = arange(6).windows(3)
assert w.shape == @[4, 3] and w.values == @[0, 1, 2, 1, 2, 3, 2, 3, 4, 3, 4, 5]
m.put(@[0, 0], 99)
assert a.values[0] == 99 and t.values[0] == 99 and flat.values[0] == 0
let halves = a.slice(0, none, none, 2).reshape(@[2, 3])
assert halves.sharesMemory(a) and halves.strides == @[6, 2]
let grid = arange(16).reshape(@[4, 4])   # the pasta cutter of cut.nim: four views with a step of 2
let lower = grid.slice(1, 1, none, 2).slice(0, 1, none, 2)
assert lower.sharesMemory(grid) and lower.offset == 5 and lower.strides == @[8, 2]
assert lower.values == @[5, 7, 13, 15]
echo "toy: ok"
