## The chart of the post, as SVG text: how far lines of a proof are from the truth. It names no
## colour: it uses the classes of the drawings of an array (`.arr`, `.ax0`, `.ax1`, in docs/theme.nim).
import std/[strutils, math]

const
  width = 340
  left = 48
  right = 12
  top = 34
  high = 250

proc text(x, y: int; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $x & "\" y=\"" & $y & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc across(k, last: int): int = left + (width - left - right) * k div last

proc down(error: float): int =
  ## From 1 at the top to 1e-17 at the bottom, a tenth at a time.
  top + int(-log10(max(error, 1e-17)) / 17.0 * high.float + 0.5)

proc line(x1, y1, x2, y2: int): string =
  "<line x1=\"" & $x1 & "\" y1=\"" & $y1 & "\" x2=\"" & $x2 & "\" y2=\"" & $y2 & "\" stroke=\"currentColor\" opacity=\"0.15\"/>"

proc errorChart*(first, fifth, sixth: seq[float]): string =
  ## The error of three lines of the proof, for two points closer and closer.
  let last = first.len - 1
  var parts = text(4, 12, "lab", "start", "how wrong the slope is")
  for (error, name) in [(1.0, "all of it"), (1e-4, "1e-4"), (1e-8, "1e-8"), (1e-12, "1e-12"), (1e-16, "1e-16")]:
    parts.add text(left - 6, down(error) + 4, "lab", "end", name)
    parts.add line(left, down(error), width - right, down(error))
  for k in countup(0, last, 3):
    parts.add text(across(k, last), top + high + 18, "lab", "middle", (if k == 0: "1" else: "1e-" & $k))
  parts.add text((left + width - right) div 2, top + high + 35, "lab", "middle", "distance y between the two points")
  proc curve(errors: seq[float]; class: string; square: bool): string =
    var points, marks = ""
    for k, e in errors:
      let (x, y) = (across(k, last), down(e))
      points.add $x & "," & $y & " "
      if square: marks.add "<rect class=\"dot\" x=\"" & $(x - 3) & "\" y=\"" & $(y - 3) & "\" width=\"6\" height=\"6\"/>"
      else: marks.add "<circle class=\"dot\" cx=\"" & $x & "\" cy=\"" & $y & "\" r=\"3\"/>"
    "<g class=\"" & class & "\"><polyline points=\"" & points.strip &
      "\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.5\" opacity=\"0.6\"/>" & marks & "</g>"
  parts.add curve(first, "ax0", true) & curve(fifth, "ax2", true) & curve(sixth, "ax1", false)
  parts.add "<g class=\"ax0\">" & text(across(8, last) - 12, down(first[8]) - 10, "axlab", "end", "line 1") & "</g>"
  parts.add "<g class=\"ax2\">" & text(across(9, last) + 8, down(fifth[9]) + 26, "axlab", "start", "line 5") & "</g>"
  parts.add "<g class=\"ax1\">" & text(across(9, last), down(sixth[9]) - 12, "axlab", "start", "line 6") & "</g>"
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $(top + high + 42) & "\" width=\"" & $width &
    "\" height=\"" & $(top + high + 42) & "\" role=\"img\" aria-label=\"The error of lines 1, 5 and 6 of the proof as the two points come closer: " &
    "the first two grow to a third and to a twentieth, the last stays at the last digit\">" & parts & "</svg>"
