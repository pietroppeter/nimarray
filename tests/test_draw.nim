## The drawings of an array (`nimarray/draw`, decision 0028): what a drawing knows of an array,
## the text drawing letter by letter (so the three targets write the same), and the SVG by
## what it holds: its tiles, its jumps, its ghosts, its words, its cuts.
import std/assertions
import nimarray
import nimarray/draw

include nimarray/compat/canfail

proc occurrences(s, part: string): int =
  ## How many times `part` is in `s`.
  result = 0
  var at = 0
  while at + part.len <= s.len:
    var same = true
    for k in 0 ..< part.len:
      if s[at + k] != part[k]:
        same = false
        break
    if same:
      result = result + 1
      at = at + part.len
    else: at = at + 1

proc has(s, part: string): bool = occurrences(s, part) > 0

proc run() {.canFail.} =
  let a = reshape(asarray(@[1, 2, 3, 4, 5, 6, 7, 8]), @[2, 4])

  # what a drawing knows of an array: the whole memory, and how the view reads it
  let odd = slice(a, 1, 1, step = 2)
  let s = strided(odd)
  assert s.viewed and s.shape == @[2, 2] and s.strides == @[4, 2] and s.offset == 1
  assert s.memory.shape == @[8] and s.memory.i == @[1'i64, 2, 3, 4, 5, 6, 7, 8]
  assert memory(odd).i.len == 8 and sharesMemory(odd, a)
  # the memory is a copy: writing in it does not reach the array
  var copyOfMemory = memory(a)
  copyOfMemory.i[0] = 99
  assert toInts(a)[0] == 1

  # the text drawing, letter by letter: by default the header and the array
  assert drawText(odd) == "shape (2, 2) of int64 on cpu\n  2  4\n  6  8"
  # with the memory: what it holds, what the array reads, the strides and the start
  assert drawText(odd, memory = true) == "memory: 8 items (^ marks the ones the array reads)\n" &
    "  1  2  3  4  5  6  7  8\n" &
    "     ^     ^     ^     ^\n" &
    "strides (4, 2), starts at item 1\n" &
    "shape (2, 2) of int64 on cpu\n" &
    "  2  4\n" &
    "  6  8"
  # floats are written the same on C, on JavaScript and on Nimony
  assert drawText(asarray(@[1.5, 2.25, -3.0, 100.5, 0.004, 12345.6])) ==
    "shape (6,) of float64 on cpu\n" &
    "    1.5   2.25     -3  100.5      0  12346"
  assert drawText(asarray(@[true, false]), memory = true) == "memory: 2 items (^ marks the ones the array reads)\n" &
    "  T  F\n  ^  ^\nstrides (1,), starts at item 0\nshape (2,) of bool on cpu\n  T  F"
  # three axes: a grid for each step of the first
  assert drawText(reshape(a, @[2, 2, 2])) == "shape (2, 2, 2) of int64 on cpu\n" &
    "axis 0: 0\n  1  2\n  3  4\naxis 0: 1\n  5  6\n  7  8"
  # a backend without views: the array alone, whatever is asked
  assert drawText(to(a, bkTape), memory = true) == "shape (2, 4) of int64 on tape\n" &
    "  1  2  3  4\n  5  6  7  8"

  # the SVG of `draw(a)`: the header and the array, and neither the memory nor the notes
  let bare = draw(odd)
  assert has(bare, "<svg class=\"arr alone\"") and has(bare, "<style>") and has(bare, "prefers-color-scheme: dark")
  assert has(bare, "shape (2, 2) of int64 on cpu")
  assert occurrences(bare, "<g class=\"tile t") == 4 and not has(bare, "memory") and not has(bare, "strides")
  assert not has(bare, "goes down")
  assert not has(draw(odd, header = false), "of int64 on cpu")
  assert has(draw(odd, notes = true), "axis 0 goes down, axis 1 goes across")
  # the options as arguments and as a whole are the same drawing
  assert draw(odd, memory = true, edge = 1) == draw(odd, drawOptions(memory = true, edge = 1))
  assert withoutStyle(draw(odd, memory = true)) == draw(odd, memory = true, style = false)
  # with the memory: one tile of memory for each item, in dashes when the array steps over it
  let svg = draw(odd, memory = true, notes = true)
  assert occurrences(svg, "<g class=\"idle") == 4
  assert occurrences(svg, "<g class=\"tile t") == 4 + 4          # four read in memory, four in the array
  assert occurrences(svg, "<path class=\"jump ") == 2           # a jump for each axis
  assert has(svg, ">+4</text>") and has(svg, ">+2</text>")
  assert has(svg, "strides (4, 2), starts at item 1")
  assert has(svg, "axis 0 goes down, axis 1 goes across")
  assert has(svg, "a tile in dashes is one the array steps over")
  # without its own colours, for a page that has them; and the rules such a page takes
  let plain = draw(odd, memory = true, style = false)
  assert has(plain, "<svg class=\"arr\"") and not has(plain, "<style>") and not has(plain, "#")
  assert has(drawCss(), ".arr .t11 rect") and not has(drawCss(), "#")
  # a broadcast: three items in memory, nine tiles, six of them ghosts, and a loop for the stride of 0
  let wide = draw(broadcastTo(asarray(@[1, 2, 3]), @[3, 3]), memory = true, notes = true)
  assert occurrences(wide, "<g class=\"ghost") == 6 and occurrences(wide, "<circle class=\"jump") == 1
  assert has(wide, "a tile in dashes is a ghost")
  # a marked item is marked in the memory and in the array
  assert occurrences(draw(a, drawOptions(sel = 5, memory = true)), " sel\"") == 2
  # and so are the items a view reads
  assert itemsReadBy(a, odd) == @[1, 3, 5, 7]
  assert occurrences(draw(a, mark = itemsReadBy(a, odd)), " sel\"") == 4
  assert occurrences(draw(a, mark = itemsReadBy(a, odd), memory = true), " sel\"") == 8
  assert fails(itemsReadBy(a, copy(odd)))
  # a backend without views draws the array and says why there is no memory
  let taped = draw(to(a, bkTape), memory = true)
  assert occurrences(taped, "<g class=\"tile t") == 8 and has(taped, "does not say how it keeps its numbers")
  assert has(taped, "of int64 on tape")

  # many axes: grids side by side, lines of grids, and beyond four only the first step
  let many = reshape(asarray(newSeq[int](2 * 2 * 3 * 2 * 2)), @[2, 2, 3, 2, 2])
  let drawn = draw(many, notes = true)
  assert occurrences(drawn, "<g class=\"tile t") == 2 * 3 * 2 * 2
  assert has(drawn, "axis 0: only the first of 2 is drawn")
  assert has(drawn, "a grid for each step of axis 2,") and has(drawn, "step of axis 1</text>")   # a long note wraps
  # named axes speak in the words
  var named = drawOptions(notes = true)
  named.axes = @[Axis(name: "rows", one: "row", labels: @[]), Axis(name: "columns", one: "column", labels: @[])]
  assert has(draw(a, named), "rows go down, columns go across")
  # a large array is cut, and the drawing says so
  let large = draw(reshape(asarray(newSeq[int](300 * 200)), @[300, 200]), memory = true)
  assert has(large, "memory: items 0 to 23 and 59976 to 59999 of 60000 are drawn")
  assert has(large, "axis 0: 0 to 23 and 276 to 299 of 300 are drawn")
  assert has(large, "axis 1: 0 to 23 and 176 to 199 of 200 are drawn")
  assert occurrences(large, "<g class=\"tile t") == 48 * 48 + 48
  assert occurrences(large, "class=\"skip\"") >= 3     # dots where the memory, the rows and the columns are cut
  # the head and the tail of each axis, as many steps as asked
  let big = reshape(asarray(newSeq[int](300 * 200)), @[300, 200])
  let edges = draw(big, edge = 3)
  assert occurrences(edges, "<g class=\"tile t") == 6 * 6
  assert has(edges, "axis 0: 0 to 2 and 297 to 299 of 300 are drawn")
  # and chosen steps in between
  assert headAndTail(10, 2) == @[0, 1, 8, 9] and headAndTail(10, 2, @[5]) == @[0, 1, 5, 8, 9]
  assert headAndTail(3, 2) == @[0, 1, 2]
  var between = drawOptions()
  between.keep = @[headAndTail(300, 2, @[150, 151]), headAndTail(200, 3)]
  let kept = draw(big, between)
  assert occurrences(kept, "<g class=\"tile t") == 6 * 6
  assert has(kept, "axis 0: 0 to 1, 150 to 151 and 298 to 299 of 300 are drawn")
  # an axis that fits is drawn whole whatever the edge
  assert not has(draw(a, edge = 2), "are drawn")
  assert has(draw(a, edge = 1), "axis 1: 0 and 3 of 4 are drawn")
  # as text: the head and the tail, with dots between
  let words = drawText(big)
  assert has(words, "...") and occurrences(words, "\n") < 30
  # a pixel: the last axis is the colour of a tile
  var colour = drawOptions(look = lkColour)
  let pixels = draw(asarray(@[255, 0, 0, 0, 0, 255], dtUint8).reshape(@[1, 2, 3]), colour)
  assert has(pixels, "fill=\"rgb(255,0,0)\"") and has(pixels, "fill=\"rgb(0,0,255)\"")
  assert occurrences(pixels, "<rect class=\"px\"") == 2
  # an empty array and an array with no axis are drawn, not refused
  assert has(draw(asarray(newSeq[int](0)), memory = true), "memory: 0 items")
  assert occurrences(draw(reshape(asarray(@[7]), newSeq[int](0))), "<g class=\"tile t") == 1

  # arrays side by side, on one scale
  let column = reshape(asarray(@[0, 10, 20]), @[3, 1])
  let row = asarray(@[1, 2, 3])
  let beside = drawBeside(@[strided(broadcastTo(column, @[3, 3])), strided(broadcastTo(row, @[3, 3])),
                            strided(column + row)], @["+", "="], drawOptions())
  assert occurrences(beside, "class=\"sign\"") == 2 and occurrences(beside, "<g class=\"ghost") == 12
  assert occurrences(beside, "<g class=\"tile t11") == 1   # only 23 is the strongest

try:
  run()
except ArrayError as e:
  assert false, e.msg
