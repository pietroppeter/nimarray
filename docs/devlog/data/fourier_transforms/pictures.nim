## The two pictures of the post, as SVG text. No colour is named but the tokens.
import std/[strutils, math]

type Distances* = tuple[n: int, numpy, ours: float]
  ## A length, and how far NumPy's transform and nimarray's are from the exact one.

proc at(x: float): string = formatFloat(x, ffDecimal, 1)

proc word(x, y: float; text: string; anchor = "middle"; size = 11): string =
  "<text class=\"lab\" x=\"" & at(x) & "\" y=\"" & at(y) & "\" text-anchor=\"" & anchor & "\" font-size=\"" & $size & "\">" & text & "</text>"

proc line(x1, y1, x2, y2: float; more = "opacity=\"0.5\""): string =
  "<line x1=\"" & at(x1) & "\" y1=\"" & at(y1) & "\" x2=\"" & at(x2) & "\" y2=\"" & at(y2) & "\" stroke=\"currentColor\" " & more & "/>"

proc svg(height: int; label, parts: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 " & $height & "\" width=\"340\" height=\"" & $height &
    "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"

proc wavesPicture*(signal, strength: seq[float]): string =
  ## The signal above, against time; under it, how strong each pitch is, as bars.
  var parts = word(10, 16, "the signal: one second", "start")
  var path = ""
  for i, y in signal:
    path.add (if i == 0: "M" else: "L") & at(12 + 316 * float(i) / float(signal.len - 1)) & " " & at(75 - 36 * y)
  parts.add line(12, 75, 328, 75, "opacity=\"0.35\"")
  parts.add "<path d=\"" & path & "\" fill=\"none\" stroke=\"var(--secondary)\" stroke-width=\"2\"/>"
  parts.add word(10, 146, "its transform: how strong each pitch is", "start")
  let step = 316.0 / float(strength.len)
  for k, s in strength:
    let x = 12 + step * float(k)
    if s > 0.01:
      parts.add "<rect x=\"" & at(x) & "\" y=\"" & at(236 - 72 * s) & "\" width=\"" & at(step - 3) & "\" height=\"" & at(72 * s) & "\" fill=\"var(--primary)\"/>"
    if k mod 5 == 0 or s > 0.01: parts.add word(x + (step - 3) / 2, 251, $k)
  parts.add line(12, 236, 328, 236)
  parts.add word(328, 268, "turns in a second", "end")
  svg(276, "A signal made of two waves, and its transform: a tall bar at 5 turns a second and a short one at 12", parts)

proc distancePicture*(rows: seq[Distances]; limit: float): string =
  ## A dot for each length: how far from the exact answer, in roundings of the largest number.
  const (left, right, floor, top) = (34.0, 330.0, 220.0, 24.0)
  let most = rows[^1].n
  proc x(n: int): float = left + (right - left) * float(n) / float(most)
  proc y(d: float): float = floor - (floor - top) * d / (limit + 0.5)
  var parts = ""
  for d in countup(0, int(limit), 2):
    parts.add line(left, y(float(d)), right, y(float(d)), (if d == int(limit): "stroke-dasharray=\"5 4\" opacity=\"0.8\"" else: "opacity=\"0.2\""))
    parts.add word(left - 6, y(float(d)) + 4, $d, "end")
  parts.add word(right, y(limit) - 6, "what the tests allow", "end")
  for r in rows:
    parts.add "<circle cx=\"" & at(x(r.n)) & "\" cy=\"" & at(y(r.numpy)) & "\" r=\"2.4\" fill=\"var(--primary)\"/>"
    parts.add "<rect x=\"" & at(x(r.n) - 2) & "\" y=\"" & at(y(r.ours) - 2) & "\" width=\"4\" height=\"4\" fill=\"var(--secondary)\"/>"
  for n in [1, 64, 128, 192, 256]:
    if n <= most: parts.add word(x(n), floor + 16, $n)
  parts.add word(right, floor + 32, "length of the signal", "end")
  parts.add "<circle cx=\"40\" cy=\"270\" r=\"4\" fill=\"var(--primary)\"/>" & word(50, 274, "NumPy", "start")
  parts.add "<rect x=\"116\" y=\"266\" width=\"8\" height=\"8\" fill=\"var(--secondary)\"/>" & word(130, 274, "nimarray", "start")
  svg(284, "For signals of 1 to 256 numbers, the distance of NumPy's transform and of nimarray's from the exact one: both stay far below the limit", parts)
