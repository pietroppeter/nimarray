## The two pictures of the post, as SVG text. No colour is named but the tokens; the text uses the classes of the
## drawings of an array (docs/theme.nim).
import std/[strutils, math]

proc at(x: float): string = formatFloat(x, ffDecimal, 1)

proc line(x0, y0, x1, y1: float; style: string): string =
  "<line x1=\"" & at(x0) & "\" y1=\"" & at(y0) & "\" x2=\"" & at(x1) & "\" y2=\"" & at(y1) & "\" " & style & "/>"

proc word(x, y: float; text: string; anchor = "middle"; size = 11): string =
  "<text class=\"lab\" x=\"" & at(x) & "\" y=\"" & at(y) & "\" text-anchor=\"" & anchor & "\" font-size=\"" & $size & "\">" & text & "</text>"

proc choicesPicture*(): string =
  ## Left, an ellipse and its two directions, one of them drawn both ways. Right, a circle: two pairs of directions,
  ## equally right.
  const (y, r) = (92.0, 42.0)
  proc pair(cx, turn, long, short: float; style: string): string =
    ## Two arrows at right angles from the middle, with a square at their ends.
    for (angle, size) in [(turn, long), (turn + PI / 2, short)]:
      let (x1, y1) = (cx + size * cos(angle), y - size * sin(angle))
      result.add line(cx, y, x1, y1, style)
      result.add "<circle cx=\"" & at(x1) & "\" cy=\"" & at(y1) & "\" r=\"3.5\" " & style & " fill=\"var(--paper)\"/>"
  const first = "stroke=\"var(--primary)\" stroke-width=\"2\""
  const second = "stroke=\"var(--secondary)\" stroke-width=\"2\" stroke-dasharray=\"5 3\""
  var parts = "<ellipse cx=\"90\" cy=\"92\" rx=\"70\" ry=\"32\" transform=\"rotate(-25 90 92)\" fill=\"none\" stroke=\"currentColor\" opacity=\"0.6\"/>"
  parts.add "<circle cx=\"255\" cy=\"92\" r=\"" & at(r) & "\" fill=\"none\" stroke=\"currentColor\" opacity=\"0.6\"/>"
  parts.add pair(90, degToRad(25.0), 70, 32, first)
  parts.add pair(90, degToRad(205.0), 70, 32, second)
  parts.add pair(255, degToRad(10.0), r, r, first)
  parts.add pair(255, degToRad(55.0), r, r, second)
  parts.add word(90, 18, "two different values") & word(255, 18, "two equal values")
  parts.add word(90, 178, "one line each,") & word(90, 192, "and a sign to choose")
  parts.add word(255, 178, "any two directions") & word(255, 192, "at right angles")
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 200\" width=\"340\" height=\"200\" role=\"img\" aria-label=\"" &
    "An ellipse with its two directions, each drawn both ways, and a circle with two different pairs of directions\">" & parts & "</svg>"

type TableRow* = tuple[name: string; roundings: seq[float]]   ## a table, and a distance for each way

proc roundingsPicture*(rows: seq[TableRow]; ways: seq[string]; limit: float): string =
  ## One line for each table: how many roundings each way is from giving it back, on a scale where a step is ten times
  ## more, with the limit. What is beyond the right edge is a cross.
  const (left, width, top, step) = (142.0, 340.0, 44.0, 16.0)
  let height = top + step * float(rows.len) + 26
  proc x(v: float): float = left + (log10(clamp(v, 0.1, 100.0)) + 1.0) / 3.0 * (width - left - 14)
  proc mark(way: int; cx, cy: float; beyond: bool): string =
    let colour = ["var(--primary)", "var(--secondary)", "currentColor"][way]
    if beyond:
      return line(cx - 4, cy - 4, cx + 4, cy + 4, "stroke=\"" & colour & "\" stroke-width=\"2\"") &
             line(cx - 4, cy + 4, cx + 4, cy - 4, "stroke=\"" & colour & "\" stroke-width=\"2\"")
    if way == 0: "<rect x=\"" & at(cx - 4) & "\" y=\"" & at(cy - 4) & "\" width=\"8\" height=\"8\" fill=\"" & colour & "\"/>"
    else: "<circle cx=\"" & at(cx) & "\" cy=\"" & at(cy) & "\" r=\"4\" stroke=\"" & colour & "\" stroke-width=\"1.5\" fill=\"" &
      (if way == 1: colour else: "none") & "\"/>"
  var parts = ""
  for k, w in ways:
    let cx = [12.0, 86.0, 164.0][k]
    parts.add mark(k, cx, 12, false) & word(cx + 9, 16, w, "start")
  for v in [0.1, 1.0, 10.0, 100.0]:
    parts.add line(x(v), top - 8, x(v), height - 22, "stroke=\"var(--neutral-3)\"")
    parts.add word(x(v), height - 8, (if v < 1.0: "0.1" else: $int(v)), size = 10)
  parts.add line(x(limit), top - 8, x(limit), height - 22, "stroke=\"var(--warning)\" stroke-width=\"3\"")
  parts.add word(x(limit), top - 13, "limit", size = 10)
  for k, r in rows:
    let cy = top + step * (float(k) + 0.5)
    parts.add word(left - 10, cy + 4, r.name, "end", 10)
    parts.add line(left, cy, width - 14, cy, "stroke=\"var(--neutral-2)\"")
    for w, v in r.roundings: parts.add mark(w, x(v) + (if v > 100.0: -float(w) * 6 + 6 else: 0.0), cy, v > 100.0)
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 " & at(height) & "\" width=\"340\" height=\"" & at(height) &
    "\" role=\"img\" aria-label=\"How many roundings three solvers are away on each hard table\">" & parts & "</svg>"
