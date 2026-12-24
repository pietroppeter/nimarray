## Draws an array of counts as a picture: one square for a point, pale when it left early,
## dark when it left late, in the page's main colour when it has not left. It is SVG text and
## names no colour but the page's own, so it follows light and dark. nimarray's `draw` shows
## the numbers of a small array in tiles; this one is for twenty thousand points without
## numbers, and runs of equal squares become one piece of a path.
import std/strutils
import nimarray

const
  shades = 11
  wide = 340.0        ## the width of a picture, in the units of its viewBox

func shade(turns: int): int =
  ## 0 for the first points of a picture to leave, up to `shades` - 1; `turns` counts from
  ## them. It does not depend on the limit, so a point keeps its shade when there are more turns.
  int(float(turns) / float(turns + 9) * float(shades))

func fill(k: int): string =
  if k == shades: "fill=\"var(--primary)\""
  else: "fill=\"currentColor\" fill-opacity=\"" & formatFloat(0.05 + 0.08 * float(k), ffDecimal, 2) & "\""

proc squares(counts: Array; limit: int): string {.raises: ArrayError.} =
  ## The points as paths, one for each shade, a point one unit wide.
  let (rows, columns) = (counts.shape[0], counts.shape[1])
  let c = toInts(counts)
  let first = min(c)
  var paths: array[shades + 1, string]
  for r in 0 ..< rows:
    var start = 0
    while start < columns:
      template kind(k: int): int = (if c[r * columns + k] >= limit: shades else: shade(c[r * columns + k] - first))
      let this = kind(start)
      var stop = start + 1
      while stop < columns and kind(stop) == this: inc stop
      paths[this].add "M" & $start & " " & $r & "h" & $(stop - start) & "v1H" & $start & "z"
      start = stop
  for k, d in paths:
    if d.len > 0: result.add "<path " & fill(k) & " d=\"" & d & "\"/>"

func n(x: float): string = formatFloat(x, ffDecimal, 1)

func svg(height: float; label, inside: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(height) &
    "\" width=\"" & n(wide) & "\" role=\"img\" aria-label=\"" & label & "\" shape-rendering=\"crispEdges\">" & inside & "</svg>"

func legend(y: float; limit: int): string =
  ## The words under a picture: what pale, dark and coloured mean.
  proc text(x: float; s: string): string =
    "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y + 10) & "\">" & s & "</text>"
  result = text(0, "left early")
  for k in 0 ..< shades:
    result.add "<rect " & fill(k) & " x=\"" & n(56.0 + 7.0 * float(k)) & "\" y=\"" & n(y) & "\" width=\"7\" height=\"12\"/>"
  result.add text(138, "left late")
  result.add "<rect " & fill(shades) & " x=\"194\" y=\"" & n(y) & "\" width=\"12\" height=\"12\"/>" &
    text(210, "still here after " & $limit)

proc picture*(counts: Array; limit: int; label: string): string {.raises: ArrayError.} =
  ## One picture with its legend. The squares are in a group with `data-i`, which a page can
  ## make answer to a tap.
  let scale = wide / float(counts.shape[1])
  let height = scale * float(counts.shape[0])
  svg(height + 20, label, "<g data-i=\"picture\" transform=\"scale(" & formatFloat(scale, ffDecimal, 4) & ")\">" &
    squares(counts, limit) & "</g>" & legend(height + 7, limit))

proc pictures*(counts: openArray[Array]; limits: openArray[int]; label: string): string {.raises: ArrayError.} =
  ## Several pictures of the same shape, two on a line, each under its number of turns.
  const gap = 10.0
  let each = (wide - gap) / 2.0
  let scale = each / float(counts[0].shape[1])
  let height = scale * float(counts[0].shape[0])
  var inside = ""
  for k, a in counts:
    let x = float(k mod 2) * (each + gap)
    let y = float(k div 2) * (height + 24.0)
    inside.add "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y + 11) & "\">" & $limits[k] &
      (if limits[k] == 1: " turn" else: " turns") & "</text><g transform=\"translate(" & n(x) & " " & n(y + 16) & ") scale(" &
      formatFloat(scale, ffDecimal, 4) & ")\">" & squares(a, limits[k]) & "</g>"
  svg(float((counts.len + 1) div 2) * (height + 24.0), label, inside)
