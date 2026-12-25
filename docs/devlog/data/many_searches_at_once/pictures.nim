## Draws where a search looked, as SVG text: a curve for each problem, and a dot for each question. It
## names no colour: it uses the classes of the drawings of an array (`.arr`, `.ax0`, `.ax1`, in docs/theme.nim).
import std/math

type Hunt* = object
  name*: string                          ## what is written beside the curve
  at*: (float, float)                    ## and where
  curve*: seq[(float, float)]            ## the function, for the eye: the search never sees it whole
  brackets*, finds*: seq[(float, float)] ## the places asked, by the two searches

const
  width = 340
  left = 34
  right = 10
  top = 44
  height = 230

proc text(x, y: float; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $int(x) & "\" y=\"" & $int(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc huntChart*(hunts: seq[Hunt]; across, up: (float, float); label: string): string =
  ## `across` and `up` are the first and the last value of the two axes.
  proc px(x: float): float = left.float + (x - across[0]) / (across[1] - across[0]) * float(width - left - right)
  proc py(y: float): float = top.float + (up[1] - y) / (up[1] - up[0]) * float(height)
  proc at(v: float): string = $(round(v * 10) / 10)
  var parts = ""
  for i, name in ["bracketMinimum asks", "findMinimum asks"]:
    let x = 4 + 172 * i
    parts.add "<g class=\"ax" & $i & "\"><rect class=\"dot\" x=\"" & $x & "\" y=\"6\" width=\"9\" height=\"9\"/>" &
      text(float(x + 14), 15, "axlab", "start", name) & "</g>"
  for y in countup(int(up[0]), int(up[1]), 10):
    if y == int(up[0]): parts.add "<line class=\"zero\" x1=\"" & $left & "\" x2=\"" & $(width - right) & "\" y1=\"" & at(py(y.float)) & "\" y2=\"" & at(py(y.float)) & "\"/>"
    parts.add text(float(left - 6), py(y.float) + 4, "lab", "end", $y)
  for h in hunts:
    var d = ""
    for i, p in h.curve: d.add (if i == 0: "M" else: "L") & at(px(p[0])) & " " & at(py(p[1]))
    parts.add "<g class=\"ax2\"><path class=\"wave\" d=\"" & d & "\"/></g>"
    parts.add text(px(h.at[0]), py(h.at[1]), "lab", "start", h.name)
    # findMinimum begins by asking again at the last three places: the first question stays in sight
    for i, dots in [h.finds, h.brackets]:
      parts.add "<g class=\"ax" & $(1 - i) & "\">"
      for p in dots:
        parts.add "<rect class=\"dot\" x=\"" & at(px(p[0]) - 2.5) & "\" y=\"" & at(py(p[1]) - 2.5) & "\" width=\"5\" height=\"5\"/>"
      parts.add "</g>"
  let bottom = float(top + height + 18)
  for x in countup(int(across[0]), int(across[1]), 30): parts.add text(px(x.float), bottom, "lab", "middle", $x & "°")
  parts.add text(float(left), float(top - 12), "lab", "start", "metres")
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $int(bottom + 8) & "\" width=\"" & $width &
    "\" height=\"" & $int(bottom + 8) & "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"
