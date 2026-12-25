## The two pictures of the post *A logistic regression like scikit-learn's*: small pictures of 8 by 8 squares, as SVG text in the page's
## own colours (the classes of `.arr`, docs/theme.nim).
import std/strutils

const
  tile = 6.0                   ## a pixel
  side = 8 * tile
  step = side + 14.0           ## from one small picture to the next

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func text(x, y: float; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\" style=\"fill:var(--ink)\">" & s & "</text>"

proc squares(x, y: float; numbers: seq[float]; largest: float; above, below: string): string =
  ## 64 numbers as 8 rows of squares: the farther from 0, the stronger the colour, `above` 0 one and `below` 0 the other.
  result = "<rect fill=\"var(--neutral-1)\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" width=\"" & n(side) & "\" height=\"" & n(side) & "\"/>"
  for i, v in numbers:
    let strength = abs(v) / largest
    if strength < 0.02: continue
    result.add "<rect fill=\"var(" & (if v > 0: above else: below) & ")\" fill-opacity=\"" & formatFloat(strength, ffDecimal, 2) & "\" x=\"" &
      n(x + float(i mod 8) * tile) & "\" y=\"" & n(y + float(i div 8) * tile) & "\" width=\"" & n(tile) & "\" height=\"" & n(tile) & "\"/>"

proc picture(high: float; label, parts: string): string =
  let wide = 5 * step
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"

proc coefficientsPicture*(coef: seq[seq[float]]): string =
  ## A small picture for each class: what each pixel says for it, or against it.
  var largest = 0.0
  for row in coef:
    for v in row: largest = max(largest, abs(v))
  var parts = ""
  for c, row in coef:
    let (x, y) = (7.0 + float(c mod 5) * step, 18.0 + float(c div 5) * (step + 12.0))
    parts.add text(x + side / 2, y - 5.0, "axlab", "middle", $c) & squares(x, y, row, largest, "--primary", "--secondary")
  let y = 18.0 + 2 * (step + 12.0)
  parts.add "<rect fill=\"var(--primary)\" x=\"7\" y=\"" & n(y - 8) & "\" width=\"9\" height=\"9\"/>" & text(20.0, y, "lab", "start", "ink here: more likely") &
    "<rect fill=\"var(--secondary)\" x=\"165\" y=\"" & n(y - 8) & "\" width=\"9\" height=\"9\"/>" & text(178.0, y, "lab", "start", "ink here: less likely")
  picture(y + 8.0, "Ten small pictures, one for each digit, of the pixels that speak for it and against it", parts)

proc rowsPicture*(rows: seq[tuple[title: string; pixels: seq[seq[float]]]]; label: string): string =
  ## Rows of five handwritten digits, each under its title.
  var parts = ""
  var y = 18.0
  for row in rows:
    parts.add text(7.0, y - 5.0, "axlab", "start", row.title)
    for i, p in row.pixels: parts.add squares(7.0 + float(i) * step, y, p, 1.0, "--ink", "--ink")
    y += side + 28.0
  picture(y - 20.0, label, parts)
