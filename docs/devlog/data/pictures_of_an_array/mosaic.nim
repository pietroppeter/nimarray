## A small mosaic: a fish of 192 tiles, as an array of shape (12, 16). Each item is the
## number of a colour. It is there so that reading memory in another order can be seen.
import toy

const rows = [
  "................",
  "...........o....",
  ".....ffff.....o.",
  "t...bbbbbbb.....",
  "tt.bbbbbbbbbb...",
  "tttbbsbbsbbebb..",
  "tttbbsbbsbbbbb..",
  "tt.byyyyyyyyb...",
  "t...byyyyyy.....",
  "......ff........",
  "................",
  "................"]

proc fish*(): Toy =
  ## The mosaic, 12 rows of 16 tiles: 0 water, 1 body, 2 belly, 3 eye, 4 fins, 5 stripes
  ## and bubbles.
  var items: seq[int] = @[]
  for row in rows:
    assert row.len == 16
    for c in row:
      case c
      of 'b': items.add 1
      of 'y': items.add 2
      of 'e': items.add 3
      of 'f', 't': items.add 4
      of 's', 'o': items.add 5
      else: items.add 0
  result = Toy(buffer: Buffer(items: items), shape: @[12, 16], strides: @[16, 1], offset: 0)
