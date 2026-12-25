## Draws an array of strengths (pieces, pitches) as a picture: time to the right, pitch up,
## more ink where the sound is stronger. It is SVG text and names no colour but the page's own, so
## it follows light and dark. Each step of grey is half as strong as the one before.
import std/strutils
import nimarray

const
  shades* = 8           ## a strength below 1/256 of the strongest is left empty
  left = 34.0           ## room for the hertz
  above = 16.0
  wide* = 340.0
  tall = 190.0
  mostRows = 256        ## more pitches than this are drawn two by two, or four by four

type Mark* = object
  ## A name beside the picture, for the pitches from `low` to `high`.
  low*, high*: float
  name*: string

func n(x: float): string =
  result = formatFloat(x, ffDecimal, 2)
  while result.endsWith("0"): result.setLen(result.len - 1)
  if result.endsWith("."): result.setLen(result.len - 1)

func fill(k: int): string =
  "fill=\"currentColor\" fill-opacity=\"" & n(0.95 - 0.115 * float(k)) & "\""

func words(x, y: float; anchor, s: string; class = "lab"): string =
  "<text class=\"" & class & "\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

func line(x1, y1, x2, y2: float; more = ""): string =
  "<line x1=\"" & n(x1) & "\" y1=\"" & n(y1) & "\" x2=\"" & n(x2) & "\" y2=\"" & n(y2) & "\" stroke=\"currentColor\" " & more & "/>"

proc levels*(strength: Array): Array {.raises: ArrayError.} =
  ## How many times each strength must be doubled to reach the strongest: 0, 1, 2 ... `shades`.
  let relative = maximum(strength / max(strength), 1e-9)
  astype(minimum(floor(-log2(relative)), float(shades)), dtInt64)

func plotRight*(marks: bool): float = (if marks: wide - 74.0 else: wide - 6.0)
func plotLeft*(): float = left

proc picture*(strength: Array; top, seconds: float; rate: int; label: string;
              marks: seq[Mark] = @[]; cut = 0.0; height = tall): string {.raises: ArrayError.} =
  ## `strength` as `spectrogram` gives it, up to `top` hertz. `cut` draws a dashed line there.
  let right = plotRight(marks.len > 0)
  let bottom = above + height
  var step = float(rate) / 2.0 / float(strength.shape[1] - 1)      # hertz from a pitch to the next
  var some = strength[_, 0 ..< int(top / step)]
  while some.shape[1] > mostRows:                                  # pairs of rows: keep the stronger
    some = max(reshape(some, @[some.shape[0], some.shape[1] div 2, 2]), axis = 2)
    step = 2.0 * step
  let (pieces, pitches) = (some.shape[0], some.shape[1])
  let k = toInts(levels(matrixTranspose(some)))
  let w = (right - left) / float(pieces)
  func y(hertz: float): float = bottom - clamp(hertz, 0.0, top) / top * height
  var paths: array[shades + 1, string]
  for p in 0 ..< pitches:
    let (low, high) = (y((float(p) - 0.5) * step), (if p == pitches - 1: above else: y((float(p) + 0.5) * step)))
    var start = 0
    while start < pieces:
      let this = k[p * pieces + start]
      var stop = start + 1
      while stop < pieces and k[p * pieces + stop] == this: inc stop
      if this < shades:
        let x = n(left + float(start) * w)
        paths[this].add "M" & x & " " & n(high) & "H" & n(left + float(stop) * w) & "V" & n(low) & "H" & x & "z"
      start = stop
  var body = words(0, 10, "start", "hertz (waves a second)")
  body.add "<g shape-rendering=\"crispEdges\">"
  for i in 0 ..< shades:
    if paths[i].len > 0: body.add "<path " & fill(i) & " d=\"" & paths[i] & "\"/>"
  body.add "</g>"
  for i in 0 .. 4:
    let hertz = top / 4 * float(i)
    body.add words(left - 5, y(hertz) + (if i == 0: 0.0 else: 4.0), "end", $int(hertz))
    if i > 0: body.add line(left, y(hertz), right, y(hertz), "stroke-opacity=\".14\"")
  body.add line(left, above, left, bottom, "stroke-opacity=\".5\"") & line(left, bottom, right, bottom, "stroke-opacity=\".5\"")
  for i in 0 .. 4:
    let at = float(i) / 4
    let x = left + at * (right - left)
    body.add line(x, bottom, x, bottom + 4, "stroke-opacity=\".5\"")
    body.add words(x, bottom + 16, (if i == 4: "end" elif i == 0: "start" else: "middle"), n(at * seconds) & (if i < 4: "" elif marks.len > 0: " s" else: " seconds"))
  for m in marks:
    body.add "<path d=\"M" & n(right + 3) & " " & n(y(m.high)) & "h4V" & n(y(m.low)) & "h-4\" fill=\"none\" stroke=\"currentColor\"/>"
    let lines = m.name.split("|")
    var ty = (y(m.high) + y(m.low)) / 2 + 4 - 6 * float(lines.len - 1)
    for part in lines:
      body.add words(right + 11, ty, "start", part)
      ty += 12
  if cut > 0: body.add line(left, y(cut), right, y(cut), "stroke-dasharray=\"5 3\" stroke-width=\"1.5\"")
  body.add "<line data-head=\"1\" x1=\"-9\" x2=\"-9\" y1=\"" & n(above) & "\" y2=\"" & n(bottom) & "\" stroke=\"var(--primary)\" stroke-width=\"2\"/>"
  # what a shade means
  let key = bottom + 26
  body.add words(left, key + 10, "start", "strongest")
  for i in 0 ..< shades:
    body.add "<rect " & fill(i) & " x=\"" & n(left + 58 + 14 * float(i)) & "\" y=\"" & n(key) & "\" width=\"14\" height=\"12\"/>"
  body.add words(left + 62 + 14 * float(shades), key + 10, "start", "each step half as strong")
  let full = key + 16
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(full) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & body & "</svg>"

# ----------------------------------------------------------- the walk that finds one pitch
proc walks*(wave: Array; cycles: seq[int]; names: seq[string]; label: string): string {.raises: ArrayError.} =
  ## For each number of turns in `cycles`: one step for every sample of `wave`, as long as the
  ## sample, in a direction that turns that many times. A panel each, a ring at the start and
  ## a disc at the end.
  let samples = wave.shape[0]
  const panel = 165.0
  var body = ""
  for i, c in cycles:
    let steps = wave * exp(-2'j * pi * c * arange(samples) / samples)
    let places = toComplexes(cumulativeSum(steps, includeInitial = true))
    let ox = float(i) * 175.0
    let scale = 118.0 / (float(samples) / 2)
    func at(k: int): (float, float) = (ox + 28 + places[k].re * scale, 88.0 - places[k].im * scale)
    body.add "<rect x=\"" & n(ox + 0.5) & "\" y=\"20\" width=\"" & n(panel - 1) & "\" height=\"136\" fill=\"none\" stroke=\"currentColor\" stroke-opacity=\".25\"/>"
    body.add words(ox, 12, "start", names[i])
    var d = ""
    for k in 0 .. samples:
      let (x, y) = at(k)
      d.add (if k == 0: "M" else: "L") & n(x) & " " & n(y)
    body.add "<path d=\"" & d & "\" fill=\"none\" stroke=\"var(--secondary)\" stroke-width=\"1.5\"/>"
    let (sx, sy) = at(0)
    let (ex, ey) = at(samples)
    body.add "<circle cx=\"" & n(ex) & "\" cy=\"" & n(ey) & "\" r=\"5\" fill=\"var(--primary)\"/>"
    body.add "<circle cx=\"" & n(sx) & "\" cy=\"" & n(sy) & "\" r=\"8\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.5\"/>"
  body.add "<circle cx=\"8\" cy=\"172\" r=\"6\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.5\"/>" & words(19, 176, "start", "the start")
  body.add "<circle cx=\"98\" cy=\"172\" r=\"5\" fill=\"var(--primary)\"/>" & words(108, 176, "start", "the end, after " & $samples & " steps")
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 182\" width=\"340\" role=\"img\" aria-label=\"" & label & "\">" & body & "</svg>"
