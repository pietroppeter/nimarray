## The picture of the post: the day's temperature, guessed from eight looks at a thermometer. SVG text, in the page's own colours.
import std/strutils

const
  wide = 340.0
  high = 230.0
  left = 26.0
  right = 8.0
  top = 10.0
  bottom = 34.0
  coldest = 0.0
  warmest = 30.0

func n(v: float): string = formatFloat(v, ffDecimal, 1)
func x(hour: float): float = left + hour / 24.0 * (wide - left - right)
func y(degrees: float): float = top + (warmest - degrees) / (warmest - coldest) * (high - top - bottom)
func text(px, py: float; anchor, s: string): string =
  "<text class=\"lab\" x=\"" & n(px) & "\" y=\"" & n(py) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc dayPicture*(hours, guess, unsure, looksAt, looks: seq[float]; label: string): string =
  ## The guess as a line, twice what it is unsure by as a band around it, and the looks as tiles.
  var parts = ""
  for d in [0, 10, 20, 30]:
    parts.add "<line class=\"zero\" x1=\"" & n(left) & "\" x2=\"" & n(wide - right) & "\" y1=\"" & n(y(float(d))) & "\" y2=\"" & n(y(float(d))) & "\"/>" &
      text(left - 5.0, y(float(d)) + 3.5, "end", $d & "°")
  for h in [0, 6, 12, 18, 24]:
    parts.add text(x(float(h)), high - bottom + 15.0, (if h == 24: "end" elif h == 0: "start" else: "middle"), $h & (if h == 0: " h" else: ""))
  var band = ""
  for i in 0 ..< hours.len: band.add n(x(hours[i])) & "," & n(y(guess[i] + 2.0 * unsure[i])) & " "
  for k in 1 .. hours.len: band.add n(x(hours[^k])) & "," & n(y(guess[^k] - 2.0 * unsure[^k])) & " "
  parts.add "<polygon points=\"" & band.strip & "\" fill=\"var(--secondary)\" fill-opacity=\"0.22\"/>"
  var line = ""
  for i in 0 ..< hours.len: line.add (if i == 0: "M" else: "L") & n(x(hours[i])) & " " & n(y(guess[i]))
  parts.add "<path fill=\"none\" stroke=\"var(--secondary)\" stroke-width=\"2\" d=\"" & line & "\"/>"
  for i in 0 ..< looks.len:
    parts.add "<rect fill=\"var(--primary)\" x=\"" & n(x(looksAt[i]) - 3.5) & "\" y=\"" & n(y(looks[i]) - 3.5) & "\" width=\"7\" height=\"7\"/>"
  let k = high - 6.0
  parts.add "<rect fill=\"var(--primary)\" x=\"" & n(left) & "\" y=\"" & n(k - 7.0) & "\" width=\"7\" height=\"7\"/>" & text(left + 12.0, k, "start", "a look") &
    "<line stroke=\"var(--secondary)\" stroke-width=\"2\" x1=\"92\" x2=\"108\" y1=\"" & n(k - 3.5) & "\" y2=\"" & n(k - 3.5) & "\"/>" & text(113.0, k, "start", "the guess") &
    "<rect fill=\"var(--secondary)\" fill-opacity=\"0.22\" x=\"186\" y=\"" & n(k - 8.0) & "\" width=\"16\" height=\"9\"/>" & text(207.0, k, "start", "where it may be")
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"
