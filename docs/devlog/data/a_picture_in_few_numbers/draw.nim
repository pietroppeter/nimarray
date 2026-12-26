## Draws the greys of the post *A picture in few numbers* as SVG text, and its two charts. A grey goes
## between the two colours `--photo-dark` and `--photo-light` of docs/theme.nim; no colour is named here.
import std/strutils
import nimarray
import parts

const
  shades = 24
  wide = 340            ## the width of a figure, in the units of its viewBox
  margin = 8            ## the room of the two strips beside a part
  thick = 5             ## how wide a strip is

type
  Greys* = object
    ## Pixels, row by row: 0 is black, 1 is white, NaN is no pixel at all.
    rows*, columns*: int
    v*: seq[float]
  Panel* = object
    ## A picture and the words over it.
    g*: Greys
    words*: string

proc greys*(p: Array): Greys {.raises: ArrayError.} =
  Greys(rows: p.shape[0], columns: p.shape[1], v: toFloats(p))

proc framed(p: Array): Greys {.raises: ArrayError.} =
  ## A picture with an empty margin at its top and its left, as wide as the strips of `partGreys`.
  let (rows, columns) = (p.shape[0], p.shape[1])
  let room = full([rows + margin, columns + margin], NaN)
  room[margin .. _, margin .. _] = p
  greys(room)

proc missingGreys*(truth, sum: Array): Greys {.raises: ArrayError.} =
  ## What a sum still lacks: middle grey where it is right, lighter where light is missing, darker where there is too much.
  framed(0.5 + (truth - sum))

proc partGreys*(p: Parts; k: int): Greys {.raises: ArrayError.} =
  ## Part `k` with its column on the left and its row on top, each as strong as a grey can be. Middle grey is zero.
  proc strong(x: Array): Array {.raises: ArrayError.} =
    let most = toFloat(max(abs(x)))
    if most < 1e-9: x * 0.0 + 0.5 else: 0.5 + x / (2.0 * most)
  let (rows, columns) = (p.columns.shape[0], p.rows.shape[1])
  let room = full([rows + margin, columns + margin], NaN)
  room[margin .. _, margin .. _] = strong(p.part(k))
  room[margin .. _, 0 ..< thick] = expandDims(strong(p.columns[_, k]), 1)
  room[0 ..< thick, margin .. _] = strong(p.rows[k])
  greys(room)

# ---- pixels as SVG

func shade(x: float): int =
  ## 1 for white up to `shades` + 1 for black; 0 where there is no pixel.
  if x != x: 0 else: 1 + int((1.0 - min(max(x, 0.0), 1.0)) * float(shades) + 0.5)

func pixels(g: Greys): string =
  ## One unit a pixel: a light ground where there are pixels, and over it a path for each shade of dark. Runs of equal
  ## pixels become one piece of a path.
  var ground = ""
  var paths: array[shades + 2, string]
  proc piece(row, start, stop: int): string = "M" & $start & " " & $row & "h" & $(stop - start) & "v1H" & $start & "z"
  for r in 0 ..< g.rows:
    var start = 0
    var lit = -1                  # where the light ground of this row began
    while start < g.columns:
      let this = shade(g.v[r * g.columns + start])
      var stop = start + 1
      while stop < g.columns and shade(g.v[r * g.columns + stop]) == this: inc stop
      if this == 0:
        if lit >= 0: ground.add piece(r, lit, start)
        lit = -1
      else:
        if lit < 0: lit = start
        if this > 1: paths[this].add piece(r, start, stop)
      start = stop
    if lit >= 0: ground.add piece(r, lit, g.columns)
  result = "<path fill=\"var(--photo-light)\" d=\"" & ground & "\"/>"
  for k in 2 ..< paths.len:
    if paths[k].len > 0:
      result.add "<path fill=\"var(--photo-dark)\" fill-opacity=\"" & formatFloat(float(k - 1) / float(shades), ffDecimal, 3) &
        "\" d=\"" & paths[k] & "\"/>"

func svgOf*(g: Greys; label: string): string =
  ## One picture, as wide as the place it is put in.
  "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $g.columns & " " & $g.rows &
    "\" width=\"100%\" role=\"img\" aria-label=\"" & label & "\" shape-rendering=\"crispEdges\">" & pixels(g) & "</svg>"

func n(x: float): string = formatFloat(x, ffDecimal, 1)

func panels*(list: openArray[Panel]; perLine: int; label: string): string =
  ## Pictures of one shape, `perLine` on a line, each under its words.
  const gap = 8.0
  let each = (float(wide) - gap * float(perLine - 1)) / float(perLine)
  let scale = each / float(list[0].g.columns)
  let height = scale * float(list[0].g.rows)
  for k, panel in list:
    let x = float(k mod perLine) * (each + gap)
    let y = float(k div perLine) * (height + 28.0)
    result.add "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y + 12) & "\">" & panel.words &
      "</text><g transform=\"translate(" & n(x) & " " & n(y + 18) & ") scale(" & formatFloat(scale, ffDecimal, 4) & ")\">" &
      pixels(panel.g) & "</g>"
  let total = float((list.len + perLine - 1) div perLine) * (height + 28.0) - 8.0
  result = "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $wide & " " & n(total) & "\" width=\"" & $wide &
    "\" role=\"img\" aria-label=\"" & label & "\" shape-rendering=\"crispEdges\">" & result & "</svg>"

# ---- charts

const (left, right, top, high) = (34.0, 8.0, 26.0, 200.0)

func text(x, y: float; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

func rule(x1, y1, x2, y2, strength: float; dashed = false): string =
  "<line x1=\"" & n(x1) & "\" y1=\"" & n(y1) & "\" x2=\"" & n(x2) & "\" y2=\"" & n(y2) & "\" stroke=\"currentColor\" opacity=\"" & n(strength) & "\"" &
    (if dashed: " stroke-dasharray=\"4 3\"" else: "") & "/>"

func chart(inside, label: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $wide & " " & n(top + high + 40) & "\" width=\"" & $wide &
    "\" role=\"img\" aria-label=\"" & label & "\">" & inside & "</svg>"

type Curve* = object
  name*: string
  colour*: int                  ## 0, 1 or 2: which colour of the look; 3 for the ink
  off*: seq[float]              ## how far after 1, 2, 3... parts, in greys
  nameAt*: tuple[x, y: float]   ## where its name goes: a number of parts, and a number of greys

func curves*(list: openArray[Curve]; label: string): string =
  ## How far a sum is from the picture, for more and more parts.
  let last = list[0].off.len
  proc across(k: float): float = left + (float(wide) - left - right) * (k - 1.0) / float(last - 1)
  proc down(greys: float): float = top + high * (1.0 - greys / 80.0)
  var inside = text(0, 12, "lab", "start", "off by, in greys of 256")
  for greys in [0.0, 20.0, 40.0, 60.0, 80.0]:
    inside.add text(left - 6, down(greys) + 4, "lab", "end", $int(greys)) & rule(left, down(greys), float(wide) - right, down(greys), 0.2)
  for k in [1, 12, 24, 36, 48, 60, 72]: inside.add text(across(float(k)), top + high + 17, "lab", "middle", $k)
  inside.add text((left + float(wide) - right) / 2, top + high + 34, "lab", "middle", "parts added")
  for c in list:
    var points = ""
    for k, x in c.off: points.add n(across(float(k + 1))) & "," & n(down(x)) & " "
    inside.add "<g class=\"ax" & $c.colour & "\"><polyline points=\"" & points.strip & "\" fill=\"none\" stroke=\"" &
      (if c.colour < 3: "var(--ax)" else: "currentColor") & "\" stroke-width=\"2\" stroke-linejoin=\"round\"/></g>" &
      text(across(c.nameAt.x), down(c.nameAt.y), "lab", "start", c.name)
  chart(inside, label)

func weightsChart*(weights: seq[float]; edge: float; kept: int; label: string): string =
  ## The weights from the second on, as dots, and the most that a part of the noise alone weighs, as a line. The dots of the
  ## first `kept` parts have the first colour.
  let step = (float(wide) - left - right) / float(weights.len)
  proc down(w: float): float = top + high * (1.0 - w / 8.0)
  var inside = text(0, 12, "lab", "start", "weight of the part")
  for w in [0.0, 2.0, 4.0, 6.0, 8.0]: inside.add text(left - 6, down(w) + 4, "lab", "end", $int(w)) & rule(left, down(w), float(wide) - right, down(w), 0.2)
  inside.add rule(left, down(edge), float(wide) - right, down(edge), 0.9, dashed = true) &
    text(float(wide) - right, down(edge) - 8, "lab", "end", "the most that noise alone weighs")
  for i, w in weights:
    let x = left + (float(i) + 0.5) * step
    inside.add "<g class=\"ax" & (if i + 2 <= kept: "0" else: "1") & "\"><rect class=\"dot\" x=\"" & n(x - 4) & "\" y=\"" & n(down(w) - 4) & "\" width=\"8\" height=\"8\"/></g>"
    if i mod 2 == 0: inside.add text(x, top + high + 17, "lab", "middle", $(i + 2))
  inside.add text((left + float(wide) - right) / 2, top + high + 34, "lab", "middle", "part, from the second on")
  chart(inside, label)
