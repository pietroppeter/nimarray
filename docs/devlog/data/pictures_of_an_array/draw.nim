## Drawings of a toy array, as SVG text. Since the step *A standard way to draw an array* the
## drawing itself is the library's (`src/nimarray/draw.nim`, which was lifted from this file):
## here a toy array is handed to it, so the figures of this post and the library's drawings
## cannot drift apart. What stays here is what only this post draws: the mosaic and the dog
## cut into piles. The same code draws the figures when the page is built and redraws them in
## the browser (explorer.nim). A drawing names no colour: its classes are styled in
## docs/theme.nim (`.arr`), from the tokens of the look.
import toy
import nimarray/values
import nimarray/draw as lib

const
  margin = 4
  width* = drawingWidth
  levels* = 12      ## shades a value can take (`t0` .. `t11`)

type Drawing = object
  parts: string
  height: int

proc finish(d: Drawing; label: string; w = width): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $w & " " & $d.height &
    "\" width=\"" & $w & "\" height=\"" & $d.height & "\" role=\"img\" aria-label=\"" & label & "\">" &
    d.parts & "</svg>"

proc shapeText*(s: seq[int]): string =
  ## A shape as Python prints it: `(3, 4)`, `(12,)`.
  result = "("
  for i, n in s:
    if i > 0: result.add ", "
    result.add $n
  if s.len == 1: result.add ","
  result.add ")"

proc top(a: Toy): int =
  result = 1
  for v in a.buffer.items: result = max(result, v)

proc strided*(a: Toy): Strided =
  ## The toy array as the library's drawing wants an array: its memory, and how it is read.
  Strided(memory: valuesOf(a.buffer.items), shape: a.shape, strides: a.strides, offset: a.offset, viewed: true)

proc options(top: int; memory = true; sel = -1; jumps = true; ghosts = true): DrawOptions =
  ## The site has the colours (`style = false`), and a shade runs from 0 to the highest item.
  result = drawOptions(memory = memory, header = memory, notes = true, style = false, sel = sel, jumps = jumps, ghosts = ghosts)
  result.hi = float(top)

proc drawArray*(a: Toy; sel = -1; jumps = true; ghosts = true): string =
  ## The picture this post is after: the memory on top, with the strides as jumps, and under
  ## it the array that reads it. `sel` marks one item in both.
  lib.draw(strided(a), options(a.top, true, sel, jumps, ghosts))

proc drawGrid*(a: Toy; ghosts = true): string =
  ## Only the array, without its memory.
  lib.draw(strided(a), options(a.top, false, -1, true, ghosts))

proc drawSum*(a, b, c: Toy; sign = "+"): string =
  ## `a + b = c`, each as a grid on one line, shaded on the scale of the result. A ghost is a
  ## cell that is not in memory: a stride of 0 reads its neighbour again.
  drawBeside(@[strided(a), strided(b), strided(c)], @[sign, "="], options(c.top, false))

proc drawMosaic*(a: Toy; tileSize = 0): string =
  ## A picture made of tiles: each item is a tile, its value one of a few colours (`m0`..).
  ## No numbers: what shows is the order in which the array reads its memory.
  var d = Drawing()
  let n = a.shape.len
  let cols = if n == 0: 1 else: a.shape[n - 1]
  let rows = if cols == 0: 0 else: a.size div cols
  var t = tileSize
  if t == 0:
    t = min(16, (width - 2 * margin) div max(cols, 1))
    t = max(3, min(t, 360 div max(rows, 1)))
  let values = a.values
  for i in 0 ..< values.len:
    d.parts.add "<rect class=\"m" & $values[i] & "\" x=\"" & $(margin + (i mod cols) * t) & "\" y=\"" &
      $(margin + (i div cols) * t) & "\" width=\"" & $(t - 1) & "\" height=\"" & $(t - 1) & "\"/>"
  d.height = rows * t + 2 * margin
  d.finish("A mosaic read as " & $rows & " rows of " & $cols & " tiles", cols * t + 2 * margin)

proc drawCut*(whole: Toy; pieces: seq[Toy]; chosen = -1; tileSize = 8): string =
  ## A picture and the piles it was cut into (cut.nim). On top the whole picture, as it lies
  ## in memory: when a pile is `chosen`, the tiles it does not read are dimmed. Under it the
  ## piles, side by side, two to a row; each is a group with `data-i`, to be pressed.
  var d = Drawing()
  let t = tileSize
  let cols = whole.shape[1]
  var read = newSeq[bool](whole.buffer.items.len)
  if chosen >= 0 and chosen < pieces.len:
    for p in pieces[chosen].positions: read[p] = true
  for p in 0 ..< read.len:
    let dim = if chosen >= 0 and not read[p]: " dim" else: ""
    d.parts.add "<rect class=\"m" & $whole.buffer.items[p] & dim & "\" x=\"" & $(margin + t + 4 + (p mod cols) * t) &
      "\" y=\"" & $(margin + (p div cols) * t) & "\" width=\"" & $(t - 1) & "\" height=\"" & $(t - 1) & "\"/>"
  let w = cols * t + 2 * (margin + t + 4)   # room for the gap between two piles, and their frame
  d.height = whole.shape[0] * t + margin
  if pieces.len > 1:
    let gap = 2 * t
    let perLine = 2
    let pw = pieces[0].shape[1] * t
    let ph = pieces[0].shape[0] * t
    let left = (w - perLine * pw - (perLine - 1) * gap) div 2
    let top = d.height + gap
    for i, piece in pieces:
      let x0 = left + (i mod perLine) * (pw + gap)
      let y0 = top + (i div perLine) * (ph + gap)
      d.parts.add "<g data-i=\"" & $i & "\">"
      let values = piece.values
      let pc = piece.shape[1]
      for k in 0 ..< values.len:
        d.parts.add "<rect class=\"m" & $values[k] & "\" x=\"" & $(x0 + (k mod pc) * t) & "\" y=\"" &
          $(y0 + (k div pc) * t) & "\" width=\"" & $(t - 1) & "\" height=\"" & $(t - 1) & "\"/>"
      if i == chosen:
        d.parts.add "<rect class=\"pick\" x=\"" & $(x0 - 3) & "\" y=\"" & $(y0 - 3) & "\" width=\"" &
          $(pw + 5) & "\" height=\"" & $(ph + 5) & "\"/>"
      d.parts.add "</g>"
    d.height = top + ((pieces.len + perLine - 1) div perLine) * (ph + gap) - gap + margin
  d.height += margin
  d.finish("A picture of " & $whole.shape[0] & " rows of " & $cols & " tiles and the " & $pieces.len &
    " piles it was cut into", w)
