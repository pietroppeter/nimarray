## The town as SVG text, for what a page shows before its script runs.
import std/[strutils, math]
import narry except round
import town, view

proc skyRow(p: Palette; which: Array; hour: float): string {.raises: ArrayError.} =
  let c = toFloats(p.between(which, hour))
  "rgb(" & $int(math.round(255 * c[0])) & "," & $int(math.round(255 * c[1])) & "," & $int(math.round(255 * c[2])) & ")"

proc svgOf*(pic: Picture; colours: Array; p: Palette; hour: float; label: string): string {.raises: ArrayError.} =
  let xy = toFloats(pic.points)
  let rgb = toFloats(colours)
  result = "<svg class=\"town\" viewBox=\"0 0 720 560\" role=\"img\" aria-label=\"" & label & "\"><defs><linearGradient id=\"town-sky\" x2=\"0\" y2=\"1\">" &
    "<stop stop-color=\"" & skyRow(p, p.high, hour) & "\"/><stop offset=\"1\" stop-color=\"" & skyRow(p, p.low, hour) &
    "\"/></linearGradient></defs><rect width=\"720\" height=\"560\" fill=\"url(#town-sky)\"/><g fill=\"currentColor\" stroke=\"currentColor\" stroke-width=\"7\" stroke-linejoin=\"round\" transform=\"scale(.1)\">"
  for f in toInts(pic.order):
    var c = "#"
    for k in 0 .. 2: c.add toHex(int(math.round(255 * rgb[3 * f + k])), 2)
    result.add "<path color=\"" & c & "\" d=\"M"
    # tenths of a unit, each corner counted from the one before, so that the page is smaller
    var (x, y) = (0, 0)
    for k in 0 .. 3:
      let (a, b) = (int(math.round(10 * xy[8 * f + 2 * k])), int(math.round(10 * xy[8 * f + 2 * k + 1])))
      if k == 1: result.add "l"
      elif k > 1: result.add " "
      result.add $(a - x) & "," & $(b - y)
      (x, y) = (a, b)
    result.add "z\"/>"
  result.add "</g></svg>"

proc framed*(drawing: string): string = "<div class=\"app-town\">" & drawing & "</div>"      ## in the frame of the figure it stands in for
