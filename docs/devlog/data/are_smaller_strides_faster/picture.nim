## Draws one walk over a small array as the toy cache of cache.nim sees it, as SVG text. A
## tile is an item; the number in it says when the walk reads it (1 is first); the small
## letter is its line of memory; a dark tile is a read that had to fetch its line, a light
## one found the line in the cache. It names no colour: its classes are those of the
## drawings of an array (`.arr` in docs/theme.nim).
import cache

const
  side = 32
  pitch = 34
  margin = 3

type Picture* = object
  svg*: string
  reads*, fetches*: int

proc text(x, y: int; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $x & "\" y=\"" & $y & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc tile(x, y: int; class, number, letter: string): string =
  result = "<g class=\"tile " & class & "\"><rect x=\"" & $x & "\" y=\"" & $y & "\" width=\"" & $side &
    "\" height=\"" & $side & "\"/>"
  if number.len > 0: result.add text(x + side div 2, y + 24, "", "middle", number)
  if letter.len > 0: result.add text(x + 3, y + 9, "pos", "start", letter)
  result.add "</g>"

const
  fetched = "t9"     ## the dark shade: the line had to be fetched
  found = "t1"       ## the light shade: the line was in the cache

proc drawWalk*(walk: Walk; rows, cols, lineItems, sets, ways: int): Picture =
  ## The array of rows x cols items kept row after row, walked once with an empty cache of
  ## `sets` shelves of `ways` lines.
  var c = newCache(lineItems, sets, ways)
  var order = newSeq[int](rows * cols)
  var wasFetch = newSeq[bool](rows * cols)
  for step in 0 ..< rows * cols:
    let item = place(walk, step, rows, cols)
    order[item] = step + 1
    wasFetch[item] = c.read(item)
  let width = max(cols * pitch + 2 * margin, 230)     # room for the legend
  var parts = ""
  for r in 0 ..< rows:
    for col in 0 ..< cols:
      let item = r * cols + col
      parts.add tile(margin + col * pitch, margin + r * pitch, (if wasFetch[item]: fetched else: found),
                     $order[item], $char(ord('A') + item div lineItems))
  # the legend: one tile of each kind, and what it means, one under the other
  let top = margin + rows * pitch + 8
  parts.add tile(margin, top, fetched, "", "")
  parts.add text(margin + pitch + 4, top + 20, "lab", "start", "its line was fetched: slow")
  parts.add tile(margin, top + pitch, found, "", "")
  parts.add text(margin + pitch + 4, top + pitch + 20, "lab", "start", "its line was in the cache: fast")
  let height = top + pitch + side + margin
  result = Picture(reads: c.reads, fetches: c.fetches, svg:
    "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $height &
    "\" width=\"" & $width & "\" height=\"" & $height & "\" role=\"img\" aria-label=\"An array of " & $rows &
    " rows of " & $cols & " items read " & $walk & ": " & $c.fetches & " of " & $c.reads &
    " reads fetch a line\">" & parts & "</svg>")
