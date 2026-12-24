## Draws a small line chart as SVG text, for the timings of the post *Are smaller strides
## faster?*: named places along the bottom, evenly spaced, and one line for each series,
## with a square at every measurement and the series named under the chart in its colour.
## It names no colour: it uses the classes of the drawings of an array (`.arr`, and `.ax0`,
## `.ax1`, `.ax2` for the three colours, in docs/theme.nim).

type Series* = object
  name*: string
  values*: seq[float]

const
  width = 340
  left = 30
  right = 10
  top = 24
  plotHeight = 170

proc niceStep(largest: float): float =
  ## A round distance between two lines of the grid, so that there are four to eight.
  result = 0.1
  for step in [0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 50.0, 100.0]:
    result = step
    if largest / step <= 7.0: break

proc short(x: float): string =
  ## A number of the grid: no decimals when it has none.
  let tenths = int(x * 10 + 0.5)
  if tenths mod 10 == 0: $(tenths div 10) else: $(tenths div 10) & "." & $(tenths mod 10)

proc text(x, y: int; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $x & "\" y=\"" & $y & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc lineChart*(places: seq[string]; series: seq[Series]; unit, along, label: string): string =
  ## `places` are the names along the bottom, `along` says what they are, `unit` what the
  ## numbers are; `label` describes the chart to someone who cannot see it.
  var largest = 0.0
  for s in series:
    for v in s.values:
      if v > largest: largest = v
  let step = niceStep(largest)
  var ceiling = step
  while ceiling < largest: ceiling += step
  let spread = float(width - left - right) / float(places.len)
  proc x(i: int): int = left + int(spread * (float(i) + 0.5))
  proc y(v: float): int = top + plotHeight - int(v / ceiling * float(plotHeight) + 0.5)
  var parts = text(0, 10, "lab", "start", unit)
  var line = 0.0
  while line <= ceiling + step / 2:
    parts.add "<line class=\"zero\" x1=\"" & $left & "\" x2=\"" & $(width - right) & "\" y1=\"" & $y(line) &
      "\" y2=\"" & $y(line) & "\"/>"
    parts.add text(left - 4, y(line) + 3, "lab", "end", short(line))
    line += step
  for i, name in places:
    parts.add text(x(i), top + plotHeight + 14, "lab", "middle", name)
  parts.add text((left + width - right) div 2, top + plotHeight + 29, "lab", "middle", along)
  var legendTop = top + plotHeight + 46
  for k, s in series:
    var path = ""
    var marks = ""
    for i, v in s.values:
      path.add (if i == 0: "M" else: " L") & $x(i) & " " & $y(v)
      marks.add "<rect class=\"dot\" x=\"" & $(x(i) - 3) & "\" y=\"" & $(y(v) - 3) & "\" width=\"6\" height=\"6\"/>"
    parts.add "<g class=\"ax" & $k & "\"><path class=\"axis\" d=\"" & path & "\"/>" & marks &
      "<rect class=\"dot\" x=\"" & $left & "\" y=\"" & $(legendTop - 8) & "\" width=\"9\" height=\"9\"/>" &
      text(left + 15, legendTop, "axlab", "start", s.name) & "</g>"
    legendTop += 16
  let height = legendTop - 6
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $height &
    "\" width=\"" & $width & "\" height=\"" & $height & "\" role=\"img\" aria-label=\"" & label & "\">" &
    parts & "</svg>"
