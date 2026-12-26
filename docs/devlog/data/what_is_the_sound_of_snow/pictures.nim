## The pictures of the post *What is the sound of snow?*, as SVG text: how loud each pitch is, a waveform, two flakes, their bubbles, how
## much a layer keeps. They name no colour but the page's own, so they follow light and dark. The figures to press draw with them too.
import std/[math, strutils]
import narry

const
  wide = 340.0
  left = 36.0
  right = 332.0
  above = 18.0
  primary = "var(--primary)"
  secondary = "var(--secondary)"
  faint = "stroke=\"currentColor\" stroke-opacity=\".14\""

func n(x: float): string =
  result = formatFloat(x, ffDecimal, 1)
  if result.endsWith(".0"): result.setLen(result.len - 2)
  if result == "-0": result = "0"

func words(x, y: float; anchor, s: string; more = ""): string =
  "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\"" & more & ">" & s & "</text>"
func line(x1, y1, x2, y2: float; more = faint): string =
  "<line x1=\"" & n(x1) & "\" y1=\"" & n(y1) & "\" x2=\"" & n(x2) & "\" y2=\"" & n(y2) & "\" " & more & "/>"
func disc(x, y: float; more: string): string =
  "<circle cx=\"" & n(x) & "\" cy=\"" & n(y) & "\" r=\"3.6\" " & more & "/>"
func svg(high: float; label, inside: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & inside & "</svg>"

type Line* = object
  ## A line of a chart and its name. `accent`: 1 the page's first colour, 2 its second, 0 grey. A chart with `dots` has marks and no line.
  name*: string
  x*, y*: seq[float]
  accent*: int
  dashed*, dots*: bool

func ink(l: Line): string = (case l.accent
  of 1: primary
  of 2: secondary
  else: "currentColor")

type Sheet = object
  x0, x1, y0, y1, tall: float
  logX: bool

func px(s: Sheet; x: float): float =
  let part = if s.logX: ln(x / s.x0) / ln(s.x1 / s.x0) else: (x - s.x0) / (s.x1 - s.x0)
  left + part * (right - left)
func py(s: Sheet; y: float): float = above + (s.y1 - clamp(y, s.y0, s.y1)) / (s.y1 - s.y0) * s.tall

func drawn(s: Sheet; l: Line): string =
  if l.dots:
    for i in 0 ..< l.x.len: result.add disc(s.px(l.x[i]), s.py(l.y[i]), "fill=\"" & l.ink & "\"")
    return
  var d = ""
  for i in 0 ..< l.x.len: d.add (if i == 0: "M" else: "L") & n(s.px(l.x[i])) & " " & n(s.py(l.y[i]))
  "<path d=\"" & d & "\" fill=\"none\" stroke=\"" & l.ink & "\" stroke-width=\"" & (if l.accent == 0: "1.4\" stroke-opacity=\".6" else: "2.2") & "\"" &
    (if l.dashed: " stroke-dasharray=\"4 3\"" else: "") & "/>"

func chart(s: Sheet; xs, ys: seq[float]; xName, yName, label: string; lines: seq[Line]; under = ""; unit = ""): string =
  let foot = above + s.tall
  var body = words(0, 10, "start", yName) & under
  for y in ys: body.add line(left, s.py(y), right, s.py(y)) & words(left - 5, s.py(y) + 4, "end", n(y) & unit)
  for x in xs: body.add line(s.px(x), foot, s.px(x), foot + 4, "stroke=\"currentColor\" stroke-opacity=\".5\"") & words(s.px(x), foot + 16, "middle", n(x))
  body.add words(right, foot + 31, "end", xName)
  for l in lines: body.add drawn(s, l)
  var y = foot + 48
  for l in lines:
    if l.name.len == 0: continue
    body.add (if l.dots: disc(left + 9, y - 4, "fill=\"" & l.ink & "\"")
              else: line(left, y - 4, left + 18, y - 4, "stroke=\"" & l.ink & "\" stroke-width=\"" & (if l.accent == 0: "1.4\" stroke-opacity=\".6" else: "2.2") & "\"" & (if l.dashed: " stroke-dasharray=\"4 3\"" else: "")))
    body.add words(left + 24, y, "start", l.name)
    y += 16
  svg(y - 8, label, body)

const twoPeaks* = [(250.0, 400.0), (1000.0, 1600.0)]

func spectra*(lines: seq[Line]; label: string; lowest = -30.0; marks = true): string =
  ## Decibels against pitch, with Arabadzhi's two peaks shaded.
  let s = Sheet(x0: 100.0, x1: 4600.0, y0: lowest, y1: 0.0, tall: 150.0, logX: true)
  var under = ""
  if marks:
    for (a, b) in twoPeaks:
      under.add "<rect x=\"" & n(s.px(a)) & "\" y=\"" & n(above) & "\" width=\"" & n(s.px(b) - s.px(a)) & "\" height=\"" & n(s.tall) &
        "\" fill=\"currentColor\" fill-opacity=\".1\"/>"
  var ys: seq[float]
  for k in 0 .. 3: ys.add lowest / 3.0 * float(k)
  chart(s, @[100.0, 200, 400, 1000, 2000, 4000], ys, "hertz (waves a second)", "decibels under the loudest", label, lines, under)

func pressures*(a, b, envelopeA, envelopeB: seq[float]): string =
  ## The two flakes, one under the other, each inside its envelope.
  let foot = 2 * 96.0 + above
  var body = words(0, 10, "start", "pascals")
  for k, (x, e) in [(a, envelopeA), (b, envelopeB)]:
    let middle = above + 48.0 + 96.0 * float(k)
    func at(i: int): float = left + (float(i) + 0.5) / float(x.len) * (right - left)
    for v in [-2.0, 0.0, 2.0]: body.add line(left, middle - 18 * v, right, middle - 18 * v) & words(left - 5, middle - 18 * v + 4, "end", n(v))
    var paths: array[3, string]
    for i in 0 ..< x.len:
      for p, v in [x[i], e[i], -e[i]]: paths[p].add (if i == 0: "M" else: "L") & n(at(i)) & " " & n(middle - 18 * v)
    for p in 1 .. 2: body.add "<path d=\"" & paths[p] & "\" fill=\"none\" stroke=\"currentColor\" stroke-opacity=\".45\" stroke-dasharray=\"3 3\"/>"
    body.add "<path d=\"" & paths[0] & "\" fill=\"none\" stroke=\"" & primary & "\" stroke-width=\"1.8\"/>"
  for i in 0 .. 4:
    let x = left + float(i) / 4 * (right - left)
    body.add words(x, foot + 14, (if i == 4: "end" else: "middle"), $(25 * i))
  body.add words(right, foot + 29, "end", "millionths of a second")
  svg(foot + 34, "The pressure of two snowflakes under water", body)

func rings*(lines: seq[Line]): string =
  chart(Sheet(x0: 0.0, x1: 130.0, y0: 0.0, y1: 20.0, tall: 150.0), @[0.0, 20, 40, 60, 80, 100, 120], @[0.0, 5, 10, 15, 20], "thousands of waves a second",
        "how long it rings (Q)", "How long a bubble rings, against its pitch", lines)

func keeps*(lines: seq[Line]): string =
  chart(Sheet(x0: 0.0, x1: 1700.0, y0: 0.0, y1: 80.0, tall: 150.0), @[0.0, 400, 800, 1200, 1600], @[0.0, 20, 40, 60, 80], "hertz (waves a second)",
        "part of the sound that stays in the snow", "What a layer of new snow keeps, against the pitch", lines, unit = "%")

proc wave*(sound: Array; seconds: float; label: string): string {.raises: ArrayError.} =
  ## How far the sound swings each way, a column for each point of the picture, with a line to show where the listening is.
  const columns = 148
  let each = sound.shape[0] div columns
  let x = reshape(sound[0 ..< each * columns], [columns, each])
  let (high, low) = (toFloats(max(x, axis = 1)), toFloats(min(x, axis = 1)))
  var most = 1e-6
  for i in 0 ..< columns: most = max(most, max(high[i], -low[i]))
  var d = ""
  for i in 0 ..< columns:
    let at = n(left + 2.0 * float(i) + 1.0)
    d.add "M" & at & " " & n(44.0 - 34.0 * high[i] / most) & "V" & n(44.6 - 34.0 * low[i] / most)
  let foot = 80.0
  svg(98, label, line(left, 44, right, 44) & "<path d=\"" & d & "\" stroke=\"currentColor\" stroke-width=\"1.4\"/>" &
    line(left, foot, right, foot, "stroke=\"currentColor\" stroke-opacity=\".5\"") & words(left, foot + 15, "middle", "0") &
    words(right, foot + 15, "end", n(seconds) & " s") &
    "<line data-head x1=\"-9\" x2=\"-9\" y1=\"6\" y2=\"80\" stroke=\"" & primary & "\" stroke-width=\"2\"/>")
