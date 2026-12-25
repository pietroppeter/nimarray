## The two pictures of the post *An optimiser beside SciPy's*: a curve and, under it, a row for each place where a search
## looked, the first at the top. SVG text in the page's own colours (the classes of `.arr`, docs/theme.nim).
import std/[strutils, math]

type Looks* = object
  name*: string
  colour*: int                 ## which of the drawing's colours
  places*: seq[float]

const
  wide = 340.0
  left = 26.0
  right = 8.0
  top = 8.0
  high = 130.0                 ## of the curve
  row = 11.0

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func text(x, y: float; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc bumpy*(a: float): float =
  ## The third function of Moré and Thuente's paper: a V with its tip rounded, and a wave on it.
  let v = if a <= 0.99: 1.0 - a elif a >= 1.01: a - 1.0 else: (a - 1.0) * (a - 1.0) / 0.02 + 0.005
  v + 1.98 / (39.0 * PI) * sin(39.0 * PI / 2.0 * a)

proc looksPicture*(f: proc (x: float): float; first, last, low, up, empty: float; ticks: seq[float]; sets: seq[Looks]; label: string): string =
  ## `f` between `first` and `last`; up to `empty` there is no function. A place off the picture is an arrow at its edge.
  proc x(v: float): float = left + (v - first) / (last - first) * (wide - left - right)
  proc y(v: float): float = top + (up - min(v, up)) / (up - low) * high
  var rows = 0.0
  for s in sets: rows += 22.0 + row * float(s.places.len)
  let bottom = top + high + 18.0
  var parts = ""
  if empty > first:
    parts.add "<rect fill=\"var(--neutral-2)\" x=\"" & n(x(first)) & "\" y=\"" & n(top) & "\" width=\"" & n(x(empty) - x(first)) & "\" height=\"" & n(high + 14.0 + rows) & "\"/>" &
      text((x(first) + x(empty)) / 2, top + high / 2, "lab", "middle", "nothing here")
  for t in ticks:
    parts.add "<line class=\"zero\" x1=\"" & n(x(t)) & "\" x2=\"" & n(x(t)) & "\" y1=\"" & n(top) & "\" y2=\"" & n(bottom + rows - 8.0) & "\"/>" &
      text(x(t), bottom - 5.0, "lab", "middle", (if t == round(t): $int(t) else: formatFloat(t, ffDecimal, 1)))
  var path = ""
  for i in 0 .. 600:
    let a = max(first, empty) + (last - max(first, empty)) * float(i) / 600.0
    if i == 0 and empty > first: continue
    path.add (if path.len == 0: "M" else: "L") & n(x(a)) & " " & formatFloat(y(f(a)), ffDecimal, 2)
  parts.add "<path fill=\"none\" stroke=\"var(--ink)\" stroke-width=\"1.5\" d=\"" & path & "\"/>"
  var at = bottom + 10.0
  for s in sets:
    parts.add "<g class=\"ax" & $s.colour & "\">" & text(wide - right, at, "axlab", "end", s.name)
    at += 12.0
    for i, p in s.places:
      parts.add text(left - 8.0, at + 3.5, "lab", "end", $(i + 1))
      if p < first: parts.add "<path class=\"dot\" d=\"M" & n(x(first) + 2) & " " & n(at) & "l7 -4v8z\"/>"
      elif p > last: parts.add "<path class=\"dot\" d=\"M" & n(x(last) - 2) & " " & n(at) & "l-7 -4v8z\"/>"
      else: parts.add "<rect class=\"dot\" x=\"" & n(x(p) - 3.5) & "\" y=\"" & n(at - 3.5) & "\" width=\"7\" height=\"7\"/>"
      at += row
    at += 10.0
    parts.add "</g>"
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(at - 8.0) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"
