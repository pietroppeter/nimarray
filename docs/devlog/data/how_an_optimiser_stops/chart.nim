## The two drawings of the post *How an optimiser stops*, as SVG text in the page's own colours: a valley
## seen from above with a walk in it, and a chart of distances on a scale of powers of ten.
import std/[strutils, math]
import nimarray

const
  wide = 340.0
  columns = 68
  rows = 60
  west* = -2.0       ## the piece of the ground that is drawn
  east* = 2.0
  south* = -1.0
  north* = 2.5
  bands = 12

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func text(x, y: float; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc ground(): string {.raises: ArrayError.} =
  ## Rosenbrock's valley, a row and a column broadcast into a map: the darker, the higher.
  let x = linspace(west, east, columns)
  let y = expandDims(linspace(north, south, rows), 1)
  let height = (1 - x) ^ 2 + 100 * (y - x ^ 2) ^ 2
  let v = toFloats(log10(height + 0.05))
  let cell = wide / float(columns)
  for band in 1 ..< bands:
    var path = ""
    for r in 0 ..< rows:
      var start = 0
      while start < columns:
        proc of0(c: int): int = min(bands - 1, max(0, int((v[r * columns + c] + 1.3) / 4.9 * float(bands))))
        let this = of0(start)
        var stop = start + 1
        while stop < columns and of0(stop) == this: inc stop
        if this == band: path.add "M" & $start & " " & $r & "h" & $(stop - start) & "v1H" & $start & "z"
        start = stop
    if path.len > 0:
      result.add "<path fill=\"var(--secondary)\" fill-opacity=\"" & formatFloat(0.72 * float(band) / float(bands - 1), ffDecimal, 2) & "\" d=\"" & path & "\"/>"
  result = "<g data-i=\"ground\" shape-rendering=\"crispEdges\" transform=\"scale(" & formatFloat(cell, ffDecimal, 4) & ")\"><rect fill=\"var(--paper)\" width=\"" &
    $columns & "\" height=\"" & $rows & "\"/>" & result & "</g>"

var kept = ""        # the ground does not change: it is computed once

proc valleyMap*(path: seq[(float, float)]; look: (float, float); looking: bool): string {.raises: ArrayError.} =
  ## The walk so far, a square at each step, and the place looked at now, when it is not a step yet.
  if kept.len == 0: kept = ground()
  let high = wide * float(rows) / float(columns)
  proc at(p: (float, float)): (float, float) =
    ((p[0] - west) / (east - west) * wide, (north - p[1]) / (north - south) * high)
  var line = ""
  var marks = ""
  let first = max(0, path.len - 400)
  for i in first ..< path.len:
    let (x, y) = at(path[i])
    if abs(x) > 5000 or abs(y) > 5000: continue
    line.add (if line.len == 0: "M" else: "L") & n(x) & " " & n(y)
    if i == 0 or i == path.len - 1 or path.len < 120:
      marks.add "<rect class=\"dot\" x=\"" & n(x - 3) & "\" y=\"" & n(y - 3) & "\" width=\"6\" height=\"6\"/>"
  let (bx, by) = at((1.0, 1.0))
  result = "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"A curved valley from above, with a walk of " & $(path.len - 1) & " steps in it\">" & kept &
    "<g class=\"ax0\"><path class=\"axis\" fill=\"none\" d=\"" & line & "\"/>" & marks & "</g>"
  if looking:
    let (x, y) = at(look)
    if abs(x) < 5000 and abs(y) < 5000:
      result.add "<rect fill=\"none\" stroke=\"var(--ink)\" stroke-width=\"1.5\" x=\"" & n(x - 5) & "\" y=\"" & n(y - 5) & "\" width=\"10\" height=\"10\"/>"
  result.add "<path stroke=\"var(--ink)\" stroke-width=\"2\" d=\"M" & n(bx - 6) & " " & n(by) & "h12M" & n(bx) & " " & n(by - 6) & "v12\"/></svg>"

type Dots* = object
  name*: string
  values*: seq[float]       ## one for each series; what is under the scale is drawn at its left end

proc distanceChart*(list: seq[Dots]; series: seq[string]; limit: float; along, label: string): string =
  ## A line for each name with a square for each series, on powers of ten from -16 to 1, and `limit` as an upright line.
  const (left, right, first, last, each) = (6.0, 12.0, -16.0, 1.0, 34.0)
  proc x(v: float): float = left + (max(first, min(last, log10(max(v, 1e-300)))) - first) / (last - first) * (wide - left - right)
  let bottom = 18.0 + each * float(list.len)
  var parts = ""
  for (p, name) in [(-15.0, "1e-15"), (-10.0, "1e-10"), (-5.0, "1e-5"), (0.0, "1")]:
    parts.add "<line class=\"zero\" x1=\"" & n(x(pow(10.0, p))) & "\" x2=\"" & n(x(pow(10.0, p))) & "\" y1=\"4\" y2=\"" & n(bottom) & "\"/>" &
      text(x(pow(10.0, p)), bottom + 14, "lab", "middle", name)
  parts.add "<line stroke=\"var(--ink)\" stroke-dasharray=\"4 3\" x1=\"" & n(x(limit)) & "\" x2=\"" & n(x(limit)) & "\" y1=\"4\" y2=\"" & n(bottom) & "\"/>"
  for i, d in list:
    let y = 16.0 + each * float(i)
    parts.add text(left, y, "lab", "start", d.name) & "<line class=\"zero\" x1=\"" & n(left) & "\" x2=\"" & n(wide - right) & "\" y1=\"" & n(y + 11) & "\" y2=\"" & n(y + 11) & "\"/>"
    for k in countdown(d.values.len - 1, 0):
      let size = if k == 1: 11.0 else: 7.0           # the second is larger, so that both show when they meet
      parts.add "<g class=\"ax" & $k & "\"><rect class=\"dot\" x=\"" & n(x(d.values[k]) - size / 2) & "\" y=\"" & n(y + 11 - size / 2) & "\" width=\"" & n(size) & "\" height=\"" & n(size) & "\"/></g>"
  parts.add text(wide / 2, bottom + 30, "lab", "middle", along)
  var y = bottom + 50
  for k, s in series:
    parts.add "<g class=\"ax" & $k & "\"><rect class=\"dot\" x=\"" & n(left) & "\" y=\"" & n(y - 9) & "\" width=\"9\" height=\"9\"/>" & text(left + 15, y, "axlab", "start", s) & "</g>"
    y += 17
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(y - 8) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"
