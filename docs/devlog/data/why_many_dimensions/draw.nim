## Drawings of arrays with many axes, as SVG text. One rule draws them all (`drawNd`): the
## last two axes are a grid, the axis before them repeats the grid side by side, the one
## before that repeats the line of grids. The same code draws the figures when the page is
## built and redraws them in the browser (app.nim). Classes are styled in docs/theme.nim;
## the only colours written here are the ones a picture's own numbers say.
import nd

const
  margin = 4
  width* = 332          ## as the drawings of *Pictures of an array*: fits a phone
  levels = 12           ## shades a temperature can take (`t0` .. `t11` in theme.nim)

type
  Axis* = object
    name*: string         ## what its steps are, in the plural: "frames"
    one*: string          ## one step: "frame"
    labels*: seq[string]  ## a name for each step ("noon"); empty when a number will do
  Look* = enum
    lkShade      ## an item is a quantity: a shade from the lowest to the highest
    lkGrey       ## an item is a brightness from 0 to 255
    lkColour     ## the last axis holds the colours of a pixel: three items make one tile
  Picture* = object
    a*: Toy
    axes*: seq[Axis]      ## one for each axis of `a`
    look*: Look
    tint*: int            ## with lkGrey: -1 grey, 0 red, 1 green, 2 blue, 3 alpha
    tintByGrid*: bool     ## with lkGrey and three axes: the grids are the colours, in order
    lo*, hi*: int         ## with lkShade: the lowest and the highest of the whole array
    legend*: string       ## what a shade or a number means, written under the drawing, a line or more
    sel*: int             ## a tile to mark, counted in reading order, or -1
    tap*: bool            ## tiles carry `data-i`, to be pressed

  Drawing = object
    parts: string
    height: int

proc text(d: var Drawing; x, y: int; s: string; class = "lab"; anchor = "start") =
  d.parts.add "<text x=\"" & $x & "\" y=\"" & $y & "\" class=\"" & class & "\" text-anchor=\"" &
    anchor & "\">" & s & "</text>"

proc finish(d: Drawing; label: string; w = width): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $w & " " & $d.height &
    "\" width=\"" & $w & "\" height=\"" & $d.height & "\" role=\"img\" aria-label=\"" & label & "\">" &
    d.parts & "</svg>"

proc shapeText*(s: seq[int]): string =
  ## A shape as Python prints it: `(3, 4)`, `(12,)`, `()`.
  result = "("
  for i, n in s:
    if i > 0: result.add ", "
    result.add $n
  if s.len == 1: result.add ","
  result.add ")"

proc stepName*(axis: Axis; i: int): string =
  ## What step `i` of an axis is called: its label, or "frame 3".
  if axis.labels.len > 0: axis.labels[i] else: axis.one & " " & $i

proc rgb(r, g, b: int): string = "rgb(" & $r & "," & $g & "," & $b & ")"

proc tinted(v, tint: int): string =
  ## A brightness as a colour: grey, or the red, green or blue it stands for.
  case tint
  of 0: rgb(v, 0, 0)
  of 1: rgb(0, v, 0)
  of 2: rgb(0, 0, v)
  else: rgb(v, v, v)

proc numberClass(v, tint: int): string =
  ## A number is written light on a dark tile and dark on a light one.
  let seen = if tint == 2: v div 4 elif tint == 0: v div 2 else: v
  if seen < 120: "num on-dark" else: "num on-light"

proc drawNd*(p: Picture): string =
  ## The one rule. With lkColour the last axis is not laid out: it is the colour of the tile.
  var d = Drawing()
  let n = p.a.shape.len
  let pixel = p.look == lkColour
  let g = if pixel: n - 1 else: n          # the axes that are laid out on the page
  assert g <= 4, "this rule draws four axes at most"
  let cols = if g >= 1: p.a.shape[g - 1] else: 1
  let rows = if g >= 2: p.a.shape[g - 2] else: 1
  let grids = if g >= 3: p.a.shape[g - 3] else: 1
  let lines = if g >= 4: p.a.shape[g - 4] else: 1
  let gap = 8
  let avail = width - 2 * margin
  var perLine = grids
  if g == 3 and (avail - (grids - 1) * gap) div (grids * cols) < 5: perLine = (grids + 1) div 2
  var t = min(27, (avail - (perLine - 1) * gap) div (perLine * cols))
  if t < 2: t = 2
  let inner = if t >= 8: t - 1 else: t     # small tiles touch, so that a picture stays whole
  let numbers = not pixel and t >= 20
  let gridW = cols * t
  let gridH = rows * t
  let caption = if g >= 3: 13 else: 0
  let heading = if g >= 4: 15 else: 0
  let left = margin + (avail - perLine * gridW - (perLine - 1) * gap) div 2
  let gridLines = if g == 3: (grids + perLine - 1) div perLine else: lines
  let lineH = heading + caption + gridH + 8
  # the names: a heading over each line of grids, a caption over each grid
  for line in 0 ..< gridLines:
    let y = line * lineH
    if g >= 4: d.text(left, y + 11, stepName(p.axes[g - 4], line), "cap line")
    if g >= 3:
      for k in 0 ..< perLine:
        let which = if g == 3: line * perLine + k else: k
        if which < grids:
          # a name that is wider than its grid gives way to the number of the step
          var name = stepName(p.axes[g - 3], which)
          if name.len * 5 > gridW + gap - 2: name = $which
          d.text(left + k * (gridW + gap), y + heading + 10, name, "cap")
  # the tiles, in reading order
  var index = newSeq[int](n)
  var count = 0
  let total = p.a.size div (if pixel: p.a.shape[n - 1] else: 1)
  while count < total:
    let col = if g >= 1: index[g - 1] else: 0
    let row = if g >= 2: index[g - 2] else: 0
    let grid = if g >= 3: index[g - 3] else: 0
    let line = if g >= 4: index[g - 4] elif g == 3: grid div perLine else: 0
    let across = if g == 3: grid mod perLine else: grid
    let x = left + across * (gridW + gap) + col * t
    let y = line * lineH + heading + caption + row * t
    let where = p.a.position(index)
    let v = p.a.buffer.items[where]
    let attrs = " x=\"" & $x & "\" y=\"" & $y & "\" width=\"" & $inner & "\" height=\"" & $inner & "\"" &
      (if p.tap: " data-i=\"" & $count & "\"" else: "")
    case p.look
    of lkColour:
      let step = p.a.strides[n - 1]
      d.parts.add "<rect class=\"px\" fill=\"" & rgb(v, p.a.buffer.items[where + step],
        p.a.buffer.items[where + 2 * step]) & "\"" & attrs & "/>"
    of lkGrey:
      let tint = if p.tintByGrid: grid else: p.tint
      d.parts.add "<rect class=\"px\" fill=\"" & tinted(v, tint) & "\"" & attrs & "/>"
      if numbers:
        d.text(x + inner div 2, y + inner div 2 + 3, $v, numberClass(v, tint), "middle")
    of lkShade:
      var level = if p.hi > p.lo: (v - p.lo) * (levels - 1) div (p.hi - p.lo) else: 0
      level = max(0, min(levels - 1, level))
      d.parts.add "<g class=\"tile t" & $level & "\"><rect" & attrs & "/>"
      if numbers:
        d.parts.add "<text x=\"" & $(x + inner div 2) & "\" y=\"" & $(y + inner div 2 + 4) &
          "\" text-anchor=\"middle\">" & $v & "</text>"
      d.parts.add "</g>"
    if count == p.sel:
      d.parts.add "<rect class=\"pick\" x=\"" & $(x - 1) & "\" y=\"" & $(y - 1) & "\" width=\"" & $(inner + 2) &
        "\" height=\"" & $(inner + 2) & "\"/>"
    inc count
    var k = g - 1
    while k >= 0:
      inc index[k]
      if index[k] < p.a.shape[k]: break
      index[k] = 0
      dec k
  d.height = gridLines * lineH + 2
  # under the drawing, in words: which axis went where
  var notes: seq[string] = @[]
  if g >= 2: notes.add p.axes[g - 2].name & " go down, " & p.axes[g - 1].name & " go across"
  elif g == 1: notes.add p.axes[0].name & " go across"
  if g >= 4: notes.add "a grid for each " & p.axes[g - 3].one & ", a line of grids for each " & p.axes[g - 4].one
  elif g == 3: notes.add "a grid for each " & p.axes[g - 3].one
  if pixel: notes.add "a tile is a pixel: its " & $p.a.shape[n - 1] & " " & p.axes[n - 1].name & " are mixed"
  var line = ""
  for c in p.legend:                       # a legend may have several lines
    if c == '\n':
      notes.add line
      line = ""
    else: line.add c
  if line.len > 0: notes.add line
  for note in notes:
    d.text(margin, d.height + 11, note)
    d.height += 14
  d.height += 4
  d.finish("An array of shape " & shapeText(p.a.shape))

proc drawShape*(shape: seq[int]; axes: seq[Axis]; unit = "numbers"): string =
  ## A shape, read aloud: a box for each axis with its length and what its steps are, and
  ## how many items that makes.
  var d = Drawing()
  let n = shape.len
  let box = min(64, (width - 2 * margin - (n - 1) * 18) div max(n, 1))
  var total = 1
  for k in 0 ..< n:
    let x = margin + k * (box + 18)
    total = total * shape[k]
    d.parts.add "<g class=\"shape ax" & $(k mod 3) & "\"><rect x=\"" & $x & "\" y=\"2\" width=\"" & $box &
      "\" height=\"30\"/><text class=\"count\" x=\"" & $(x + box div 2) & "\" y=\"23\" text-anchor=\"middle\">" &
      $shape[k] & "</text><text class=\"axlab\" x=\"" & $(x + box div 2) & "\" y=\"45\" text-anchor=\"middle\">" &
      axes[k].name & "</text><text class=\"pos\" x=\"" & $(x + box div 2) & "\" y=\"56\" text-anchor=\"middle\">axis " &
      $k & "</text></g>"
    if k < n - 1: d.text(x + box + 9, 23, "×", "sign", "middle")
  d.text(margin, 74, "shape " & shapeText(shape) & ": " & $n & (if n == 1: " axis, " else: " axes, ") & $total & " " & unit)
  d.height = 80
  d.finish("The shape " & shapeText(shape))

proc drawPixel*(values: seq[int]): string =
  ## One pixel: the tile, and the numbers that make it, each on a tile of its own colour.
  var d = Drawing()
  const names = ["red", "green", "blue", "alpha"]
  d.parts.add "<rect class=\"px\" fill=\"" & rgb(values[0], values[1], values[2]) & "\" x=\"" & $margin &
    "\" y=\"4\" width=\"40\" height=\"40\"/>"
  d.text(margin + 52, 29, "=", "sign", "middle")
  for k in 0 ..< values.len:
    let x = margin + 66 + k * 62
    d.parts.add "<rect class=\"px\" fill=\"" & tinted(values[k], k) & "\" x=\"" & $x & "\" y=\"4\" width=\"54\" height=\"40\"/>"
    d.text(x + 27, 29, $values[k], numberClass(values[k], k), "middle")
    d.text(x + 27, 56, names[k], "cap", "middle")
  d.height = 62
  d.finish("A pixel and its numbers")

proc drawWave*(sound: Toy; names: seq[string]; first, count: int): string =
  ## `count` samples of a sound from sample `first`, a line of dots for each channel: a dot's
  ## height is where the cone of the loudspeaker is at that moment.
  var d = Drawing()
  let half = 34
  let step = (width - 2 * margin - 8) div count
  for channel in 0 ..< sound.shape[1]:
    let top = channel * (2 * half + 30)
    let mid = top + 16 + half
    d.text(margin, top + 11, names[channel], "cap")
    d.parts.add "<path class=\"zero\" d=\"M" & $margin & " " & $mid & " H" & $(width - margin) & "\"/>"
    var path = ""
    for i in 0 ..< count:
      let v = sound.at(@[first + i, channel])
      let x = margin + 4 + i * step
      let y = mid - v * half div 14000
      path.add (if i == 0: "M" else: " L") & $x & " " & $y
      d.parts.add "<circle class=\"dot ax" & $channel & "\" cx=\"" & $x & "\" cy=\"" & $y & "\" r=\"1.6\"/>"
    d.parts.add "<path class=\"wave ax" & $channel & "\" d=\"" & path & "\"/>"
    d.height = mid + half + 4
  d.text(margin, d.height + 11, "samples go across: the first " & $count & " are drawn")
  d.text(margin, d.height + 25, "up: the cone is pushed out; down: it is pulled in")
  d.height += 32
  d.finish("The first samples of a sound in two channels")
