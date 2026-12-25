## Draws an array of greys as SVG text: a missing pixel in the page's main colour, the others
## between the two colours `--photo-dark` and `--photo-light` of docs/theme.nim, so that light
## is light in both modes of the page. Runs of equal pixels become one piece of a path.
import std/strutils
import nimarray

const
  shades = 24
  wide = 340.0        ## the width of a figure, in the units of its viewBox

type Panel* = object
  ## A picture, or the piece of it that starts at `top`, `left`, and the words over it.
  p*: Array
  words*: string

func n(x: float): string = formatFloat(x, ffDecimal, 1)

func shade(x: float): int =
  ## 0 for white up to `shades` for black, and one more for a pixel that is missing.
  if x != x: shades + 1
  else: int((1.0 - min(max(x, 0.0), 1.0)) * float(shades) + 0.5)

proc pixels(p: Array): string {.raises: ArrayError.} =
  ## One unit a pixel: a light ground, and over it a path for each shade of dark.
  let (rows, columns) = (p.shape[0], p.shape[1])
  let v = toFloats(p)
  var paths: array[shades + 2, string]      # the last is for what is missing
  for r in 0 ..< rows:
    var start = 0
    while start < columns:
      let this = shade(v[r * columns + start])
      var stop = start + 1
      while stop < columns and shade(v[r * columns + stop]) == this: inc stop
      paths[this].add "M" & $start & " " & $r & "h" & $(stop - start) & "v1H" & $start & "z"
      start = stop
  result = "<rect fill=\"var(--photo-light)\" width=\"" & $columns & "\" height=\"" & $rows & "\"/>"
  for k in 1 ..< paths.len:
    if paths[k].len == 0: continue
    let paint = if k > shades: "fill=\"var(--primary)\""
                else: "fill=\"var(--photo-dark)\" fill-opacity=\"" & formatFloat(float(k) / float(shades), ffDecimal, 3) & "\""
    result.add "<path " & paint & " d=\"" & paths[k] & "\"/>"

func svg(height: float; label, inside: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(height) &
    "\" width=\"" & n(wide) & "\" role=\"img\" aria-label=\"" & label & "\" shape-rendering=\"crispEdges\">" & inside & "</svg>"

proc picture*(p: Array; label: string): string {.raises: ArrayError.} =
  ## One picture as wide as the figure, in a group with `data-i`, which a page can make answer
  ## to a tap.
  let scale = wide / float(p.shape[1])
  svg(scale * float(p.shape[0]), label, "<g data-i=\"picture\" transform=\"scale(" & formatFloat(scale, ffDecimal, 4) & ")\">" &
    pixels(p) & "</g>")

proc panels*(list: openArray[Panel]; perLine: int; label: string): string {.raises: ArrayError.} =
  ## Several pictures of one shape, `perLine` on a line, each under its words.
  const gap = 8.0
  let each = (wide - gap * float(perLine - 1)) / float(perLine)
  let scale = each / float(list[0].p.shape[1])
  let height = scale * float(list[0].p.shape[0])
  var inside = ""
  for k, panel in list:
    let x = float(k mod perLine) * (each + gap)
    let y = float(k div perLine) * (height + 26.0)
    inside.add "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y + 12) & "\">" & panel.words &
      "</text><g transform=\"translate(" & n(x) & " " & n(y + 18) & ") scale(" & formatFloat(scale, ffDecimal, 4) & ")\">" &
      pixels(panel.p) & "</g>"
  svg(float((list.len + perLine - 1) div perLine) * (height + 26.0) - 6.0, label, inside)
