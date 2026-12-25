## Draws the diagram that Ukichiro Nakaya made in the 1930s, as Kenneth Libbrecht's review of 2005 tells it (its figure 2):
## which kind of crystal grows at which temperature and with how much vapour in the air. The curve is computed here with
## nimarray: how much more vapour the air over supercooled water holds than ice can stand (Magnus's formulas, as the
## World Meteorological Organization gives them). The places of the kinds are read off the review's words, not measured.
import std/[strutils, math]
import nimarray

const
  (left, top, wide, tall) = (34.0, 16.0, 300.0, 230.0)
  coldest = -35.0
  most = 0.32             ## grams of vapour in a cubic metre of air, over what ice can stand

func d1(x: float): string = formatFloat(x, ffDecimal, 1)
func across(celsius: float): float = left + celsius / coldest * wide
func up(excess: float): float = top + tall - excess / most * tall

proc excessOverWater*(celsius: Array): Array {.raises: ArrayError.} =
  ## Grams of vapour in a cubic metre of air that is saturated over liquid water, beyond what is saturated over ice.
  let overWater = 611.2 * exp(17.62 * celsius / (243.12 + celsius))      # pascals
  let overIce = 611.2 * exp(22.46 * celsius / (272.62 + celsius))
  result = (overWater - overIce) / (461.5 * (celsius + 273.15)) * 1000.0

func plate(x, y, r: float): string =
  var points = ""
  for k in 0 .. 5: points.add d1(x + r * cos(float(k) * PI / 3)) & "," & d1(y + r * sin(float(k) * PI / 3)) & " "
  "<polygon class=\"kind\" points=\"" & points & "\"/>"

func star(x, y, r: float; branches = false): string =
  result = "<path class=\"kind\" d=\""
  for k in 0 .. 5:
    let (c, s) = (cos(float(k) * PI / 3), sin(float(k) * PI / 3))
    result.add "M" & d1(x) & " " & d1(y) & "L" & d1(x + r * c) & " " & d1(y + r * s)
    if branches:
      for (at, long) in [(0.45, 0.3), (0.72, 0.2)]:
        for turn in [PI / 3, -PI / 3]:
          let (px, py) = (x + at * r * c, y + at * r * s)
          result.add "M" & d1(px) & " " & d1(py) & "L" & d1(px + long * r * cos(float(k) * PI / 3 + turn)) & " " &
            d1(py + long * r * sin(float(k) * PI / 3 + turn))
  result.add "\"/>"

func column(x, y, w, h: float): string =
  "<rect class=\"kind\" x=\"" & d1(x - w / 2) & "\" y=\"" & d1(y - h / 2) & "\" width=\"" & d1(w) & "\" height=\"" & d1(h) & "\"/>"

proc nakayaDiagram*(): string {.raises: ArrayError.} =
  result = "<svg class=\"snow chart\" viewBox=\"0 0 340 296\" role=\"img\" aria-label=\"Nakaya's diagram: the kind of snow crystal by temperature and vapour\">"
  # the four bands of temperature
  for (warm, cold, name) in [(0.0, -3.5, "plates"), (-3.5, -10.0, "columns"), (-10.0, -22.0, "plates"), (-22.0, -35.0, "columns, plates")]:
    result.add "<rect class=\"band" & (if name.startsWith("columns"): " other" else: "") & "\" x=\"" & d1(across(warm)) & "\" y=\"" & d1(top) & "\" width=\"" &
      d1(across(cold) - across(warm)) & "\" height=\"" & d1(tall) & "\"/>"
    result.add "<text x=\"" & d1((across(warm) + across(cold)) / 2) & "\" y=\"" & d1(top + 11) & "\" text-anchor=\"middle\">" & name & "</text>"
  # the curve of a cloud of droplets
  let celsius = linspace(0.0, coldest, 71)
  let (xs, ys) = (toFloats(celsius), toFloats(excessOverWater(celsius)))
  var curve = ""
  for i in 0 ..< xs.len: curve.add (if i == 0: "M" else: "L") & d1(across(xs[i])) & " " & d1(up(ys[i]))
  result.add "<path class=\"curve\" d=\"" & curve & "\"/>"
  result.add "<text class=\"note\" x=\"" & d1(across(-24)) & "\" y=\"" & d1(up(0.185)) & "\">in a cloud</text>"
  # the kinds: simple at the bottom, more elaborate with more vapour
  result.add plate(across(-1.8), up(0.03), 6) & star(across(-1.8), up(0.1), 7, true)
  result.add column(across(-6.5), up(0.03), 6, 11) & column(across(-6.5), up(0.11), 4, 16) & column(across(-6.5), up(0.2), 1.5, 24)
  result.add plate(across(-16), up(0.03), 7) & plate(across(-13.5), up(0.1), 9) & star(across(-18.5), up(0.1), 9) &
    star(across(-15.3), up(0.225), 14, true)
  result.add column(across(-28), up(0.03), 6, 10) & plate(across(-31), up(0.03), 6) & column(across(-28.5), up(0.1), 5, 13)
  for (x, y, words) in [(-6.5, 0.265, "needles"), (-15.3, 0.285, "dendrites"), (-27.0, 0.065, "thick plates")]:
    result.add "<text class=\"note\" x=\"" & d1(across(x)) & "\" y=\"" & d1(up(y)) & "\" text-anchor=\"middle\">" & words & "</text>"
  # the axes
  result.add "<path class=\"axis\" d=\"M" & d1(left) & " " & d1(top) & "V" & d1(top + tall) & "H" & d1(left + wide) & "\"/>"
  for celsius in [0, -5, -10, -15, -20, -25, -30, -35]:
    result.add "<text x=\"" & d1(across(float(celsius))) & "\" y=\"" & d1(top + tall + 13) & "\" text-anchor=\"middle\">" & $celsius & "</text>"
  result.add "<text x=\"" & d1(left + wide / 2) & "\" y=\"" & d1(top + tall + 28) & "\" text-anchor=\"middle\">temperature, °C</text>"
  for excess in [0.0, 0.1, 0.2, 0.3]:
    result.add "<text x=\"" & d1(left - 5) & "\" y=\"" & d1(up(excess) + 3.5) & "\" text-anchor=\"end\">" & d1(excess) & "</text>"
  result.add "<text transform=\"translate(9 " & d1(top + tall / 2) & ") rotate(-90)\" text-anchor=\"middle\">more vapour, g/m³</text></svg>"
