## Checks the toy with many axes and the scenes on the three targets:
##   nim r check.nim, nim js -d:nodejs -r check.nim, nimony c -r check.nim
import std/assertions
when defined(nimony): import std/syncio
import nd, scenes

let a = arange(24).reshape(@[2, 3, 4])
assert a.strides == @[12, 4, 1]
let sheet = a.pick(0, 1)                      # a[1]
assert sheet.shape == @[3, 4] and sheet.offset == 12 and sheet.sharesMemory(a)
let column = a.pick(2, 3)                     # a[:, :, 3]
assert column.shape == @[2, 3] and column.strides == @[12, 4] and column.values == @[3, 7, 11, 15, 19, 23]
assert a.pick(0, 1).pick(0, 2).pick(0, 3).shape.len == 0 and a.at(@[1, 2, 3]) == 23
let first = a.moveAxis(2, 0)                  # np.moveaxis(a, 2, 0)
assert first.shape == @[4, 2, 3] and first.strides == @[1, 12, 4] and first.sharesMemory(a)
assert a.sumAxis(0).values == @[12, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 34]
assert a.meanAxis(2).values == @[1, 5, 9, 13, 17, 21]
assert fromItems(@[2, 2], @[-3, 2, -1, -2]).meanAxis(1).values == @[-1, -2]   # rounded down, as //
assert stack(@[sheet, sheet]).shape == @[2, 3, 4]

let colour = picture()
assert colour.shape == @[10, 12, 3] and colour.strides == @[36, 3, 1]
assert colour.pick(0, 5).pick(0, 4).values == @[215, 40, 35]      # the red back
assert leaf().pick(0, 5).pick(0, 4).values != colour.pick(0, 5).pick(0, 4).values   # `over` made a new picture
assert grey(colour).shape == @[10, 12] and grey(colour).at(@[5, 4]) == 96
let film = clip()
assert film.shape == @[8, 10, 12, 3] and film.strides == @[360, 36, 3, 1]
assert film.pick(0, 0).values == colour.values == false          # frame 0 has the ladybird at column 0
assert film.pick(0, 3).values == colour.values                   # frame 3 is the picture
let strip = film.pick(1, 5)                                      # clip[:, 5]: one row through time
assert strip.shape == @[8, 12, 3] and strip.sharesMemory(film)
assert batch().shape == @[4, 8, 10, 12, 3] and batch().size == 11520
assert batch().pick(0, 3).pick(0, 0).values == film.pick(0, 7).values   # the last clip runs backwards

let valley = weather()
assert valley.shape == @[4, 3, 5, 6]
for moment in 0 .. 3: assert valley.at(@[moment, 0, houseRow, houseCol]) == notebookDay[moment]
assert valley.at(@[1, 2, 0, 0]) == 9 - 12 - 2

let sound = tune()
assert sound.shape == @[16000, 2]
assert sound.at(@[0, 0]) == 0 and sound.at(@[1, 0]) == 3138 and sound.at(@[4, 0]) == 11448
var loud = 0
for i in 0 ..< sound.buffer.items.len: loud = max(loud, abs(sound.buffer.items[i]))
assert loud <= loudest
echo "many axes: ok"
