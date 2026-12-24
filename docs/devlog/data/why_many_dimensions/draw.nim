## Drawings of arrays with many axes, as SVG text. One rule draws them all (`drawNd`): the
## last two axes are a grid, the axis before them repeats the grid side by side, the one
## before that repeats the line of grids. The same code draws the figures when the page is
## built and redraws them in the browser (app.nim). Classes are styled in docs/theme.nim;
## the only colours written here are the ones a picture's own numbers say.
import nd
import nimarray/values
import nimarray/draw as lib
export lib.Axis, lib.Look

const
  margin = 4
  width* = 332          ## as the drawings of *Pictures of an array*: fits a phone
  levels = 12           ## shades a temperature can take (`t0` .. `t11` in theme.nim)

type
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
  ## The one rule, which is now the library's (`draw` of `src/nimarray/draw.nim`, lifted from
  ## here): the picture is handed to it. With lkColour the last axis is not laid out: it is
  ## the colour of the tile.
  var o = drawOptions(memory = false, header = false, notes = true, style = false, sel = p.sel, arrows = false, tap = p.tap, look = p.look,
                      legend = p.legend)
  o.axes = p.axes
  o.tint = p.tint
  o.tintByGrid = p.tintByGrid
  o.lo = float(p.lo)
  o.hi = float(p.hi)
  o.minTile = 5
  o.maxTiles = 20000   # the batch of clips is drawn whole
  lib.draw(Strided(memory: valuesOf(p.a.buffer.items), shape: p.a.shape, strides: p.a.strides,
                   offset: p.a.offset, viewed: true), o)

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
