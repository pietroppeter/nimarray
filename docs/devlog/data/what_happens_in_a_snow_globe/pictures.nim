## The pictures of the post *What happens in a snow globe*, as SVG text: three swirls, how long the water moves, the way of one flake,
## and heaps. They name no colour but the page's own, so they follow light and dark.
import std/[math, strutils]
import narry except round
import water

const
  wide = 340.0
  primary = "var(--primary)"
  secondary = "var(--secondary)"

func n(x: float; digits = 1): string =
  result = formatFloat(x, ffDecimal, digits)
  if '.' in result: result = result.strip(leading = false, chars = {'0'}).strip(leading = false, chars = {'.'})
  if result in ["-0", ""]: result = "0"

func words(x, y: float; anchor, s: string): string =
  "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"
func path(d, ink: string; thick: float; more = ""): string =
  "<path d=\"" & d & "\" fill=\"none\" stroke=\"" & ink & "\" stroke-width=\"" & n(thick) & "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" " & more & "/>"
func ring(x, y, r: float; more = "fill=\"none\""): string =
  "<circle cx=\"" & n(x) & "\" cy=\"" & n(y) & "\" r=\"" & n(r) & "\" stroke=\"currentColor\" stroke-opacity=\".45\" stroke-width=\"1.6\" " & more & "/>"
func svg(high: float; label, inside: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & inside & "</svg>"

# ---- snow

func snow(x, y: seq[float]; cx, cy, r, thick: float): string =
  ## A dot for each flake: a line of no length with round ends.
  var d = ""
  for i in 0 ..< x.len: d.add "M" & n(cx + r * x[i]) & " " & n(cy - r * y[i]) & "h0"
  path(d, "var(--photo-light)", thick, "stroke-opacity=\".85\"")

func still*(x, y: seq[float]): string =
  ## The globe before it is touched.
  let (cx, cy, r) = (170.0, 160.0, 146.0)
  svg(338, "A snow globe with its snow at rest",
    "<path d=\"M" & n(cx - 66) & " " & n(cy + 131) & "h132l22 34h-176z\" fill=\"var(--neutral-7)\"/>" &
    ring(cx, cy, r + 2, "fill=\"var(--photo-dark)\"") & snow(x, y, cx, cy, r, 5.0))

func heaps*(all: seq[tuple[tilt: int; x, y: seq[float]]]): string =
  ## The same snow in a glass that is tilted more and more, as the room sees it. The mark on the glass was at the bottom.
  let r = 50.0
  var body = ""
  for k, h in all:
    let (cx, cy, a) = (56.0 + 114.0 * float(k), 56.0, degToRad(float(h.tilt)))
    var x, y = newSeq[float](h.x.len)
    # tilting the pull one way is turning the glass the other way
    for i in 0 ..< h.x.len:
      x[i] = cos(a) * h.x[i] - sin(a) * h.y[i]
      y[i] = sin(a) * h.x[i] + cos(a) * h.y[i]
    let (mx, my) = (sin(a), -cos(a))
    body.add ring(cx, cy, r + 1, "fill=\"var(--photo-dark)\"") & snow(x, y, cx, cy, r, 1.9)
    body.add path("M" & n(cx + mx * (r + 1)) & " " & n(cy - my * (r + 1)) & "L" & n(cx + mx * (r + 9)) & " " & n(cy - my * (r + 9)), primary, 4)
    body.add words(cx, 136, "middle", (if h.tilt == 0: "upright" else: "tilted " & $h.tilt & "°"))
  svg(144, "The heap of snow in a globe upright, tilted by 15 and by 45 degrees", body)

# ---- swirls

type Kind* = enum
  ## Three swirls whose names say what they do.
  spin = "Spin", wring = "Wring", roll = "Roll"

proc swirl*(w: Water; what: Kind): Array {.raises: ArrayError.} =
  ## How much of each of the fifty makes this one. Swirls that fade equally fast can be mixed in any way, so we ask for the mixture nearest
  ## to a simple movement.
  let (x, weight) = places()
  let zero = zeros(shape(weight))
  let aim = case what
    of spin: stack([x[2, _], zero, -x[0, _]])
    of wring: stack([x[2, _] * x[1, _], zero, -x[0, _] * x[1, _]])
    of roll: stack([zero, 1.0 - 2.0 * sum(x * x, axis = 0), zero])
  let all = w.pushed(w.powers.at(x), aim * weight)
  let slowest = if what == spin: w.fades[0] else: w.fades[3]
  let kept = all * astype(abs(w.fades - slowest) < 0.01, dtFloat64)
  kept / vectorNorm(kept)

proc follow(w: Water; much, start: Array; seconds: float; steps: int): seq[Array] {.raises: ArrayError.} =
  ## Where drops that start at some points are, moment by moment.
  var x = start
  result.add x
  let part = seconds / float(steps)
  for i in 1 .. steps:
    let half = x + w.flow(much, w.powers.at(x)).u * (part / 2.0)
    x = x + w.flow(much, w.powers.at(half)).u * part
    result.add x

proc swirls*(w: Water): string {.raises: ArrayError.} =
  let r = 50.0
  var body = ""
  for what in Kind:
    let (cx, cy) = (56.0 + 114.0 * float(ord(what)), 56.0)
    # drops all around, on a few circles
    var at: seq[float]
    let circles = case what
      of spin: @[(0.72, 0.0), (0.45, 0.62), (0.45, -0.62), (0.32, 0.0)]
      of wring: @[(0.62, 0.45), (0.62, -0.45), (0.3, 0.72), (0.3, -0.72)]
      of roll: @[(0.22, 0.0)]
    let around = if what == roll: 7 else: 4
    for axis in 0 .. 2:
      for (far, up) in circles:
        for k in 0 ..< around:
          let a = 2.0 * PI * (float(k) + 0.3) / float(around)
          at.add(if axis == 0: far * cos(a) elif axis == 1: up else: far * sin(a))
    let ways = w.follow(w.swirl(what), reshape(asarray(at), [3, -1]), (if what == roll: 2.6 else: 1.5), 40)
    # seen from a little above
    let look = degToRad(24.0)
    var spots: seq[seq[float]]
    for x in ways: spots.add toFloats(x)
    let many = at.len div 3
    var (back, front) = ("", "")
    for i in 0 ..< many:
      var d = ""
      var (px, py, qx, qy, deep) = (0.0, 0.0, 0.0, 0.0, 0.0)
      for k, s in spots:
        let (x, y, z) = (s[i], s[many + i], s[2 * many + i])
        (qx, qy) = (px, py)
        px = cx + r * x
        py = cy - r * (y * cos(look) - z * sin(look))
        deep += y * sin(look) + z * cos(look)
        d.add (if k == 0: "M" else: "L") & n(px) & " " & n(py)
      let long = hypot(px - qx, py - qy) + 0.001
      let (ux, uy) = ((px - qx) / long, (py - qy) / long)
      let tip = "M" & n(px - ux * 5 - uy * 3.4) & " " & n(py - uy * 5 + ux * 3.4) & "L" & n(px) & " " & n(py) & "L" & n(px - ux * 5 + uy * 3.4) & " " & n(py - uy * 5 - ux * 3.4)
      let ink = if what == wring and at[many + i] < 0.0: secondary else: primary
      if deep < 0.0: back.add path(d & tip, ink, 1.3, "stroke-opacity=\".4\"")
      else: front.add path(d & tip, ink, 2.0)
    body.add ring(cx, cy, r + 1) & back & front & words(cx, 128, "middle", $what)
  svg(136, "Three swirls: the water spins, wrings, and rolls up in the middle and down at the side", body)

# ---- charts

func stirred*(speeds: seq[tuple[name: string; v: seq[float]]]; step, most: float): string =
  ## The speed of the water after each gesture, one under the other, on the same scale.
  let (left, right, tall) = (8.0, 332.0, 46.0)
  var body = ""
  for k, s in speeds:
    let foot = 62.0 + 66.0 * float(k)
    var d = "M" & n(left) & " " & n(foot)
    var top = 0.0
    for i in 0 ..< s.v.len:
      d.add "L" & n(left + (right - left) * float(i) / float(s.v.len - 1)) & " " & n(foot - tall * s.v[i] / most)
      top = max(top, s.v[i])
    body.add "<path d=\"" & d & "L" & n(right) & " " & n(foot) & "z\" fill=\"" & secondary & "\" fill-opacity=\".22\"/>" & path(d, secondary, 2.0)
    body.add path("M" & n(left) & " " & n(foot) & "H" & n(right), "currentColor", 1, "stroke-opacity=\".35\"")
    body.add words(right, foot - tall + 4, "end", s.name & ": at most " & n(top, 2))
  let foot = 62.0 + 66.0 * float(speeds.len - 1)
  let last = float(speeds[0].v.len) * step
  for t in countup(0, int(last), 3): body.add words(left + (right - left) * float(t) / last, foot + 16, (if t == 0: "start" elif float(t) >= last - 0.1: "end" else: "middle"), $t & (if t == 0: " s" else: ""))
  svg(foot + 24, "How fast the water moves after each of the four gestures", body)

func ways*(all: seq[tuple[name: string; x, y: seq[float]]]): string =
  ## The way of one flake in each globe, from above to below, at the same scale; a dot for each picture on the screen.
  var body = ""
  let scale = 420.0
  for k, w in all:
    let (cx, top) = (85.0 + 170.0 * float(k), 24.0)
    let middle = (min(w.x) + max(w.x)) / 2.0
    let up = min(w.y)
    var (line, dots) = ("", "")
    for i in 0 ..< w.x.len:
      let (px, py) = (cx + scale * (w.x[i] - middle), top + 8 + scale * (w.y[i] - up))
      line.add (if i == 0: "M" else: "L") & n(px) & " " & n(py)
      dots.add "M" & n(px) & " " & n(py) & "h0"
    let ink = if k == 0: primary else: secondary
    body.add words(cx, 12, "middle", w.name) & path(line, ink, 1.0, "stroke-opacity=\".6\"") & path(dots, ink, 3.6)
  var high = 0.0
  for w in all: high = max(high, (max(w.y) - min(w.y)) * scale)
  svg(high + 44, "The way of one flake in the first globe, a jagged line, and in this one, a smooth one", body)
