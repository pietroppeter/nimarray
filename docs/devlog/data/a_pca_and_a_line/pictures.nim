## The two pictures of the post, as SVG text in the page's own colours: points of three kinds on a plane, and points with a line through them.
import std/strutils

const
  wide = 340.0
  high = 300.0
  left = 42.0
  right = 8.0
  top = 10.0
  bottom = 52.0

type Frame = object
  ## What part of the plane is drawn.
  x0, x1, y0, y1: float

func n(v: float): string = formatFloat(v, ffDecimal, 1)
func x(f: Frame; v: float): float = left + (v - f.x0) / (f.x1 - f.x0) * (wide - left - right)
func y(f: Frame; v: float): float = top + (f.y1 - v) / (f.y1 - f.y0) * (high - top - bottom)
func text(px, py: float; anchor, s: string): string =
  "<text class=\"lab\" x=\"" & n(px) & "\" y=\"" & n(py) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

func mark(kind: int; px, py: float): string =
  ## A square, a circle or a triangle, each in its colour, so that the kinds are told apart without the colours too.
  case kind
  of 0: "<rect fill=\"var(--primary)\" fill-opacity=\"0.8\" x=\"" & n(px - 3.0) & "\" y=\"" & n(py - 3.0) & "\" width=\"6\" height=\"6\"/>"
  of 1: "<circle fill=\"none\" stroke=\"var(--secondary)\" stroke-width=\"1.6\" cx=\"" & n(px) & "\" cy=\"" & n(py) & "\" r=\"3\"/>"
  else: "<path fill=\"var(--success)\" fill-opacity=\"0.85\" d=\"M" & n(px) & " " & n(py - 4.0) & "l4 7h-8z\"/>"

func axes(f: Frame; across, up: seq[int]; below, beside: string): string =
  for v in up:
    result.add "<line class=\"zero\" x1=\"" & n(left) & "\" x2=\"" & n(wide - right) & "\" y1=\"" & n(f.y(float(v))) & "\" y2=\"" & n(f.y(float(v))) & "\"/>" &
      text(left - 5.0, f.y(float(v)) + 3.5, "end", $v)
  for v in across: result.add text(f.x(float(v)), high - bottom + 14.0, "middle", $v)
  result.add text((left + wide - right) / 2.0, high - bottom + 29.0, "middle", below)
  result.add "<text class=\"lab\" text-anchor=\"middle\" transform=\"translate(10 " & n((top + high - bottom) / 2.0) & ") rotate(-90)\">" & beside & "</text>"

func whole(parts, label: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"

func winePicture*(places: seq[float]; grower: seq[float]; label: string): string =
  ## A mark for each wine at its two numbers (`places` holds them two by two), and what each mark is.
  let f = Frame(x0: -4.8, x1: 4.8, y0: -4.2, y1: 4.2)
  var parts = f.axes(@[-4, -2, 0, 2, 4], @[-4, -2, 0, 2, 4], "along the first direction", "along the second")
  for i in 0 ..< grower.len: parts.add mark(int(grower[i]), f.x(places[2 * i]), f.y(places[2 * i + 1]))
  for k, name in ["first grower", "second", "third"]:
    let at = [54.0, 158.0, 238.0][k]
    parts.add mark(k, at, high - 9.0) & text(at + 9.0, high - 5.5, "start", name)
  whole(parts, label)

func linePicture*(across, up: seq[float]; slope, start: float; label: string): string =
  ## A mark for each person, and the line that misses them least.
  let f = Frame(x0: 17.0, x1: 43.0, y0: 0.0, y1: 360.0)
  var parts = f.axes(@[20, 25, 30, 35, 40], @[0, 100, 200, 300], "body mass index", "how far it went in a year")
  for i in 0 ..< across.len:
    parts.add "<rect fill=\"var(--secondary)\" fill-opacity=\"0.5\" x=\"" & n(f.x(across[i]) - 2.0) & "\" y=\"" & n(f.y(up[i]) - 2.0) & "\" width=\"4\" height=\"4\"/>"
  parts.add "<line stroke=\"var(--primary)\" stroke-width=\"2.5\" x1=\"" & n(f.x(f.x0)) & "\" x2=\"" & n(f.x(f.x1)) & "\" y1=\"" & n(f.y(start + slope * f.x0)) &
    "\" y2=\"" & n(f.y(start + slope * f.x1)) & "\"/>"
  whole(parts, label)
