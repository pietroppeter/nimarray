## The pictures of the post *A planet lost, and found with least squares*, as SVG text: the sky of 7 December 1801 (`skyMap`), the
## orbits from above (`above`), and how far each sighting is from an orbit (`strip`). The board to press draws with them too.
import std/strutils
from std/math import `mod`
import nimarray
import orbit, sightings

const
  wide* = 340.0
  moon* = 0.52                   ## how wide the full moon is, in degrees

func n*(x: float): string = formatFloat(x, ffDecimal, 1)

func svg(high: float; label, inside: string): string =
  "<svg class=\"orbit\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" role=\"img\" aria-label=\"" &
    label & "\">" & inside & "</svg>"

func line(x1, y1, x2, y2: float; class: string): string =
  "<line class=\"" & class & "\" x1=\"" & n(x1) & "\" y1=\"" & n(y1) & "\" x2=\"" & n(x2) & "\" y2=\"" & n(y2) & "\"/>"
func words(x, y: float; text: string; class = ""; anchor = "start"): string =
  "<text x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\"" & (if class.len > 0: " class=\"" & class & "\"" else: "") & ">" & text & "</text>"
func disc(x, y, r: float; class: string): string =
  "<circle class=\"" & class & "\" cx=\"" & n(x) & "\" cy=\"" & n(y) & "\" r=\"" & n(r) & "\"/>"

# ---- the sky

type Mark* = object
  long*, lat*: float
  class*, name*: string
  under*: bool                   ## its name goes under it
  small*: bool

type Part* = object
  ## A piece of the sky, in degrees: longitudes from `right` to `left` (east is left when you look up at the south), latitudes from
  ## `low` to `high`, with a line every `step` degrees.
  right*, left*, low*, high*, step*: float

const
  widePart* = Part(right: 160.0, left: 181.0, low: 8.0, high: 13.0, step: 5.0)
  nearPart* = Part(right: 172.6, left: 177.0, low: 9.5, high: 10.9, step: 1.0)

func skyHigh(p: Part): float = 26.0 + (p.high - p.low) * wide / (p.left - p.right)
func skyX(p: Part; long: float): float = (p.left - long) * wide / (p.left - p.right)
func skyY(p: Part; lat: float): float = 10.0 + (p.high - lat) * wide / (p.left - p.right)

proc skyMarks*(marks: openArray[Mark]; part = widePart): string =
  ## Discs with a name. One that is off the map waits at its edge.
  for m in marks:
    let x = min(max(part.skyX((m.long + 360.0) mod 360.0), 6.0), wide - 6.0)
    let y = min(max(part.skyY(m.lat), 16.0), part.skyHigh - 22.0)
    result.add disc(x, y, (if m.small: 2.2 else: 4.5), m.class)
    if m.name.len > 0:
      let anchor = if x > wide - 60.0: "end" elif x < 60.0: "start" else: "middle"
      let at = if anchor == "end": min(x + 6.0, wide - 2.0) elif anchor == "start": max(x - 6.0, 2.0) else: x
      result.add words(at, (if m.under: y + 16.0 else: y - 9.0), m.name, anchor = anchor)

proc skyFrame*(part = widePart): string =
  ## The sheet of the map, and the full moon to measure with.
  var d = float(int(part.right / part.step) + 1) * part.step
  while d < part.left:
    result.add line(part.skyX(d), 10.0, part.skyX(d), part.skyHigh - 16.0, "grid") & words(part.skyX(d), part.skyHigh - 4.0, $int(d) & "°", "soft", "middle")
    d += part.step
  d = float(int(part.low / part.step) + 1) * part.step
  while d < part.high:
    result.add line(0.0, part.skyY(d), wide, part.skyY(d), "grid") & words(2.0, part.skyY(d) - 3.0, $int(d) & "°", "soft")
    d += part.step
  let r = moon / 2.0 * wide / (part.left - part.right)
  result.add "<circle class=\"moon\" cx=\"" & n(wide - r - 6.0) & "\" cy=\"" & n(part.skyHigh - 22.0 - r) & "\" r=\"" & n(r) & "\"/>" &
    words(wide - 2.0 * r - 10.0, part.skyHigh - 22.0, "the full moon", "soft", "end")

proc skyMap*(marks: openArray[Mark]; label: string; part = widePart): string =
  svg(part.skyHigh, label, skyFrame(part) & "<g data-part=\"sky\">" & skyMarks(marks, part) & "</g>")

# ---- the orbits from above

const
  aboveHigh = 320.0
  scale = 46.0                   ## the distance from the earth to the sun, in the picture

func px(x: float): float = wide / 2.0 + scale * x
func py(y: float): float = aboveHigh / 2.0 - 2.0 - scale * y

proc path(points: Array; class: string; close = true): string {.raises: ArrayError.} =
  ## A line through places given as rows.
  let v = toFloats(points[_, 0 .. 1])
  result = "<path class=\"path " & class & "\" d=\""
  for i in 0 ..< v.len div 2:
    result.add (if i == 0: "M" else: "L") & n(px(v[2 * i])) & " " & n(py(v[2 * i + 1]))
  result.add (if close: "Z" else: "") & "\"/>"

proc ellipse*(orbit: Array; class: string): string {.raises: ArrayError.} =
  ## A whole turn, in 90 places.
  let e = elements(orbit)
  if e.stretch >= 0.95 or e.size <= 0.0: return ""
  let turn = 365.25 * e.size * sqrt(asarray(e.size))
  path(along(expandDims(orbit, 0), expandDims(linspace(0.0, 1.0, 91) * turn, 0))[0, _, _], class)

proc placeOn(orbit: Array; day: float): tuple[x, y: float] {.raises: ArrayError.} =
  let p = along(expandDims(orbit, 0), asarray([[day - middle]]))[0, 0, _]
  (px(toFloat(p[0])), py(toFloat(p[1])))

proc onOrbit*(orbit: Array; class: string): string {.raises: ArrayError.} =
  ## The ellipse, the piece Piazzi saw, and where the body is on 7 December, with the line of sight from the earth.
  let seen = along(expandDims(orbit, 0), expandDims(linspace(1.0, 42.0, 9) - middle, 0))[0, _, _]
  let (x, y) = placeOn(orbit, foundAt)
  let home = toFloats(skyOf(asarray([foundAt])).earth)
  result = ellipse(orbit, class) & path(seen, class & " thick", close = false) &
    line(px(home[0]), py(home[1]), x, y, "look") & disc(x, y, 5.0, "fill-" & class)

proc aboveFrame*(): string {.raises: ArrayError.} =
  ## The sun, and the earth's year with the piece of it from which Piazzi looked.
  let year = skyOf(linspace(1.0, 366.0, 74)).earth
  let weeks = skyOf(linspace(1.0, 42.0, 9)).earth
  let home = toFloats(skyOf(asarray([foundAt])).earth)
  let was = toFloats(skyOf(asarray([21.0])).earth)
  result = path(year, "axis") & path(weeks, "round thick", close = false) & disc(px(0.0), py(0.0), 7.0, "fill-sun") &
    words(px(0.0), py(0.0) + 20.0, "sun", anchor = "middle") & disc(px(home[0]), py(home[1]), 4.0, "fill-round") &
    words(px(home[0]) + 8.0, py(home[1]) + 4.0, "earth, 7 Dec") & words(px(was[0]) + 5.0, py(was[1]) + 14.0, "Jan")

proc above*(inside, label: string): string {.raises: ArrayError.} =
  svg(aboveHigh, label, aboveFrame() & "<g data-part=\"above\">" & inside & "</g>")

# ---- the sightings, beside an orbit

const
  stripHigh* = 176.0
  reach* = 160.0                 ## the strip goes this many seconds of arc up and down
func stripX*(day: float): float = 36.0 + (day - 1.0) / 41.0 * (wide - 48.0)
func stripY*(seconds: float; reach = reach): float = 80.0 - min(max(seconds, -reach), reach) / reach * 72.0

func curve*(day, y: seq[float]; class: string; reach = reach): string =
  result = "<path class=\"path " & class & "\" d=\""
  for i in 0 ..< day.len: result.add (if i == 0: "M" else: "L") & n(stripX(day[i])) & " " & n(stripY(y[i], reach))
  result.add "\"/>"

func dots*(day, y: seq[float]; moved = -1; reach = reach): string =
  for i in 0 ..< day.len:
    result.add disc(stripX(day[i]), stripY(y[i], reach), (if i == moved: 7.0 else: 4.0), (if i == moved: "fill-moved" else: "fill-seen"))

func stripFrame*(reach = reach; tick = 60.0): string =
  for t in [-2.0 * tick, -tick, 0.0, tick, 2.0 * tick]:
    result.add line(36.0, stripY(t, reach), wide, stripY(t, reach), (if t == 0.0: "axis" else: "grid")) &
      words(32.0, stripY(t, reach) + 4.0, (if t > 0.0: "+" else: "") & $int(t) & "″", "soft", "end")
  for (day, name) in [(1.0, "1 Jan"), (15.0, "15 Jan"), (32.0, "1 Feb"), (42.0, "11")]:
    result.add words(stripX(day), stripHigh - 6.0, name, "soft", "middle")

func strip*(inside, label: string; reach = reach; tick = 60.0; drag = false): string =
  svg(stripHigh, label, stripFrame(reach, tick) & "<g data-part=\"strip\">" & inside & "</g>" &
    (if drag: "<rect class=\"drag\" data-i=\"strip\" width=\"340\" height=\"160\" fill=\"transparent\"/>" else: ""))

# ---- one wild sighting, by both rules

func wildChart*(wild, bySquares, bySizes: seq[float]; label: string): string =
  ## How far off December is (up) for a last sighting that is off by so much (across, in seconds of arc).
  const (top, most) = (20.0, 600.0)
  func x(w: float): float = 34.0 + w / most * (wide - 50.0)
  func y(d: float): float = 176.0 - d / top * 160.0
  var inside = ""
  for d in [0.0, 5.0, 10.0, 15.0, 20.0]:
    inside.add line(34.0, y(d), wide - 16.0, y(d), (if d == 0.0: "axis" else: "grid")) & words(30.0, y(d) + 4.0, $int(d) & "°", "soft", "end")
  for w in [0.0, 200.0, 400.0, 600.0]: inside.add words(x(w), 192.0, $int(w) & "″", "soft", "middle")
  for (d, class) in [(bySquares, "his"), (bySizes, "ours")]:
    inside.add "<path class=\"path " & class & "\" d=\""
    for i in 0 ..< wild.len: inside.add (if i == 0: "M" else: "L") & n(x(wild[i])) & " " & n(y(d[i]))
    inside.add "\"/>"
  inside.add words(x(330.0), y(14.5), "least squares", anchor = "end") & words(x(330.0), y(2.6), "least sizes")
  svg(200.0, label, inside)
