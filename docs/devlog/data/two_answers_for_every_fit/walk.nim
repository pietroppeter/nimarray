## Draws how far a walk downhill is from two answers, step by step, as SVG text: a row of tiles for each
## answer, the distance on a scale where every line is a hundred times smaller than the one above. It
## names no colour: it uses the classes of the drawings of an array (`.arr`, `.ax0`, `.ax1`, in docs/theme.nim).
import std/math

type Trace* = object
  name*: string
  colour*: int                       ## which of the three colours
  points*: seq[(int, float)]         ## the step, and the distance after it

const
  width = 340
  left = 46
  right = 8
  top = 44
  height = 190
  decades = 16.0

proc text(x, y: float; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $int(x) & "\" y=\"" & $int(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc walkChart*(traces: seq[Trace]; label: string): string =
  var last = 1
  for t in traces:
    for p in t.points: last = max(last, p[0])
  proc across(step: int): float = float(left) + float(step) / float(last) * float(width - left - right)
  proc down(d: float): float = float(top) + min(decades, -log10(max(d, 1e-16))) / decades * float(height)
  var parts = ""
  for i, t in traces:
    parts.add "<g class=\"ax" & $t.colour & "\"><rect class=\"dot\" x=\"4\" y=\"" & $(5 + 16 * i) & "\" width=\"9\" height=\"9\"/>" &
      text(18, float(14 + 16 * i), "axlab", "start", t.name) & "</g>"
  for d in countup(0, 16, 4):
    let y = down(pow(10.0, -float(d)))
    parts.add text(float(left - 6), y + 4, "lab", "end", if d == 0: "1" else: "1e-" & $d)
  for t in traces:
    parts.add "<g class=\"ax" & $t.colour & "\">"
    for p in t.points:
      parts.add "<rect class=\"dot\" x=\"" & $int(across(p[0]) - 2) & "\" y=\"" & $int(down(p[1]) - 2) & "\" width=\"5\" height=\"5\"/>"
    parts.add "</g>"
  let bottom = float(top + height + 20)
  parts.add text(float(left), bottom, "lab", "start", "start") & text(float(width - right), bottom, "lab", "end", "step " & $last)
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $int(bottom + 8) & "\" width=\"" & $width &
    "\" height=\"" & $int(bottom + 8) & "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"
