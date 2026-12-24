## Drawings of a toy array, as SVG text: the memory as a row of tiles, the array as a grid,
## and the strides as jumps between tiles. The same code draws the figures when the page is
## built and redraws them in the browser (explorer.nim). A drawing names no colour: its
## classes are styled in docs/theme.nim (`.arr`), from the tokens of the look.
import toy

const
  pitch = 27        ## from one tile to the next
  side = 25         ## a tile
  perRow = 12       ## tiles of memory in a row
  margin = 4
  width* = perRow * pitch + 2 * margin
  levels* = 12      ## shades a value can take (`t0` .. `t11` in theme.nim)

type Drawing = object
  parts: string
  height: int

proc level(value, top: int): int =
  ## The shade of a value: 0 is the lightest, `levels - 1` the darkest.
  if top <= 0: return 0
  result = value * (levels - 1) div top
  if result < 0: result = 0
  if result > levels - 1: result = levels - 1

proc text(d: var Drawing; x, y: int; s: string; class = "lab"; anchor = "start") =
  d.parts.add "<text x=\"" & $x & "\" y=\"" & $y & "\" class=\"" & class & "\" text-anchor=\"" &
    anchor & "\">" & s & "</text>"

proc tile(d: var Drawing; x, y: int; label, class: string; attrs = "") =
  ## A square tile with a number in it.
  d.parts.add "<g class=\"" & class & "\"" & attrs & "><rect x=\"" & $x & "\" y=\"" & $y &
    "\" width=\"" & $side & "\" height=\"" & $side & "\"/>"
  if label.len > 0:
    d.parts.add "<text x=\"" & $(x + side div 2) & "\" y=\"" & $(y + 17) & "\" text-anchor=\"middle\">" &
      label & "</text>"
  d.parts.add "</g>"

proc arrow(d: var Drawing; x1, y1, x2, y2: int; class: string) =
  ## A straight arrow, for an axis.
  d.parts.add "<path class=\"axis " & class & "\" d=\"M" & $x1 & " " & $y1 & " L" & $x2 & " " & $y2 & "\"/>"
  if x1 == x2:
    d.parts.add "<path class=\"head " & class & "\" d=\"M" & $(x2 - 3) & " " & $(y2 - 5) & " L" & $x2 & " " & $y2 &
      " L" & $(x2 + 3) & " " & $(y2 - 5) & " Z\"/>"
  else:
    d.parts.add "<path class=\"head " & class & "\" d=\"M" & $(x2 - 5) & " " & $(y2 - 3) & " L" & $x2 & " " & $y2 &
      " L" & $(x2 - 5) & " " & $(y2 + 3) & " Z\"/>"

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

proc signed(n: int): string =
  if n > 0: "+" & $n else: $n

proc memory(d: var Drawing; a: Toy; top, sel: int; jumps: bool) =
  ## The buffer as rows of tiles: the ones the array reads are shaded by their value, the
  ## others are left empty. Over one row, each axis is a jump from the first item read.
  let items = a.buffer.items
  var used = newSeq[bool](items.len)
  for p in a.positions: used[p] = true
  d.text(margin, d.height + 11, "memory: " & $items.len & " items")
  d.height += 18
  let oneRow = items.len <= perRow
  if jumps and oneRow and a.size > 0:
    # an arc per axis, from the first item to the one a step along that axis reaches
    let base = d.height + 40
    for k in 0 ..< a.shape.len:
      if a.shape[k] < 2: continue
      let x1 = margin + a.offset * pitch + side div 2
      let stride = a.strides[k]
      let class = "ax" & $(k mod 3)
      if stride == 0:
        # a step that goes nowhere: a loop, drawn to the left of the tile's middle
        d.parts.add "<circle class=\"jump " & class & "\" cx=\"" & $(x1 - 5) & "\" cy=\"" & $(base - 10) & "\" r=\"7\"/>"
        d.text(x1 - 5, base - 20, "0", "jumplab " & class, "middle")
        continue
      # two axes with the same stride make the same jump: the later one is drawn higher
      var same = 0
      for j in 0 ..< k:
        if a.shape[j] > 1 and a.strides[j] == stride: inc same
      let x2 = x1 + stride * pitch
      let rise = min(28, 9 + 3 * abs(stride)) + 9 * same
      # the arcs start and land a little apart, so that two axes do not hide each other
      let nudge = (k - 1) * 3
      d.parts.add "<path class=\"jump " & class & "\" d=\"M" & $(x1 + nudge) & " " & $(base - 2) & " Q" &
        $((x1 + x2) div 2) & " " & $(base - 2 * rise) & " " & $(x2 + nudge) & " " & $(base - 4) & "\"/>"
      d.parts.add "<path class=\"head " & class & "\" d=\"M" & $(x2 + nudge - 3) & " " & $(base - 6) & " L" &
        $(x2 + nudge) & " " & $(base - 1) & " L" & $(x2 + nudge + 3) & " " & $(base - 6) & " Z\"/>"
      d.text((x1 + x2) div 2 + nudge, base - rise - 3, signed(stride), "jumplab " & class, "middle")
    d.height += 42
  for p in 0 ..< items.len:
    let x = margin + (p mod perRow) * pitch
    let y = d.height + (p div perRow) * (pitch + 12)
    var class = "idle"
    if used[p]: class = "tile t" & $level(items[p], top)
    if p == sel: class.add " sel"
    d.tile(x, y, $items[p], class)
    d.text(x + side div 2, y + side + 9, $p, "pos", "middle")
  d.height += ((items.len + perRow - 1) div perRow) * (pitch + 12)

proc grid(d: var Drawing; a: Toy; x0, top, sel: int; ghosts: bool): int =
  ## The array as its shape says: a row, a table, or tables side by side for three axes.
  ## Returns the width it took. A cell read again through a stride of 0 is a ghost.
  let n = a.shape.len
  let cols = if n == 0: 1 else: a.shape[n - 1]
  let rows = if n >= 2: a.shape[n - 2] else: 1
  let blocks = if n >= 3: a.shape[0] else: 1
  let left = x0 + (if n >= 2: 24 else: 0)
  let y0 = d.height + 16 + (if n >= 3: 14 else: 0)
  let blockWidth = cols * pitch + 14
  # the axes, in the colours of their jumps
  if n >= 1:
    let class = "ax" & $((n - 1) mod 3)
    let y = y0 - 7
    d.arrow(left, y, left + min(cols * pitch - 2, 40), y, class)
    d.text(left + min(cols * pitch - 2, 40) + 4, y + 4, "axis " & $(n - 1), "axlab " & class)
  if n >= 2:
    let class = "ax" & $((n - 2) mod 3)
    let reach = min(rows * pitch - 2, 40)
    d.arrow(left - 9, y0, left - 9, y0 + reach, class)
    d.parts.add "<text class=\"axlab " & class & "\" text-anchor=\"middle\" transform=\"translate(" & $(left - 14) &
      " " & $(y0 + max(reach div 2, 17)) & ") rotate(-90)\">axis " & $(n - 2) & "</text>"
  if n >= 3:
    d.arrow(left, y0 - 21, left + blocks * blockWidth - 20, y0 - 21, "ax0")
    d.text(left + blocks * blockWidth - 16, y0 - 17, "axis 0", "axlab ax0")
  let positions = a.positions
  var index = newSeq[int](n)
  for count in 0 ..< positions.len:
    let col = if n >= 1: index[n - 1] else: 0
    let row = if n >= 2: index[n - 2] else: 0
    let blk = if n >= 3: index[0] else: 0
    var ghost = false
    if ghosts:
      for k in 0 ..< n:
        if a.strides[k] == 0 and index[k] > 0: ghost = true
    var class = "tile t" & $level(a.buffer.items[positions[count]], top)
    if ghost: class = "ghost"
    if count == sel: class.add " sel"
    d.tile(left + blk * blockWidth + col * pitch, y0 + row * pitch, $a.buffer.items[positions[count]], class,
           " data-i=\"" & $count & "\"")
    var k = n - 1
    while k >= 0:
      inc index[k]
      if index[k] < a.shape[k]: break
      index[k] = 0
      dec k
  d.height = y0 + rows * pitch + (if n >= 2: 0 else: 2)
  result = left - x0 + blocks * blockWidth - 14
  if n >= 2: d.height = max(d.height, y0 + 36)

proc top(a: Toy): int =
  result = 1
  for v in a.buffer.items: result = max(result, v)

proc drawArray*(a: Toy; sel = -1; jumps = true; ghosts = true): string =
  ## The picture this post is after: the memory on top, with the strides as jumps, and under
  ## it the array that reads it. `sel` marks one item in both.
  var d = Drawing()
  let selPos = if sel >= 0 and sel < a.size: a.positions[sel] else: -1
  d.memory(a, a.top, selPos, jumps)
  d.height += 8
  d.text(margin, d.height + 11, "the array: shape " & shapeText(a.shape))
  d.height += 14
  discard d.grid(a, margin, a.top, sel, ghosts)
  d.height += 6
  d.finish("An array of shape " & shapeText(a.shape) & " and the memory it reads")

proc drawGrid*(a: Toy; ghosts = true): string =
  ## Only the array, without its memory.
  var d = Drawing()
  let w = d.grid(a, margin, a.top, -1, ghosts)
  d.height += 6
  d.finish("An array of shape " & shapeText(a.shape), w + 2 * margin + 44)

proc drawSum*(a, b, c: Toy; sign = "+"): string =
  ## `a + b = c`, each as a grid on one line, shaded on the scale of the result. A ghost is a
  ## cell that is not in memory: a stride of 0 reads its neighbour again.
  var d = Drawing()
  let scale = c.top
  var x = margin
  let start = d.height
  var bottom = 0
  for i, operand in [a, b, c]:
    d.height = start
    if i > 0:
      d.text(x + 8, start + 16 + pitch * operand.shape[0] div 2 + 6, (if i == 1: sign else: "="), "sign", "middle")
      x += 16
    x += d.grid(operand, x, scale, -1, true) + 6
    bottom = max(bottom, d.height)
  d.height = bottom + 6
  d.finish("Two arrays stretched to one shape and their sum", max(x, 200))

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
