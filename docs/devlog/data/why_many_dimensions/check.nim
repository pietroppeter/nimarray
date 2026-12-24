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

let air = room()
assert air.shape == @[4, 3, 5, 8]
for i in 0 ..< 3 * 5 * 8:                                       # at the start the room is cold,
  let v = air.buffer.items[i]                                   # but for the heater and the window
  assert v == coldRoom or v == heater or v == window
for moment in 0 .. 3:
  for slice in 0 .. 2: assert air.at(@[moment, slice, 4, 0]) == heater
  assert air.at(@[moment, 0, 1, 7]) == window and air.at(@[moment, 0, 2, 7]) == window
assert air.at(@[3, 1, 0, 3]) > air.at(@[3, 1, 4, 3])            # in the end the ceiling is warmer than the floor
assert air.at(@[3, 0, 3, 6]) < air.at(@[3, 2, 3, 6])            # and it is colder by the window than on the far side

let sound = tune()
assert sound.shape == @[16000, 2]
assert sound.at(@[0, 0]) == 0 and sound.at(@[1, 0]) == 3138 and sound.at(@[4, 0]) == 11448
var loud = 0
for i in 0 ..< sound.buffer.items.len: loud = max(loud, abs(sound.buffer.items[i]))
assert loud <= loudest
echo "many axes: ok"
