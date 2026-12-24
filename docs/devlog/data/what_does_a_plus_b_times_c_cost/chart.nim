## Draws a small bar chart as SVG text, for the timings of the post *What does `a + b * c`
## cost?*: one bar for each way of computing, its name above it and its number at its end.
## It names no colour: it uses the classes of the drawings of an array (`.arr`, and `.ax0`,
## `.ax1`, `.ax2` for the three colours, in docs/theme.nim).

type Bar* = object
  name*: string
  value*: float
  colour*: int      ## 0, 1 or 2: which of the three colours

const
  width = 340
  left = 4
  right = 46
  rowHeight = 34
  barHeight = 12

proc short(x: float): string =
  ## A number with one decimal under ten, none above.
  if x >= 9.95: return $int(x + 0.5)
  let tenths = int(x * 10 + 0.5)
  $(tenths div 10) & "." & $(tenths mod 10)

proc text(x, y: int; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $x & "\" y=\"" & $y & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc barChart*(bars: seq[Bar]; unit, label: string): string =
  ## `unit` says what the numbers are, above the bars; `label` describes the chart to
  ## someone who cannot see it.
  var largest = 0.0
  for b in bars:
    if b.value > largest: largest = b.value
  var parts = text(left, 10, "lab", "start", unit)
  var y = 22
  for b in bars:
    let w = max(2, int(b.value / largest * float(width - left - right) + 0.5))
    parts.add "<g class=\"ax" & $b.colour & "\">" & text(left, y + 10, "axlab", "start", b.name) &
      "<rect class=\"dot\" x=\"" & $left & "\" y=\"" & $(y + 15) & "\" width=\"" & $w & "\" height=\"" & $barHeight & "\"/>" &
      "</g>" & text(left + w + 5, y + 25, "lab", "start", short(b.value))
    y += rowHeight
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $(y + 2) &
    "\" width=\"" & $width & "\" height=\"" & $(y + 2) & "\" role=\"img\" aria-label=\"" & label & "\">" &
    parts & "</svg>"
